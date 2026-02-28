#!/bin/bash

# 1. Update and Prerequisites
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl gpg software-properties-common apt-transport-https git build-essential

# 2. Add GitHub CLI Repository
if ! command -v gh &> /dev/null; then
    sudo mkdir -p -m 755 /etc/apt/keyrings
    curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
    sudo apt update
fi

# 3. Bulk Install
# Added: neovim, ripgrep (for searching), fd-find (for fast file finding)
sudo apt install -y neovim ripgrep fd-find \
                    gdb hexedit tmux gedit vim \
                    wget unzip bzip2 tar htop valgrind gh \
                    openjdk-21-jdk python3-pip python3-venv

# 4. Install LazyVim (The IDE layer for Neovim)
if [ ! -d "$HOME/.config/nvim" ]; then
    echo "Setting up LazyVim..."
    git clone https://github.com/LazyVim/starter ~/.config/nvim
    rm -rf ~/.config/nvim/.git
fi

# 5. Setup Tmux Plugin Manager (TPM)
if [ ! -d "$HOME/.tmux/plugins/tpm" ]; then
    git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
fi

# 6. Create .tmux.conf (Standardized for Ctrl-a)
if [ ! -f "$HOME/.tmux.conf" ]; then
    cat <<EOF > ~/.tmux.conf
unbind C-b
set-option -g prefix C-a
bind-key C-a send-prefix
set -g mouse on
bind r source-file ~/.tmux.conf \; display-message "Config reloaded!"
set -g pane-base-index 1
set -g base-index 1
set -g default-terminal "screen-256color"
bind | split-window -h
bind - split-window -v
bind S setw synchronize-panes
set -g status-bg colour235
set -g status-fg colour136
setw -g mode-keys vi
set -g @plugin 'tmux-plugins/tpm'
set -g @plugin 'tmux-plugins/tmux-resurrect'
set -g @plugin 'tmux-plugins/tmux-continuum'
set -g @continuum-restore 'on'
run '~/.tmux/plugins/tpm/tpm'
EOF
fi

# 7. Install Ghidra & Setup Alias
#if [ ! -d "/opt/ghidra" ]; then
#    echo "Installing Ghidra..."
#    GHIDRA_LATEST_URL=$(curl -s https://api.github.com/repos/NationalSecurityAgency/ghidra/releases/latest | grep "browser_download_url.*_window.*\.zip" | cut -d '"' -f 4)
#    wget -O /tmp/ghidra.zip "$GHIDRA_LATEST_URL"
#    sudo unzip /tmp/ghidra.zip -d /opt
#    rm /tmp/ghidra.zip
#    GHIDRA_DIR=$(find /opt -maxdepth 1 -type d -name "ghidra_*")
#    if ! grep -q "alias ghidra=" ~/.bashrc; then
#        echo "alias ghidra='$GHIDRA_DIR/ghidraRun'" >> ~/.bashrc
#    fi
#    sudo ln -sf "$GHIDRA_DIR/ghidraRun" /usr/local/bin/ghidra
#fi

# 8. Git Identity
#echo "Enter Git Name:"
#read git_name
#echo "Enter Git Email:"
#read git_email
#git config --global user.name "$git_name"
#git config --global user.email "$git_email"

echo "-------------------------------------------------------"
echo "Setup complete."
echo "-------------------------------------------------------"
