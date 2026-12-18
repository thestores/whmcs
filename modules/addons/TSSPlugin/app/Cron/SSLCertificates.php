<?php

namespace TSSPlugin\App\Cron;

use Exception;
use TSSPlugin\App\Libs\Certificates\CertificateSyncHelpers;
use TSSPlugin\App\Libs\Gateway\SSLTrustCenterApi;
use TSSPlugin\App\Models\CronCheck;
use TSSPlugin\App\Repositories\Whmcs\AddonModuleRepository;
use TSSPlugin\App\Kernel\Console\Command;
use TSSPlugin\App\Libs\Logs\Logger;
use Symfony\Component\Console\Input\InputInterface;
use Symfony\Component\Console\Output\OutputInterface;
use Symfony\Component\Console\Style\SymfonyStyle;

/**
 * Class Sample
 * @package TSSPlugin\App\Cron
 */
class SSLCertificates extends Command
{
    /**
     * Command name
     * @var string
     */
    protected $name = 'SSLCertificates';

    /**
     * Command description
     * @var string
     */
    protected $description = 'SSL Certificates sync.';

    /**
     * Command help text
     * @var string
     */
    protected $help = '';

    /**
     * Configure command
     */
    protected function setup()
    {
    }

    /**
     * Run your custom code
     * @param InputInterface $input
     * @param OutputInterface $output
     * @return int|null|void
     */
    protected function process(InputInterface $input, OutputInterface $output, SymfonyStyle $io)
    {
        $checkCron = (new AddonModuleRepository())->checkCron('cron2');
        if($checkCron === false)
        {
            return;
        }

        $addonConfig = (new AddonModuleRepository())->getModuleConfiguration();
        // not connected yet (the setup wizard is not finished): nothing to ask
        $credentials = (array)($addonConfig['credentials'] ?? []);

        $timestamp = time();
        $errors = false;
        // certificate (item) ID => status reported by the vendor
        $reported = [];
        // ACME / Plan + Automate subscriptions reported as changed (SUB-5)
        $subscriptionFeed = new \TSSPlugin\App\Libs\Subscriptions\SubscriptionFeed();

        $lastSync = (new AddonModuleRepository())->getLastCertificatesSync();
        // /services/updates?since=<unix time>: changes since the last successful run, 5 minutes overlap for changes
        // made while the previous run was going; first run looks one week back
        $since = $lastSync ? max(0, (int)$lastSync - 300) : $timestamp - 7 * 86400;

        $errorToDB = '';

        foreach ($credentials as $vendor => $credential)
        {
            \TSSPlugin\App\Libs\Support\TraceId::nextItem();
            try {

                $provider = strtolower($vendor);
                $sandbox  = $provider == 'tss' && $credential['OperationMode'] == 'sandbox';
                if($sandbox)
                {
                    $credential['PartnerCode'] = $credential['TestPartnerCode'];
                    $credential['AuthToken'] =  $credential['TestAuthToken'];
                }

                if(empty($credential['PartnerCode']) || empty($credential['AuthToken'])) continue;

                // sandbox credentials only work on the sandbox gateway
                $api = new SSLTrustCenterApi($vendor, $credential['PartnerCode'], $credential['AuthToken'], 'tls', $sandbox);
                $updates = $api->ordersUpdate($since);

                foreach ($updates as $update)
                {
                    \TSSPlugin\App\Libs\Support\TraceId::nextItem();
                    // subscriptions: read again after the TLS orders (SubscriptionFeed)
                    if(is_array($update) && $subscriptionFeed->add((string)$vendor, $update))
                    {
                        continue;
                    }
                    // TLS only: S/MIME, code / document signing and the other orders have their own refresh below
                    if(empty($update['id']) || (isset($update['category']) && $update['category'] !== 'tls'))
                    {
                        continue;
                    }
                    $reported[(string)$update['id']] = isset($update['status']) ? (string)$update['status'] : '';
                }

            } catch (Exception $e) {

                $errorToDB = $e->getMessage();
                $errors    = true; // keep the last sync time, so the next run asks for these changes again
                $io->write('Error Check Status: ' . $e->getMessage());
                continue;

            }
        }

        if($errors === false)
        {
            (new AddonModuleRepository())->updateLastCertificatesSync($timestamp);
        }

        // order requests that got no answer: find their orders (M-30)
        try
        {
            foreach(\TSSPlugin\App\Libs\Certificates\UnconfirmedOrder::reconcile() as $line)
            {
                $io->write('Unconfirmed order ' . $line . "\n");
            }
        }
        catch(\Throwable $e)
        {
            $io->write('Unconfirmed orders: ' . $e->getMessage());
        }

        // product addons and their certificate services ended outside the module's own calls (M-14)
        try
        {
            foreach(\TSSPlugin\App\Libs\Certificates\AddonCertificates::reconcile() as $change)
            {
                Logger::info('Product addon certificates: ' . $change);
            }
        }
        catch(\Throwable $e)
        {
            $io->write('Product addon check: ' . $e->getMessage());
        }

        $certificatesQuery = CertificateSyncHelpers::getCertificatesQuery()
            ->whereIn('tblsslorders.remoteid', array_map('strval', array_keys($reported)) ?: ['0']);

        // one-time conversion: orders that still hold the order ID instead of the certificate (item) ID are never
        // reported by /services/updates - each is read once and its item ID stored (CertificateSyncHelpers)
        $legacyCertificates = CertificateSyncHelpers::itemIdConversionBatch(array_map('strval', array_keys($reported)));


        $output->write('Start checking certificates...') .

        $io->title('Progress Bar!');
        $io->progressStart($certificatesQuery->count());

        $failed  = [];
        $toCheck = array_merge($certificatesQuery->get()->toArray(), $legacyCertificates);
        foreach ($toCheck as $certificate) {
            \TSSPlugin\App\Libs\Support\TraceId::nextItem();

            $io->progressAdvance(1);

            try {

                // a reported order: its status decides whether the order is read (CertificateSyncHelpers);
                // an order of the item ID conversion is always read
                if(array_key_exists((string)$certificate['remoteid'], $reported))
                {
                    CertificateSyncHelpers::applyReportedStatus($certificate, $reported[(string)$certificate['remoteid']], $addonConfig);
                }
                else
                {
                    CertificateSyncHelpers::syncCertificate($certificate, $addonConfig);
                }
                CertificateSyncHelpers::clearAwaitingConfiguration((int)$certificate['id']);

            } catch (\Throwable $e) {

                // counted as handled: an order that keeps failing must not hold a place among the oldest ones for ever
                \WHMCS\Database\Capsule::table('tblsslorders')->where('serviceid', (int)$certificate['id'])->update(['updated_at' => date('Y-m-d H:i:s')]);

                // submitted, but the client never chose how to validate: the order waits, it has not failed (read less often, see CertificateSyncHelpers)
                if(SSLTrustCenterApi::isAwaitingConfiguration($e))
                {
                    CertificateSyncHelpers::markAwaitingConfiguration((int)$certificate['id']);
                    $io->write('Waiting for configuration: service #' . (int)$certificate['id']);
                    continue;
                }

                $failed[$certificate['id']] = $e->getMessage();
                $io->write('Error: ' . $e->getMessage());

                Logger::error($e->getMessage(), \TSSPlugin\App\Libs\Support\LogContext::exception($e, ['service' => $certificate['id']]));

                continue;

            }


        }

        // certificates bought at payment and completed with their token outside WHMCS (a hosting panel plugin): the
        // services waiting for their details take those orders over (App\Libs\Certificates\IncompleteOrder)
        foreach(\TSSPlugin\App\Libs\Certificates\IncompleteOrder::adoptReported(array_keys($reported)) as $serviceId => $message)
        {
            $failed[$serviceId] = $message;
        }
        // orders migrated from the legacy TheSSLStore module that were bought at payment: their token is read once
        foreach(\TSSPlugin\App\Libs\Certificates\IncompleteOrder::claimMigratedBatch() as $serviceId => $message)
        {
            $failed[$serviceId] = $message;
        }

        // S/MIME and code signing orders (own order data, not in the /services/updates handling above)
        foreach(\TSSPlugin\App\Libs\ProductLines\GatewayOrderService::TYPES as $type)
        {
            try
            {
                foreach($type::refreshOpen() as $serviceId => $message)
                {
                    $failed[$serviceId] = $message;
                    $io->write('Error (' . $type::LABEL . '): ' . $message);
                }
            }
            catch(Exception $e)
            {
                $io->write('Error (' . $type::LABEL . '): ' . $e->getMessage());
            }
        }

        // one line that says how many orders failed and which, instead of the message of the last one
        if($failed)
        {
            $errorToDB = \TSSPlugin\App\Libs\Support\CronErrors::summary($failed, count($toCheck));
        }

        // subscriptions the vendors reported as changed: details, sign-in links, EAB keys read again (SUB-5)
        list($subscriptionsRead, $subscriptionErrors) = $subscriptionFeed->refresh();
        foreach($subscriptionErrors as $serviceId => $message)
        {
            $io->write('Subscription of service #' . $serviceId . ': ' . $message);
            $errorToDB = $errorToDB ?: $message;
        }

        // ACME subscriptions waiting for their certificate and not reported above (were refreshed by the retired
        // SSLCertificatesProcessing; kept while the TheSSLStore feed does not report every change)
        foreach(\TSSPlugin\App\Models\AcmeSubscription::where('status', 'pending')->whereNotIn('service_id', $subscriptionsRead ?: [0])->get() as $subscription)
        {
            \TSSPlugin\App\Libs\Support\TraceId::nextItem();
            try
            {
                \TSSPlugin\App\Libs\Subscriptions\AcmeHelpers::refreshAcmeCertificateDetails($subscription->service_id);
            }
            catch(\Throwable $e)
            {
                $errorToDB = $errorToDB ?: $e->getMessage();
            }
        }

        // legacy migration housekeeping: expired backup tables, log rows older than 30 days
        try
        {
            \TSSPlugin\App\Migration\Engine::housekeeping();
        }
        catch(\Throwable $e)
        {
            $errorToDB = $errorToDB ?: $e->getMessage();
        }

        // instant updates from GoGetSSL are on by default while an order waits (not shown as a cron error: the order
        // status sync above still covers every order)
        try
        {
            \TSSPlugin\App\Libs\Certificates\InstantUpdates::ensure();
        }
        catch(\Throwable $e)
        {
            Logger::error('Instant updates: ' . $e->getMessage());
        }

        CronCheck::updateOrCreate(
            ['type' => 'SSLCertificates'],
            ['last_run' => date('Y-m-d H:i:s'), 'last_error' => $errorToDB]
        );

        $io->progressFinish();
        $io->success('Finished!');
    }
}
