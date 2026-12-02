#!/bin/bash

NOCONFIRM=false

if [[ "$1" == "-y" ]]; then
    NOCONFIRM=true
fi

set -e

# Define the array of packages
packages=(
    tmux
    vim
    git
    python3
    zoxide
)

# List all the packages to be installed
echo "The following packages will be installed:"
for pkg in "${packages[@]}"; do
  echo "$pkg"
done

if ! $NOCONFIRM; then
    read -p "Type 'DOWNLOAD' To Continue: " userInput

    if [[ "$userInput" != "DOWNLOAD" ]]; then
        echo "ABORTING SCRIPT"
        echo "You must type 'DOWNLOAD' to proceed"
        exit 1
    fi

fi



# Install packages
for pkg in "${packages[@]}"; do
  echo "Installing $pkg..."
  sudo apt install -y "$pkg"
done


#sleep 1
#echo "Installing zoxide"
#curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
#

echo "Installation complete"

sleep 2

echo "CREATING/APPENDING TO ~/.vimrc, ~/.bashrc, and ~/.tmux.conf"

DUMP_REPO="https://github.com/Josue-JP/Dump"
git clone $DUMP_REPO

cd Dump/home

bashrc=$(python3 script.py bashrc)
vimrc=$(python3 script.py vimrc)
tmuxconf=$(python3 script.py tmux.conf)

cd -

rm -rf Dump

# Variables
VIMRC="$HOME/.vimrc"
VIM_PLUG_PATH="$HOME/.vim/autoload/plug.vim"
TMUX_CONF="$HOME/.tmux.conf"
BASH_RC="$HOME/.bashrc"



# Use the variables
printf '%s\n' "$bashrc" >> $BASH_RC
printf '%s\n' "$vimrc" >> $VIMRC
printf '%s\n' "$tmuxconf" >> $TMUX_CONF


# Install vim-plug first
if [ ! -f "$VIM_PLUG_PATH" ]; then
  echo "Installing vim-plug..."
  curl -fLo "$VIM_PLUG_PATH" --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
fi

# Overwrite (not append) the vimrc
printf '%s\n' "$vimrc" > "$VIMRC"

# Install plugins (and show errors if any)
echo "Installing Vim plugins..."
vim -c 'PlugInstall' -c 'qa!'
