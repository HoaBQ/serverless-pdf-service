<#
  Week 2 - Moc 15/12: kiem thu Lambda RIE tren cong 9000 (04-rie).
  Chay tu thu muc goc repo. Can Docker Desktop. Co credentials Learner Lab trong PowerShell
  thi request thanh cong that (upload S3 that); khong co thi cac request hop le tra 500 (ghi ro trong evidence).

    .\infra\week2_rie_test.ps1 -Build      # build lai image roi test
    .\infra\week2_rie_test.ps1             # dung image pdf-gen-lambda:week2 da build
#>
param(
  [string]$Image = "pdf-gen-lambda:week2",
  [string]$Bucket = "pdf-gen-output-24110300",
  [int]$Port = 9000,
  [switch]$Build
)
$ErrorActionPreference = "Stop"
function Check($step) { if ($LASTEXITCODE -ne 0) { throw "Loi o buoc: $step (exit $LASTEXITCODE)" } }

$outDir = "docs\evidence\week2\04-rie"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$url = "http://localhost:$Port/2015-03-31/functions/function/invocations"
$hasCreds = [bool]$env:AWS_ACCESS_KEY_ID

Write-Host "== Thoi diem: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz') | Creds AWS trong shell: $hasCreds ==" -ForegroundColor Cyan

if ($Build) {
  docker build --platform linux/amd64 --provenance=false -f infra/Dockerfile -t $Image .; Check "docker build"
}
docker image inspect $Image | Out-Null; Check "image $Image chua co (chay lai voi -Build)"

$old = docker ps -aq -f "name=^pdf-rie$"
if ($old) { docker rm -f pdf-rie | Out-Null }

Write-Host "== docker run (cong host $Port -> 8080) ==" -ForegroundColor Cyan
docker run -d --name pdf-rie -p "${Port}:8080" `
  -e BUCKET_NAME=$Bucket -e PRESIGNED_TTL=600 -e AWS_DEFAULT_REGION=us-east-1 `
  -e AWS_ACCESS_KEY_ID -e AWS_SECRET_ACCESS_KEY -e AWS_SESSION_TOKEN $Image | Out-Null
Check "docker run"
Start-Sleep -Seconds 3

# Tao 2 payload loi
$badTemplate = Join-Path $env:TEMP "rie_bad_template.json"
$badData = Join-Path $env:TEMP "rie_missing_data.json"
Set-Content -Path $badTemplate -Value '{"template":"nope","data":{}}' -Encoding ASCII
Set-Content -Path $badData -Value '{"template":"invoice"}' -Encoding ASCII

$results = @()
function Invoke-Case($name, $file, $expectStatus) {
  $sw = [Diagnostics.Stopwatch]::StartNew()
  $resp = Invoke-RestMethod -Method Post -Uri $url -InFile $file -ContentType "application/json; charset=utf-8"
  $sw.Stop()
  $status = $resp.statusCode
  $body = $null
  if ($resp.body) { $body = $resp.body | ConvertFrom-Json }
  $ok = ($status -eq $expectStatus)
  $row = [pscustomobject]@{
    Case = $name; Expect = $expectStatus; Status = $status; Pass = $ok
    WallMs = [math]::Round($sw.Elapsed.TotalMilliseconds)
    RenderMs = $body.render_time_ms; SizeBytes = $body.file_size_bytes
  }
  # Luu response da che presigned URL (khong commit URL con hieu luc)
  $safe = [ordered]@{ statusCode = $status }
  if ($body) { foreach ($p in $body.PSObject.Properties) { $safe[$p.Name] = $p.Value } }
  foreach ($k in @("url", "presigned_url")) { if ($safe.Contains($k)) { $safe[$k] = "<redacted>" } }
  ($safe | ConvertTo-Json -Depth 5) | Set-Content -Path "$outDir\response_$name.json" -Encoding UTF8
  # Neu thanh cong: tai PDF that de kiem tra dau tieng Viet
  if ($status -eq 200 -and $body.presigned_url) {
    Invoke-WebRequest -Uri $body.presigned_url -OutFile "$outDir\rie_$name.pdf"
  }
  return $row
}

# Request dau tien = cold start (khoi tao runtime + WeasyPrint)
$results += Invoke-Case "invoice_cold" "tests\sample_invoice.json" 200
$results += Invoke-Case "certificate" "tests\sample_certificate.json" 200
$results += Invoke-Case "report" "tests\sample_report.json" 200
$results += Invoke-Case "invoice_warm" "tests\sample_invoice.json" 200
$results += Invoke-Case "err_bad_template" $badTemplate 400
$results += Invoke-Case "err_missing_data" $badData 400

Write-Host "== Ket qua RIE ==" -ForegroundColor Cyan
$results | Format-Table -AutoSize
$results | Format-Table -AutoSize | Out-String | Set-Content -Path "$outDir\rie_summary.txt" -Encoding UTF8

docker logs pdf-rie --tail 40 | Set-Content -Path "$outDir\rie_container.log" -Encoding UTF8
docker rm -f pdf-rie | Out-Null
Write-Host "Da luu evidence vao $outDir (response da che presigned URL). Gioi han: RIE local khong chung minh API Gateway/Lambda that." -ForegroundColor Yellow
if (-not $hasCreds) { Write-Host "Luu y: khong co credentials AWS -> request hop le se tra 500 (S3). Dan 3 bien Learner Lab roi chay lai de co request 200." -ForegroundColor Yellow }
