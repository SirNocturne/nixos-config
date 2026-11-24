#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

EDITOR="/usr/bin/nvim"
VISUAL="/usr/bin/nvim"

eval "$(starship init bash)"

source /home/glofink/.config/broot/launcher/bash/br
