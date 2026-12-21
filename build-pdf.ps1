# Builds a single PDF with the content of every page, for uploading to the
# bot console's Knowledge Hub (Document tab).
# Run: powershell -ExecutionPolicy Bypass -File build-pdf.ps1
# Output: ..\Vasudha-Bank-Customer-Information-Guide.pdf

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding($false)
$outPdf = Join-Path (Split-Path $root -Parent) 'Vasudha-Bank-Customer-Information-Guide.pdf'
$tmpHtml = Join-Path $env:TEMP 'vasudha-bank-guide.html'

# Page order and section titles in the PDF
$pages = [ordered]@{
  'index.html'                  = 'Vasudha Bank Overview'
  'about.html'                  = 'About Vasudha Bank'
  'savings-account.html'        = 'Savings Accounts'
  'current-account.html'        = 'Current Accounts'
  'kyc.html'                    = 'Account Opening and KYC'
  'fixed-deposits.html'         = 'Fixed and Recurring Deposits'
  'loans.html'                  = 'Loans Overview and EMI Guide'
  'home-loan.html'              = 'Home Loan'
  'personal-loan.html'          = 'Personal Loan'
  'car-loan.html'               = 'Car Loan'
  'education-loan.html'         = 'Education Loan'
  'gold-loan.html'              = 'Gold Loan'
  'debit-cards.html'            = 'Debit Cards'
  'credit-cards.html'           = 'Credit Cards'
  'digital-banking.html'        = 'Digital Banking'
  'upi-payments.html'           = 'UPI, NEFT, RTGS, IMPS and Cheques'
  'interest-rates.html'         = 'Interest Rates'
  'service-charges.html'        = 'Service Charges'
  'lockers.html'                = 'Safe Deposit Lockers'
  'safe-banking.html'           = 'Safe Banking and Fraud Prevention'
  'grievance-redressal.html'    = 'Complaints and Grievance Redressal'
  'contact-us.html'             = 'Contact Us and Branches'
  'faq.html'                    = 'Frequently Asked Questions'
  'customer-rights-policy.html' = 'Customer Rights Policy'
  'deposit-policy.html'         = 'Deposit Policy'
  'fair-practices-code.html'    = 'Fair Practices Code for Lenders'
  'compensation-policy.html'    = 'Compensation Policy'
  'privacy-policy.html'         = 'Privacy Policy'
  'terms-of-use.html'           = 'Terms of Use'
}

function Get-PageContent([string]$file) {
  $c = [IO.File]::ReadAllText((Join-Path $root $file), $utf8)
  $m = [regex]::Match($c, '(?s)<main id="main">(.*)</main>')
  if (-not $m.Success) { throw "No <main> in $file" }
  $b = $m.Groups[1].Value
  $b = [regex]::Replace($b, '(?s)<nav class="breadcrumb".*?</nav>', '')
  $b = [regex]::Replace($b, '(?s)<div class="toc">.*?</div>', '')
  $b = [regex]::Replace($b, '(?s)<div class="btn-row">.*?</div>', '')
  $b = [regex]::Replace($b, '(?s)<div class="icon"[^>]*>.*?</div>', '')
  $b = [regex]::Replace($b, '(?s)<span class="more">.*?</span>', '')
  # FAQ: collapsed <details> would print empty, so turn them into Q&A blocks
  $b = [regex]::Replace($b, '(?s)<details><summary>(.*?)</summary>(.*?)</details>', '<div class="qa"><h3>Q: $1</h3>$2</div>')
  # Links are not clickable in the knowledge base: keep their text only
  $b = [regex]::Replace($b, '(?s)<a\b[^>]*>(.*?)</a>', '$1')
  # The page's own <h1> becomes <h2>; the section title is the <h1>
  $b = $b -replace '<h1>', '<h2 class="page-h1">' -replace '</h1>', '</h2>'
  $b = $b -replace ' style="[^"]*"', ''
  return $b
}

$toc = ($pages.Values | ForEach-Object { "<li>$_</li>" }) -join "`n"
$sections = New-Object System.Text.StringBuilder
$n = 0
foreach ($file in $pages.Keys) {
  $n++
  $title = $pages[$file]
  $content = Get-PageContent $file
  [void]$sections.AppendLine("<section class=`"doc-page`"><h1>$n. $title</h1>$content</section>")
}

$css = @'
@page { size: A4; margin: 16mm 14mm; }
* { box-sizing: border-box; }
body { font-family: "Segoe UI", Arial, sans-serif; font-size: 10.5pt; line-height: 1.45; color: #111; margin: 0; }
h1 { font-size: 19pt; color: #073a50; border-bottom: 2px solid #0b4f6c; padding-bottom: 4px; margin: 0 0 10px; }
h2 { font-size: 13.5pt; color: #073a50; margin: 16px 0 6px; break-after: avoid; }
h2.page-h1 { font-size: 15pt; margin-top: 4px; }
h3 { font-size: 11.5pt; color: #0b4f6c; margin: 12px 0 4px; break-after: avoid; }
p { margin: 0 0 7px; }
ul, ol { margin: 4px 0 10px; padding-left: 22px; }
li { margin: 2px 0; }
.doc-page { break-before: page; }
table { width: 100%; border-collapse: collapse; margin: 6px 0 12px; font-size: 9.5pt; }
caption { text-align: left; font-weight: bold; padding: 4px 0; }
th, td { border: 1px solid #9aa5ae; padding: 4px 6px; text-align: left; vertical-align: top; }
thead th { background: #e7f2f7; }
tbody th { background: #f5f8fa; width: 35%; }
tr { break-inside: avoid; }
.container, .section, .page-hero, .hero, .hero-grid, .grid, .section-head, .table-wrap { display: block; padding: 0; margin: 0; }
.section { margin-top: 6px; }
.card, .hero-card, .cta-band { border: 1px solid #c9d3da; border-radius: 6px; padding: 6px 10px; margin: 6px 0; break-inside: avoid; }
.card h3, .hero-card h2, .cta-band h2 { margin-top: 2px; }
.notice { border-left: 3px solid #c98c00; background: #fff8e6; padding: 6px 10px; margin: 8px 0; break-inside: avoid; }
.notice-danger { border-color: #b42318; background: #fdecea; }
.notice-info { border-color: #0b4f6c; background: #e7f2f7; }
.tag { display: inline-block; font-size: 8pt; font-weight: bold; color: #7a5600; text-transform: uppercase; }
.stats { display: flex; gap: 24px; margin: 6px 0 10px; }
.stat strong { display: block; font-size: 13pt; color: #0b4f6c; }
.hero-card ul { list-style: none; padding-left: 0; }
.hero-card li { display: flex; justify-content: space-between; border-bottom: 1px solid #e1e6ea; padding: 2px 0; }
.qa { margin: 0 0 8px; break-inside: avoid; }
.qa h3 { margin-bottom: 2px; }
.updated { font-size: 8.5pt; color: #555; margin-top: 10px; }
.cover { text-align: left; padding-top: 60mm; }
.cover .logo { width: 22mm; height: 22mm; border-radius: 4mm; background: #0b4f6c; color: #fff; font-size: 30pt; font-weight: 800; display: flex; align-items: center; justify-content: center; }
.cover h1 { font-size: 28pt; border: 0; margin: 10mm 0 3mm; }
.cover .sub { font-size: 13pt; color: #333; }
.cover .meta { margin-top: 12mm; font-size: 10pt; color: #444; }
.contents { break-before: page; }
.contents ol { columns: 2; font-size: 11pt; }
'@

$html = @"
<!DOCTYPE html>
<html lang="en"><head><meta charset="UTF-8"><title>Vasudha Bank Customer Information Guide</title><style>$css</style></head>
<body>
<div class="cover">
  <div class="logo">V</div>
  <h1>Vasudha Bank<br>Customer Information Guide</h1>
  <p class="sub">Accounts, deposits, loans, cards, digital banking, payments, interest rates, service charges, safe banking, complaints and policies.</p>
  <p class="meta">Rates and charges effective 1 December 2026.<br>Last updated: 21 December 2026.<br>24x7 Helpline: 1800-000-0000 | Email: support@vasudhabank.in</p>
</div>
<div class="contents"><h1>Contents</h1><ol>
$toc
</ol></div>
$($sections.ToString())
</body></html>
"@

[IO.File]::WriteAllText($tmpHtml, $html, $utf8)

$edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $edge) { throw 'Microsoft Edge not found' }
if (Test-Path $outPdf) { Remove-Item $outPdf }
$url = 'file:///' + ($tmpHtml -replace '\\', '/')
$proc = Start-Process -FilePath $edge -ArgumentList @('--headless=new', '--disable-gpu', '--no-pdf-header-footer', '--print-to-pdf-no-header', "--print-to-pdf=`"$outPdf`"", $url) -PassThru -WindowStyle Hidden
$proc.WaitForExit(120000) | Out-Null
for ($i = 0; $i -lt 20 -and -not (Test-Path $outPdf); $i++) { Start-Sleep -Milliseconds 500 }
if (-not (Test-Path $outPdf)) { throw 'PDF was not created' }
Write-Output ("Created {0} ({1:N0} KB)" -f $outPdf, ((Get-Item $outPdf).Length / 1KB))
