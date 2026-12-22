{*
    One migration run ($run): the five steps of the run lit up as it goes (the runner of
    resources/assets/js/pages/migration.js keeps posting batches until the run is finished and marks the steps from
    the run's status), the result of the check after it, the cron lines still to change on the server, what was left
    out, and the run's log, backups and rollback.
*}
{$m = 'admin.migration'}
<div class="mod-box tss-mig tss-migration__run is-{$run.status}">
    <div class="mod-box-head">
        <div class="mod-box-top mod-bar">
            <span class="mod-box-icon">{icon name='sync'}</span>
            <div class="mod-bar-title"> {$run.title} </div>
        </div>
    </div>
    <div class="mod-box-body">
        <div class="mod-box-content">
            <div class="tss-runner" x-data="moduleMigrationRunner({$run.runner|json_encode})" :class="'is-' + progress.status">
                {* a stopped run (failed, rolled back) shows its result, not the steps *}
                <ol class="tss-mig__steps is-live" x-show="stepState(0) !== 'off'">
                    {foreach $run.steps as $i => $step}
                        <li :class="'is-' + stepState({$i})">
                            <span class="tss-mig__dot">{icon name=$step.icon}</span>
                            <b>{$step.title}</b>
                            <span>{$step.text}</span>
                        </li>
                    {/foreach}
                </ol>
                <div class="tss-runner__head">
                    <span class="tss-runner__state" x-text="states[progress.status] || progress.status"></span>
                    <span class="tss-runner__pct" x-text="progress.percent + '%'"></span>
                </div>
                <div class="tss-runner__bar"><span :style="'width:' + progress.percent + '%'"></span></div>
                <ul class="tss-runner__counts">
                    <li><b x-text="progress.jobs.done"></b> {t key="{$m}.runner_done"}</li>
                    <li><b x-text="progress.jobs.skipped"></b> {t key="{$m}.runner_skipped"}</li>
                    <li :class="progress.jobs.failed &gt; 0 &amp;&amp; 'is-bad'"><b x-text="progress.jobs.failed"></b> {t key="{$m}.runner_failed"}</li>
                    <li><b x-text="progress.jobs.pending"></b> {t key="{$m}.runner_pending"}</li>
                </ul>
                <p class="tss-runner__note" x-show="running" x-cloak>{t key="{$m}.runner_keep_open"}</p>
                <p class="tss-runner__error" x-show="error" x-text="error" x-cloak></p>
                <p class="tss-runner__note" x-show="justFinished" x-cloak>{t key="{$m}.runner_finished"} <a href="" @click.prevent="window.location.reload()">{t key="{$m}.runner_reload"}</a></p>
            </div>

            <span class="tss-html">
                {if $run.stale}<div class="tss-note is-warn">{t key="{$m}.run_stale"}</div>{/if}
                {if $run.verify}
                    <div class="tss-note is-{$run.verify.tone}">{$run.verify.text}{if $run.verify.problems !== ''}<br>{$run.verify.problems}{/if}</div>
                {/if}
                {if $run.exceptions}
                    <details class="tss-details">
                        <summary>{$run.exceptionsTitle}</summary>
                        <table class="tss-table">
                            <thead><tr><th>{t key="{$m}.col_object"}</th><th>{t key="{$m}.col_status"}</th><th>{t key="{$m}.col_reason"}</th></tr></thead>
                            <tbody>
                                {foreach $run.exceptions as $exception}
                                    <tr><td>{$exception.object}</td><td>{$exception.status}</td><td>{$exception.reason}</td></tr>
                                {/foreach}
                            </tbody>
                        </table>
                    </details>
                {/if}
                {if $run.cron}
                    {* cron after a completed run: nothing to add when the WHMCS cron starts the jobs (green), else one line (yellow) *}
                    <div class="tss-note is-{$run.cron.tone} tss-mig__cron">
                        <b>{$run.cron.title}</b>
                        <p>{$run.cron.own}</p>
                        {if $run.cron.ownLine !== ''}<pre>{$run.cron.ownLine}</pre>{/if}
                        {if $run.cron.legacy !== ''}<p>{$run.cron.legacy}</p><pre>{$run.cron.legacyLines}</pre>{/if}
                    </div>
                {/if}
                {if $run.deactivated !== ''}<p class="tss-muted">{$run.deactivated}</p>{/if}
                {if $run.autoRollback !== ''}<div class="tss-note is-bad">{$run.autoRollback}</div>{/if}

                <div class="tss-actions">
                    {if $run.errorReport}
                        <a class="mod-btn mod-btn--primary" href="{url page='migration' action='errorReport' id=$run.id}">{t key="{$m}.btn_error_report"}</a>
                    {/if}
                    <a class="mod-btn mod-btn--default" href="{url page='migration' action='log' id=$run.id}">{t key="{$m}.btn_log"}</a>
                    {if $run.hasBackups}
                        <span class="tss-muted">{$run.backupsUntil}</span>
                        <form method="post" action="{url page='migration' action='extendBackups' id=$run.id}">
                            <input type="hidden" name="token" value="{$token}">
                            {if $wizard}<input type="hidden" name="return" value="wizard">{/if}
                            <button type="submit" class="mod-btn mod-btn--default">{t key="{$m}.btn_extend"}</button>
                        </form>
                        <form method="post" action="{url page='migration' action='deleteBackups' id=$run.id}" data-confirm="{t key="{$m}.confirm_delete"}" data-confirm-title="{t key="{$m}.title"}">
                            <input type="hidden" name="token" value="{$token}">
                            {if $wizard}<input type="hidden" name="return" value="wizard">{/if}
                            <button type="submit" class="mod-btn mod-btn--default">{t key="{$m}.btn_delete_backups"}</button>
                        </form>
                        {if $run.canRollback}
                            <form method="post" action="{url page='migration' action='rollback' id=$run.id}" data-confirm="{t key="{$m}.confirm_rollback"}" data-confirm-title="{t key="{$m}.title"}">
                                <input type="hidden" name="token" value="{$token}">
                                {if $wizard}<input type="hidden" name="return" value="wizard">{/if}
                                <button type="submit" class="mod-btn mod-btn--danger">{t key="{$m}.btn_rollback"}</button>
                            </form>
                        {elseif $run.noRollback !== ''}
                            <span class="tss-muted">{$run.noRollback}</span>
                        {/if}
                    {else}
                        <span class="tss-muted">{t key="{$m}.backups_deleted"}</span>
                    {/if}
                </div>
            </span>
        </div>
    </div>
</div>
