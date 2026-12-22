
pipeline {
    agent any

    triggers {
        pollSCM('H/5 * * * *')
    }

    options {
        timestamps()
        timeout(time: 30, unit: 'MINUTES')
    }

    environment {
        REG_NO = '035'
        APP_NAME = 'shopcalc-35'
        APP_PORT = '8035'
        CONTAINER_PORT = '8080'
    }

    stages {

        stage('Build') {
            steps {
                echo 'Building ShopCalc application'
                sh 'mvn -B compile'
            }
        }

        stage('Test') {
            steps {
                echo 'Running JUnit tests'
                sh 'mvn -B test'
            }
            post {
                always {
                    junit '**/target/surefire-reports/*.xml'
                }
            }
        }

        stage('Package') {
            steps {
                echo 'Packaging application JAR'
                sh 'mvn -B package -DskipTests'
                archiveArtifacts artifacts: 'target/*.jar',
                                 fingerprint: true
            }
        }

        stage('Docker Build') {
            steps {
                echo 'Building Docker image'
                sh 'docker build -t shopcalc-35:${BUILD_NUMBER} .'
            }
        }

        stage('Manual Approval') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    input message: 'Approve deployment of ShopCalc?',
                          ok: 'Deploy'
                }
            }
        }

        stage('Deploy') {
            steps {
                echo 'Deploying ShopCalc container'

                sh '''
                    docker rm -f shopcalc-35 || true

                    docker run -d \
                      --name shopcalc-35 \
                      --restart unless-stopped \
                      -p 8035:8080 \
                      -e REG_NO=035 \
                      shopcalc-35:${BUILD_NUMBER}
                '''
            }
        }

        stage('Smoke Test') {
            steps {
                echo 'Testing ShopCalc HTTP endpoints'

                sh '''
                    sleep 5

                    BODY1=$(curl -sS "http://localhost:8035/score?x=5")
                    STATUS1=$(curl -sS -o /dev/null -w "%{http_code}" "http://localhost:8035/score?x=5")

                    echo "First test: HTTP $STATUS1, result $BODY1"

                    test "$STATUS1" = "200"
                    test "$BODY1" = "59"

                    BODY2=$(curl -sS "http://localhost:8035/score?x=-2")
                    STATUS2=$(curl -sS -o /dev/null -w "%{http_code}" "http://localhost:8035/score?x=-2")

                    echo "Second test: HTTP $STATUS2, result $BODY2"

                    test "$STATUS2" = "200"
                    test "$BODY2" = "-11"

                    echo "Both smoke tests passed!"
                '''
            }
        }
    }

    post {
        success {
            echo 'ShopCalc deployment successful!'
        }

        failure {
            echo 'ShopCalc pipeline failed. Check the console output.'
        }

        always {
            sh 'docker image prune -f'
        }
    }
}
