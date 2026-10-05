#!/bin/bash

# Assignment 7 - Maven Build Utility

PROJECT_DIR="$(cd "$(dirname "$0")/spring3hibernate" && pwd)"
WAR_FILE="$PROJECT_DIR/target/Spring3HibernateApp.war"

show_help() {
    echo "Usage: ./buildMaven.sh [option]"
    echo
    echo "Options:"
    echo "  -a                  Generate project artifact"
    echo "  -i                  Install artifact to local Maven repository"
    echo "  -s <tool>           Perform static code analysis"
    echo "                      Tools: checkstyle, findbugs, pmd"
    echo "  -t <plugin>         Perform unit test and code coverage analysis"
    echo "  -d                  Deploy artifact to Tomcat"
    echo "  -h                  Display this help"
    echo
    echo "Examples:"
    echo "  ./buildMaven.sh -a"
    echo "  ./buildMaven.sh -i"
    echo "  ./buildMaven.sh -s checkstyle"
    echo "  ./buildMaven.sh -s findbugs"
    echo "  ./buildMaven.sh -s pmd"
    echo "  ./buildMaven.sh -t cobertura"
    echo "  ./buildMaven.sh -d"
}

check_project() {
    if [ ! -f "$PROJECT_DIR/pom.xml" ]; then
        echo "ERROR: Maven project not found."
        echo "Expected project at: $PROJECT_DIR"
        exit 1
    fi
}

generate_artifact() {
    echo "=========================================="
    echo "Generating Maven artifact..."
    echo "=========================================="

    cd "$PROJECT_DIR" || exit 1

    mvn clean package

    if [ $? -eq 0 ]; then
        echo
        echo "SUCCESS: Artifact generated."
        echo "Artifact: $WAR_FILE"
    else
        echo
        echo "ERROR: Artifact generation failed."
        exit 1
    fi
}

install_artifact() {
    echo "=========================================="
    echo "Installing artifact to local repository..."
    echo "=========================================="

    cd "$PROJECT_DIR" || exit 1

    mvn install -Ddependency-check.skip=true

    if [ $? -eq 0 ]; then
        echo
        echo "SUCCESS: Artifact installed to local Maven repository."
    else
        echo
        echo "ERROR: Artifact installation failed."
        exit 1
    fi
}

static_analysis() {
    TOOL="$1"

    cd "$PROJECT_DIR" || exit 1

    case "$TOOL" in
        checkstyle)
            echo "=========================================="
            echo "Running Checkstyle analysis..."
            echo "=========================================="
            mvn checkstyle:checkstyle
            ;;

        findbugs)
            echo "=========================================="
            echo "Running FindBugs analysis..."
            echo "=========================================="
            mvn findbugs:findbugs
            ;;

        pmd)
            echo "=========================================="
            echo "Running PMD analysis..."
            echo "=========================================="
            mvn pmd:pmd
            ;;

        *)
            echo "ERROR: Unsupported static analysis tool: $TOOL"
            echo
            echo "Supported tools:"
            echo "  checkstyle"
            echo "  findbugs"
            echo "  pmd"
            exit 1
            ;;
    esac

    if [ $? -eq 0 ]; then
        echo
        echo "SUCCESS: $TOOL analysis completed."
    else
        echo
        echo "ERROR: $TOOL analysis failed."
        exit 1
    fi
}

unit_test() {
    PLUGIN="$1"

    cd "$PROJECT_DIR" || exit 1

    if [ -z "$PLUGIN" ]; then
        echo "ERROR: Unit test plugin name is required."
        echo "Example: ./buildMaven.sh -t cobertura"
        exit 1
    fi

    echo "=========================================="
    echo "Running unit tests and code coverage..."
    echo "Plugin: $PLUGIN"
    echo "=========================================="

    if [ "$PLUGIN" = "cobertura" ]; then
        mvn test cobertura:cobertura
    else
        mvn test "$PLUGIN"
    fi

    if [ $? -eq 0 ]; then
        echo
        echo "SUCCESS: Unit tests and analysis completed."
    else
        echo
        echo "ERROR: Unit test/analysis failed."
        exit 1
    fi
}

deploy_to_tomcat() {
    echo "=========================================="
    echo "Deploying artifact to Tomcat..."
    echo "=========================================="

    cd "$PROJECT_DIR" || exit 1

    if [ ! -f "$WAR_FILE" ]; then
        echo "WAR file not found. Generating artifact..."
        mvn clean package -Ddependency-check.skip=true

        if [ $? -ne 0 ]; then
            echo "ERROR: Could not generate WAR artifact."
            exit 1
        fi
    fi

    TOMCAT_WEBAPPS="/var/lib/tomcat9/webapps"

    if [ ! -d "$TOMCAT_WEBAPPS" ]; then
        echo "ERROR: Tomcat webapps directory not found."
        echo "Expected: $TOMCAT_WEBAPPS"
        exit 1
    fi

    echo "Tomcat webapps: $TOMCAT_WEBAPPS"
    echo "Deploying: $WAR_FILE"

    if [ -w "$TOMCAT_WEBAPPS" ]; then
        cp "$WAR_FILE" "$TOMCAT_WEBAPPS/"
    else
        sudo cp "$WAR_FILE" "$TOMCAT_WEBAPPS/"
    fi

    if [ $? -eq 0 ]; then
        echo
        echo "SUCCESS: Artifact deployed to Tomcat."
        echo "Deployment location: $TOMCAT_WEBAPPS/"
    else
        echo
        echo "ERROR: Deployment failed."
        exit 1
    fi
}

check_project

case "$1" in

    -a)
        generate_artifact
        ;;

    -i)
        install_artifact
        ;;

    -s)
        if [ -z "$2" ]; then
            echo "ERROR: Static analysis tool is required."
            echo "Use: checkstyle, findbugs, or pmd"
            exit 1
        fi
        static_analysis "$2"
        ;;

    -t)
        unit_test "$2"
        ;;

    -d)
        deploy_to_tomcat
        ;;

    -h|--help)
        show_help
        ;;

    *)
        echo "ERROR: Invalid option."
        echo
        show_help
        exit 1
        ;;

esac
