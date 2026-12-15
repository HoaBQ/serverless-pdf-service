#!/usr/bin/env bash
# ==============================================================================
# Script dựng nền tảng AWS Learner Lab Tuần 1 (Foundations & Tagging)
# Đề tài: A PDF Generation Service with Lambda Container Images (Group: Serverless)
# Chạy trên: AWS CloudShell / Cloud9 / Linux đã cấu hình AWS CLI
# Ràng buộc Learner Lab: Region us-east-1, chỉ dùng LabRole có sẵn, gắn đủ Tags
# ==============================================================================

set -euo pipefail

# Ten bucket S3 la duy nhat toan cau: moi account dung ten rieng.
#   BUCKET_NAME=pdf-gen-output-24110300 bash infra/week1_setup.sh
REGION="${AWS_REGION:-us-east-1}"
BUCKET_NAME="${BUCKET_NAME:-pdf-gen-output-24110300}"
ECR_REPO="${ECR_REPO:-pdf-gen-lambda}"

TAG_PROJECT="PDFGenService"
TAG_OWNER="24110213_24110300"
TAG_ENV="Development"

echo "=== [1/5] Xác thực danh tính AWS & Timestamp ==="
date -u
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "Account ID : $ACCOUNT_ID"
echo "Region     : $REGION"

echo "=== [2/5] Kiểm tra LabRole có sẵn (Không tạo IAM User/Role mới) ==="
LAB_ROLE_ARN=$(aws iam get-role --role-name LabRole --query "Role.Arn" --output text)
echo "LabRole ARN: $LAB_ROLE_ARN"

echo "=== [3/5] Khởi tạo S3 Bucket Private + Block Public Access + Lifecycle + Tags ==="
if aws s3api head-bucket --bucket "$BUCKET_NAME" 2>/dev/null; then
  echo "S3 Bucket $BUCKET_NAME đã tồn tại."
else
  if [ "$REGION" = "us-east-1" ]; then
    aws s3api create-bucket --bucket "$BUCKET_NAME" --region "$REGION"
  else
    aws s3api create-bucket --bucket "$BUCKET_NAME" --region "$REGION" \
      --create-bucket-configuration LocationConstraint="$REGION"
  fi
  echo "Đã tạo S3 Bucket: $BUCKET_NAME"
fi

aws s3api put-public-access-block \
  --bucket "$BUCKET_NAME" \
  --public-access-block-configuration "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true"

aws s3api put-bucket-tagging \
  --bucket "$BUCKET_NAME" \
  --tagging "TagSet=[{Key=Project,Value=${TAG_PROJECT}},{Key=Owner,Value=${TAG_OWNER}},{Key=Environment,Value=${TAG_ENV}}]"

aws s3api put-bucket-lifecycle-configuration \
  --bucket "$BUCKET_NAME" \
  --lifecycle-configuration '{
    "Rules": [
      {
        "ID": "ExpireGeneratedPDFsAfter3Days",
        "Filter": {"Prefix": "pdfs/"},
        "Status": "Enabled",
        "Expiration": {"Days": 3}
      }
    ]
  }'

for prefix in "pdfs/invoice/" "pdfs/certificate/" "pdfs/report/"; do
  aws s3api put-object --bucket "$BUCKET_NAME" --key "$prefix" >/dev/null
done
echo "Đã cấu hình Block Public Access, Lifecycle (3 ngày), Prefixes và Tags cho S3."

echo "=== [4/5] Khởi tạo Amazon ECR Repository + Lifecycle + Tags ==="
if aws ecr describe-repositories --repository-names "$ECR_REPO" --region "$REGION" >/dev/null 2>&1; then
  echo "ECR Repository $ECR_REPO đã tồn tại."
else
  aws ecr create-repository \
    --repository-name "$ECR_REPO" \
    --region "$REGION" \
    --image-scanning-configuration scanOnPush=true \
    --tags Key=Project,Value="${TAG_PROJECT}" Key=Owner,Value="${TAG_OWNER}" Key=Environment,Value="${TAG_ENV}"
  echo "Đã tạo ECR Repository: $ECR_REPO"
fi

aws ecr put-lifecycle-policy \
  --repository-name "$ECR_REPO" \
  --region "$REGION" \
  --lifecycle-policy-text '{
    "rules": [
      {
        "rulePriority": 1,
        "description": "Keep only last 5 images to save ECR storage",
        "selection": {
          "tagStatus": "any",
          "countType": "imageCountMoreThan",
          "countNumber": 5
        },
        "action": {"type": "expire"}
      }
    ]
  }'

echo "=== [5/5] Kiểm tra cấu hình (chụp ảnh phần này làm minh chứng) ==="
date -u
echo "Account ID: $ACCOUNT_ID | Region: $REGION"
echo "--- S3 tags ---"
aws s3api get-bucket-tagging --bucket "$BUCKET_NAME" --query "TagSet" --output table
echo "--- S3 Block Public Access ---"
aws s3api get-public-access-block --bucket "$BUCKET_NAME" --query "PublicAccessBlockConfiguration" --output table
echo "--- S3 prefixes ---"
aws s3 ls "s3://$BUCKET_NAME/pdfs/"
echo "--- ECR repository + tags ---"
ECR_ARN=$(aws ecr describe-repositories --repository-names "$ECR_REPO" --region "$REGION" --query "repositories[0].repositoryArn" --output text)
echo "$ECR_ARN"
aws ecr list-tags-for-resource --resource-arn "$ECR_ARN" --region "$REGION" --query "tags" --output table
aws ecr get-lifecycle-policy --repository-name "$ECR_REPO" --region "$REGION" --query "lifecyclePolicyText" --output text

echo "=== HOÀN TẤT NỀN TẢNG TUẦN 1 ==="
echo "S3 Bucket : s3://$BUCKET_NAME"
echo "ECR URI   : ${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com/${ECR_REPO}"
