<#
  Week 3: smoke test E2E qua API Gateway that: 3 template (200) + 2 ca loi (400).
  Chay tu thu muc goc repo, PowerShell da co credentials Learner Lab.
    .\infra\week3_smoke_test.ps1
  Exit 0 neu 5/5 pass, exit 1 neu co ca fail. Presigned URL bi che trong evidence.
#>
param(
  [string]$StackName = "pdf-gen-service",
  [string]$Region = "us-east-1",
  [string]$ApiUrl = "",
  [string]$OutDir = "docs\evidence\week3\01-e2e",
  [int]$Ttl = 600
)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

if (-not $ApiUrl) {
  $ApiUrl = aws cloudformation describe-stacks --stack-name $StackName --region $Region --query "Stacks[0].Outputs[?OutputKey=='ApiEndpoint'].OutputValue" --output text
  if ($LASTEXITCODE -ne 0 -or -not $ApiUrl) { throw "Khong lay duoc ApiEndpoint tu stack $StackName" }
}
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$badTemplate = Join-Path ([IO.Path]::GetTempPath()) "smoke_bad_template.json"
$missingData = Join-Path ([IO.Path]::GetTempPath()) "smoke_missing_data.json"
Set-Content -Path $badTemplate -Value '{"template":"nope","data":{}}' -Encoding ASCII
Set-Content -Path $missingData -Value '{"template":"invoice"}' -Encoding ASCII

$cases = @(
  @{ Name = "invoice";          File = "tests/sample_invoice.json";     Expect = 200 },
  @{ Name = "certificate";      File = "tests/sample_certificate.json"; Expect = 200 },
  @{ Name = "report";           File = "tests/sample_report.json";      Expect = 200 },
  @{ Name = "err_bad_template"; File = $badTemplate;                    Expect = 400 },
  @{ Name = "err_missing_data"; File = $missingData;                    Expect = 400 }
)

$rows = foreach ($c in $cases) {
  $status = 0; $body = $null; $note = @()
  $sw = [Diagnostics.Stopwatch]::StartNew()
  try {
    $r = Invoke-WebRequest -UseBasicParsing -Method Post -Uri $ApiUrl -InFile $c.File -ContentType "application/json; charset=utf-8"
    $status = [int]$r.StatusCode
    $body = $r.Content | ConvertFrom-Json
  } catch {
    if ($_.Exception.Response) { $status = [int]$_.Exception.Response.StatusCode }
    if ($_.ErrorDetails.Message) { try { $body = $_.ErrorDetails.Message | ConvertFrom-Json } catch { $note += "body khong phai JSON" } }
  }
  $sw.Stop()
  if ($status -ne $c.Expect) { $note += "status $status" }

  if ($status -eq 200 -and $body.presigned_url) {
    # TTL: SigV4 co X-Amz-Expires=<giay>, SigV2 co Expires=<epoch>
    $url = $body.presigned_url
    $ttlOk = $false
    if ($url -match "[?&]X-Amz-Expires=(\d+)") { $ttlOk = ([int]$Matches[1] -eq $Ttl) }
    elseif ($url -match "[?&]Expires=(\d+)") {
      $left = [long]$Matches[1] - [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
      $ttlOk = ($left -gt ($Ttl - 60) -and $left -le ($Ttl + 60))
    }
    if (-not $ttlOk) { $note += "TTL trong URL sai" }
    $pdf = Join-Path $OutDir "e2e_$($c.Name).pdf"
    try {
      Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $pdf
      if ((Get-Item $pdf).Length -ne $body.file_size_bytes) { $note += "sai kich thuoc PDF" }
      if ((Get-FileHash $pdf -Algorithm SHA256).Hash -ne $body.sha256) { $note += "sai sha256" }
    } catch { $note += "khong tai duoc PDF" }
  } elseif ($c.Expect -eq 200) { $note += "khong co presigned_url" }

  if ($body) {
    foreach ($k in "url", "presigned_url") { if ($body.PSObject.Properties[$k]) { $body.$k = "<redacted>" } }
    $body | ConvertTo-Json -Depth 5 | Set-Content -Path (Join-Path $OutDir "response_$($c.Name).json") -Encoding UTF8
  }
  [pscustomobject]@{
    Case = $c.Name; Expect = $c.Expect; Status = $status; Pass = ($note.Count -eq 0)
    WallMs = $sw.ElapsedMilliseconds; RenderMs = $body.render_time_ms; SizeBytes = $body.file_size_bytes
    Note = ($note -join "; ")
  }
}

$passed = @($rows | Where-Object { $_.Pass }).Count
$report = @(
  "Smoke test E2E | $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz') | Region $Region",
  "API: $ApiUrl",
  ($rows | Format-Table -AutoSize | Out-String -Width 200),
  "KET QUA: $passed/$($cases.Count) pass"
)
$report | Set-Content -Path (Join-Path $OutDir "smoke_summary.txt") -Encoding UTF8
$report | Out-Host
if ($passed -ne $cases.Count) { exit 1 }
exit 0
