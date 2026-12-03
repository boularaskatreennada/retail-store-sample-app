
"""pipeline {
    agent any

    environment {
        AWS_REGION = 'us-east-1'
        AWS_ACCOUNT_ID = '006407167039'
        ECR_REGISTRY = '006407167039.dkr.ecr.us-east-1.amazonaws.com'
        EKS_CLUSTER = 'eks-shopops'

        DOCKER = 'C:\\Users\\HP\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe'

        KUBECTL = 'C:\\Users\\HP\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\kubectl.exe'

        TRIVY = 'C:\\Users\\HP\\AppData\\Local\\Microsoft\\WinGet\\Packages\\AquaSecurity.Trivy_Microsoft.Winget.Source_8wekyb3d8bbwe\\trivy.exe'
    }

    options {
        timestamps()
        skipDefaultCheckout(true)
        timeout(time: 60, unit: 'MINUTES')
    }

    stages {

        // 1. CHECKOUT
        stage('Checkout') {
            steps {
                checkout scm
                bat 'git rev-parse --short HEAD'
            }
        }

        // 2. VERIFY TOOLS
        stage('Verify Tools') {
            steps {
                bat '''
                    "%DOCKER%" version
                    "%KUBECTL%" version --client
                    "%TRIVY%" --version
                    aws --version
                '''
            }
        }

        // 3. AWS AUTHENTICATION
        stage('AWS Authentication') {
            steps {
                withCredentials([
                    string(credentialsId: 'aws-access-key',
                           variable: 'AWS_ACCESS_KEY_ID'),

                    string(credentialsId: 'aws-secret-key',
                           variable: 'AWS_SECRET_ACCESS_KEY'),

                    string(credentialsId: 'aws-session-token',
                           variable: 'AWS_SESSION_TOKEN')
                ]) {
                    bat '''
                        aws sts get-caller-identity --region %AWS_REGION%
                    '''
                }
            }
        }

        // 4. BUILD DOCKER IMAGES
        stage('Build Docker Images') {
            steps {
                script {
                    def services = [
                        'ui',
                        'cart',
                        'catalog',
                        'orders',
                        'checkout'
                    ]

                    for (service in services) {
                        bat """
                            "%DOCKER%" build ^
                            -t %ECR_REGISTRY%/retail-${service}:%BUILD_NUMBER% ^
                            -f src/${service}/Dockerfile ^
                            src/${service}
                        """
                    }
                }
            }
        }

        // 5. TRIVY SECURITY SCAN
        stage('Trivy Security Scan') {
            steps {
                script {
                    def services = [
                        'ui',
                        'cart',
                        'catalog',
                        'orders',
                        'checkout'
                    ]

                    for (service in services) {
                        bat """
                            "%TRIVY%" image ^
                            --severity HIGH,CRITICAL ^
                            --exit-code 0 ^
                            %ECR_REGISTRY%/retail-${service}:%BUILD_NUMBER%
                        """
                    }
                }
            }
        }

        // 6. PUSH IMAGES TO AMAZON ECR
        stage('Push to Amazon ECR') {
            steps {
                withCredentials([
                    string(credentialsId: 'aws-access-key',
                           variable: 'AWS_ACCESS_KEY_ID'),

                    string(credentialsId: 'aws-secret-key',
                           variable: 'AWS_SECRET_ACCESS_KEY'),

                    string(credentialsId: 'aws-session-token',
                           variable: 'AWS_SESSION_TOKEN')
                ]) {
                    script {
                        bat '''
                            aws ecr get-login-password --region %AWS_REGION% | "%DOCKER%" login --username AWS --password-stdin %ECR_REGISTRY%
                        '''

                        def services = [
                            'ui',
                            'cart',
                            'catalog',
                            'orders',
                            'checkout'
                        ]

                        for (service in services) {
                            bat """
                                "%DOCKER%" push %ECR_REGISTRY%/retail-${service}:%BUILD_NUMBER%
                            """
                        }
                    }
                }
            }
        }

        // 7. CONNECT TO EKS
        stage('Connect to Amazon EKS') {
            steps {
                withCredentials([
                    string(credentialsId: 'aws-access-key',
                           variable: 'AWS_ACCESS_KEY_ID'),

                    string(credentialsId: 'aws-secret-key',
                           variable: 'AWS_SECRET_ACCESS_KEY'),

                    string(credentialsId: 'aws-session-token',
                           variable: 'AWS_SESSION_TOKEN')
                ]) {
                    bat '''
                        aws eks update-kubeconfig ^
                        --name %EKS_CLUSTER% ^
                        --region %AWS_REGION%

                        "%KUBECTL%" get nodes
                    '''
                }
            }
        }

        // 8. DEPLOY TO EKS
        stage('Deploy to Amazon EKS') {
            steps {
                script {
                    def deployments = [
                        [name: 'ui',       container: 'ui',       namespace: 'ui',       repo: 'retail-ui'],
                        [name: 'carts',    container: 'carts',    namespace: 'carts',    repo: 'retail-cart'],
                        [name: 'catalog',  container: 'catalog',  namespace: 'catalog',  repo: 'retail-catalog'],
                        [name: 'orders',   container: 'orders',   namespace: 'orders',   repo: 'retail-orders'],
                        [name: 'checkout', container: 'checkout', namespace: 'checkout', repo: 'retail-checkout']
                    ]

                    for (app in deployments) {
                        def image = "${env.ECR_REGISTRY}/${app.repo}:${env.BUILD_NUMBER}"

                        bat """
                            "%KUBECTL%" set image deployment/${app.name} ${app.container}=${image} -n ${app.namespace}

                            "%KUBECTL%" rollout status deployment/${app.name} -n ${app.namespace} --timeout=180s
                        """
                    }
                }
            }
        }

        // 9. VERIFY DEPLOYMENTS
        stage('Verify Deployments') {
            steps {
                bat '''
                    "%KUBECTL%" get deployments -A
                    "%KUBECTL%" get pods -A
                '''
            }
        }
    }

    post {
        success {
            echo 'ShopOps CI/CD: Build, Trivy, ECR Push and EKS Deployment completed!'
        }

        failure {
            echo 'ShopOps CI/CD failed. Check the stage logs.'
        }

        always {
            echo 'ShopOps pipeline execution finished.'
        }
    }
}
"""
pipeline {
    agent any

    environment {
        AWS_REGION = 'us-east-1'
        AWS_ACCOUNT_ID = '006407167039'
        ECR_REGISTRY = '006407167039.dkr.ecr.us-east-1.amazonaws.com'
        EKS_CLUSTER = 'eks-shopops'
        REUSE_TAG = '11'

        DOCKER = 'C:\\Users\\HP\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\docker.exe'
        KUBECTL = 'C:\\Users\\HP\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin\\kubectl.exe'
        TRIVY = 'C:\\Users\\HP\\AppData\\Local\\Microsoft\\WinGet\\Packages\\AquaSecurity.Trivy_Microsoft.Winget.Source_8wekyb3d8bbwe\\trivy.exe'
    }

    options {
        timestamps()
        skipDefaultCheckout(true)
        timeout(time: 60, unit: 'MINUTES')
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
                    "%KUBECTL%" version --client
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
                    bat 'aws sts get-caller-identity --region %AWS_REGION%'
                }
            }
        }

        stage('Build Remaining Docker Images') {
            steps {
                script {
                    def services = ['catalog', 'orders', 'checkout']

                    for (service in services) {
                        bat """
                            "%DOCKER%" build ^
                            -t %ECR_REGISTRY%/retail-${service}:%BUILD_NUMBER% ^
                            -f src/${service}/Dockerfile ^
                            src/${service}
                        """
                    }
                }
            }
        }

        stage('Trivy Security Scan') {
            steps {
                script {
                    def imageTags = [
                        ui: '11',
                        cart: '11',
                        catalog: env.BUILD_NUMBER,
                        orders: env.BUILD_NUMBER,
                        checkout: env.BUILD_NUMBER
                    ]

                    for (service in imageTags.keySet()) {
                        bat """
                            "%TRIVY%" image ^
                            --severity HIGH,CRITICAL ^
                            --exit-code 0 ^
                            %ECR_REGISTRY%/retail-${service}:${imageTags[service]}
                        """
                    }
                }
            }
        }

        stage('Push to Amazon ECR') {
            steps {
                withCredentials([
                    string(credentialsId: 'aws-access-key', variable: 'AWS_ACCESS_KEY_ID'),
                    string(credentialsId: 'aws-secret-key', variable: 'AWS_SECRET_ACCESS_KEY'),
                    string(credentialsId: 'aws-session-token', variable: 'AWS_SESSION_TOKEN')
                ]) {
                    script {
                        bat '''
                            aws ecr get-login-password --region %AWS_REGION% | "%DOCKER%" login --username AWS --password-stdin %ECR_REGISTRY%
                        '''

                        def imageTags = [
                            ui: '11',
                            cart: '11',
                            catalog: env.BUILD_NUMBER,
                            orders: env.BUILD_NUMBER,
                            checkout: env.BUILD_NUMBER
                        ]

                        for (service in imageTags.keySet()) {
                            bat """
                                "%DOCKER%" push %ECR_REGISTRY%/retail-${service}:${imageTags[service]}
                            """
                        }
                    }
                }
            }
        }

        stage('Connect to Amazon EKS') {
            steps {
                withCredentials([
                    string(credentialsId: 'aws-access-key', variable: 'AWS_ACCESS_KEY_ID'),
                    string(credentialsId: 'aws-secret-key', variable: 'AWS_SECRET_ACCESS_KEY'),
                    string(credentialsId: 'aws-session-token', variable: 'AWS_SESSION_TOKEN')
                ]) {
                    bat '''
                        aws eks update-kubeconfig ^
                        --name %EKS_CLUSTER% ^
                        --region %AWS_REGION%

                        "%KUBECTL%" get nodes
                    '''
                }
            }
        }

        stage('Deploy to Amazon EKS') {
            steps {
                script {
                    def deployments = [
                        [name: 'ui', container: 'ui', namespace: 'ui', repo: 'retail-ui', tag: '11'],
                        [name: 'carts', container: 'carts', namespace: 'carts', repo: 'retail-cart', tag: '11'],
                        [name: 'catalog', container: 'catalog', namespace: 'catalog', repo: 'retail-catalog', tag: env.BUILD_NUMBER],
                        [name: 'orders', container: 'orders', namespace: 'orders', repo: 'retail-orders', tag: env.BUILD_NUMBER],
                        [name: 'checkout', container: 'checkout', namespace: 'checkout', repo: 'retail-checkout', tag: env.BUILD_NUMBER]
                    ]

                    for (app in deployments) {
                        def image = "${env.ECR_REGISTRY}/${app.repo}:${app.tag}"

                        bat """
                            "%KUBECTL%" set image deployment/${app.name} ${app.container}=${image} -n ${app.namespace}

                            "%KUBECTL%" rollout status deployment/${app.name} -n ${app.namespace} --timeout=180s
                        """
                    }
                }
            }
        }

        stage('Verify Deployments') {
            steps {
                bat '''
                    "%KUBECTL%" get deployments -A
                    "%KUBECTL%" get pods -A
                '''
            }
        }
    }

    post {
        success {
            echo 'ShopOps CI/CD: Build, Trivy, ECR Push and EKS Deployment completed!'
        }

        failure {
            echo 'ShopOps CI/CD failed. Check the stage logs.'
        }

        always {
            echo 'ShopOps pipeline execution finished.'
        }
    }
}