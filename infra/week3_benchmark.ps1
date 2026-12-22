# Benchmark memory 512/1024/1536/2048 MB, moi muc 3 lan goi. Chay tu goc repo.
# Doi memory bang AWS CLI (khong sam deploy), xong tra ve muc ban dau.
param(
  [string]$Fn = "PDFGenService-Generator",
  [string]$Region = "us-east-1",
  [string]$Sample = "tests\sample_certificate.json",
  [string]$OutDir = "docs\evidence\week3\05-benchmark"
)
$ErrorActionPreference = "Stop"
function Check($s) { if ($LASTEXITCODE -ne 0) { throw "Loi: $s" } }
function SetMem($m) {
  aws lambda update-function-configuration --function-name $Fn --memory-size $m --region $Region | Out-Null; Check "set memory"
  aws lambda wait function-updated --function-name $Fn --region $Region; Check "wait"
}
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$orig = aws lambda get-function-configuration --function-name $Fn --region $Region --query MemorySize --output text; Check "get config"
$tmp = Join-Path $env:TEMP "bench_resp.json"
$rows = @()
try {
  foreach ($mem in 512, 1024, 1536, 2048) {
    SetMem $mem
    foreach ($run in 1..3) {
      $log = aws lambda invoke --function-name $Fn --region $Region --payload "fileb://$Sample" --log-type Tail --query LogResult --output text $tmp; Check "invoke"
      $body = (Get-Content $tmp -Raw -Encoding UTF8 | ConvertFrom-Json)
      if ($body.statusCode -ne 200) { throw "Status $($body.statusCode) o $mem MB" }
      $render = ($body.body | ConvertFrom-Json).render_time_ms
      $text = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($log))
      $r = [regex]::Match($text, 'REPORT .*?\tDuration: ([\d.]+) ms\s+Billed Duration: (\d+) ms.*?Max Memory Used: (\d+) MB')
      if (-not $r.Success) { throw "Khong thay dong REPORT" }
      $init = [regex]::Match($text, 'Init Duration: ([\d.]+) ms').Groups[1].Value
      $billed = [int]$r.Groups[2].Value
      $rows += [pscustomobject]@{ MemoryMB=$mem; Run=$run; InitMs=$init; DurationMs=$r.Groups[1].Value; BilledMs=$billed; RenderMs=$render; MaxUsedMB=$r.Groups[3].Value; GBs=[math]::Round($billed/1000*$mem/1024, 4) }
    }
  }
} finally {
  SetMem $orig
  Remove-Item $tmp -ErrorAction SilentlyContinue
}
$rows | Export-Csv (Join-Path $OutDir "benchmark.csv") -NoTypeInformation -Encoding UTF8
$rows | Format-Table -AutoSize
