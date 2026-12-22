pipeline {
    agent any

    environment {
        APP_NAME  = 'shopcalc-22'
        APP_PORT  = '8022'
        REG_NO    = 'FA23-BSE-022'
        // Jenkins itself runs on Java 21; the app is built and tested on 17.
        JAVA_HOME = '/usr/lib/jvm/java-17-amazon-corretto.x86_64'
    }

    triggers {
        pollSCM('H/2 * * * *')
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '15'))
    }

    stages {
        stage('Build') {
            steps {
                sh 'mvn -B clean compile'
            }
        }

        stage('Test') {
            steps {
                sh 'mvn -B test'
            }
            post {
                always {
                    junit 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Package') {
            steps {
                sh 'mvn -B package -DskipTests'
                archiveArtifacts artifacts: 'target/shopcalc.jar', fingerprint: true
            }
        }

        stage('Docker image') {
            steps {
                sh 'docker build -t $APP_NAME:$BUILD_NUMBER .'
            }
        }

        stage('Approval') {
            steps {
                timeout(time: 15, unit: 'MINUTES') {
                    input message: "Deploy ${APP_NAME}:${BUILD_NUMBER} to port ${APP_PORT}?", ok: 'Deploy'
                }
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    docker rm -f $APP_NAME || true
                    docker run -d --name $APP_NAME \
                        --restart unless-stopped \
                        -e REG_NO=$REG_NO \
                        -p $APP_PORT:8080 \
                        $APP_NAME:$BUILD_NUMBER
                '''
            }
        }

        stage('Smoke test') {
            steps {
                sh '''
                    check() {
                        got=$(curl -fsS --retry 10 --retry-delay 2 --retry-all-errors \
                            "http://localhost:$APP_PORT/score?x=$1")
                        echo "score($1) = $got (expected $2)"
                        [ "$got" = "$2" ]
                    }
                    check 5 39
                    check 10 69
                '''
            }
        }
    }

    post {
        success {
            echo "SUCCESS: ${APP_NAME}:${BUILD_NUMBER} is live on port ${APP_PORT}."
        }
        failure {
            echo "FAILURE: build ${BUILD_NUMBER} failed. Check the first red stage."
        }
        always {
            // Only this project's images that no container is using.
            sh 'docker image prune -af --filter "label=app=$APP_NAME"'
        }
    }
}
