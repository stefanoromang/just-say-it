# Legacy source-download handoff only. No script downloads, execution-policy changes,
# forced process termination, security-marker removal or destructive portable fallback.
# Normal users should download JustSayIt-Windows-Setup.exe from Releases.
# Stefano Roman Gunness · MIT License
param([switch]$Portable)
$url = if ($Portable) {
    'https://github.com/stefanoromang/just-say-it/releases/latest'
} else {
    'https://github.com/stefanoromang/just-say-it/releases/latest/download/JustSayIt-Windows-Setup.exe'
}
Start-Process $url
