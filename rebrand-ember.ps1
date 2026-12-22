# Qt branding preview only. Build and run offline with a fresh, disposable data directory.
[CmdletBinding()]
param([switch]$Apply)
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$utf8 = [System.Text.UTF8Encoding]::new($false, $true)
$changes = @{
    'src/qt/guiconstants.h' = [ordered]@{
        'QAPP_ORG_NAME "Blackcoin"' = 'QAPP_ORG_NAME "Ember"'
        '"Blackmore-Qt' = '"Ember-Qt'
    }
    'src/qt/bitcoinunits.cpp' = [ordered]@{
        '"BLK"' = '"EMBER"'
        '"mBLK"' = '"mEMBER"'
        'BLK (blits)' = 'EMBER'
        'Micro-Blackcoins (blits)' = 'Micro-Embers'
        'Blackcoins' = 'Embers'
        'Satoshi (sat)' = 'Spark'
    }
}
$expected = @{ '"Blackmore-Qt' = 4; 'Blackcoins' = 2; 'Satoshi (sat)' = 2 }
$pending = @{}
foreach ($file in ($changes.Keys | Sort-Object)) {
    $path = Join-Path $root $file
    $text = $utf8.GetString([IO.File]::ReadAllBytes($path))
    foreach ($old in $changes[$file].Keys) {
        $count = [regex]::Matches($text, [regex]::Escape($old)).Count
        $want = 1
        if ($expected.ContainsKey($old)) { $want = $expected[$old] }
        if ($count -ne $want) { throw "Unexpected source in $file for '$old': expected $want matches, found $count. No changes written." }
        $new = $changes[$file][$old]
        $text = $text.Replace($old, $new)
        Write-Host "$file : $old -> $new ($count)"
    }
    $pending[$path] = $text
}
if (-not $Apply) { Write-Host 'Dry run only. Rerun with -Apply to write the changes.'; return }
foreach ($path in $pending.Keys) { [IO.File]::WriteAllBytes($path, $utf8.GetBytes($pending[$path])) }
Write-Host 'Qt branding updated. Review git diff before committing. This is not an Ember network build.'
