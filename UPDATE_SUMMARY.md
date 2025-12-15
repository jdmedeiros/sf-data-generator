# Data Generator - Update Summary

## What's New

### Added Scripts

1. **scripts/generate_shared_data.sh**
   - Creates data in 4 shared mount points: /mnt/efs/star{1,2,3,4}
   - star1: Exclusive to jsmith (4 project directories, 15-25 files each)
   - star2: Shared by all users (datasets, models, results, archives subdirectories)
   - star3: Exclusive to mchen (5 project directories, 12-20 files each)
   - star4: Collaborative projects (6 projects with 3-5 random users contributing)

2. **scripts/stats_shared.sh**
   - Generates statistics for shared storage
   - Outputs CSV and text reports showing file counts and sizes per user per mount point
   - Shows overall mount point summaries

### Updated Files

1. **README.md**
   - Added "Shared Storage" section with usage instructions
   - Added "Complete Workflow" section showing the full process

2. **scripts/cleanup.sh**
   - Now also removes /mnt/efs/star{1,2,3,4} directories

## Usage

```bash
# Extract the tarball
tar -xzf data-generator-updated.tar.gz
cd data-generator

# Run the complete workflow
sudo ./scripts/create_users.sh           # Create 10 users
sudo ./scripts/generate_data.sh          # Generate home directory data
sudo ./scripts/generate_shared_data.sh   # Generate shared storage data

# View statistics
./scripts/stats.sh                       # Home directory stats
./scripts/stats_shared.sh                # Shared storage stats

# Cleanup everything
sudo ./scripts/cleanup.sh
```

## Shared Storage Structure

```
/mnt/efs/
├── star1/           (Exclusive: jsmith)
│   ├── project_1/
│   ├── project_2/
│   ├── project_3/
│   └── project_4/
├── star2/           (Shared: all users)
│   ├── datasets/
│   ├── models/
│   ├── results/
│   └── archives/
├── star3/           (Exclusive: mchen)
│   ├── project_1/
│   ├── project_2/
│   ├── project_3/
│   ├── project_4/
│   └── project_5/
└── star4/           (Collaborative)
    ├── collaborative_project_1/
    ├── collaborative_project_2/
    ├── collaborative_project_3/
    ├── collaborative_project_4/
    ├── collaborative_project_5/
    └── collaborative_project_6/
```

## File Ownership

- **star1**: All files owned by jsmith
- **star2**: Files prefixed with username (e.g., `jsmith_data_file.csv`)
- **star3**: All files owned by mchen
- **star4**: Files prefixed with contributing username

## Output Files

After running stats_shared.sh:
- `output/shared_storage_stats.csv` - CSV with per-user, per-mount statistics
- `output/shared_storage_report.txt` - Detailed text report

## Notes

- Uses fallocate for instant file creation (falls back to dd if unavailable)
- All file sizes and counts are randomized within configured ranges
- Files use realistic research data templates per department
- Collaborative projects in star4 have random user contributors (3-5 per project)
