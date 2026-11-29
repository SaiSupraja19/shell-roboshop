#!/bin/bash

USER_ID=$(id -u)
LOGS_FOLDER=/var/log/roboshop
LOGS_FILE=$LOGS_FOLDER/$0.log

mkdir -p /var/log/roboshop

CHECK_ROOT() {
    if [ "$USER_ID" -ne 0 ]; then
        echo "Run the script with root user"
        exit 1
    fi
}

VALIDATE() {
    if [ "$1" -ne 0 ]; then
        echo "$2...FAILURE"
        exit 1
    else 
        echo "$2...SUCCESS"
    fi
}

CHECK_ROOT

# dnf module disable redis -y
# dnf module enable redis:7 -y
# VALIDATE $? "Enabling Redis 7 version"

dnf install redis -y 
VALIDATE $? "Installing Redis"

sed -i -e '/s/127.0.0.1/0.0.0.0/g' -e '/protected-mode/ c protected-mode no' /etc/redis/redis.conf
VALIDATE $? "Updating config file"

systemctl enable redis 
VALIDATE $? "Enabling Redis"

systemctl start redis 
VALIDATE $? "Starting Redis"