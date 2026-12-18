{*
    The blocks of the Migration page ($blocks from App\Libs\Setup\MigrationScreen): a run (run.tpl), a legacy module
    (source.tpl), the earlier runs folded together (history), "nothing found", and in the wizard ($wizard) "done,
    continue" / "later".
    $error: what the last action said when it failed. Texts: admin.migration.*
*}
{if $error !== ''}
    <span class="tss-html"><div class="tss-note is-bad">{$error}</div></span>
{/if}
{foreach $blocks as $block}
    {if $block.kind === 'run'}
        {include file='admin/migration/run.tpl' run=$block}
    {elseif $block.kind === 'source'}
        {include file='admin/migration/source.tpl' src=$block}
    {elseif $block.kind === 'history'}
        <details class="tss-mig tss-mig__fold tss-mig__history">
            <summary>{$block.title}</summary>
            {foreach $block.runs as $earlier}
                {include file='admin/migration/run.tpl' run=$earlier}
            {/foreach}
        </details>
    {elseif $block.kind === 'none'}
        <div class="mod-box">
            <div class="mod-box-head">
                <div class="mod-box-top mod-bar">
                    <span class="mod-box-icon">{icon name='database-outline'}</span>
                    <div class="mod-bar-title"> {t key='admin.migration.title'} </div>
                </div>
            </div>
            <div class="mod-box-body"><div class="mod-box-content"><span class="tss-html"><p class="tss-muted">{t key='admin.migration.none_found'}</p></span></div></div>
        </div>
    {elseif $block.kind === 'done'}
        <span class="tss-html">
            <div class="tss-note is-ok">{t key='admin.migration.wizard_done'}</div>
            <div class="tss-actions"><a class="mod-btn mod-btn--success" href="{$block.next}">{t key='admin.migration.wizard_continue'}</a></div>
        </span>
    {elseif $block.kind === 'later'}
        <span class="tss-html"><p class="tss-muted">{t key='admin.migration.wizard_later_hint'} <a href="{$block.next}">{t key='admin.migration.wizard_later'}</a></p></span>
    {/if}
{/foreach}
<script src="{$assets}/assets/js/pages/migration.js?v={$version}"></script>
