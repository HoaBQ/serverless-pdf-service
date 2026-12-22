<#
  Week 3: deploy mot lenh: sam validate -> build -> push ECR -> sam deploy -> smoke test.
  Yeu cau: Docker Desktop dang chay, AWS CLI, SAM CLI, credentials Learner Lab.
  Bucket va ECR nam ngoai stack: tao truoc bang infra/week1_setup.sh.
    .\infra\week3_deploy.ps1            # deploy / cap nhat
    .\infra\week3_deploy.ps1 -Clean     # XOA stack roi deploy lai tu dau (URL API se doi)
#>
param(
  [string]$Bucket = "pdf-gen-output-24110300",
  [string]$Tag = "v1.2",
  [string]$Region = "us-east-1",
  [string]$StackName = "pdf-gen-service",
  [int]$Memory = 1024,
  [int]$ReservedConcurrency = 5,
  [string]$OutDir = "docs\evidence\week3\04-iac",
  [switch]$Clean
)
$ErrorActionPreference = "Stop"
function Check($step) { if ($LASTEXITCODE -ne 0) { throw "Loi o buoc: $step (exit $LASTEXITCODE)" } }
function Test-Aws([scriptblock]$cmd) {
  $ErrorActionPreference = "Continue"
  & $cmd 2>$null | Out-Null
  return ($LASTEXITCODE -eq 0)
}
foreach ($t in "aws", "docker", "sam") {
  if (-not (Get-Command $t -ErrorAction SilentlyContinue)) { throw "Thieu cong cu: $t" }
}
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
Start-Transcript -Path (Join-Path $OutDir "deploy_$(Get-Date -Format 'yyyyMMdd-HHmmss').txt") | Out-Null
try {
  $acc = aws sts get-caller-identity --query Account --output text; Check "sts"
  $registry = "$acc.dkr.ecr.$Region.amazonaws.com"
  $repo = "$registry/pdf-gen-lambda"
  if (-not (Test-Aws { aws s3api head-bucket --bucket $Bucket })) { throw "Chua co bucket $Bucket (chay infra/week1_setup.sh)" }
  if (-not (Test-Aws { aws ecr describe-repositories --repository-names pdf-gen-lambda --region $Region })) { throw "Chua co ECR pdf-gen-lambda (chay infra/week1_setup.sh)" }

  Write-Host "== [1/5] sam validate ==" -ForegroundColor Cyan
  sam validate --template-file infra/template.yaml --region $Region | Out-Host; Check "sam validate"

  Write-Host "== [2/5] docker build ==" -ForegroundColor Cyan
  docker build --platform linux/amd64 --provenance=false -f infra/Dockerfile -t "${repo}:$Tag" . | Out-Host; Check "docker build"

  Write-Host "== [3/5] push ECR ==" -ForegroundColor Cyan
  aws ecr get-login-password --region $Region | docker login --username AWS --password-stdin $registry; Check "ecr login"
  docker push "${repo}:$Tag" | Out-Host; Check "docker push"
  # Deploy theo digest: cung tag nhung image moi thi CloudFormation van cap nhat Lambda
  $digest = aws ecr describe-images --repository-name pdf-gen-lambda --image-ids imageTag=$Tag --region $Region --query "imageDetails[0].imageDigest" --output text; Check "describe-images"

  Write-Host "== [4/5] sam deploy ==" -ForegroundColor Cyan
  $exists = Test-Aws { aws cloudformation describe-stacks --stack-name $StackName --region $Region }
  if ($Clean -and $exists) {
    aws cloudformation delete-stack --stack-name $StackName --region $Region; Check "delete-stack"
    aws cloudformation wait stack-delete-complete --stack-name $StackName --region $Region; Check "wait delete"
    Write-Host "Da xoa stack $StackName"
    $exists = $false
  }
  if (-not $exists) {
    $lg = aws logs describe-log-groups --log-group-name-prefix /aws/lambda/PDFGenService-Generator --region $Region --query "length(logGroups)" --output text; Check "describe-log-groups"
    if ([int]$lg -gt 0) { throw "Log group cu con sot: aws logs delete-log-group --log-group-name /aws/lambda/PDFGenService-Generator --region $Region" }
  }
  sam deploy --template-file infra/template.yaml --stack-name $StackName --region $Region `
    --resolve-s3 --image-repository $repo --capabilities CAPABILITY_IAM --no-confirm-changeset --no-fail-on-empty-changeset `
    --tags "Project=PDFGenService" "Owner=24110213_24110300" "Environment=Development" `
    --parameter-overrides "ImageUri=$repo@$digest" "OutputBucketName=$Bucket" "CreateOutputBucket=false" "LambdaMemoryMB=$Memory" "ReservedConcurrencyLimit=$ReservedConcurrency" "OwnerTag=24110213_24110300" | Out-Host
  Check "sam deploy"

  Write-Host "== [5/5] smoke test ==" -ForegroundColor Cyan
  & "$PSScriptRoot\week3_smoke_test.ps1" -StackName $StackName -Region $Region -OutDir (Join-Path $OutDir "smoke")
  if ($LASTEXITCODE -ne 0) { throw "Smoke test FAIL" }
  Write-Host "DEPLOY OK | image $Tag $digest" -ForegroundColor Green
} finally {
  Stop-Transcript | Out-Null
}
