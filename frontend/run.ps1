param(
    [string]$DeviceId = "25241"
)

function Get-LocalIPv4 {
    $addresses = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object {
            $_.IPAddress -notlike '127.*' -and
            $_.IPAddress -notlike '169.254.*' -and
            $_.PrefixOrigin -ne 'WellKnown'
        } |
        Select-Object -ExpandProperty IPAddress

    $lanAddress = $addresses | Where-Object { $_ -like '192.168.*' } | Select-Object -First 1
    if ($lanAddress) {
        return $lanAddress
    }

    if ($addresses) {
        return $addresses | Select-Object -First 1
    }

    return $null
}

$ip = Get-LocalIPv4
if (-not $ip) {
    Write-Warning "Could not detect local IP. Pass API_BASE_URL manually with --dart-define."
    Set-Location $PSScriptRoot
    flutter run -d $DeviceId @args
    exit $LASTEXITCODE
}

$apiBaseUrl = "http://${ip}:8080"
Write-Host "Using API base URL: $apiBaseUrl"
Write-Host "Make sure the Spring backend is running on port 8080."

Set-Location $PSScriptRoot
flutter run -d $DeviceId --dart-define=API_BASE_URL=$apiBaseUrl @args
