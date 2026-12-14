#!/bin/bash
# =====================================================================
# BashLab: An Interactive Linux Command-Line Learning Environment
# Course : Bio-Unix and Shell Scripting Group Project 2026
# Run    : bash bash_tutorial.sh   (Linux or WSL, Bash 4+, works offline)
#
# Group 13 members (name | student no. | registration no. | email)
#   1. Momodou Jallow| 2600723463 | 2026/HD07/23463X| galleh.mj@gmail.com
#   2. Logose Doreen Sandra | 2600723475| 2026/HD07/23475U | logosedoreensandra@gmail.com
#   3. David Nkurunziza| 2600732310 | 2026/HD07/32310U| davidkizere@gmail.com
# =====================================================================

# ---------------- Settings and progress records ----------------

declare -A guided_done practical_done                      # Lists of commands completed in each mode
failures=0                                                 # Count of unsuccessful attempts
modules=("Linux file system and paths" "Files and directories" "Text processing" "File permissions")   # Module titles
module_commands=("pwd ls cd find" "mkdir touch cp mv rm" "grep sed awk cut tr" "chmod chown stat umask")   # Commands per module
total=18                                                   # Total number of commands taught
if [[ -t 1 ]]; then                                        # Use colour only on a real terminal
    green=$'\e[32m' red=$'\e[31m' bold=$'\e[1m' reset=$'\e[0m'   # Terminal colour codes
else                                                       # Output is redirected
    green="" red="" bold="" reset=""                       # Use plain text
fi                                                         # End of colour setup
