<p align="center">
  <a href="https://www.thesslstore.com"><img src="assets/thesslstore-logo.png" alt="TheSSLStore" width="270"></a>
</p>

<h1 align="center">TheSSLStore Plugin for WHMCS</h1>

<p align="center">
  Sell SSL certificates and website security products from your own WHMCS, under your own brand, at your own prices.<br>
  Free for TheSSLStore partners.
</p>

<p align="center">
  <a href="https://github.com/thestores/whmcs/releases/download/v2.15.1/TheSSLStore_Plugin_2.15.1.zip"><b>Download 2.15.1</b></a> &nbsp;·&nbsp;
  <a href="https://github.com/thestores/whmcs/wiki/Quick-Start">Quick Start</a> &nbsp;·&nbsp;
  <a href="https://github.com/thestores/whmcs/wiki">Documentation</a> &nbsp;·&nbsp;
  <a href="https://github.com/thestores/whmcs/releases">Releases</a> &nbsp;·&nbsp;
  <a href="https://github.com/thestores/whmcs/issues/new">Report an issue</a>
</p>

***
**Requires:** PHP 8.1+ and WHMCS 8.6+, fully compatible with WHMCS 9.x. Using the older TheSSLStore module (thesslstorefullv2)? The plugin [migrates it for you](https://github.com/thestores/whmcs/wiki/Migration-from-the-Legacy-Module).
***

![TheSSLStore Plugin dashboard](assets/dashboard.png)

The TheSSLStore Plugin connects WHMCS to your TheSSLStore partner account. Your clients order and pay in WHMCS like for any other product. The plugin buys the certificate from TheSSLStore, guides your client through setup and domain validation, and delivers the certificate. After that it takes care of reissues, renewals and reminders, so you don't have to do them by hand.

One partner account gives you the catalogue of the major certificate authorities: DigiCert, GeoTrust, Thawte and RapidSSL from DigiCert, and Sectigo, Comodo and PositiveSSL from Sectigo. See [About TheSSLStore](https://github.com/thestores/whmcs/wiki/About-TheSSLStore).

## Best features

### Get started in minutes
- **Setup wizard**: checks your server, connects your TheSSLStore account and imports your first products with prices, step by step.
- **Sandbox mode**: rehearse the whole flow with your sandbox partner code before you go live.
- **One-click migration** from the legacy TheSSLStore module (thesslstorefullv2): products, orders, subscriptions, AutoInstall certificates and settings move over with backups, and can be rolled back for 14 days, until the first new order or renewal.
- **Import existing orders** placed directly at TheSSLStore, so they are managed from WHMCS too.

### Prices that protect your margin
- **Catalogue sync**: new TheSSLStore products and price changes reach WHMCS automatically.
- **Automatic pricing** with a margin, a minimum profit per sale, price rounding and alerts when a price falls below your cost.
- **Client markups**: discounts or premiums for chosen clients, chosen products, or both, without touching your base prices.
- One-time and recurring billing, multi-year orders, SAN / UCC / wildcard and DigiCert FLEX support.

### The whole certificate lifecycle, automated
- **Guided client setup**: built-in CSR generator, the validation methods each certificate authority offers (e-mail, DNS, HTTP / HTTPS file) and a live validation status page.
- **DigiCert options**: organizations created once and reused, DCV scope and signature algorithm choices.
- **Automatic delivery** in every format the client needs, plus self-service reissue and validation method changes.
- **Renewals and reminders**: renewal invoices, renewal into the existing order and expiry e-mails at the times you choose.
- **AutoInstall SSL for cPanel**: creates the key and CSR, validates, installs, and later reissues and renews the certificate on the client's cPanel account by itself.

### More than SSL
- **ACME** (Sectigo, PositiveSSL) and **Automate** (RapidSSL, GeoTrust) subscriptions for automated certificate management.
- **S/MIME** e-mail certificates, **Code Signing** (including hardware tokens), **Document Signing** and **X9 PKI** certificates.
- **Verified and Common Mark Certificates** (VMC / CMC), **HackerGuardian PCI** scanning and **CodeGuard** website backup.

### Visibility and control
- **Dashboard** with certificates in progress, sales, margin and cron health.
- **Reports and statistics**, a **certificate log** for every order and e-mail alerts when something needs your attention, including a low-balance alert for your partner account.
- **Send report**: e-mails the plugin log and system details to TheSSLStore API support in one click, for faster help.

### Your brand, your language
- Fully white-labelled: your clients see your company, not ours.
- Editable **e-mail templates** with per-language texts.
- Client area in **English, German, French, Spanish, Czech and Danish**; add your own translations without losing them on update.

### Safe updates
- **One-click updates** from the admin area. Every release is **signed** and verified file by file; if the new version does not start, the previous one is restored automatically.

## Get started

1. **Have a TheSSLStore partner account.** [Become a partner](https://www.thesslstore.com) if you don't have one yet.
2. **Get your API credentials.** You need the **Partner Code** and **Auth Token** from the API settings of your TheSSLStore partner area, and the sandbox pair if you want to test first ([Settings: API](https://github.com/thestores/whmcs/wiki/Settings-API)).
3. **Download and install.** Get the [latest ZIP](https://github.com/thestores/whmcs/releases/download/v2.15.1/TheSSLStore_Plugin_2.15.1.zip), upload the `modules` folder to your WHMCS root and activate **TheSSLStore Plugin** under *System Settings > Addon Modules* ([Installation](https://github.com/thestores/whmcs/wiki/Installation)).
4. **Follow the setup wizard.** It connects your account and imports products. Then add the [cron line](https://github.com/thestores/whmcs/wiki/CRON-Jobs) and place one test order in the sandbox ([Quick Start](https://github.com/thestores/whmcs/wiki/Quick-Start)).

## Documentation

The [Wiki](https://github.com/thestores/whmcs/wiki) covers everything, from a 5-minute [How It Works](https://github.com/thestores/whmcs/wiki/How-It-Works) and [Best Practices](https://github.com/thestores/whmcs/wiki/Best-Practices) to every setting and a [Troubleshooting](https://github.com/thestores/whmcs/wiki/Troubleshooting) guide.

Release notes for every version are on the [Releases](https://github.com/thestores/whmcs/releases) page.

## Support, suggestions, new features

We welcome feature requests, suggestions and bug reports. [Open an issue](https://github.com/thestores/whmcs/issues/new) and tell us what you need, or contact TheSSLStore support at support@thesslstore.com or 727-388-4240. The **Help** panel on the plugin dashboard has the same contacts.

## License

This project is licensed under the [MIT License](LICENSE).
