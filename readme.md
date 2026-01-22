# Ansible on AWS EC2 with Terraform

## Watch Me
[![Watch the project walkthrough](https://img.shields.io/badge/🎥-Watch%20Demo-blue)](https://www.loom.com/share/ca8606f92dd84438b69e3f747be3b286)

Automated provisioning of EC2 instances for Ansible configuration management using Terraform and deployment of Apache web server using Ansible.

## Understanding the Builder/Decorator Pattern

Think of this project like building and decorating a house:
- **Terraform = The Builder**: Creates the foundation (EC2 instances, security groups, networking)
- **Ansible = The Decorator**: Adds the finishing touches (installs software, configures services)

Terraform builds the infrastructure, then Ansible configures what runs on it.

## Architecture

- **1 Master Instance**: Ansible control node
- **2 Node Instances**: Target hosts for configuration
- **Security Group**: SSH (port 22) and HTTP (port 80) access
- **EBS Encryption**: All volumes encrypted at rest

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform installed
- AWS key pair created

## Quick Start

### Step 1: Build Infrastructure (Terraform)

1. **Initialize Terraform**:
   ```bash
   terraform init
   ```

2. **Set your key pair and restrict SSH access**:
   Edit `variables.tf` and change `allowed_ssh_cidr` to your IP range.

3. **Deploy infrastructure**:
   ```bash
   terraform plan
   terraform apply -var="key_name=your-actual-key-name"
   ```

4. **Get the instance IPs**:
   ```bash
   terraform output
   ```
   Copy the master_ip and node_ips for the next step.

### Step 2: Configure Software (Ansible)

5. **SSH into master instance**:
   ```bash
   ssh -i "ansible.pem" ubuntu@<master_ip>
   ```

6. **Install Ansible on master**:
   ```bash
   sudo apt-get update
   sudo apt-get install software-properties-common
   sudo apt-add-repository ppa:ansible/ansible
   sudo apt-get update
   sudo apt-get install ansible
   ```

7. **Install Python on node instances** (SSH to each node):
   ```bash
   sudo apt-get update
   sudo apt-get install python3
   ```

8. **Set up SSH keys on master**:
   ```bash
   cd ~/.ssh
   ssh-keygen
   cat id_rsa.pub
   ```

9. **Copy public key to each node**:
   ```bash
   ssh ubuntu@<node_ip>
   sudo nano ~/.ssh/authorized_keys
   # Paste the public key from step 8
   exit
   ```

10. **Create Ansible inventory on master**:
    ```bash
    sudo nano /etc/ansible/hosts
    ```
    Add:
    ```ini
    [Workers]
    worker1 ansible_ssh_host=<node_ip_1>
    worker2 ansible_ssh_host=<node_ip_2>
    ```

11. **Test connectivity**:
    ```bash
    ansible -m ping all
    ansible -m ping Workers
    ```

12. **Create and run playbook**:
    ```bash
    nano webserver.yml
    # Create your playbook
    ansible-playbook webserver.yml --syntax-check
    ansible-playbook webserver.yml
    ```

13. **Test Apache installation**:
    Visit `http://<node_ip>` in your browser to see Apache running.

## Project Files

**Terraform (Infrastructure)**:
- `main.tf` - Main infrastructure resources
- `variables.tf` - Input variables
- `outputs.tf` - Output values (instance IPs)

**Ansible (Configuration)**:
- `webserver.yml` - Ansible playbook for Apache installation
- `inventory` - Host file (you create this with the IPs)

## Security Features

- EBS volume encryption
- Configurable SSH access restrictions
- Security group with minimal required ports
- Detailed monitoring enabled

## Cleanup

To destroy all resources:
```bash
terraform destroy
```