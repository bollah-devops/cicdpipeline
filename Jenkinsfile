pipeline {
  agent any

  environment {
    AWS_REGION = 'us-east-1'
    APP_NAME = 'cicd-pipeline-app'
  }

  options {
    timestamps()
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Terraform Apply') {
      steps {
        withCredentials([
          [$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'aws-jenkins-creds']
        ]) {
          dir('infrastructure/terraform') {
            sh 'terraform init -input=false'
            sh 'terraform apply -auto-approve -input=false -var-file="terraform.tfvars"'
            sh 'terraform output -raw ec2_public_ip > ../../.ec2_ip'
            sh 'terraform output -raw ecr_repository_url > ../../.ecr_repo'
          }
        }
      }
    }

    stage('Build and Push Docker Image') {
      steps {
        withCredentials([
          [$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'aws-jenkins-creds']
        ]) {
          script {
            def ecrRepo = readFile('.ecr_repo').trim()
            sh "aws ecr get-login-password --region ${AWS_REGION} | docker login --username AWS --password-stdin ${ecrRepo}"
            sh "docker build -t ${APP_NAME}:${BUILD_NUMBER} ."
            sh "docker tag ${APP_NAME}:${BUILD_NUMBER} ${ecrRepo}:${BUILD_NUMBER}"
            sh "docker tag ${APP_NAME}:${BUILD_NUMBER} ${ecrRepo}:latest"
            sh "docker push ${ecrRepo}:${BUILD_NUMBER}"
            sh "docker push ${ecrRepo}:latest"
          }
        }
      }
    }

    stage('Ansible Deploy') {
      steps {
        withCredentials([
          [$class: 'AmazonWebServicesCredentialsBinding', credentialsId: 'aws-jenkins-creds'],
          sshUserPrivateKey(credentialsId: 'ec2-ssh-private-key', keyFileVariable: 'SSH_KEY_FILE', usernameVariable: 'SSH_USER')
        ]) {
          script {
            def hostIp = readFile('.ec2_ip').trim()
            def ecrRepo = readFile('.ecr_repo').trim()

            sh "timeout 300 bash -c 'until nc -z ${hostIp} 22; do sleep 5; done'"

            writeFile file: 'ansible/inventory.ini', text: "[app]\n${hostIp} ansible_user=ec2-user ansible_ssh_private_key_file=${SSH_KEY_FILE}\n"

            sh "ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i ansible/inventory.ini ansible/deploy.yml --extra-vars 'ecr_repo=${ecrRepo} image_tag=${BUILD_NUMBER} aws_region=${AWS_REGION}'"
          }
        }
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: '.ec2_ip,.ecr_repo,ansible/inventory.ini', allowEmptyArchive: true
    }
  }
}
