#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/../config/users.json"

echo "=== Cleanup Script ==="
echo "This will DELETE all generated users and their data!"
read -p "Are you sure? (type 'yes' to confirm): " confirmation

if [ "$confirmation" != "yes" ]; then
    echo "Cleanup cancelled."
    exit 0
fi

users=$(jq -r '.users[] | .username' "$CONFIG_FILE")

for username in $users; do
    if id "$username" &>/dev/null; then
        echo "Deleting user: $username"
        userdel -r "$username" 2>/dev/null || true
        echo "  ✓ Deleted"
    fi
done

# Clean up shared storage
echo ""
echo "Cleaning up shared storage..."
rm -rf /mnt/efs/star{1,2,3,4} 2>/dev/null || true
echo "  ✓ Shared storage cleaned"

echo ""
echo "Cleanup completed."
