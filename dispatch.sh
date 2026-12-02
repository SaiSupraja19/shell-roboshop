#!/bin/bash

USER=$(id -u)
LOGS_FOLDER="/var/log/shell-roboshop"
LOGS_FILE="$LOGS_FOLDER/$0.log"
SCRIPT_DIR=$PWD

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

dnf install golang -y &>>$LOGS_FILE
VALIDATE $? "Installing golang"

id roboshop &>>$LOGS_FILE
if [ $? -ne 0 ]; then
    useradd --system --home /app --shell /sbin/nologin --comment "roboshop system user" roboshop &>>$LOGS_FILE
    VALIDATE $? "Creating system user"
else
    echo "Roboshop user already exists"
fi

mkdir -p /app &>>$LOGS_FILE
VALIDATE $? "Creating app directory" 

curl -L -o /tmp/dispatch.zip https://roboshop-artifacts.s3.amazonaws.com/dispatch-v3.zip &>>$LOGS_FILE
VALIDATE $? "Downloading the file"


cd /app 
rm -rf /app/* &>>$LOGS_FILE
unzip /tmp/dispatch.zip &>>$LOGS_FILE
VALIDATE $? "Unzipping the file to original directory"

go mod init dispatch &>>$LOGS_FILE
go get &>>$LOGS_FILE
go build &>>$LOGS_FILE
VALIDATE $? "Downloading the dependency pakages"

cp $SOURCE_DIR/dispatch.service /etc/systemd/system/dispatch.service &>>$LOGS_FILE
VALIDATE $? "Updating config file"

systemctl daemon-reload &>>$LOGS_FILE
VALIDATE $? "Reloading the file"

systemctl enable dispatch &>>$LOGS_FILE
systemctl start dispatch &>>$LOGS_FILE
VALIDATE $? "Enabling and starting the service"

