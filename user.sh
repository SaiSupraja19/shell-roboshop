#!/bin/bash

USER_ID=$(id -u)
LOGS_FOLDER=/var/log/roboshop
LOGS_FILE=$LOGS_FOLDER/$0.log
SOURCE_DIR=$PWD

CHECK_ROOT() {
    if [ $USER_ID -ne 0 ]; then
        echo "Please execute the sccript using root user"
        exit 1
    fi
}

VALIDATE() {
    if [ $1 -ne 0 ]; then
        echo "$2...FAILURE"
        exit 1
    else
        echo "$2...SUCCESS"
    fi
}

CHECK_ROOT
mkdir -p /var/log/roboshop

dnf install nodejs -y &>>$LOGS_FILE
VALIDATE $? "Installing Nodejs"

id roboshop &>>$LOGS_FILE
    if [ $? -ne 0 ]; then
        useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>$LOGS_FILE
    else    
        echo "User already exists...SKIPPNG"
    fi

mkdir -p /app &>>$LOGS_FILE
VALIDATE $? "Creating app directory"

curl -L -o /tmp/user.zip https://roboshop-artifacts.s3.amazonaws.com/user-v3.zip &>>$LOGS_FILE
VALIDATE $? "Downloading the file"

cd /app 
rm -rf /app/*
unzip /tmp/user.zip &>>$LOGS_FILE
VALIDATE $? "Unzipping the file to original drectory"

npm install &>>$LOGS_FILE
VALIDATE $? "Downloading the dependency pakages"

cp $SOURCE_DIR/user.service /etc/systemd/system/user.service &>>$LOGS_FILE
VALIDATE $? "Copying config file"

systemctl daemon-reload &>>$LOGS_FILE
VALIDATE $? "Reloading the system"

systemctl enable user &>>$LOGS_FILE
systemctl start user &>>$LOGS_FILE
VALIDATE $? "Enabling and starting the service"

