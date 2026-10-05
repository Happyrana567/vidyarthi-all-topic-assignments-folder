def call(Map config = [:]) {

    stage('Clone') {
        deleteDir()

        git branch: 'Happyrana567',
            credentialsId: 'github-jenkins-rsa',
            url: 'git@github.com:OT-MyGurukulam/Jenkins_35.git'   
       
        echo "Repository cloned successfully"
        echo "Environment: ${config.ENVIRONMENT}"
        echo "Code Base Path: ${config.CODE_BASE_PATH}"
    }

    if (config.KEEP_APPROVAL_STAGE.toString().toBoolean()) {
        stage('User Approval') {
            input message: "Deploy Ansible configuration to ${config.ENVIRONMENT}?",
                  ok: 'Approve'
        }
    }

    stage('Playbook Execution') {
    sh """
        export LANG=C.UTF-8
        export LC_ALL=C.UTF-8
        ansible-playbook assignment6/${config.CODE_BASE_PATH}/${config.PLAYBOOK_NAME} \
        -e "target_environment=${config.ENVIRONMENT}"
    """
    }

    stage('Notification') {
        echo "${config.ACTION_MESSAGE}"

        slackSend(
            channel: config.SLACK_CHANNEL_NAME,
            message: "${config.ACTION_MESSAGE} | Environment: ${config.ENVIRONMENT} | Build: ${env.JOB_NAME} #${env.BUILD_NUMBER}"
        )
    }
}
