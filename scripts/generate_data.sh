#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
USERS_CONFIG="$SCRIPT_DIR/../config/users.json"
TEMPLATES_CONFIG="$SCRIPT_DIR/../config/research_templates.json"
LOG_FILE="$SCRIPT_DIR/../output/generation_log.txt"

echo "=== Data Generation Started: $(date) ===" | tee -a "$LOG_FILE"

if ! command -v jq &> /dev/null; then
    echo "Error: jq is required. Install with: sudo apt-get install jq"
    exit 1
fi

random_range() {
    local min=$1
    local max=$2
    echo $((min + RANDOM % (max - min + 1)))
}

generate_filename() {
    local template=$1
    local id=$2
    local num=$3
    local date=$(date +%Y%m%d)
    
    filename="$template"
    filename="${filename//\{id\}/$id}"
    filename="${filename//\{num\}/$num}"
    filename="${filename//\{date\}/$date}"
    
    echo "$filename"
}

users=$(jq -r '.users[] | .username' "$USERS_CONFIG")

for username in $users; do
    echo "Processing user: $username" | tee -a "$LOG_FILE"
    
    department=$(jq -r ".users[] | select(.username==\"$username\") | .department" "$USERS_CONFIG")
    num_dirs=$(jq -r ".users[] | select(.username==\"$username\") | .num_dirs" "$USERS_CONFIG")
    files_min=$(jq -r ".users[] | select(.username==\"$username\") | .files_per_dir[0]" "$USERS_CONFIG")
    files_max=$(jq -r ".users[] | select(.username==\"$username\") | .files_per_dir[1]" "$USERS_CONFIG")
    size_min=$(jq -r ".users[] | select(.username==\"$username\") | .file_size_mb[0]" "$USERS_CONFIG")
    size_max=$(jq -r ".users[] | select(.username==\"$username\") | .file_size_mb[1]" "$USERS_CONFIG")
    
    directories=$(jq -r ".\"$department\".directories[]" "$TEMPLATES_CONFIG" | head -n "$num_dirs")
    mapfile -t file_templates < <(jq -r ".\"$department\".file_templates[]" "$TEMPLATES_CONFIG")
    
    user_home="/home/$username"
    total_files=0
    
    for dir in $directories; do
        dir_path="$user_home/research/$dir"
        mkdir -p "$dir_path"
        
        num_files=$(random_range $files_min $files_max)
        
        echo "  Creating directory: $dir (generating $num_files files)..." | tee -a "$LOG_FILE"
        
        for ((i=1; i<=num_files; i++)); do
            template="${file_templates[$((RANDOM % ${#file_templates[@]}))]}"
            filename=$(generate_filename "$template" "$RANDOM" "$i")
            filepath="$dir_path/$filename"
            size_mb=$(random_range $size_min $size_max)
            
            # Use fallocate (instant) or fall back to dd
            if ! fallocate -l ${size_mb}M "$filepath" 2>/dev/null; then
                dd if=/dev/zero of="$filepath" bs=1M count=$size_mb status=none 2>/dev/null
            fi
            
            chown "$username:$username" "$filepath"
            
            # Safe increment
            total_files=$((total_files + 1))
            
            # Show progress every 10 files
            if [ $((i % 10)) -eq 0 ]; then
                echo "    Progress: $i/$num_files files..."
            fi
        done
        
        echo "  ✓ Created directory: $dir ($num_files files)" | tee -a "$LOG_FILE"
    done
    
    chown -R "$username:$username" "$user_home/research"
    chmod -R 755 "$user_home/research"
    
    echo "  Total files created for $username: $total_files" | tee -a "$LOG_FILE"
    echo "" | tee -a "$LOG_FILE"
done

echo "=== Data Generation Completed: $(date) ===" | tee -a "$LOG_FILE"
