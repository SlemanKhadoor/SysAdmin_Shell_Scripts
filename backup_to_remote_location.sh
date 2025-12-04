#!/bin/bash

SOURCE_DIR="" # ex: /var/www/html
LOCAL_BACKUP_DIR="" # ex: /backup

if [ ! -d "$SOURCE_DIR" ]; then
  echo "Source directory doesn't exist"
  exit 1
fi

if [ ! -d "$LOCAL_BACKUP_DIR" ]; then
  mkdir -p "$LOCAL_BACKUP_DIR"
fi

# =========================
# backup creation
# =========================
# If needed generate timestamp and add it to backup file mame
#TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")    # timestamp in a specific format
BACKUP_FILE="$LOCAL_BACKUP_DIR/xfusioncorp_blog.zip"

zip -r "$BACKUP_FILE" "$SOURCE_DIR"

if [ $? -eq 0 ]; then    # checking the exit staus of last command (0 succes, else failed)
  echo "Backup was created successfully $BACKUP_FILE"
fi

# =========================
# Move to backup server (Remote location)
# =========================
# to enable passwordless copy 
# generate ssh keys on the server you are taking the backup from ssh-keygen
# add the public key you generated to the authorized_keys file in the .ssh folder 
# in the hi=ome directory of BACKUP_SERVER_USER
#----------------------
BACKUP_SERVER_USER="" # ex: user
BACKUP_SERVER_IP="" # ex: 192.168.1.100
REMOTE_BACKUP_DIR="" # ex: /backup

scp "$BACKUP_FILE" "$BACKUP_SERVER_USER"@"$BACKUP_SERVER_IP":"$REMOTE_BACKUP_DIR"

if [ $? -eq 0 ]; then    # checking the exit staus of last command
  echo "Backup file was transfered successfully"
fi


# =========================
# LOCAL BACKUP ROTATION
# =========================
# This section is only required when we add the timestamp to the name when we create
# the backup, as it will create different file each time and we need to remove old files
# from our server

RETENTION_DAYS=7  # Keep backups newer than 7 days
echo "Removing backups older than $RETENTION_DAYS days."
find "$LOCAL_BACKUP_DIR" -type f -name "*.zip" -mtime +"$RETENTION_DAYS" -print -delete

echo "Old local backups were removed"

