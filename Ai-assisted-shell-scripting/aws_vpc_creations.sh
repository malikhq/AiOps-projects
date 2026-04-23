#!/usr/bin/env bash
#

############################################
# Description: Create VPC in AWS
# - Create VPC
# - Create Subnet
#
# - Verify if user has aws installed user might be using windows, mac or linux
# - Verify if aws cli credentials configured
# - This script support command to create and teardown VPC and Subnet if it already exists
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

# Check if VPC already exists
EXISTING_VPC_ID=$(aws ec2 describe-vpcs --filters "Name=tag:Name,Values=$VPC_NAME" --query 'Vpcs[0].VpcId' --output text --region $REGION)
if [ "$EXISTING_VPC_ID" != "None" ]; then
    echo "VPC with name $VPC_NAME already exists with ID: $EXISTING_VPC_ID. Deleting existing VPC and its resources..."
    # Delete existing Subnet
    EXISTING_SUBNET_ID=$(aws ec2 describe-subnets --filters "Name=vpc-id,Values=$EXISTING_VPC_ID" "Name=tag:Name,Values=$SUBNET_NAME" --query 'Subnets[0].SubnetId' --output text --region $REGION)
    if [ "$EXISTING_SUBNET_ID" != "None" ]; then
        aws ec2 delete-subnet --subnet-id $EXISTING_SUBNET_ID --region $REGION
        echo "Deleted existing Subnet with ID: $EXISTING_SUBNET_ID"
    fi
    # Delete existing VPC
    aws ec2 delete-vpc --vpc-id $EXISTING_VPC_ID --region $REGION
    echo "Deleted existing VPC with ID: $EXISTING_VPC_ID"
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
aws ec2 create-tags --resources $VPC_ID --tags Key=Name,Value=$ VPC_NAME --region $REGION       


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
aws ec2 create-tags --resources $SUBNET_ID --tags Key=Name,Value=$SUBNET_NAME --region $REGION
echo "VPC and Subnet creation completed successfully."              
# End of script

# AiOps-Projects
# description: This repository contains various projects related to Artificial Intelligence Operations (AIOps). AIOps is the application of artificial intelligence (AI) and machine learning (ML) techniques to automate and enhance IT operations. The projects in this repository cover a wide range of topics, including but not limited to:
# - Anomaly Detection: Projects that focus on identifying unusual patterns or behaviors in IT systems using AI and ML algorithms.
# - Predictive Analytics: Projects that use AI and ML to predict future events or trends in IT operations, such as predicting system failures or performance issues.
# - Chatbots: Projects that involve the development of AI-powered chatbots for IT support and operations.
# - Automation: Projects that leverage AI and ML to automate various IT operational tasks, such as incident management, root cause analysis, and remediation.
# - Monitoring and Observability: Projects that utilize AI and ML to enhance monitoring and observability of IT systems, including log analysis, performance monitoring, and capacity planning.
# - AIOps Platforms: Projects that involve the development of AIOps platforms or tools that integrate various AI and ML techniques to provide comprehensive AIOps solutions for IT operations teams.
# The repository aims to provide practical examples and implementations of AIOps concepts and techniques, as well as to foster collaboration and knowledge sharing among practitioners and enthusiasts in the field of AIOps. Each project includes documentation, code samples, and instructions for setup and usage, making it accessible for both beginners and experienced professionals in the AIOps domain.   
