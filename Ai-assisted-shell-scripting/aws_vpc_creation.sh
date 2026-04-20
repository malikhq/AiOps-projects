#!/usr/bin/env bash
#
############################################
# Description: Create VPC in AWS
# - Create VPC
# - Create Subnet
#
# - Verify if user has aws installed user might be using windows, mac or linux
# - Verify if aws cli credentials configured
##############################################
# Variables
VPC_NAME="MyVPC"
CIDR_BLOCK="10.0.0.0/16"
SUBNET_NAME="MySubnet"
SUBNET_CIDR_BLOCK="10.0.1.0/24"
SUBNET_AVAILABILITY_ZONE="us-east-1a"
REGION="us-east-1"

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo "AWS CLI not found. Please install AWS CLI to proceed."
    exit 1
fi

# Check if AWS CLI credentials are configured
if ! aws sts get-caller-identity &> /dev/null; then
    echo "AWS CLI credentials not configured. Please configure AWS CLI credentials to proceed."
    exit 1
fi

# Create VPC
echo "Creating VPC..."
VPC_ID=$(aws ec2 create-vpc --cidr-block $CIDR_BLOCK --query 'Vpc.VpcId' --output text --region $REGION)
if [ -z "$VPC_ID" ]; then
    echo "Failed to create VPC."
    exit 1
fi
echo "VPC created with ID: $VPC_ID" 

# Add Name tag to VPC
aws ec2 create-tags --resources $VPC_ID --tags Key=Name,Value=$VPC_NAME --region $REGION

# Create Subnet
echo "Creating Subnet..."
SUBNET_ID=$(aws ec2 create-subnet --vpc-id $VPC_ID --cidr-block $SUBNET_CIDR_BLOCK --availability-zone $SUBNET_AVAILABILITY_ZONE
    --query 'Subnet.SubnetId' --output text --region $REGION)
if [ -z "$SUBNET_ID" ]; then
    echo "Failed to create Subnet."
    exit 1
fi
echo "Subnet created with ID: $SUBNET_ID"       

# Add Name tag to Subnet
aws ec2 create-tags --resources $SUBNET_ID --tags Key=Name,Value=$              

SUBNET_NAME --region $REGION
echo "VPC and Subnet creation completed successfully."

# End of script 