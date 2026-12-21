# Vasudha Bank website

A static website for **Vasudha Bank**, a sample Indian bank (not RBI-licensed). It is the knowledge source for a Level 1 banking chatbot: host the site, add its URL to the bot console's Knowledge Hub (URL scraper), then embed the bot on the site.

Plain HTML and CSS. No framework, no build tools, no server. All content and links are in the HTML, so scrapers can read every page without running JavaScript.

## Pages (31)

| Area | Pages |
|---|---|
| Home & about | `index.html`, `about.html`, `sitemap.html` |
| Accounts | `savings-account.html`, `current-account.html`, `kyc.html`, `lockers.html` |
| Deposits | `fixed-deposits.html` |
| Loans | `loans.html`, `home-loan.html`, `personal-loan.html`, `car-loan.html`, `education-loan.html`, `gold-loan.html` |
| Cards | `debit-cards.html`, `credit-cards.html` |
| Digital & payments | `digital-banking.html`, `upi-payments.html` |
| Rates & charges | `interest-rates.html`, `service-charges.html` |
| Support | `contact-us.html`, `grievance-redressal.html`, `safe-banking.html`, `faq.html` |
| Policies | `policies.html`, `customer-rights-policy.html`, `deposit-policy.html`, `fair-practices-code.html`, `compensation-policy.html`, `privacy-policy.html`, `terms-of-use.html` |

## Preview locally

Double-click `index.html` to open it in a browser.

## Editing

- **Page content:** edit the page's HTML file directly.
- **Navigation menu or footer:** edit `_partials/header.html` or `_partials/footer.html`, then run:

  ```powershell
  powershell -ExecutionPolicy Bypass -File build.ps1
  ```

  This copies the header and footer into every page, between the `<!-- HEADER START/END -->` and `<!-- FOOTER START/END -->` markers. Don't edit the header or footer inside individual pages, because the script overwrites it.
- **Rates and charges** appear on several pages. If you change one, search all files for the old value so the bot never sees two different numbers:
  - FD rates: `fixed-deposits.html`, `interest-rates.html`, `faq.html`, `index.html`
  - Loan rates: the loan page, `loans.html`, `interest-rates.html`, `faq.html`
  - Charges: the product page and `service-charges.html`
- After any content change, update the "Last updated" line and re-scrape in the bot console.

## Hosting (free options)

**Netlify Drop (fastest, no account setup needed to try):**
1. Go to https://app.netlify.com/drop
2. Drag this folder onto the page.
3. You get a public URL like `https://something.netlify.app`. Sign in to keep it permanently and rename it.

**GitHub Pages:**
1. Create a public GitHub repository and upload the contents of this folder (`index.html` must be at the root).
2. Repository Settings > Pages > Deploy from branch > `main` / root.
3. The site appears at `https://<username>.github.io/<repo>/`.

**Cloudflare Pages** also works: create a project, choose direct upload, and upload the folder.

## Adding to the bot's knowledge base

1. In the bot console, go to **Knowledge Hubs > URL** and add the hosted home page URL.
2. Check that **Page Count** is about 31. If it is much lower, the scraper may not follow links. Add `sitemap.html` as a second URL (it links to every page), or add the important pages one by one.
3. Re-scrape whenever you change content.

## Adding the chatbot

When you publish the bot, the console gives you an embed snippet (usually a `<script>` tag). Add it to `_partials/footer.html` just before or after the `main.js` script line, and run `build.ps1`. The bot then appears on every page.

## Notes on content

Vasudha Bank is not a real, licensed bank. Its rates, charges, names, addresses, phone numbers (`1800-000-0000`, `+91 00000 00000`, etc.) and `@vasudhabank.in` email addresses are samples. The real public references are 1930, cybercrime.gov.in, cms.rbi.org.in, 14448, udgam.rbi.org.in and sancharsaathi.gov.in. They appear in fraud and complaint answers so users get correct guidance. The footer and Terms of Use carry a one-line notice that this is a showcase site.
