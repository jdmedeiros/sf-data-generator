# Usage Guide

## Installation

1. Extract the archive
2. Install dependencies: `sudo apt-get install jq bc`
3. Run scripts as root (for user creation)

## Step-by-Step

### 1. Create Users
```bash
sudo ./scripts/create_users.sh
```

### 2. Generate Research Data
```bash
sudo ./scripts/generate_data.sh
```

### 3. View Statistics
```bash
./scripts/stats.sh
```

### 4. Cleanup
```bash
sudo ./scripts/cleanup.sh
```

## Customization

Edit `config/users.json` and `config/research_templates.json` to customize behavior.
