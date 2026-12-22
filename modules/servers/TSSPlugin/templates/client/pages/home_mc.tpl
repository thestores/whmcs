{if $allOk === true}
<div class="validate-ssl-unified tss-cert tss-smime">

    <div id="tss-mc-alerts">
        {if $flashSuccess}
            <div class="alert alert-success" role="alert">{$flashSuccess nofilter}</div>
        {/if}
        {if $flashError}
            <div class="alert alert-danger" role="alert">{$flashError|escape:'html':'UTF-8':false}</div>
        {/if}
        {if $refreshError}
            <div class="alert alert-warning" role="alert">{$text->t('smimeRefreshFailed')} {$refreshError|escape:'html':'UTF-8':false}</div>
        {/if}
    </div>

    <section class="tss-card tss-hero tss-hero--{$mcTone|escape}">
        <div class="tss-hero__head">
            <span class="tss-hero__icon">
                <svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M12 15a6 6 0 1 0 0-12 6 6 0 0 0 0 12Z"/><path d="m8.21 13.89-1.21 7.11 5-3 5 3-1.21-7.12"/></svg>
            </span>
            <div class="tss-hero__title">
                {if $mcOrdered}<span class="tss-badge tss-badge--{$mcTone|escape}">{$mcStatusText|escape:'html':'UTF-8':false}</span>{/if}
                <h3>{$productName|escape}</h3>
            </div>
        </div>
        {if $mcStep}
        {* where the order stands: paid, the client's enrolment, the certificate authority's validation, issued *}
        <div class="tss-steps">
            <span class="tss-step tss-step--done">
                <span class="tss-step__n"><svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><path d="m20 6-11 11-5-5"/></svg></span> {$text->t('sslStepPaid')}
            </span>
            <span class="tss-step{if $mcStep > 2} tss-step--done{elseif $mcStep == 2} tss-step--current{/if}">
                <span class="tss-step__n">{if $mcStep > 2}<svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><path d="m20 6-11 11-5-5"/></svg>{else}2{/if}</span> {$text->t('mcStepEnrolment')}
            </span>
            <span class="tss-step{if $mcStep > 3} tss-step--done{elseif $mcStep == 3} tss-step--current tss-step--running{/if}">
                <span class="tss-step__n">{if $mcStep > 3}<svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><path d="m20 6-11 11-5-5"/></svg>{else}3{/if}</span> {$text->t('mcStepValidation')}
            </span>
            <span class="tss-step{if $mcStep == 4} tss-step--done{/if}">
                <span class="tss-step__n">{if $mcStep == 4}<svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><path d="m20 6-11 11-5-5"/></svg>{else}4{/if}</span> {$text->t('sslStepIssued')}
            </span>
        </div>
        {/if}
        <div class="tss-hero__foot">
            <p>
                {if !$mcOrdered}{$text->t('mcInfoNotOrdered')}
                {elseif $mcEnrollmentLink}{$text->t('mcInfoIncomplete')}
                {elseif $mcStatus == 'active'}{$text->t('mcInfoActive')}
                {elseif $mcTone == 'wait'}{$text->t('mcInfoPending')}
                {elseif $mcTone == 'off'}{$text->t('smimeInfoClosed')}
                {else}{$text->t('smimeInfoContactSupport')}{/if}
            </p>
            <div class="tss-actions">
                {if $mcEnrollmentLink}
                    <a class="tss-btn tss-btn--primary" href="{$mcEnrollmentLink|escape}" target="_blank" rel="noopener">
                        <svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M15 3h6v6M10 14 21 3M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/></svg>
                        {$text->t('mcOpenEnrollment')}
                    </a>
                {/if}
                {if $mcCanOrder}
                    <button id="tss-mc-order" type="button" class="tss-btn tss-btn--primary">
                        <span>{$text->t('mcOrderNow')}</span>
                    </button>
                {/if}
                {if $mcOrdered}
                    <button id="tss-mc-refresh" type="button" class="tss-btn{if $mcTone == 'wait'} tss-btn--primary{/if}">
                        <svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M3 12a9 9 0 0 1 9-9 9.75 9.75 0 0 1 6.74 2.74L21 8"/><path d="M21 3v5h-5"/><path d="M21 12a9 9 0 0 1-9 9 9.75 9.75 0 0 1-6.74-2.74L3 16"/><path d="M8 16H3v5"/></svg>
                        <span>{$text->t('smimeRefreshDetails')}</span>
                    </button>
                {/if}
            </div>
        </div>
    </section>

    {if $mcStep == 3}
    {* the certificate authority validates the order: what it checks and what the client has to watch for *}
    <section class="tss-card tss-card--running">
        <h4 class="tss-card__title">
            <svg class="tss-ic tss-spin" viewBox="0 0 24 24" aria-hidden="true"><path d="M21 12a9 9 0 1 1-6.22-8.56"/></svg>
            {$text->t('mcValidationSection')}
        </h4>
        <div class="tss-form">
            <p class="tss-note tss-note--plain">{$text->t('mcValidationIntro')}</p>
            <ul class="tss-list">
                <li><strong>{$text->t('mcValidationOrgTitle')}</strong> {$text->t('mcValidationOrg')}</li>
                <li><strong>{$text->t('mcValidationMarkTitle')}</strong> {$text->t('mcValidationMark')}</li>
                <li><strong>{$text->t('mcValidationDomainsTitle')}</strong> {$text->t('mcValidationDomains')}</li>
            </ul>
            <p class="tss-note tss-note--plain">{$text->t('mcValidationIssued')}</p>
        </div>
        {if $mcDomains}
        <dl class="tss-dl">
            {foreach $mcDomains as $mcDomain}
                <dt class="tss-mono">{$mcDomain.name|escape}</dt>
                <dd>{if $mcDomain.approved}<span class="tss-badge tss-badge--ok">{$text->t('mcDomainApproved')}</span>{else}<span class="tss-badge tss-badge--wait">{$text->t('mcDomainWaiting')}</span>{/if}</dd>
            {/foreach}
        </dl>
        {/if}
    </section>
    {/if}

    {if $mcMark || $mcLogo}
    {* the mark the client enrolled: the logo (shown as an image only - an SVG is never put into the page as markup) *}
    <section class="tss-card">
        <h4 class="tss-card__title">
            <svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><rect width="18" height="18" x="3" y="3" rx="2"/><circle cx="9" cy="9" r="2"/><path d="m21 15-3.09-3.09a2 2 0 0 0-2.82 0L6 21"/></svg>
            {$text->t('mcMarkSection')}
        </h4>
        <div class="tss-mark">
            <div class="tss-mark__logo">
                {if $mcLogo}<img src="{$mcLogo|escape}" alt="{$text->t('mcLogoAlt')}" width="140" height="140">{else}<span class="tss-note tss-note--plain">{$text->t('mcNoLogo')}</span>{/if}
            </div>
            {if $mcMark}
            <dl class="tss-dl tss-mark__details">
                {if $mcMark.typeLabel}<dt>{$text->t('mcMarkType')}</dt><dd>{$mcMark.typeLabel|escape:'html':'UTF-8':false}</dd>{/if}
                {if $mcMark.registration.number}<dt>{$text->t('mcRegNumber')}</dt><dd class="tss-mono">{$mcMark.registration.number|escape}</dd>{/if}
                {if $mcMark.registration.country}<dt>{$text->t('mcRegCountry')}</dt><dd>{$mcMark.registration.country|escape}</dd>{/if}
                {if $mcMark.registration.state}<dt>{$text->t('mcRegState')}</dt><dd>{$mcMark.registration.state|escape}</dd>{/if}
                {if $mcMark.registration.locality}<dt>{$text->t('mcRegLocality')}</dt><dd>{$mcMark.registration.locality|escape}</dd>{/if}
                {if $mcMark.citation}<dt>{$text->t('mcCitation')}</dt><dd>{$mcMark.citation|escape}</dd>{/if}
                {if $mcMark.logoUrl}<dt>{$text->t('mcHostedLogo')}</dt><dd><a href="{$mcMark.logoUrl|escape}" target="_blank" rel="noopener" style="word-break:break-all">{$mcMark.logoUrl|escape}</a></dd>{/if}
                {if $mcMark.certificateUrl}<dt>{$text->t('mcHostedCertificate')}</dt><dd><a href="{$mcMark.certificateUrl|escape}" target="_blank" rel="noopener" style="word-break:break-all">{$mcMark.certificateUrl|escape}</a></dd>{/if}
            </dl>
            {/if}
        </div>
        {if $mcLogo || $mcLogoLink}
        <div class="tss-form">
            <div class="tss-actions">
                {if $mcLogo}
                    <a class="tss-btn" href="{$mcLogo|escape}" download="logo.svg">
                        <svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><path d="m7 10 5 5 5-5"/><path d="M12 15V3"/></svg>
                        {$text->t('mcDownloadLogo')}
                    </a>
                {/if}
                {if $mcLogoLink}
                    <a class="tss-btn" href="{$mcLogoLink|escape}" target="_blank" rel="noopener">
                        <svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M15 3h6v6M10 14 21 3M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/></svg>
                        {$text->t('mcUpdateLogo')}
                    </a>
                {/if}
            </div>
            {if $mcLogoLink}<p class="tss-note tss-note--plain tss-mark__hint">{$text->t('mcUpdateLogoHint')}</p>{/if}
        </div>
        {/if}
    </section>
    {/if}

    {if $mcOrg || $mcContacts}
    <section class="tss-card">
        <h4 class="tss-card__title">
            <svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M3 21h18"/><path d="M5 21V7l7-4 7 4v14"/><path d="M9 21v-6h6v6"/></svg>
            {$text->t('mcOrgSection')}
        </h4>
        <dl class="tss-dl">
            {if $mcOrg}
            <dt>{$text->t('mcOrgName')}</dt><dd>{$mcOrg.name|escape}</dd>
            {if $mcOrg.assumedName}<dt>{$text->t('mcOrgAssumedName')}</dt><dd>{$mcOrg.assumedName|escape}</dd>{/if}
            {if $mcOrg.unit}<dt>{$text->t('mcOrgUnit')}</dt><dd>{$mcOrg.unit|escape}</dd>{/if}
            {if $mcOrg.addressLines}<dt>{$text->t('mcOrgAddress')}</dt><dd>{foreach $mcOrg.addressLines as $mcLine}{$mcLine|escape}{if !$mcLine@last}<br>{/if}{/foreach}</dd>{/if}
            {if $mcOrg.phone}<dt>{$text->t('mcOrgPhone')}</dt><dd>{$mcOrg.phone|escape}</dd>{/if}
            {if $mcOrg.duns}<dt>{$text->t('mcOrgDuns')}</dt><dd class="tss-mono">{$mcOrg.duns|escape}</dd>{/if}
            {/if}
            {foreach $mcContacts as $mcContact}
            <dt>{$mcContact.label|escape:'html':'UTF-8':false}</dt>
            <dd>{$mcContact.name|escape}{if $mcContact.title}, {$mcContact.title|escape}{/if}{if $mcContact.email}<br><a href="mailto:{$mcContact.email|escape}">{$mcContact.email|escape}</a>{/if}{if $mcContact.phone}<br>{$mcContact.phone|escape}{/if}</dd>
            {/foreach}
        </dl>
    </section>
    {/if}

    {if $mcEnrollmentLink}
    <section class="tss-card">
        <h4 class="tss-card__title">
            <svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M9 11l3 3L22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg>
            {$text->t('mcEnrollmentSection')}
        </h4>
        <div class="tss-form"><p class="tss-note tss-note--plain">{$text->t('mcEnrollmentHint')}</p></div>
        <dl class="tss-dl">
            <dt>{$text->t('mcEnrollmentLink')}</dt>
            <dd><a href="{$mcEnrollmentLink|escape}" target="_blank" rel="noopener" class="tss-mono" style="word-break:break-all">{$mcEnrollmentLink|escape}</a></dd>
        </dl>
    </section>
    {/if}

    <div class="tss-grid">
        <section class="tss-card">
            <h4 class="tss-card__title">
                <svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><path d="M15 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V7Z"/><path d="M14 2v4a2 2 0 0 0 2 2h4"/><path d="M10 9H8M16 13H8M16 17H8"/></svg>
                {$text->t('mcDetailsSection')}
            </h4>
            <dl class="tss-dl">
                <dt>{$text->t('mcValidity')}</dt><dd>{if $mcValidFrom || $mcValidTill}{if $mcValidFrom}{$mcValidFrom|escape}{else}-{/if} &ndash; {if $mcValidTill}{$mcValidTill|escape}{else}-{/if}{elseif $mcTerm}{$mcTerm|escape} {$text->t('mcMonths')}{else}{$text->t('validation_page', 'NA')}{/if}</dd>
                {if $mcSans || $mcSansWildcard}<dt>{$text->t('mcAdditionalDomains')}</dt><dd>{$mcSans|escape}{if $mcSansWildcard} + {$mcSansWildcard|escape} {$text->t('mcWildcard')}{/if}</dd>{/if}
                <dt>{$text->t('smimeOrderedAt')}</dt><dd>{if $mcOrderedAt}{$mcOrderedAt|escape}{else}{$text->t('validation_page', 'NA')}{/if}</dd>
                <dt>{$text->t('validation_page', 'StoreAPIOrder')}</dt><dd class="tss-mono">{if $mcItemId}{$mcItemId|escape}{else}{$text->t('validation_page', 'NA')}{/if}</dd>
                <dt>{$text->t('validation_page', 'VendorOrderID')}</dt><dd class="tss-mono">{if $mcVendorOrderId}{$mcVendorOrderId|escape}{else}{$text->t('validation_page', 'NA')}{/if}</dd>
            </dl>
        </section>

        <section class="tss-card">
            <h4 class="tss-card__title">
                <svg class="tss-ic" viewBox="0 0 24 24" aria-hidden="true"><rect width="20" height="14" x="2" y="5" rx="2"/><path d="M2 10h20"/></svg>
                {$text->t('validation_page', 'cardBilling')}
            </h4>
            <dl class="tss-dl">
                <dt>{$text->t('validation_page', 'RegistrationDate')}</dt><dd>{if $billing.registration}{$billing.registration|escape:'html':'UTF-8':false}{else}{$text->t('validation_page', 'NA')}{/if}</dd>
                <dt>{$text->t('smimeNextDue')}</dt><dd>{if $billing.nextDue}{$billing.nextDue|escape:'html':'UTF-8':false}{else}{$text->t('validation_page', 'NA')}{/if}</dd>
                <dt>{$text->t('validation_page', 'ReccuringAmount')}</dt><dd>{$billing.amount|escape:'html':'UTF-8':false}</dd>
                <dt>{$text->t('validation_page', 'BillingCycle')}</dt><dd>{$billing.cycle|escape}</dd>
            </dl>
        </section>
    </div>
</div>

<script type="text/javascript">
    $(document).ready(function () {
        var clone = $('.validate-ssl-unified').clone();
        $('.product-details').html(clone);
        $('.mod-module .validate-ssl-unified').remove();
        // the rest of the page and the messages go along (main.tpl)
        modPageRestToOverview();
        // the module's stylesheet lives in the block below and has to survive it
        $('head').append($('link[href*="theme.css"]').first());
        // WHMCS's own tab strip under the page: the module shows everything above it
        $('.product-details').closest('.tab-pane').find('> .nav-tabs, > .tab-content').remove();
    });

    function tssMcPost(action, btn) {
        var alerts = $('#tss-mc-alerts');
        btn.prop('disabled', true);
        $.post('clientarea.php?action=productdetails&id={$serviceid}&json=1', {ldelim}'mod-action': action, token: '{$csrfToken}'{rdelim}, function (ret) {
            var payload;
            try {
                payload = typeof ret === 'object' ? ret : JSON.parse(String(ret).replace('<JSONRESPONSE#', '').replace('#ENDJSONRESPONSE>', ''));
            } catch (e) {
                payload = {ldelim}result: 'error'{rdelim};
            }
            if (payload.result === 'error') {
                alerts.html($('<div class="alert alert-danger" role="alert"></div>').text($.alertText(payload.error || '{$text->t('smimeErrorOccurred')|escape:'javascript'}')));
                btn.prop('disabled', false);
                return;
            }
            window.location.reload();
        }).fail(function () {
            alerts.html($('<div class="alert alert-danger" role="alert"></div>').text($.alertText('{$text->t('smimeErrorOccurred')|escape:'javascript'}')));
            btn.prop('disabled', false);
        });
    }
    $(document).on('click', '#tss-mc-refresh', function () { tssMcPost('refreshMarkCertificateDetails', $(this)); });
    $(document).on('click', '#tss-mc-order', function () { tssMcPost('createMarkCertificate', $(this)); });
</script>
{/if}
