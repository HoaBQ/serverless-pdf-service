<#
  Week 4: Don sach 100% tai nguyen AWS (KHONG khoi phuc duoc) va luu log xac minh.
  Chay tu thu muc goc repo, PowerShell da dang nhap AWS CLI (Learner Lab).
    .\infra\week4_cleanup.ps1
    .\infra\week4_cleanup.ps1 -Force   # bo qua buoc go DELETE xac nhan
#>
param(
  [string]$StackName = "pdf-gen-service",
  [string]$SamStack  = "aws-sam-cli-managed-default",
  [string]$Bucket    = "pdf-gen-output-24110300",
  [string]$Repo      = "pdf-gen-lambda",
  [string]$Region    = "us-east-1",
  [string]$OutDir    = "docs\evidence\week4\cleanup",
  [switch]$Force
)
$ErrorActionPreference = "Stop"

function Test-StackExists([string]$Name) {
  $old = $ErrorActionPreference; $ErrorActionPreference = "Continue"
  $null = aws cloudformation describe-stacks --stack-name $Name --region $Region 2>$null
  $ok = ($LASTEXITCODE -eq 0)
  $ErrorActionPreference = $old
  return $ok
}

function Remove-S3BucketCompletely([string]$Name) {
  if (-not $Name -or $Name -eq "None") { return }
  $old = $ErrorActionPreference; $ErrorActionPreference = "Continue"
  $null = aws s3api head-bucket --bucket $Name --region $Region 2>$null
  $exists = ($LASTEXITCODE -eq 0)
  $ErrorActionPreference = $old
  if (-not $exists) { Write-Host "  [skip] Bucket $Name khong ton tai."; return }

  Write-Host "  Xoa object trong s3://$Name ..."
  aws s3 rm "s3://$Name" --recursive --region $Region | Out-Null

  # Xoa them versions / delete markers (SAM bucket thuong bat versioning)
  $old = $ErrorActionPreference; $ErrorActionPreference = "Continue"
  $verJson = aws s3api list-object-versions --bucket $Name --region $Region --output json 2>$null
  $ErrorActionPreference = $old
  if ($verJson) {
    $ver = $verJson | ConvertFrom-Json
    $objs = @()
    foreach ($v in @($ver.Versions))      { if ($v.Key) { $objs += @{ Key = $v.Key; VersionId = $v.VersionId } } }
    foreach ($m in @($ver.DeleteMarkers)) { if ($m.Key) { $objs += @{ Key = $m.Key; VersionId = $m.VersionId } } }
    if ($objs.Count -gt 0) {
      Write-Host "  Xoa $($objs.Count) version/delete-marker ..."
      for ($i = 0; $i -lt $objs.Count; $i += 500) {
        $end = [Math]::Min($i + 499, $objs.Count - 1)
        $chunk = @{ Objects = $objs[$i..$end]; Quiet = $true } | ConvertTo-Json -Depth 4 -Compress
        $tmp = Join-Path $env:TEMP "s3_del_batch.json"
        [IO.File]::WriteAllText($tmp, $chunk, (New-Object Text.UTF8Encoding($false)))
        aws s3api delete-objects --bucket $Name --region $Region --delete "file://$tmp" | Out-Null
        Remove-Item $tmp -ErrorAction SilentlyContinue
      }
    }
  }

  aws s3 rb "s3://$Name" --region $Region
  if ($LASTEXITCODE -ne 0) { throw "Khong xoa duoc bucket s3://$Name" }
  Write-Host "  [ok] Da xoa bucket $Name"
}

Write-Host "== [1/6] Kiem tra danh tinh AWS =="
$acct = aws sts get-caller-identity --query Account --output text
if ($LASTEXITCODE -ne 0 -or -not $acct) { throw "Chua dang nhap AWS CLI. Hay nap key Learner Lab truoc." }
Write-Host "Account: $acct | Region: $Region"
Write-Host "Se xoa vinh vien: stack '$StackName', bucket '$Bucket', ECR '$Repo', va stack '$SamStack' (+ bucket SAM)."

if (-not $Force) {
  $confirm = Read-Host "Go chinh xac 'DELETE' de xac nhan xoa"
  if ($confirm -ne "DELETE") { Write-Host "Da huy."; exit 0 }
}

Write-Host "== [2/6] Xoa stack chinh ($StackName) =="
if (Test-StackExists $StackName) {
  aws cloudformation delete-stack --stack-name $StackName --region $Region
  aws cloudformation wait stack-delete-complete --stack-name $StackName --region $Region
  if ($LASTEXITCODE -ne 0) { throw "Xoa stack $StackName that bai" }
  Write-Host "  [ok] Da xoa stack $StackName"
} else {
  Write-Host "  [skip] Stack $StackName khong ton tai."
}

Write-Host "== [3/6] Xoa bucket S3 dau ra ($Bucket) =="
Remove-S3BucketCompletely $Bucket

Write-Host "== [4/6] Xoa ECR repository ($Repo) =="
$old = $ErrorActionPreference; $ErrorActionPreference = "Continue"
$null = aws ecr describe-repositories --repository-names $Repo --region $Region 2>$null
$ecrExists = ($LASTEXITCODE -eq 0)
$ErrorActionPreference = $old
if ($ecrExists) {
  aws ecr delete-repository --repository-name $Repo --force --region $Region | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "Xoa ECR $Repo that bai" }
  Write-Host "  [ok] Da xoa ECR $Repo"
} else {
  Write-Host "  [skip] ECR $Repo khong ton tai."
}

Write-Host "== [5/6] Kiem tra va xoa tai nguyen mac dinh SAM ($SamStack) =="
if (Test-StackExists $SamStack) {
  $samBucket = aws cloudformation describe-stacks --stack-name $SamStack --region $Region --query "Stacks[0].Outputs[?OutputKey=='SourceBucket'].OutputValue" --output text
  Remove-S3BucketCompletely $samBucket
  aws cloudformation delete-stack --stack-name $SamStack --region $Region
  aws cloudformation wait stack-delete-complete --stack-name $SamStack --region $Region
  if ($LASTEXITCODE -ne 0) { throw "Xoa stack $SamStack that bai" }
  Write-Host "  [ok] Da xoa stack $SamStack"
} else {
  Write-Host "  [skip] Stack $SamStack khong ton tai."
}

$old = $ErrorActionPreference; $ErrorActionPreference = "Continue"
docker rm -f pdf-rie 2>$null | Out-Null
$ErrorActionPreference = $old

Write-Host "== [6/6] Xac minh sau khi xoa & luu log =="
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$stacks = (aws cloudformation list-stacks --region $Region --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE --query "StackSummaries[].StackName" --output text)
$s3list = (aws s3 ls)
$ecrs   = (aws ecr describe-repositories --region $Region --query "repositories[].repositoryName" --output text)
$lambdas = (aws lambda list-functions --region $Region --query "Functions[].FunctionName" --output text)

$report = @(
  "=== VERIFY CLEANUP | $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz') ===",
  "Account: $acct | Region: $Region",
  "--- Stacks ---",
  ($(if ($stacks) { $stacks } else { "(none)" })),
  "--- S3 Buckets ---",
  ($(if ($s3list) { ($s3list -join "`n") } else { "(none)" })),
  "--- ECR Repos ---",
  ($(if ($ecrs) { $ecrs } else { "(none)" })),
  "--- Lambda Functions ---",
  ($(if ($lambdas) { $lambdas } else { "(none)" }))
)
$logPath = Join-Path $OutDir "cleanup_verify.txt"
$report | Set-Content -Path $logPath -Encoding UTF8
$report | Out-Host
Write-Host "`nDa luu log tai: $logPath"

