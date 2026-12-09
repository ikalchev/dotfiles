#!/bin/bash

# Install fish for the detected OS. No-op if fish is already installed.
if command -v fish &>/dev/null; then
    echo "fish is already installed: $(command -v fish)"
    exit 0
fi

# Detect the operating system
OS=$(uname -s)

# Perform actions based on the detected OS
case "$OS" in
    Linux)
        if command -v apt-add-repository &>/dev/null; then
            echo "Detected Debian/Ubuntu Linux"
            sudo apt-add-repository ppa:fish-shell/release-3
            sudo apt update
            sudo apt install fish
        elif command -v dnf &>/dev/null; then
            echo "Detected Fedora/RHEL Linux"
            if command -v rpm-ostree &>/dev/null; then
                # Immutable ostree systems (Bazzite/Silverblue/Kinoite):
                # the layered package only becomes available after a reboot.
                sudo rpm-ostree install -y fish
            else
                sudo dnf install -y fish
            fi
        else
            echo "No supported package manager found (need apt or dnf)" >&2
            exit 1
        fi

        # Make sure the fish binary is listed in /etc/shells so chsh accepts it
        FISH_BIN="$(command -v fish || echo /usr/bin/fish)"
        if ! grep -qxF "$FISH_BIN" /etc/shells 2>/dev/null; then
            echo "$FISH_BIN" | sudo tee -a /etc/shells >/dev/null
        fi
        ;;
    Darwin)
        echo "Detected macOS"
        
        if ! command -v brew &>/dev/null; then
            echo "Homebrew not found. Installing Homebrew..."
            /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        else
            echo "Homebrew is already installed."
        fi

        brew install fish
        ;;
    *)
        echo "Unsupported operating system: $OS"
        exit 1
        ;;
esac

