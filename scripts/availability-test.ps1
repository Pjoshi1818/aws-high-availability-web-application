param(
    [Parameter(Mandatory=$true)]
    [string]$url
)

for ($i = 0; $i -lt 120; $i++) {
    $status = curl.exe -s -o NUL -w "%{http_code}" --max-time 5 $url

    Write-Host "$(Get-Date -Format 'HH:mm:ss') HTTP Status: $status"

    Start-Sleep -Seconds 3
}