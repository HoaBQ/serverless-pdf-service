<#
  Week 3 (18/12 + 19/12 combined):
  1. Audit 6 security/compliance items on Learner Lab -> docs/evidence/week3/03-security/security_check_output.txt
  2. Invoke live API 4 times (1st cold + 3 warm), fetch CloudWatch Logs & Metrics -> docs/evidence/week3/02-cloudwatch/cw_report_summary.txt
  Run from repo root after deploying updated handler (e.g. .\infra\week2_deploy.ps1 -Tag v1.1).
#>
param(
  [string]$StackName = "pdf-gen-service",
  [string]$FunctionName = "PDFGenService-Generator",
  [string]$Bucket = "pdf-gen-output-24110300",
  [string]$LogGroup = "/aws/lambda/PDFGenService-Generator",
  [string]$Region = "us-east-1",
  [string]$Sample = "tests\sample_certificate.json"
)

$ErrorActionPreference = "Stop"
function Check($step) { if ($LASTEXITCODE -ne 0) { throw "Failed at: $step (exit $LASTEXITCODE)" } }

$secDir = "docs\evidence\week3\03-security"
$cwDir  = "docs\evidence\week3\02-cloudwatch"
New-Item -ItemType Directory -Force -Path $secDir, $cwDir | Out-Null

$secLog = New-Object System.Collections.Generic.List[string]
$cwLog  = New-Object System.Collections.Generic.List[string]

$nowUtc = (Get-Date).ToUniversalTime()
$acc = aws sts get-caller-identity --query Account --output text; Check "sts"
$secLog.Add("=== WEEK 3 SECURITY AUDIT | $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz') | Account: $acc | Region: $Region ===")

# 1. IAM LabRole & Lambda configuration
$fnCfg = aws lambda get-function-configuration --function-name $FunctionName --region $Region --output json | ConvertFrom-Json; Check "lambda config"
$secLog.Add("[1] Lambda Role       : $($fnCfg.Role)")
$secLog.Add("    Memory/Timeout    : $($fnCfg.MemorySize) MB / $($fnCfg.Timeout) s")
$secLog.Add("    PRESIGNED_TTL env : $($fnCfg.Environment.Variables.PRESIGNED_TTL)")

# 2. S3 Block Public Access & Bucket Policy
$s3Pub = aws s3api get-public-access-block --bucket $Bucket --query "PublicAccessBlockConfiguration" --output json; Check "s3 public access"
$secLog.Add("[2] S3 PublicAccess   : $($s3Pub -replace '\s+', ' ')")
$prevPref = $ErrorActionPreference; $ErrorActionPreference = "Continue"
$polStatus = aws s3api get-bucket-policy-status --bucket $Bucket --output json 2>$null
$ErrorActionPreference = $prevPref
if ($LASTEXITCODE -eq 0 -and $polStatus) {
  $secLog.Add("    S3 PolicyStatus   : $($polStatus -replace '\s+', ' ')")
} else {
  $secLog.Add("    S3 PolicyStatus   : No bucket policy attached (private by default)")
}

# 3. Lambda Reserved Concurrency
$conc = aws lambda get-function-concurrency --function-name $FunctionName --region $Region --output json; Check "lambda concurrency"
$secLog.Add("[3] Concurrency       : $($conc -replace '\s+', ' ')")

# 4. API Gateway HTTP API Throttling
$apiUrl = aws cloudformation describe-stacks --stack-name $StackName --region $Region --query "Stacks[0].Outputs[?OutputKey=='ApiEndpoint'].OutputValue" --output text; Check "describe-stacks"
if ($apiUrl -match "https://([^.]+)\.execute-api\.") {
  $apiId = $Matches[1]
  $stage = aws apigatewayv2 get-stage --api-id $apiId --stage-name prod --region $Region --query "DefaultRouteSettings" --output json; Check "apigw stage"
  $secLog.Add("[4] API Throttle      : $($stage -replace '\s+', ' ')")
}

# 5. Tags check
$tags = aws resourcegroupstaggingapi get-resources --region $Region --tag-filters "Key=Project,Values=PDFGenService" --query "ResourceTagMappingList[].{Arn:ResourceARN,Tags:Tags}" --output json; Check "tagging api"
$secLog.Add("[5] Tagged Resources  :")
$secLog.Add($tags)

# 6. CloudWatch Log Group Retention
$lgInfo = aws logs describe-log-groups --log-group-name-prefix $LogGroup --region $Region --query "logGroups[?logGroupName=='$LogGroup'] | [0].{Name:logGroupName,RetentionDays:retentionInDays}" --output json; Check "describe-log-groups"
$secLog.Add("[6] LogGroup Retention: $($lgInfo -replace '\s+', ' ')")

$secPath = Join-Path $secDir "security_check_output.txt"
$secLog | Out-File -FilePath $secPath -Encoding utf8
Write-Host "Saved security audit: $secPath" -ForegroundColor Green

# --- Cold/Warm Start & CloudWatch Checks ---
$startMs = ([DateTimeOffset]$nowUtc.AddMinutes(-5)).ToUnixTimeMilliseconds()
$cwLog.Add("=== WEEK 3 CLOUDWATCH & COLD/WARM CHECKS | $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz') ===")
$cwLog.Add("LogGroup: $LogGroup | $($lgInfo -replace '\s+', ' ')")
$cwLog.Add("")
$cwLog.Add("Run | WallMs | Status | RenderMs | SizeBytes | TTL_Param_OK | SHA256_Prefix")

for ($i = 1; $i -le 4; $i++) {
  $sw = [Diagnostics.Stopwatch]::StartNew()
  $resp = Invoke-RestMethod -Method Post -Uri $apiUrl -InFile $Sample -ContentType "application/json; charset=utf-8"
  $sw.Stop()
  $ttlOk = [bool]($resp.presigned_url -match "X-Amz-Expires=600" -or $resp.expires_in -eq 600)
  $shaShort = if ($resp.sha256) { $resp.sha256.Substring(0, 12) } else { "" }
  $line = "$i   | $($sw.ElapsedMilliseconds) | $($resp.status) | $($resp.render_time_ms) | $($resp.file_size_bytes) | $ttlOk | $shaShort"
  $cwLog.Add($line)
  Write-Host "Call $i -> $line"
}

Write-Host "Waiting 10s for CloudWatch Logs ingestion..." -ForegroundColor Cyan
Start-Sleep -Seconds 10

$eventsJson = aws logs filter-log-events --log-group-name $LogGroup --start-time $startMs --region $Region --query "events[].message" --output json; Check "filter-log-events"
$cwLog.Add("")
$cwLog.Add("=== FILTERED LOG MESSAGES (STRUCTURED + REPORT) ===")
foreach ($msg in ($eventsJson | ConvertFrom-Json)) {
  if ($msg -match "pdf_generated|REPORT RequestId:|INIT_START") {
    $cwLog.Add($msg.Trim())
  }
}

$mStart = $nowUtc.AddMinutes(-30).ToString("yyyy-MM-ddTHH:mm:ssZ")
$mEnd   = [DateTime]::UtcNow.AddMinutes(2).ToString("yyyy-MM-ddTHH:mm:ssZ")
$cwLog.Add("")
$cwLog.Add("=== LAMBDA METRICS (LAST 30 MIN) ===")
foreach ($metric in @("Invocations", "Errors", "Throttles")) {
  $mVal = aws cloudwatch get-metric-statistics --namespace AWS/Lambda --metric-name $metric --dimensions "Name=FunctionName,Value=$FunctionName" --start-time $mStart --end-time $mEnd --period 1800 --statistics Sum --region $Region --query "Datapoints[].Sum" --output text; Check "metric $metric"
  $cwLog.Add("$metric Sum: $mVal")
}

$cwPath = Join-Path $cwDir "cw_report_summary.txt"
$cwLog | Out-File -FilePath $cwPath -Encoding utf8
Write-Host "Saved CloudWatch summary: $cwPath" -ForegroundColor Green
