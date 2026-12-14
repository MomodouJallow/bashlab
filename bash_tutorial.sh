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

# ---------------- Screen helpers ----------------

line() {                                                   # Draw a divider
    echo "------------------------------------------------------------"   # Print dashes
}                                                          # End of function

good() {                                                   # Show a success message
    echo "${green}[OK] $1${reset}"                         # Print it in green
}                                                          # End of function

error() {                                                  # Show an error message
    echo "${red}ERROR: $1 Please try again.${reset}"       # Print it in red
}                                                          # End of function

ask() {                                                    # Read a line typed by the learner
    if ! read -e -r -p "$1" answer; then                   # Show prompt $1 and read into 'answer'
        echo                                               # New line after Ctrl+D
        finish                                             # Leave cleanly
    fi                                                     # End of check
}                                                          # End of function

welcome() {                                                # Show the welcome screen
    [[ -t 1 ]] && clear                                    # Clear the screen on a real terminal
    echo "${bold}============================================================"   # Top border
    echo "                        B a s h L a b"           # Application name
    echo "     An Interactive Linux Command-Line Learning Environment"   # Subtitle
    echo "============================================================${reset}"   # Bottom border
    echo "  4 modules | 18 commands | guided and practical exercises"   # What is inside
    echo "  Type q at the main menu to quit. Your files are always kept."   # How to leave
    line                                                   # Draw a divider
}                                                          # End of function

progress() {                                               # Show the progress summary
    local i cmd g p                                        # Loop variables and marks
    line                                                   # Draw a divider
    echo "${bold}PROGRESS SUMMARY${reset}"                 # Heading
    for i in "${!modules[@]}"; do                          # Go through each module
        echo "${modules[i]}"                               # Module title
        for cmd in ${module_commands[i]}; do               # Go through its commands
            g="-" p="-"                                    # Assume not completed
            [[ -n ${guided_done[$cmd]} ]] && g="done"      # Mark guided completion
            [[ -n ${practical_done[$cmd]} ]] && p="done"   # Mark practical completion
            printf '   %-7s guided: %-5s practical: %s\n' "$cmd" "$g" "$p"   # Print one row
        done                                               # End of commands
    done                                                   # End of modules
    echo "Guided lessons    : ${#guided_done[@]}/$total"   # Guided total
    echo "Practical tasks   : ${#practical_done[@]}/$total"   # Practical total
    echo "Attempts to retry : $failures"                   # Mistakes made
    echo "Overall progress  : $(( (${#guided_done[@]} + ${#practical_done[@]}) * 100 / (2 * total) ))%"   # Percentage
}                                                          # End of function

finish() {                                                 # Clean exit
    progress                                               # Show the final summary
    line                                                   # Draw a divider
    echo "Thank you for using BashLab."                    # Farewell
    [[ -f .bash_tutorial ]] && echo "All your practice files are preserved in: $PWD"   # Where the work is
    exit 0                                                 # End the program
}                                                          # End of function

explain_failure() {                                        # Turn a command's error into advice
    case $1 in                                             # Inspect the error text
        *"No such file"*) echo "Tip: check the file or directory name; ls shows what exists." ;;   # Missing item
        *"Permission denied"*) echo "Tip: you lack permission; inspect it with ls -l." ;;   # Access problem
        *"invalid option"* | *"unrecognized option"*) echo "Tip: that option does not exist; check its spelling." ;;   # Bad option
        *"File exists"*) echo "Tip: something with that name already exists." ;;   # Name clash
        *"missing"*) echo "Tip: the command needs more arguments." ;;   # Too few arguments
        *) echo "Tip: compare your command with the explanation or ask for a hint." ;;   # Anything else
    esac                                                   # End of case
}                                                          # End of function

# ---------------- Directory and example files ----------------

setup_directory() {                                        # Create and enter the practice directory
    local name                                             # Directory name
    while true; do                                         # Repeat until successful
        ask "Enter a name for your practice directory: "   # Prompt the learner
        name=$answer                                       # Store the name
        if [[ -z $name || $name == "." || $name == ".." || $name == */* || $name == -* ]]; then   # Unsafe names
            error "Use a simple name (no '/', not starting with '-', not blank)."   # Explain
        elif [[ -e $name && ! -d $name ]]; then            # A file has this name
            error "A file called '$name' already exists."  # Explain
        elif [[ -d $name && ! -f $name/.bash_tutorial && -n $(ls -A -- "$name" 2>/dev/null) ]]; then   # Someone's data
            error "'$name' holds other files. Choose a new or empty directory."   # Protect it
        elif mkdir -p -- "$name" &>/dev/null && cd -- "$name" &>/dev/null; then   # Silently create and enter
            break                                          # Done
        else                                               # Something went wrong
            error "Could not create or open '$name'."      # Explain
        fi                                                 # End of checks
    done                                                   # End of loop
}                                                          # End of function

create_examples() {                                        # Create any missing starting files
    {                                                      # Group so output can be hidden
        mkdir -p dir1 dir2                                 # Two subdirectories
        [[ -e file1.txt ]] || : > file1.txt                # Empty file, kept if already there
        [[ -e file2.txt ]] || printf '%s\n' lion elephant giraffe zebra monkey tiger rabbit cat dog horse > file2.txt   # 10 animals
        [[ -e dir2/file3.txt ]] || printf '%s\n' maize cassava banana coffee sorghum millet bamboo mango aloe cotton > dir2/file3.txt   # 10 plants
        touch .bash_tutorial                               # Hidden marker for a BashLab folder
    } &>/dev/null                                          # Show nothing to the learner
}                                                          # End of function