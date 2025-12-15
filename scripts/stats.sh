#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/../config/users.json"
STATS_FILE="$SCRIPT_DIR/../output/user_stats.csv"
REPORT_FILE="$SCRIPT_DIR/../output/stats_report.txt"

mkdir -p "$SCRIPT_DIR/../output"

echo "Username,Full Name,Department,Directories,Total Files,Total Size (MB),Average File Size (MB),Largest File (MB),Smallest File (MB)" > "$STATS_FILE"

cat > "$REPORT_FILE" <<REPORT
================================================================================
UNIVERSITY RESEARCH DATA - STATISTICS REPORT
Generated: $(date)
================================================================================

REPORT

users=$(jq -r '.users[] | .username' "$CONFIG_FILE")

total_users=0
total_files_all=0
total_size_all=0

for username in $users; do
    if [ ! -d "/home/$username" ]; then
        continue
    fi
    
    ((total_users++))
    
    full_name=$(jq -r ".users[] | select(.username==\"$username\") | .full_name" "$CONFIG_FILE")
    department=$(jq -r ".users[] | select(.username==\"$username\") | .department" "$CONFIG_FILE")
    
    research_dir="/home/$username/research"
    
    if [ ! -d "$research_dir" ]; then
        echo "$username,$full_name,$department,0,0,0,0,0,0" >> "$STATS_FILE"
        continue
    fi
    
    num_dirs=$(find "$research_dir" -type d -mindepth 1 -maxdepth 1 | wc -l)
    num_files=$(find "$research_dir" -type f | wc -l)
    total_size=$(du -sm "$research_dir" 2>/dev/null | cut -f1)
    
    if [ $num_files -gt 0 ]; then
        avg_size=$(echo "scale=2; $total_size / $num_files" | bc)
        largest=$(find "$research_dir" -type f -exec du -m {} + | sort -rn | head -1 | cut -f1)
        smallest=$(find "$research_dir" -type f -exec du -m {} + | sort -n | head -1 | cut -f1)
    else
        avg_size=0
        largest=0
        smallest=0
    fi
    
    echo "$username,$full_name,$department,$num_dirs,$num_files,$total_size,$avg_size,$largest,$smallest" >> "$STATS_FILE"
    
    ((total_files_all += num_files))
    ((total_size_all += total_size))
    
    cat >> "$REPORT_FILE" <<USERREPORT
User: $username
Name: $full_name
Department: $department
-------------------
Directories: $num_dirs
Total Files: $num_files
Total Size: ${total_size} MB
Average File Size: ${avg_size} MB
Largest File: ${largest} MB
Smallest File: ${smallest} MB

USERREPORT
    
    echo "✓ Processed stats for $username"
done

cat >> "$REPORT_FILE" <<SUMMARY
================================================================================
SUMMARY
================================================================================
Total Users: $total_users
Total Files: $total_files_all
Total Storage: $total_size_all MB ($(echo "scale=2; $total_size_all / 1024" | bc) GB)
Average Files per User: $(echo "scale=2; $total_files_all / $total_users" | bc)
Average Storage per User: $(echo "scale=2; $total_size_all / $total_users" | bc) MB

================================================================================
SUMMARY

echo ""
echo "Statistics generated:"
echo "  CSV: $STATS_FILE"
echo "  Report: $REPORT_FILE"
echo ""
cat "$REPORT_FILE"
