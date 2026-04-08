#!/bin/bash

# 1. Setup local bin and paths
mkdir -p "$HOME/bin"
export PATH="$HOME/bin:$PATH"

# 2. Download Neovim AppImage
echo "Downloading Neovim..."
curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.appimage
chmod u+x nvim-linux-x86_64.appimage

# 3. Handle FUSE / AppImage extraction (Common on 42 Linux)
# If the machine doesn't support FUSE, we extract it.
if ! ./nvim-linux-x86_64.appimage --version > /dev/null 2>&1; then
    echo "FUSE not supported. Extracting AppImage..."
    ./nvim-linux-x86_64.appimage --appimage-extract > /dev/null
    mv squashfs-root "$HOME/bin/nvim-extracted"
    ln -sf "$HOME/bin/nvim-extracted/AppRun" "$HOME/bin/nvim"
    rm nvim-linux-x86_64.appimage
else
    mv nvim-linux-x86_64.appimage "$HOME/bin/nvim"
fi

# 4. Persistence: Update .zshrc if PATH isn't already there
if ! grep -q 'export PATH="$HOME/bin:$PATH"' "$HOME/.zshrc"; then
    echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.zshrc"
    echo "Added ~/bin to PATH in .zshrc"
fi

# 5. LazyVim Setup
echo "Setting up LazyVim..."
[ -d "$HOME/.config/nvim" ] && mv "$HOME/.config/nvim" "$HOME/.config/nvim.bak$(date +%Y%m%d_%H%M%S)"
[ -d "$HOME/.local/share/nvim" ] && mv "$HOME/.local/share/nvim" "$HOME/.local/share/nvim.bak"

git clone https://github.com/LazyVim/starter "$HOME/.config/nvim"
rm -rf "$HOME/.config/nvim/.git"

echo "Done. Run 'source ~/.zshrc' and then type 'nvim' to finish plugin installation."
