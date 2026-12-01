def call(Map config = [:]) {
    String service = config.service
    if (!service) {
        error 'service is required'
    }

    String deploymentFile = config.deploymentFile ?: "k8s/${service}-deployment.yaml"
    String ecrRepository = config.ecrRepository ?: 'cloud-devops-app'
    String awsRegion = config.awsRegion ?: 'us-east-1'
    String awsCredentialsId = config.awsCredentialsId ?: 'aws-credentials'
    String githubCredentialsId = config.githubCredentialsId ?: 'github-token'
    String manifestRepository = config.manifestRepository ?: 'ahmedishanab2-hue/CloudDevOpsProject'
    String manifestBranch = config.manifestBranch ?: 'main'

    node {
        String tag = "${env.BUILD_NUMBER}"
        String localImage = "${service}:${tag}"
        String remoteImage = ''

        stage('Build Image') {
            checkout scm
            sh "docker build -t ${localImage} ./${service}"
        }

        stage('Scan Image') {
            sh "trivy image --no-progress --exit-code 1 --severity HIGH,CRITICAL ${localImage}"
        }

        stage('Push Image') {
            withCredentials([
                usernamePassword(
                    credentialsId: awsCredentialsId,
                    usernameVariable: 'AWS_ACCESS_KEY_ID',
                    passwordVariable: 'AWS_SECRET_ACCESS_KEY'
                )
            ]) {
                String repositoryUri = sh(
                    script: "aws ecr describe-repositories --repository-names ${ecrRepository} --region ${awsRegion} --query 'repositories[0].repositoryUri' --output text",
                    returnStdout: true
                ).trim()
                String registryHost = repositoryUri.tokenize('/')[0]
                remoteImage = "${repositoryUri}:${service}-${tag}"

                sh """
                    set +x
                    export AWS_DEFAULT_REGION=${awsRegion}
                    aws ecr get-login-password --region ${awsRegion} | docker login --username AWS --password-stdin ${registryHost}
                    docker tag ${localImage} ${remoteImage}
                    docker push ${remoteImage}
                """
            }
        }

        stage('Delete Image Locally') {
            sh "docker image rm -f ${localImage} ${remoteImage} || true"
        }

        stage('Update Manifests') {
            sh """
                sed -i 's|image: .*|image: ${remoteImage}|' ${deploymentFile}
                git config user.name 'Jenkins'
                git config user.email 'jenkins@example.com'
                git add ${deploymentFile}
                git diff --cached --quiet || git commit -m 'Update ${service} image to ${tag}'
            """
        }

        stage('Push Manifests') {
            withCredentials([
                string(credentialsId: githubCredentialsId, variable: 'GITHUB_TOKEN')
            ]) {
                sh """
                    set +x
                    git remote set-url origin "https://github.com/${manifestRepository}.git"
                    git -c http.extraHeader="AUTHORIZATION: bearer \${GITHUB_TOKEN}" push origin HEAD:${manifestBranch}
                """
            }
        }
    }
}
