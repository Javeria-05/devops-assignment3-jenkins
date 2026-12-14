pipeline {
    agent { label 'fa23-bse-063-linux' }

    triggers {
        pollSCM('* * * * *')
    }

    options {
        skipDefaultCheckout(true)
        buildDiscarder(logRotator(numToKeepStr: '30'))
    }

    environment {
        RECEIVER_URL = 'http://host.docker.internal:5001/report'
    }

    stages {
        stage('Checkout') {
            steps {
                script {
                    def scmVars = checkout scm
                    env.GIT_COMMIT = scmVars.GIT_COMMIT
                    env.GIT_BRANCH = scmVars.GIT_BRANCH
                }
                sh 'git log -1 --oneline'
            }
        }

        stage('Environment Check') {
            steps {
                echo "Job name     : ${env.JOB_NAME}"
                echo "Build number : ${env.BUILD_NUMBER}"
                echo "Agent name   : ${env.NODE_NAME}"
                echo "Workspace    : ${env.WORKSPACE}"
                echo "Commit       : ${env.GIT_COMMIT}"
                sh 'hostname && python3 --version'
            }
        }

        stage('Install Dependencies') {
            steps {
                sh '''
                    python3 -m venv venv
                    venv/bin/pip install --quiet --upgrade pip
                    venv/bin/pip install --quiet -r requirements.txt
                    venv/bin/pip list
                '''
            }
        }

        stage('Test') {
            steps {
                catchError(buildResult: 'FAILURE', stageResult: 'FAILURE') {
                    sh 'venv/bin/python -m pytest -v --junitxml=report.xml'
                }
            }
        }

        stage('Generate Report') {
            steps {
                sh 'venv/bin/python scripts/generate_report.py'
            }
        }

        stage('Archive Artifacts') {
            steps {
                junit allowEmptyResults: true, testResults: 'report.xml'
                archiveArtifacts artifacts: 'report.json, report.xml, summary.txt',
                                 allowEmptyArchive: true, fingerprint: true
            }
        }

        stage('Send Report') {
            steps {
                sh 'venv/bin/python scripts/send_report.py'
            }
        }
    }

    post {
        success { echo 'Build PASSED: all tests passed and the report was sent.' }
        failure { echo 'Build FAILED: see the test report in the archived artifacts.' }
    }
}
