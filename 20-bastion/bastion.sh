#!/bin/bash

# 1. Log all output and errors to a file so you can debug via SSH if needed
exec > /var/log/bastion-userdata.log 2>&1

# 2. Install yum-utils, git, and Terraform
yum install -y yum-utils git
yum-config-manager --add-repo https://hashicorp.com
yum -y install terraform

# 3. Clone repository into ec2-user's home directory
mkdir -p /opt/databases
cd /opt/databases
if [ ! -d "multitier-dev-infra" ]; then
    git clone https://github.com/vikasarisela/multitier-dev-infra.git
else
    cd multitier-dev-infra && git pull
fi

# 4. Run Terraform for 40-databases
cd /opt/databases/multitier-dev-infra/40-databases
terraform init
terraform apply -auto-approve

# 5. Hand ownership of the repo and .terraform cache to ec2-user AFTER terraform runs
chown -R ec2-user:ec2-user /opt/databases/multitier-dev-infra