# Inserts the shared header and footer (from _partials) into every page.
# Each page marks the spots with:
#   <!-- HEADER START --> ... <!-- HEADER END -->
#   <!-- FOOTER START --> ... <!-- FOOTER END -->
# Run after editing the navigation or footer:
#   powershell -ExecutionPolicy Bypass -File build.ps1

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$header = [System.IO.File]::ReadAllText((Join-Path $root '_partials\header.html'), $utf8NoBom).Trim()
$footer = [System.IO.File]::ReadAllText((Join-Path $root '_partials\footer.html'), $utf8NoBom).Trim()

$headerBlock = "<!-- HEADER START -->`n$header`n<!-- HEADER END -->"
$footerBlock = "<!-- FOOTER START -->`n$footer`n<!-- FOOTER END -->"

$headerEval = [System.Text.RegularExpressions.MatchEvaluator] { param($m) $headerBlock }
$footerEval = [System.Text.RegularExpressions.MatchEvaluator] { param($m) $footerBlock }

$count = 0
Get-ChildItem -Path $root -Filter '*.html' -File | ForEach-Object {
    $html = [System.IO.File]::ReadAllText($_.FullName, $utf8NoBom)
    if ($html -notmatch '<!-- HEADER START -->' -or $html -notmatch '<!-- FOOTER START -->') {
        Write-Warning "Skipped $($_.Name): markers not found"
        return
    }
    $html = [regex]::Replace($html, '(?s)<!-- HEADER START -->.*?<!-- HEADER END -->', $headerEval)
    $html = [regex]::Replace($html, '(?s)<!-- FOOTER START -->.*?<!-- FOOTER END -->', $footerEval)
    [System.IO.File]::WriteAllText($_.FullName, $html, $utf8NoBom)
    $count++
}
Write-Output "Updated $count pages."
