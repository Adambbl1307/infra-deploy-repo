pipeline {
  agent none
  options { disableConcurrentBuilds() }
  stages {
    stage('Construire et publier les deux images') {
      parallel {
        stage('Frontend') {
          steps {
            script {
              def runFront = build job: 'frontend-repo', wait: true, propagate: true
              env.FRONT_TAG = "b${runFront.number}"
            }
          }
        }
        stage('Backend') {
          steps {
            script {
              def runBack = build job: 'backend-repo', wait: true, propagate: true
              env.BACK_TAG = "b${runBack.number}"
            }
          }
        }
      }
    }
    stage('Déploiement et test HTTP') {
      agent { label 'deploy' }
      steps {
        echo "frontend:${env.FRONT_TAG} backend:${env.BACK_TAG}"
        withCredentials([
          usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'HUB_USER', passwordVariable: 'HUB_TOKEN'),
          string(credentialsId: 'postgres-password', variable: 'DB_PASSWORD')
        ]) {
          sh '''
            set +x
            set -eu
            export DOCKER_CONFIG=$(mktemp -d)
            trap 'rm -rf "$DOCKER_CONFIG"' EXIT
            printf '%s' "$HUB_TOKEN" | docker login -u "$HUB_USER" --password-stdin
            docker compose config -q
            docker compose pull
            docker compose up -d --wait --wait-timeout 100
            sh test.sh
            docker compose ps
          '''
        }
      }
    }
  }
}
