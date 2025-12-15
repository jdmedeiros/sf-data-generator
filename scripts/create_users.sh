#!/bin/bash

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/../config/users.json"
LOG_FILE="$SCRIPT_DIR/../output/generation_log.txt"

mkdir -p "$SCRIPT_DIR/../output"
echo "=== User Creation Started: $(date) ===" | tee -a "$LOG_FILE"

if ! command -v jq &> /dev/null; then
    echo "Error: jq is required but not installed. Install with: sudo apt-get install jq"
    exit 1
fi

users=$(jq -r '.users[] | .username' "$CONFIG_FILE")

for username in $users; do
    full_name=$(jq -r ".users[] | select(.username==\"$username\") | .full_name" "$CONFIG_FILE")
    department=$(jq -r ".users[] | select(.username==\"$username\") | .department" "$CONFIG_FILE")
    
    if id "$username" &>/dev/null; then
        echo "User $username already exists, skipping..." | tee -a "$LOG_FILE"
        continue
    fi
    
    useradd -m -s /bin/bash -c "$full_name" "$username"
    echo "$username:Passw0rd" | chpasswd
    
    cat > "/home/$username/USER_INFO.txt" <<USERINFO
Name: $full_name
Department: $department
Username: $username
Password: Passw0rd
Created: $(date)
USERINFO
    
    chown "$username:$username" "/home/$username/USER_INFO.txt"
    echo "✓ Created user: $username ($full_name - $department)" | tee -a "$LOG_FILE"
done

echo "=== User Creation Completed: $(date) ===" | tee -a "$LOG_FILE"
echo ""
echo "All users created with password: Passw0rd"
