# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
*i*) ;;
*) return ;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
#HISTCONTROL=ignoreboth
HISTCONTROL=ignoredups

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=10000
HISTFILESIZE=10000

# add timestamp to bash history
HISTTIMEFORMAT="%F %T "

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# make "**" in pathname expansion match all files and subdirectories
shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
# portable across Debian (/usr/bin/lesspipe) and Arch-style (lesspipe.sh)
if command -v lesspipe >/dev/null; then
	eval "$(SHELL=/bin/sh lesspipe)"
elif command -v lesspipe.sh >/dev/null; then
	eval "$(SHELL=/bin/sh lesspipe.sh)"
fi

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
	debian_chroot=$(</etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
xterm-color | *-256color | foot | xterm-kitty | screen* | tmux*)
	color_prompt=yes
	;;
esac

# force_color_prompt overrides the $TERM detection:
# "no" disables, "yes" forces on; uncomment to use
#force_color_prompt=yes

case "${force_color_prompt:-}" in
no)
	color_prompt=
	;;
yes)
	command -v tput >/dev/null && tput setaf 1 >&/dev/null && color_prompt=yes
	;;
esac

# set colors if color_prompt is enabled
if [ "$color_prompt" = yes ]; then
	BLUE="\[\033[1;34m\]" RED="\[\033[1;31m\]" GREEN="\[\033[1;32m\]" NC="\[\033[0m\]"
fi

# change color and suffix char for root user (unset vars expand empty without color)
if ((EUID == 0)); then
	COLOR=$RED
	CHAR='#'
else
	COLOR=$GREEN
	CHAR='$'
fi

# the actual prompt
PS1="${debian_chroot:+($debian_chroot)}$COLOR\u@\h [ $BLUE\w$COLOR ]$NC$CHAR "

# set default value for error_led if not already set
if [ "$color_prompt" = yes ]; then
	error_led=${error_led:-yes}
else
	error_led=${error_led:-code}
fi

# edit this to use a fixed value for error_led:
#error_led="code"

# add error code led prefix to prompt
__error_led() {
	local ec=$?
	[ -n "$_PS1" ] || _PS1=$PS1
	case $error_led in
	yes | led)
		PS1="\[\e[1;$((ec ? 31 : 32))m\]• \[\e[1;37m\]${VIRTUAL_ENV:+(${VIRTUAL_ENV##*/}) }$_PS1"
		;;
	code)
		PS1="$ec ${VIRTUAL_ENV:+(${VIRTUAL_ENV##*/}) }$_PS1"
		;;
	esac
}
PROMPT_COMMAND=__error_led

# remove color_prompt specific variables
unset COLOR BLUE RED GREEN NC CHAR color_prompt force_color_prompt

# If this is an xterm-like terminal, set the title to user@host:  dir
case "$TERM" in
xterm* | rxvt* | foot* | screen* | tmux*)
	PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h:  \w\a\]$PS1"
	;;
*) ;;
esac

# enable color support of ls and grep
if command -v dircolors >/dev/null; then
	# custom palettes: Debian-style (~/.dircolors), Arch/Fedora-style
	# (~/.dir_colors, /etc/DIR_COLORS); otherwise dircolors' built-in defaults
	if [ -r ~/.dircolors ]; then
		eval "$(dircolors -b ~/.dircolors)"
	elif [ -r ~/.dir_colors ]; then
		eval "$(dircolors -b ~/.dir_colors)"
	elif [ -r /etc/DIR_COLORS ]; then
		eval "$(dircolors -b /etc/DIR_COLORS)"
	else
		eval "$(dircolors -b)"
	fi

	alias ls='ls --color=auto'
	alias grep='grep --color=auto'
fi

# Alias definitions
# universal aliases
alias l='ls -la'
alias ip='ip --color=auto'
alias dufl='duf --only local'
alias ncdu='ncdu -x --color dark --exclude-kernfs'

# universal helpers
digshort() {
	dig +nocmd +noall +answer +ttlunits $1 A $2 $1 AAAA $2
}

checkcert() {
	openssl crl2pkcs7 -nocrl -certfile "$1" | openssl pkcs7 -print_certs -noout
}

# setup-specific ones go in ~/.bash_aliases
if [ -f ~/.bash_aliases ]; then
	# shellcheck disable=SC1090
	. ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
	if [ -f /usr/share/bash-completion/bash_completion ]; then
		. /usr/share/bash-completion/bash_completion
	elif [ -f /etc/bash_completion ]; then
		. /etc/bash_completion
	fi
fi
