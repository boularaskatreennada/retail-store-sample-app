```groovy
pipeline {
    agent any

    environment {
        AWS_DEFAULT_REGION = 'us-east-1'
        AWS_ACCOUNT_ID = '006407167039'
        ECR_REGISTRY = '006407167039.dkr.ecr.us-east-1.amazonaws.com'

        DOCKER = 'C:\\Users\\HP\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe'
        TRIVY = 'C:\\Users\\HP\\AppData\\Local\\Microsoft\\WinGet\\Packages\\AquaSecurity.Trivy_Microsoft.Winget.Source_8wekyb3d8bbwe\\trivy.exe'
    }

    options {
        timestamps()
        skipDefaultCheckout(true)
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
                bat 'git rev-parse --short HEAD'
            }
        }

        stage('Verify Tools') {
            steps {
                bat '''
                    "%DOCKER%" version
                    "%TRIVY%" --version
                    aws --version
                '''
            }
        }

        stage('AWS Authentication') {
            steps {
                withCredentials([
                    string(credentialsId: 'aws-access-key', variable: 'AWS_ACCESS_KEY_ID'),
                    string(credentialsId: 'aws-secret-key', variable: 'AWS_SECRET_ACCESS_KEY'),
                    string(credentialsId: 'aws-session-token', variable: 'AWS_SESSION_TOKEN')
                ]) {
                    bat 'aws sts get-caller-identity'
                    bat 'aws ecr get-login-password --region %AWS_DEFAULT_REGION% | "%DOCKER%" login --username AWS --password-stdin %ECR_REGISTRY%'
                }
            }
        }

        stage('Build Docker Images') {
            steps {
                script {
                    def services = ['ui', 'cart', 'catalog', 'orders', 'checkout']

                    for (service in services) {
                        bat """
                            "%DOCKER%" build --load -t retail-${service}:latest -f src/${service}/Dockerfile src/${service}
                        """
                    }
                }
            }
        }

        stage('Security Scan') {
            steps {
                script {
                    def services = ['ui', 'cart', 'catalog', 'orders', 'checkout']

                    for (service in services) {
                        bat """
                            "%TRIVY%" image --severity HIGH,CRITICAL retail-${service}:latest
                        """
                    }
                }
            }
        }
    }

    post {
        success {
            echo 'ShopOps: Docker builds and security scans completed successfully.'
        }
        failure {
            echo 'ShopOps pipeline failed. Check the stage logs.'
        }
    }
}
```