#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/../config/users.json"
STATS_FILE="$SCRIPT_DIR/../output/shared_storage_stats.csv"
REPORT_FILE="$SCRIPT_DIR/../output/shared_storage_report.txt"

mkdir -p "$SCRIPT_DIR/../output"

echo "Username,star1 Files,star1 Size (MB),star2 Files,star2 Size (MB),star3 Files,star3 Size (MB),star4 Files,star4 Size (MB),Total Files,Total Size (MB)" > "$STATS_FILE"

cat > "$REPORT_FILE" <<REPORT
================================================================================
SHARED STORAGE - STATISTICS REPORT
Generated: $(date)
================================================================================

REPORT

users=$(jq -r '.users[] | .username' "$CONFIG_FILE")

total_files_all=0
total_size_all=0

for username in $users; do
    full_name=$(jq -r ".users[] | select(.username==\"$username\") | .full_name" "$CONFIG_FILE")
    
    # Count files and size per mount point
    star1_files=$(find /mnt/efs/star1 -user $username -type f 2>/dev/null | wc -l)
    star1_size=$(find /mnt/efs/star1 -user $username -type f -exec du -m {} + 2>/dev/null | awk '{sum+=$1} END {print sum+0}')
    
    star2_files=$(find /mnt/efs/star2 -user $username -type f 2>/dev/null | wc -l)
    star2_size=$(find /mnt/efs/star2 -user $username -type f -exec du -m {} + 2>/dev/null | awk '{sum+=$1} END {print sum+0}')
    
    star3_files=$(find /mnt/efs/star3 -user $username -type f 2>/dev/null | wc -l)
    star3_size=$(find /mnt/efs/star3 -user $username -type f -exec du -m {} + 2>/dev/null | awk '{sum+=$1} END {print sum+0}')
    
    star4_files=$(find /mnt/efs/star4 -user $username -type f 2>/dev/null | wc -l)
    star4_size=$(find /mnt/efs/star4 -user $username -type f -exec du -m {} + 2>/dev/null | awk '{sum+=$1} END {print sum+0}')
    
    total_files=$((star1_files + star2_files + star3_files + star4_files))
    total_size=$((star1_size + star2_size + star3_size + star4_size))
    
    echo "$username,$star1_files,$star1_size,$star2_files,$star2_size,$star3_files,$star3_size,$star4_files,$star4_size,$total_files,$total_size" >> "$STATS_FILE"
    
    total_files_all=$((total_files_all + total_files))
    total_size_all=$((total_size_all + total_size))
    
    cat >> "$REPORT_FILE" <<USERREPORT
User: $username ($full_name)
-------------------
star1: $star1_files files (${star1_size} MB)
star2: $star2_files files (${star2_size} MB)
star3: $star3_files files (${star3_size} MB)
star4: $star4_files files (${star4_size} MB)
Total: $total_files files (${total_size} MB)

USERREPORT
    
    echo "✓ Processed stats for $username"
done

# Overall summary
cat >> "$REPORT_FILE" <<SUMMARY
================================================================================
MOUNT POINT SUMMARY
================================================================================
SUMMARY

for mount in star1 star2 star3 star4; do
    mount_files=$(find /mnt/efs/$mount -type f 2>/dev/null | wc -l)
    mount_size=$(du -sm /mnt/efs/$mount 2>/dev/null | cut -f1)
    echo "/mnt/efs/$mount: $mount_files files (${mount_size} MB)" >> "$REPORT_FILE"
done

cat >> "$REPORT_FILE" <<SUMMARY2

================================================================================
OVERALL SUMMARY
================================================================================
Total Files Across All Mounts: $total_files_all
Total Storage: $total_size_all MB ($(echo "scale=2; $total_size_all / 1024" | bc) GB)

================================================================================
SUMMARY2

echo ""
echo "Shared storage statistics generated:"
echo "  CSV: $STATS_FILE"
echo "  Report: $REPORT_FILE"
echo ""
cat "$REPORT_FILE"
