param(
    [string]$DeviceId = "25241"
)

Set-Location $PSScriptRoot
flutter run -d $DeviceId @args
