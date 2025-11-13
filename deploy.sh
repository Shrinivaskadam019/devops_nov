#!/bin/bash

# ---------- Configuration ----------
REGION="ap-south-1"                   # Mumbai region
AMI_ID="ami-055e3d4f0bbebdd2b"        # Amazon Linux 2 AMI
INSTANCE_TYPE="t2.micro"
KEY_NAME="techeazy-key"               # must match your .pem key name (without extension)
SEC_GROUP="techeazy-sg"

# ---------- Create Security Group ----------
echo "✅ Creating Security Group (ignore error if exists)"
aws ec2 create-security-group \
  --group-name $SEC_GROUP \
  --description "DevOps security group" \
  --region $REGION 2>/dev/null || true

aws ec2 authorize-security-group-ingress \
  --group-name $SEC_GROUP \
  --protocol tcp --port 22 --cidr 0.0.0.0/0 --region $REGION 2>/dev/null || true

aws ec2 authorize-security-group-ingress \
  --group-name $SEC_GROUP \
  --protocol tcp --port 80 --cidr 0.0.0.0/0 --region $REGION 2>/dev/null || true

# ---------- Launch EC2 ----------
echo "🚀 Launching EC2..."
INSTANCE_ID=$(aws ec2 run-instances \
  --image-id $AMI_ID \
  --instance-type $INSTANCE_TYPE \
  --security-groups $SEC_GROUP \
  --key-name $KEY_NAME \
  --region $REGION \
  --query "Instances[0].InstanceId" \
  --output text)

echo "📌 Instance ID: $INSTANCE_ID"
echo "⏳ Waiting 90 seconds for instance to start..."
sleep 90

PUBLIC_IP=$(aws ec2 describe-instances \
  --instance-id $INSTANCE_ID \
  --region $REGION \
  --query "Reservations[0].Instances[0].PublicIpAddress" \
  --output text)

echo "🌍 EC2 Public IP = $PUBLIC_IP"

# ---------- Deploy Application ----------
echo "⚙ Installing Java + Maven + App on EC2"
ssh -o StrictHostKeyChecking=no -i "$KEY_NAME.pem" ec2-user@$PUBLIC_IP << 'EOF'
sudo yum update -y
sudo amazon-linux-extras install java-openjdk11 -y
sudo yum install git maven -y
git clone https://github.com/Trainings-TechEazy/test-repo-for-devops.git
cd test-repo-for-devops
mvn clean package -DskipTests
sudo nohup java -jar target/*.jar --server.port=80 > app.log 2>&1 &
EOF

echo "✅ Deployment Done!"
echo "🌐 Open in browser → http://$PUBLIC_IP/hello"
