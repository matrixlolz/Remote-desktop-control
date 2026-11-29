# rdp.ps1 — enable RDP, create a dedicated user, tunnel 3389 via bore, keep alive.
# Runs on a Windows runner. AnyDesk is not used.
$ErrorActionPreference = 'Stop'

$User = 'rdpuser'
$Pass = if ($env:RDP_PASS) { $env:RDP_PASS } else { 'Rd-Whop!2026' }
$Ports = @(48621, 48622, 48623, 48624, 48625)

Write-Host "[rdp] enabling Remote Desktop"
Set-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -Name fDenyTSConnections -Value 0
Set-ItemProperty 'HKLM:\System\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' -Name UserAuthentication -Value 0
Enable-NetFirewallRule -DisplayGroup 'Remote Desktop' -ErrorAction SilentlyContinue

Write-Host "[rdp] creating user $User"
net user $User $Pass /add 2>$null | Out-Null
net localgroup Administrators $User /add 2>$null | Out-Null
net localgroup 'Remote Desktop Users' $User /add 2>$null | Out-Null

Write-Host "[rdp] fetching bore"
$zip = Join-Path $env:TEMP 'bore.zip'
Invoke-WebRequest 'https://github.com/ekzhang/bore/releases/download/v0.5.3/bore-v0.5.3-x86_64-pc-windows-msvc.zip' -OutFile $zip
Expand-Archive $zip -DestinationPath (Join-Path $env:TEMP 'bore') -Force
$exe = (Get-ChildItem (Join-Path $env:TEMP 'bore') -Recurse -Filter bore.exe | Select-Object -First 1).FullName

$proc = $null
$chosen = $null
foreach ($port in $Ports) {
    $out = Join-Path $env:TEMP "bore_$port.out"
    $err = Join-Path $env:TEMP "bore_$port.err"
    Remove-Item $out, $err -ErrorAction SilentlyContinue
    $p = Start-Process -FilePath $exe -ArgumentList @('local', '3389', '--to', 'bore.pub', '--port', "$port") -RedirectStandardOutput $out -RedirectStandardError $err -PassThru
    Start-Sleep -Seconds 6
    if (-not $p.HasExited) { $proc = $p; $chosen = $port; break }
    Write-Host "[rdp] port $port unavailable, trying next"
}
if (-not $proc) { throw 'bore failed on all ports' }

$ip = $null
try { $ip = [System.Net.Dns]::GetHostAddresses('bore.pub') | Where-Object { $_.AddressFamily -eq 'InterNetwork' } | Select-Object -First 1 -ExpandProperty IPAddressToString } catch {}

$hostLine = if ($ip) { "bore.pub:$chosen  (IP $ip`:$chosen)" } else { "bore.pub:$chosen" }
$line = "RDP ready | host=$hostLine | user=$User | pass=$Pass"
Write-Host $line
if ($env:GITHUB_STEP_SUMMARY) { $line | Out-File $env:GITHUB_STEP_SUMMARY -Append }

powercfg /change standby-timeout-ac 0 2>$null
powercfg /change monitor-timeout-ac 0 2>$null

Write-Host '[rdp] keep-alive started'
while ($true) {
    if ($proc.HasExited) { throw "bore died: $(Get-Content (Join-Path $env:TEMP "bore_$chosen.err") -Raw)" }
    Start-Sleep -Seconds 60
}
