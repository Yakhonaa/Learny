# Run the Spring backend (sets JAVA_HOME if missing)
$javaCmd = Get-Command java -ErrorAction SilentlyContinue
if (-not $env:JAVA_HOME -and $javaCmd) {
    $javaBin = Split-Path $javaCmd.Source -Parent
    $env:JAVA_HOME = Split-Path $javaBin -Parent
}

Set-Location $PSScriptRoot
& .\mvnw.cmd @args
