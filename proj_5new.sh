#!/bin/bash

# File names
CSV_FILE="users.csv"
REPORT="user_report.txt"

# If users.csv does not exist, create a sample
if [ ! -f "$CSV_FILE" ]; then
    echo "Creating sample $CSV_FILE..."
    cat <<EOL > "$CSV_FILE"
username,group,home
yoelah,my_group,/home/yoelah
anna,admins,/home/anna
mike,staff,/home/mike
EOL
fi

# Initialize report
echo "User Creation Report - $(date)" > "$REPORT"
echo "---------------------------------" >> "$REPORT"

# Read CSV skipping the header
tail -n +2 "$CSV_FILE" | while IFS=',' read -r USER GROUP HOME_DIR
do
    # Strip Windows CR if needed
    USER=$(echo "$USER" | tr -d '\r')
    GROUP=$(echo "$GROUP" | tr -d '\r')
    HOME_DIR=$(echo "$HOME_DIR" | tr -d '\r')

    echo "Processing: $USER ($GROUP)"

    # Create group if it does not exist
    if ! getent group "$GROUP" >/dev/null; then
        sudo groupadd "$GROUP"
        echo "Created group: $GROUP" >> "$REPORT"
    fi

    # Create user if it does not exist
    if ! id "$USER" >/dev/null 2>&1; then
        sudo useradd -m -d "$HOME_DIR" -g "$GROUP" "$USER"
        echo "Created user: $USER" >> "$REPORT"
    fi

    # Ensure home directory exists
    if [ ! -d "$HOME_DIR" ]; then
        sudo mkdir -p "$HOME_DIR"
        echo "Created home directory: $HOME_DIR" >> "$REPORT"
    fi

    # Set permissions
    if sudo chown "$USER:$GROUP" "$HOME_DIR" && sudo chmod 750 "$HOME_DIR"; then
        echo "Set permissions for $HOME_DIR" >> "$REPORT"
    else
        echo "Failed to set permissions for $HOME_DIR" >> "$REPORT"
    fi

    echo "" >> "$REPORT"

done

echo "Done! See $REPORT for details."