#!/bin/bash

# Shell Environment Backup Script for macOS
# This script backs up all shell configurations before cleanup

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Create backup directory with timestamp
BACKUP_DIR="$HOME/shell_cleanup_backup_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"

echo -e "${BLUE}🔍 Shell Environment Backup Script${NC}"
echo -e "${BLUE}Creating backup in: $BACKUP_DIR${NC}\n"

# Function to backup file if it exists
backup_file() {
    local file="$1"
    local description="$2"
    
    if [ -f "$file" ]; then
        cp "$file" "$BACKUP_DIR/" 2>/dev/null && \
        echo -e "${GREEN}✅ Backed up:${NC} $file ($description)" || \
        echo -e "${RED}❌ Failed to backup:${NC} $file"
    fi
}

# Function to backup directory if it exists
backup_dir() {
    local dir="$1"
    local backup_name="$2"
    local description="$3"
    
    if [ -d "$dir" ]; then
        cp -r "$dir" "$BACKUP_DIR/$backup_name" 2>/dev/null && \
        echo -e "${GREEN}✅ Backed up:${NC} $dir ($description)" || \
        echo -e "${RED}❌ Failed to backup:${NC} $dir"
    fi
}

# Function to find and backup files matching pattern
find_and_backup() {
    local pattern="$1"
    local description="$2"
    local found_files
    
    found_files=$(find "$HOME" -maxdepth 2 -name "$pattern" -type f 2>/dev/null || true)
    
    if [ -n "$found_files" ]; then
        echo -e "\n${YELLOW}Found $description files:${NC}"
        echo "$found_files" | while read -r file; do
            if [ -f "$file" ]; then
                filename=$(basename "$file")
                cp "$file" "$BACKUP_DIR/${filename}_$(echo "$file" | sed 's|/|_|g')" 2>/dev/null && \
                echo -e "${GREEN}✅ Backed up:${NC} $file" || \
                echo -e "${RED}❌ Failed to backup:${NC} $file"
            fi
        done
    fi
}

echo -e "${YELLOW}📋 Backing up standard shell configuration files...${NC}"

# Backup standard bash files
backup_file "$HOME/.bashrc" "Bash runtime config"
backup_file "$HOME/.bash_profile" "Bash login profile"
backup_file "$HOME/.bash_login" "Bash login script"
backup_file "$HOME/.bash_logout" "Bash logout script"
backup_file "$HOME/.bash_history" "Bash command history"

# Backup standard zsh files
backup_file "$HOME/.zshrc" "Zsh runtime config"
backup_file "$HOME/.zshenv" "Zsh environment"
backup_file "$HOME/.zprofile" "Zsh profile"
backup_file "$HOME/.zlogin" "Zsh login script"
backup_file "$HOME/.zlogout" "Zsh logout script"
backup_file "$HOME/.zsh_history" "Zsh command history"

# Backup fish configuration
if [ -d "$HOME/.config/fish" ]; then
    backup_dir "$HOME/.config/fish" "fish_config" "Fish shell configuration"
fi

# Backup general shell files
backup_file "$HOME/.profile" "General shell profile"
backup_file "$HOME/.envrc" "direnv configuration"
backup_file "$HOME/.environment" "Environment variables"

# Backup shell framework directories
backup_dir "$HOME/.oh-my-zsh" "oh-my-zsh" "Oh My Zsh framework"
backup_dir "$HOME/.oh-my-bash" "oh-my-bash" "Oh My Bash framework"

# Look for any other shell-related files
echo -e "\n${YELLOW}🔎 Searching for additional shell files...${NC}"
find_and_backup ".*sh_*" "additional shell"
find_and_backup ".*zsh*" "additional zsh"
find_and_backup ".*bash*" "additional bash"

# Backup Node.js related configurations
echo -e "\n${YELLOW}📦 Backing up Node.js configurations...${NC}"
backup_file "$HOME/.npmrc" "npm configuration"
backup_file "$HOME/.yarnrc" "Yarn configuration"
backup_file "$HOME/.nvmrc" "nvm version file"
backup_dir "$HOME/.nvm" "nvm" "Node Version Manager"

# Backup Python related configurations
echo -e "\n${YELLOW}🐍 Backing up Python configurations...${NC}"
backup_file "$HOME/.pypirc" "PyPI configuration"
backup_file "$HOME/.python-version" "pyenv version file"
backup_dir "$HOME/.pyenv" "pyenv" "Python version manager"

# Create environment snapshot
echo -e "\n${YELLOW}📸 Creating environment snapshot...${NC}"
cat > "$BACKUP_DIR/environment_snapshot.txt" << EOF
=== ENVIRONMENT SNAPSHOT ===
Date: $(date)
Current Shell: $SHELL
User: $(whoami)
Home: $HOME

=== PATH ===
$(echo "$PATH" | tr ':' '\n')

=== NODE/NPM PATHS ===
NODE_PATH: $NODE_PATH
Which node: $(which node 2>/dev/null || echo "not found")
Which npm: $(which npm 2>/dev/null || echo "not found")
Node version: $(node --version 2>/dev/null || echo "not found")
NPM version: $(npm --version 2>/dev/null || echo "not found")

=== PYTHON PATHS ===
PYTHONPATH: $PYTHONPATH
Which python3: $(which python3 2>/dev/null || echo "not found")
Which pip3: $(which pip3 2>/dev/null || echo "not found")
Python3 version: $(python3 --version 2>/dev/null || echo "not found")

=== SHELL VARIABLES ===
$(env | grep -i shell || true)

=== ALIASES ===
$(alias 2>/dev/null || echo "No aliases found")

=== FUNCTIONS ===
$(declare -f 2>/dev/null | head -20 || echo "No functions found")

EOF

echo -e "${GREEN}✅ Environment snapshot saved${NC}"

# Create cleanup instructions
cat > "$BACKUP_DIR/cleanup_instructions.md" << 'EOF'
# Shell Cleanup Instructions

This backup was created before cleaning up your shell environment.

## Files in this backup:
- All shell configuration files found on your system
- Node.js and Python configuration files
- Environment snapshot with current settings

## To restore (if needed):
```bash
# Copy specific files back to home directory
cp filename ~/ 

# Or restore entire directories
cp -r directory_name ~/.config/fish  # for fish config
```

## Next Steps:
1. Run the cleanup commands provided
2. Set up clean fish shell configuration
3. Install nvm and pyenv for clean dependency management
4. Test your new environment

## Backup created on:
EOF
echo "$(date)" >> "$BACKUP_DIR/cleanup_instructions.md"

# Summary
echo -e "\n${BLUE}📊 Backup Summary:${NC}"
echo "Backup location: $BACKUP_DIR"
echo "Files backed up: $(find "$BACKUP_DIR" -type f | wc -l | tr -d ' ')"
echo "Directories backed up: $(find "$BACKUP_DIR" -type d | wc -l | tr -d ' ')"

echo -e "\n${GREEN}✨ Backup completed successfully!${NC}"
echo -e "${BLUE}You can now proceed with the cleanup process.${NC}"
echo -e "${YELLOW}💡 Tip: Keep this backup until you've verified your new setup works perfectly.${NC}"