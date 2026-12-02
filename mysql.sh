#!/bin/bash

USER=$(id -u)
LOGS_FOLDER="/var/log/shell-roboshop"
LOGS_FILE="$LOGS_FOLDER/$0.log"
SOURCE_DIR=$PWD

CHECK_ROOT() {
    if [ "$USER" != 0 ]; then
        echo "Please run the script using root user"
        exit 1
    fi 
}

VALIDATE() {
    if [ $1 != 0 ]; then
        echo "$2...FAILURE"
        exit 1
    else 
        echo "$2...SUCCESS"
    fi
}

CHECK_ROOT

dnf install mysql-server -y
VALIDATE $?  "Installing MySQL server"

systemctl enable mysqld
VALIDATE $? "Enabling Mysql server"

systemctl start mysqld  
VALIDATE $?  "Starting mysql server"

mysql_secure_installation --set-root-pass RoboShop@1
VALIDATE $? "Setup root password"