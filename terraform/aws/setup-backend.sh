#!/bin/bash

# Script to set up AWS S3 bucket and DynamoDB table for Terraform state
# This is a one-time setup that needs to be done before using Terraform

set -e

# Configuration - Update these values
BUCKET_NAME="terraform-state-fadi"
DYNAMODB_TABLE="terraform-state-lock-fadi"
REGION="us-east-1"

echo "Setting up AWS backend for Terraform state..."

# Check if AWS CLI is configured
if ! aws sts get-caller-identity &> /dev/null; then
    echo "Please configure AWS CLI first:"
    echo "  aws configure"
    exit 1
fi

# Get AWS account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "Using AWS Account: $ACCOUNT_ID"
echo "Region: $REGION"
echo ""

# Create S3 bucket
echo "Creating S3 bucket: $BUCKET_NAME"
if aws s3api head-bucket --bucket "$BUCKET_NAME" 2>/dev/null; then
    echo "Bucket $BUCKET_NAME already exists. Skipping creation."
else
    # Create bucket
    if [ "$REGION" == "us-east-1" ]; then
        # us-east-1 doesn't need LocationConstraint
        aws s3api create-bucket \
            --bucket "$BUCKET_NAME" \
            --region "$REGION" \
            --output none
    else
        aws s3api create-bucket \
            --bucket "$BUCKET_NAME" \
            --region "$REGION" \
            --create-bucket-configuration LocationConstraint="$REGION" \
            --output none
    fi
    
    # Enable versioning
    echo "Enabling versioning on bucket..."
    aws s3api put-bucket-versioning \
        --bucket "$BUCKET_NAME" \
        --versioning-configuration Status=Enabled \
        --output none
    
    # Enable encryption
    echo "Enabling encryption on bucket..."
    aws s3api put-bucket-encryption \
        --bucket "$BUCKET_NAME" \
        --server-side-encryption-configuration '{
            "Rules": [{
                "ApplyServerSideEncryptionByDefault": {
                    "SSEAlgorithm": "AES256"
                }
            }]
        }' \
        --output none
    
    # Block public access
    echo "Blocking public access..."
    aws s3api put-public-access-block \
        --bucket "$BUCKET_NAME" \
        --public-access-block-configuration \
            "BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true" \
        --output none
fi

# Create DynamoDB table for state locking
echo "Creating DynamoDB table: $DYNAMODB_TABLE"
if aws dynamodb describe-table --table-name "$DYNAMODB_TABLE" --region "$REGION" &> /dev/null; then
    echo "DynamoDB table $DYNAMODB_TABLE already exists. Skipping creation."
else
    aws dynamodb create-table \
        --table-name "$DYNAMODB_TABLE" \
        --attribute-definitions AttributeName=LockID,AttributeType=S \
        --key-schema AttributeName=LockID,KeyType=HASH \
        --billing-mode PAY_PER_REQUEST \
        --region "$REGION" \
        --output none
    
    echo "Waiting for table to be active..."
    aws dynamodb wait table-exists \
        --table-name "$DYNAMODB_TABLE" \
        --region "$REGION"
fi

echo ""
echo "✅ Backend setup complete!"
echo ""
echo "S3 Bucket: $BUCKET_NAME"
echo "DynamoDB Table: $DYNAMODB_TABLE"
echo "Region: $REGION"
echo ""
echo "Backend configuration in terraform.tf:"
echo "  bucket         = \"$BUCKET_NAME\""
echo "  key            = \"eks-cluster/terraform.tfstate\""
echo "  region         = \"$REGION\""
echo "  encrypt        = true"
echo "  dynamodb_table = \"$DYNAMODB_TABLE\""
echo ""
echo "You can now run: terraform init"

