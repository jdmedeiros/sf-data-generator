# University Research Data Generator

Automated tool for generating realistic university research data with multiple users, departments, and file structures.

## Features

- Creates 10 research users with unique specialties
- Generates realistic research data (files and directories)
- Provides comprehensive statistics per user
- Fully configurable via JSON
- Complete cleanup capabilities

## Prerequisites
```bash
sudo apt-get update
sudo apt-get install jq bc
```

## Quick Start
```bash
# Create users
sudo ./scripts/create_users.sh

# Generate research data
sudo ./scripts/generate_data.sh

# View statistics
./scripts/stats.sh

# Cleanup (removes all users and data)
sudo ./scripts/cleanup.sh
```

## Configuration

### Users Configuration (`config/users.json`)

Customize:
- Number of users
- Departments
- File counts per directory
- File size ranges

### Research Templates (`config/research_templates.json`)

Customize:
- Directory structures per department
- File naming patterns
- Research specialties

## Output

- `output/user_stats.csv` - Statistics in CSV format
- `output/stats_report.txt` - Detailed text report
- `output/generation_log.txt` - Generation log

## User Credentials

All users are created with:
- Username: As specified in config
- Password: `Passw0rd`

## Shared Storage

Generate data in shared mount points (`/mnt/efs/star{1,2,3,4}`):

```bash
# Generate shared storage data
sudo ./scripts/generate_shared_data.sh

# View shared storage statistics
./scripts/stats_shared.sh
```

### Shared Storage Layout

- **`/mnt/efs/star1`** - Exclusive to jsmith (4 project directories)
- **`/mnt/efs/star2`** - Shared by all users (datasets, models, results, archives)
- **`/mnt/efs/star3`** - Exclusive to mchen (5 project directories)
- **`/mnt/efs/star4`** - Collaborative projects (6 projects with 3-5 users each)

### Complete Workflow

```bash
# 1. Create users and home directory data
sudo ./scripts/create_users.sh
sudo ./scripts/generate_data.sh

# 2. Generate shared storage data
sudo ./scripts/generate_shared_data.sh

# 3. View all statistics
./scripts/stats.sh              # Home directory stats
./scripts/stats_shared.sh       # Shared storage stats
```

## License

MIT License
