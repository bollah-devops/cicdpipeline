# CI/CD Project (Jenkins + Terraform + Ansible + Docker + AWS)

## Flow

1. You push code to GitHub.
2. Jenkins triggers pipeline from `Jenkinsfile`.
3. Terraform provisions AWS infrastructure.
4. Docker image is built and pushed to ECR.
5. Ansible deploys container to EC2.

## Files

- `app/` - Python Flask app
- `Dockerfile` - container image build
- `infrastructure/terraform/` - AWS infrastructure as code
- `ansible/deploy.yml` - deployment playbook
- `Jenkinsfile` - complete CI/CD pipeline

## Jenkins credentials required

- `aws-jenkins-creds`
- `ec2-ssh-private-key` (user: `ec2-user`, private key for `cicdkey`)

## Terraform variables

Configured in `infrastructure/terraform/terraform.tfvars`:

- `aws_region = "us-east-1"`
- `key_pair_name = "cicdkey"`
- `expected_account_id = "759371407233"`

## Endpoint after deploy

- `http://<EC2_PUBLIC_IP>/`
