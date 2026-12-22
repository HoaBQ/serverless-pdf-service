<#
  Week 2: build image -> push ECR -> sam deploy -> goi API -> tai PDF bang chung.
  Chay tu thu muc goc repo, trong PowerShell da dan 3 bien AWS (Learner Lab > AWS Details > AWS CLI).
  Yeu cau: Docker Desktop dang chay, AWS CLI, SAM CLI. Da chay infra/week1_setup.sh (S3 + ECR) tren cung account.

    .\infra\week2_deploy.ps1                       # mac dinh bucket pdf-gen-output-24110300
    .\infra\week2_deploy.ps1 -ReservedConcurrency 0 # neu Lab bao loi UnreservedConcurrentExecution
#>
param(
  [string]$Bucket = "pdf-gen-output-24110300",
  [string]$Tag = "v1.1",
  [string]$Region = "us-east-1",
  [int]$Memory = 1024,
  [int]$ReservedConcurrency = 5,
  [string]$StackName = "pdf-gen-service",
  [string]$Sample = "tests\sample_certificate.json",
  [string]$OutPdf = "tests\output\aws_rendered_sample.pdf"
)
$ErrorActionPreference = "Stop"
function Check($step) { if ($LASTEXITCODE -ne 0) { throw "Loi o buoc: $step (exit $LASTEXITCODE)" } }

Write-Host "== [1/6] Danh tinh AWS ==" -ForegroundColor Cyan
Get-Date -Format "yyyy-MM-dd HH:mm:ss zzz"
$acc = aws sts get-caller-identity --query Account --output text; Check "sts"
Write-Host "Account ID: $acc | Region: $Region"
$repo = "$acc.dkr.ecr.$Region.amazonaws.com/pdf-gen-lambda"
$uri  = "${repo}:$Tag"

Write-Host "== [2/6] Build image (linux/amd64, khong provenance de Lambda chap nhan) ==" -ForegroundColor Cyan
docker build --platform linux/amd64 --provenance=false -f infra/Dockerfile -t "pdf-gen-lambda:week2" -t $uri .; Check "docker build"

Write-Host "== [3/6] Push ECR ==" -ForegroundColor Cyan
aws ecr get-login-password --region $Region | docker login --username AWS --password-stdin "$acc.dkr.ecr.$Region.amazonaws.com"; Check "ecr login"
docker push $uri; Check "docker push"
aws ecr describe-images --repository-name pdf-gen-lambda --region $Region --query "imageDetails[].{tags:imageTags,digest:imageDigest,pushed:imagePushedAt,sizeMB:imageSizeInBytes}" --output table

Write-Host "== [4/6] Cap nhat Lambda / SAM deploy ==" -ForegroundColor Cyan
if (Get-Command sam -ErrorAction SilentlyContinue) {
  sam validate --template-file infra/template.yaml --region $Region; Check "sam validate"
  sam deploy --template-file infra/template.yaml --stack-name $StackName --region $Region `
    --resolve-s3 --image-repository $repo --capabilities CAPABILITY_IAM --no-confirm-changeset --no-fail-on-empty-changeset `
    --tags "Project=PDFGenService" "Owner=24110213_24110300" "Environment=Development" `
    --parameter-overrides "ImageUri=$uri" "OutputBucketName=$Bucket" "CreateOutputBucket=false" "LambdaMemoryMB=$Memory" "ReservedConcurrencyLimit=$ReservedConcurrency" "OwnerTag=24110213_24110300"
  Check "sam deploy"
} else {
  Write-Host "SAM CLI khong co tren may -> cap nhat truc tiep code Lambda bang AWS CLI." -ForegroundColor Yellow
  aws lambda get-function --function-name PDFGenService-Generator --region $Region --query "Configuration.FunctionName" --output text; Check "Lambda chua ton tai: deploy tu dau can SAM CLI (infra/week3_deploy.ps1)"
  aws lambda update-function-code --function-name PDFGenService-Generator --image-uri $uri --region $Region | Out-Null; Check "lambda update-function-code"
  aws lambda wait function-updated --function-name PDFGenService-Generator --region $Region; Check "lambda wait function-updated"
}

Write-Host "== [5/6] Goi API that ==" -ForegroundColor Cyan
$api = aws cloudformation describe-stacks --stack-name $StackName --region $Region --query "Stacks[0].Outputs[?OutputKey=='ApiEndpoint'].OutputValue" --output text; Check "describe-stacks"
Write-Host "API: $api"
$resp = Invoke-RestMethod -Method Post -Uri $api -InFile $Sample -ContentType "application/json; charset=utf-8"
$resp | Select-Object status, template, s3_key, expires_in, render_time_ms, file_size_bytes, sha256 | Format-List

Write-Host "== [6/6] Tai PDF bang chung ==" -ForegroundColor Cyan
$outDir = Split-Path -Parent $OutPdf
if ($outDir) { New-Item -ItemType Directory -Force -Path $outDir | Out-Null }
Invoke-WebRequest -Uri $resp.presigned_url -OutFile $OutPdf
Write-Host "Da luu $OutPdf ($((Get-Item $OutPdf).Length) bytes). Khong commit presigned URL."
aws lambda get-function-configuration --function-name PDFGenService-Generator --region $Region --query "{Memory:MemorySize,Timeout:Timeout,Role:Role,Image:CodeSha256}" --output table
aws lambda get-function-concurrency --function-name PDFGenService-Generator --region $Region


