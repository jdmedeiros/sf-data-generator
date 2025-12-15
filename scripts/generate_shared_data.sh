#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
USERS_CONFIG="$SCRIPT_DIR/../config/users.json"
TEMPLATES_CONFIG="$SCRIPT_DIR/../config/research_templates.json"
LOG_FILE="$SCRIPT_DIR/../output/generation_log.txt"

echo "=== Shared Storage Data Generation Started: $(date) ===" | tee -a "$LOG_FILE"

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

# Create mount points
echo "Creating mount point directories..." | tee -a "$LOG_FILE"
mkdir -p /mnt/efs/star{1,2,3,4}

# Get all users
users=$(jq -r '.users[] | .username' "$USERS_CONFIG")
user_array=($users)

# ============================================================================
# STAR1 - Exclusive to jsmith (first user)
# ============================================================================
exclusive_user1="${user_array[0]}"  # jsmith
echo "" | tee -a "$LOG_FILE"
echo "=== Configuring /mnt/efs/star1 (Exclusive to $exclusive_user1) ===" | tee -a "$LOG_FILE"

department1=$(jq -r ".users[] | select(.username==\"$exclusive_user1\") | .department" "$USERS_CONFIG")
mapfile -t file_templates1 < <(jq -r ".\"$department1\".file_templates[]" "$TEMPLATES_CONFIG")

# Create project directories for exclusive_user1
for project_num in {1..4}; do
    project_dir="/mnt/efs/star1/project_${project_num}"
    mkdir -p "$project_dir"
    
    num_files=$(random_range 15 25)
    echo "  Creating $project_dir ($num_files files for $exclusive_user1)..." | tee -a "$LOG_FILE"
    
    for ((i=1; i<=num_files; i++)); do
        template="${file_templates1[$((RANDOM % ${#file_templates1[@]}))]}"
        filename=$(generate_filename "$template" "$RANDOM" "$i")
        filepath="$project_dir/$filename"
        size_mb=$(random_range 10 50)
        
        if ! fallocate -l ${size_mb}M "$filepath" 2>/dev/null; then
            dd if=/dev/zero of="$filepath" bs=1M count=$size_mb status=none 2>/dev/null
        fi
        
        chown "$exclusive_user1:$exclusive_user1" "$filepath"
    done
    
    chown -R "$exclusive_user1:$exclusive_user1" "$project_dir"
    chmod -R 755 "$project_dir"
done

echo "  ✓ Completed /mnt/efs/star1 (owned by $exclusive_user1)" | tee -a "$LOG_FILE"

# ============================================================================
# STAR3 - Exclusive to mchen (second user)
# ============================================================================
exclusive_user2="${user_array[1]}"  # mchen
echo "" | tee -a "$LOG_FILE"
echo "=== Configuring /mnt/efs/star3 (Exclusive to $exclusive_user2) ===" | tee -a "$LOG_FILE"

department2=$(jq -r ".users[] | select(.username==\"$exclusive_user2\") | .department" "$USERS_CONFIG")
mapfile -t file_templates2 < <(jq -r ".\"$department2\".file_templates[]" "$TEMPLATES_CONFIG")

# Create project directories for exclusive_user2
for project_num in {1..5}; do
    project_dir="/mnt/efs/star3/project_${project_num}"
    mkdir -p "$project_dir"
    
    num_files=$(random_range 12 20)
    echo "  Creating $project_dir ($num_files files for $exclusive_user2)..." | tee -a "$LOG_FILE"
    
    for ((i=1; i<=num_files; i++)); do
        template="${file_templates2[$((RANDOM % ${#file_templates2[@]}))]}"
        filename=$(generate_filename "$template" "$RANDOM" "$i")
        filepath="$project_dir/$filename"
        size_mb=$(random_range 8 40)
        
        if ! fallocate -l ${size_mb}M "$filepath" 2>/dev/null; then
            dd if=/dev/zero of="$filepath" bs=1M count=$size_mb status=none 2>/dev/null
        fi
        
        chown "$exclusive_user2:$exclusive_user2" "$filepath"
    done
    
    chown -R "$exclusive_user2:$exclusive_user2" "$project_dir"
    chmod -R 755 "$project_dir"
done

echo "  ✓ Completed /mnt/efs/star3 (owned by $exclusive_user2)" | tee -a "$LOG_FILE"

# ============================================================================
# STAR2 - Shared by ALL users
# ============================================================================
echo "" | tee -a "$LOG_FILE"
echo "=== Configuring /mnt/efs/star2 (Shared by all users) ===" | tee -a "$LOG_FILE"

# Create shared directories
mkdir -p /mnt/efs/star2/{datasets,models,results,archives}

# Each user contributes files to shared directories
for username in "${user_array[@]}"; do
    department=$(jq -r ".users[] | select(.username==\"$username\") | .department" "$USERS_CONFIG")
    mapfile -t file_templates < <(jq -r ".\"$department\".file_templates[]" "$TEMPLATES_CONFIG")
    
    echo "  Adding files from $username to shared directories..." | tee -a "$LOG_FILE"
    
    # Datasets directory - 3-6 files per user
    num_files=$(random_range 3 6)
    for ((i=1; i<=num_files; i++)); do
        template="${file_templates[$((RANDOM % ${#file_templates[@]}))]}"
        filename="${username}_$(generate_filename "$template" "$RANDOM" "$i")"
        filepath="/mnt/efs/star2/datasets/$filename"
        size_mb=$(random_range 15 60)
        
        if ! fallocate -l ${size_mb}M "$filepath" 2>/dev/null; then
            dd if=/dev/zero of="$filepath" bs=1M count=$size_mb status=none 2>/dev/null
        fi
        
        chown "$username:$username" "$filepath"
    done
    
    # Models directory - 2-4 files per user
    num_files=$(random_range 2 4)
    for ((i=1; i<=num_files; i++)); do
        template="${file_templates[$((RANDOM % ${#file_templates[@]}))]}"
        filename="${username}_$(generate_filename "$template" "$RANDOM" "$i")"
        filepath="/mnt/efs/star2/models/$filename"
        size_mb=$(random_range 20 80)
        
        if ! fallocate -l ${size_mb}M "$filepath" 2>/dev/null; then
            dd if=/dev/zero of="$filepath" bs=1M count=$size_mb status=none 2>/dev/null
        fi
        
        chown "$username:$username" "$filepath"
    done
    
    # Results directory - 4-7 files per user
    num_files=$(random_range 4 7)
    for ((i=1; i<=num_files; i++)); do
        template="${file_templates[$((RANDOM % ${#file_templates[@]}))]}"
        filename="${username}_$(generate_filename "$template" "$RANDOM" "$i")"
        filepath="/mnt/efs/star2/results/$filename"
        size_mb=$(random_range 5 30)
        
        if ! fallocate -l ${size_mb}M "$filepath" 2>/dev/null; then
            dd if=/dev/zero of="$filepath" bs=1M count=$size_mb status=none 2>/dev/null
        fi
        
        chown "$username:$username" "$filepath"
    done
done

chmod -R 755 /mnt/efs/star2

echo "  ✓ Completed /mnt/efs/star2 (shared by all users)" | tee -a "$LOG_FILE"

# ============================================================================
# STAR4 - Shared by ALL users (collaborative projects)
# ============================================================================
echo "" | tee -a "$LOG_FILE"
echo "=== Configuring /mnt/efs/star4 (Shared collaborative space) ===" | tee -a "$LOG_FILE"

# Create collaborative project directories
for collab_num in {1..6}; do
    collab_dir="/mnt/efs/star4/collaborative_project_${collab_num}"
    mkdir -p "$collab_dir"
    
    echo "  Creating collaborative_project_${collab_num}..." | tee -a "$LOG_FILE"
    
    # Each project has contributions from 3-5 random users
    num_contributors=$(random_range 3 5)
    
    # Shuffle users and pick random subset
    shuffled_users=($(shuf -e "${user_array[@]}"))
    contributing_users=("${shuffled_users[@]:0:$num_contributors}")
    
    for contributor in "${contributing_users[@]}"; do
        department=$(jq -r ".users[] | select(.username==\"$contributor\") | .department" "$USERS_CONFIG")
        mapfile -t file_templates < <(jq -r ".\"$department\".file_templates[]" "$TEMPLATES_CONFIG")
        
        # Each contributor adds 2-5 files
        num_files=$(random_range 2 5)
        for ((i=1; i<=num_files; i++)); do
            template="${file_templates[$((RANDOM % ${#file_templates[@]}))]}"
            filename="${contributor}_$(generate_filename "$template" "$RANDOM" "$i")"
            filepath="$collab_dir/$filename"
            size_mb=$(random_range 10 45)
            
            if ! fallocate -l ${size_mb}M "$filepath" 2>/dev/null; then
                dd if=/dev/zero of="$filepath" bs=1M count=$size_mb status=none 2>/dev/null
            fi
            
            chown "$contributor:$contributor" "$filepath"
        done
    done
    
    chmod -R 755 "$collab_dir"
done

echo "  ✓ Completed /mnt/efs/star4 (collaborative projects)" | tee -a "$LOG_FILE"

# ============================================================================
# Summary
# ============================================================================
echo "" | tee -a "$LOG_FILE"
echo "=== Shared Storage Summary ===" | tee -a "$LOG_FILE"
echo "star1: $(du -sh /mnt/efs/star1 2>/dev/null | cut -f1) (exclusive: $exclusive_user1)" | tee -a "$LOG_FILE"
echo "star2: $(du -sh /mnt/efs/star2 2>/dev/null | cut -f1) (shared: all users)" | tee -a "$LOG_FILE"
echo "star3: $(du -sh /mnt/efs/star3 2>/dev/null | cut -f1) (exclusive: $exclusive_user2)" | tee -a "$LOG_FILE"
echo "star4: $(du -sh /mnt/efs/star4 2>/dev/null | cut -f1) (shared: collaborative)" | tee -a "$LOG_FILE"

echo "" | tee -a "$LOG_FILE"
echo "=== Shared Storage Data Generation Completed: $(date) ===" | tee -a "$LOG_FILE"
