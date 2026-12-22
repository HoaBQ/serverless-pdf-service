<#
  Week 3: gui mot loat request dong thoi de kiem tra throttle (5 rps / burst 10).
  Dung template khong ton tai (400) nen khong tao PDF tren S3.
    .\infra\week3_throttle_test.ps1
  Exit 0 neu co it nhat 1 response 429, exit 1 neu khong.
#>
param(
  [string]$StackName = "pdf-gen-service",
  [string]$Region = "us-east-1",
  [string]$ApiUrl = "",
  [int]$Requests = 60,
  [string]$OutDir = "docs\evidence\week3\03-security"
)
$ErrorActionPreference = "Stop"
if (-not $ApiUrl) {
  $ApiUrl = aws cloudformation describe-stacks --stack-name $StackName --region $Region --query "Stacks[0].Outputs[?OutputKey=='ApiEndpoint'].OutputValue" --output text
  if ($LASTEXITCODE -ne 0 -or -not $ApiUrl) { throw "Khong lay duoc ApiEndpoint tu stack $StackName" }
}
Add-Type -AssemblyName System.Net.Http
[Net.ServicePointManager]::DefaultConnectionLimit = $Requests
$client = New-Object System.Net.Http.HttpClient

$tasks = 1..$Requests | ForEach-Object {
  $content = New-Object System.Net.Http.StringContent('{"template":"nope","data":{}}', [Text.Encoding]::UTF8, "application/json")
  $client.PostAsync($ApiUrl, $content)
}
$codes = foreach ($t in $tasks) {
  try { [int]$t.GetAwaiter().GetResult().StatusCode } catch { "error" }
}
$client.Dispose()

$count429 = @($codes | Where-Object { $_ -eq 429 }).Count
$report = @(
  "Throttle test | $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz') | Region $Region",
  "API: $ApiUrl",
  "So request: $Requests",
  ($codes | Group-Object | Sort-Object Name | ForEach-Object { "Status $($_.Name): $($_.Count)" }),
  "KET QUA: $count429 response 429"
)
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$report | Set-Content -Path (Join-Path $OutDir "throttle_test.txt") -Encoding UTF8
$report | Out-Host
if ($count429 -eq 0) { exit 1 }
exit 0
