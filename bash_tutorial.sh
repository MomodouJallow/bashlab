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
# ---------------- Lesson content ----------------

load_lesson() {                                            # Define a function that loads one command's lesson
    case $1 in                                             # Choose the lesson by command name
        pwd)                                               # Lesson for pwd
            about="pwd tells you which directory you are standing in."   # Summary
            why1="Show the full path, starting from the root (/)."   # Explanation 1
            run1='pwd'                                     # Example 1
            why2="The -P option shows the real location, resolving any shortcuts (symbolic links)."   # Explanation 2
            run2='pwd -P' ;;                               # Example 2
        ls)                                                # Lesson for ls
            about="ls shows what is inside a directory."   # Summary
            why1="List the names of the items in your practice directory."   # Explanation 1
            run1='ls'                                      # Example 1
            why2="The -l option gives one item per line with permissions, owner, size and date."   # Explanation 2
            run2='ls -l' ;;                                # Example 2
        cd)                                                # Lesson for cd
            about="cd moves you to another directory. In this tutorial you return here after each example."   # Summary
            why1="Move into dir2, then (&& means 'if that worked') print where you are."   # Explanation 1
            run1='cd dir2 && pwd'                          # Example 1
            why2="The -P option follows the real physical path while moving into dir1."   # Explanation 2
            run2='cd -P dir1 && pwd' ;;                    # Example 2
        find)                                              # Lesson for find
            about="find searches a directory and everything below it."   # Summary
            why1="Search from here (.) for names ending in .txt; * stands for any characters."   # Explanation 1
            run1='find . -name "*.txt"'                    # Example 1
            why2="The -type d option keeps only directories."   # Explanation 2
            run2='find . -type d' ;;                       # Example 2
        mkdir)                                             # Lesson for mkdir
            about="mkdir makes new directories."           # Summary
            why1="Make 'projects'. The -p option avoids an error if it already exists."   # Explanation 1
            run1='mkdir -p projects'                       # Example 1
            why2="Make a folder inside a folder; -v reports each one that gets created."   # Explanation 2
            run2='mkdir -p -v school/biology' ;;           # Example 2
        touch)                                             # Lesson for touch
            about="touch creates an empty file, or refreshes the time stamp of an existing one."   # Summary
            why1="Create notes.txt and then list the directory to see it."   # Explanation 1
            run1='touch notes.txt && ls'                   # Example 1
            why2="With -c, touch will NOT create a missing file, so ghost.txt will not appear."   # Explanation 2
            run2='touch -c ghost.txt && ls' ;;             # Example 2
        cp)                                                # Lesson for cp
            about="cp copies files and directories: cp SOURCE DESTINATION."   # Summary
            why1="Copy the animal list to a new file and display the copy with cat."   # Explanation 1
            run1='cp file2.txt animals_copy.txt && cat animals_copy.txt'   # Example 1
            why2="The -r option copies a whole directory; -v reports what was copied."   # Explanation 2
            run2='cp -r -v dir2 backup' ;;                 # Example 2
        mv)                                                # Lesson for mv
            about="mv moves or renames items. The original name disappears."   # Summary
            why1="Make draft.txt, rename it to final.txt, then list the directory."   # Explanation 1
            run1='touch draft.txt && mv draft.txt final.txt && ls'   # Example 1
            why2="Make memo.txt and move it into dir1; -v reports the move."   # Explanation 2
            run2='touch memo.txt && mv -v memo.txt dir1/' ;;   # Example 2
        rm)                                                # Lesson for rm
            about="rm deletes permanently (there is no recycle bin), so check names carefully."   # Summary
            why1="Make a throwaway file and delete it; -v reports the deletion."   # Explanation 1
            run1='touch junk.txt && rm -v junk.txt'        # Example 1
            why2="Make a throwaway directory; the -r option deletes it and its contents."   # Explanation 2
            run2='mkdir -p trash && rm -r -v trash' ;;     # Example 2
        grep)                                              # Lesson for grep
            about="grep prints the lines that contain a pattern."   # Summary
            why1="Show the animals whose names contain 'ra'."   # Explanation 1
            run1='grep "ra" file2.txt'                     # Example 1
            why2="Find names containing 'o'; -n adds the line number."   # Explanation 2
            run2='grep -n "o" file2.txt' ;;                # Example 2
        sed)                                               # Lesson for sed
            about="sed edits text as it streams past; the file itself stays unchanged here."   # Summary
            why1="Substitute (s) the word cat with leopard."   # Explanation 1
            run1="sed 's/cat/leopard/' file2.txt"          # Example 1
            why2="The -n option stops automatic printing, so only lines 1 to 3 (p) appear."   # Explanation 2
            run2="sed -n '1,3p' file2.txt" ;;              # Example 2
        awk)                                               # Lesson for awk
            about="awk processes text line by line and column by column."   # Summary
            why1="Print the line number (NR) followed by the first column (\$1)."   # Explanation 1
            run1="awk '{print NR, \$1}' file2.txt"         # Example 1
            why2="The -v option sets a variable; show only names longer than 5 letters."   # Explanation 2
            run2="awk -v min=5 'length(\$0) > min' file2.txt" ;;   # Example 2
        cut)                                               # Lesson for cut
            about="cut slices out parts of every line."    # Summary
            why1="The -c option picks characters: here the first three of each name."   # Explanation 1
            run1='cut -c 1-3 file2.txt'                    # Example 1
            why2="-d sets the separator and -f the field; the pipe (|) feeds echo's text into cut."   # Explanation 2
            run2="echo 'maize,beans,rice' | cut -d ',' -f 2" ;;   # Example 2
        tr)                                                # Lesson for tr
            about="tr translates or deletes single characters."   # Summary
            why1="Turn lowercase into capitals; < sends the file into tr."   # Explanation 1
            run1="tr 'a-z' 'A-Z' < file2.txt"              # Example 1
            why2="The -d option deletes the listed characters, here the vowels."   # Explanation 2
            run2="tr -d 'aeiou' < file2.txt" ;;            # Example 2
        chmod)                                             # Lesson for chmod
            about="chmod sets who may read (r=4), write (w=2) and execute (x=1) a file."   # Summary
            why1="Give the owner (u) permission to execute file1.txt, then check it."   # Explanation 1
            run1='chmod u+x file1.txt && ls -l file1.txt'  # Example 1
            why2="640 means owner read+write, group read, others nothing; -v reports the change."   # Explanation 2
            run2='chmod -v 640 file2.txt' ;;               # Example 2
        chown)                                             # Lesson for chown
            about="chown sets a file's owner. Giving files to someone else needs administrator rights."   # Summary
            why1="Set yourself as owner; \$(whoami) is replaced by your username."   # Explanation 1
            run1='chown "$(whoami)" file1.txt && ls -l file1.txt'   # Example 1
            why2="Set owner and group by ID number (user:group); -v reports the result."   # Explanation 2
            run2='chown -v "$(id -u):$(id -g)" file2.txt' ;;   # Example 2
        stat)                                              # Lesson for stat
            about="stat shows detailed information about a file, including permissions."   # Summary
            why1="Display all the details of file2.txt."   # Explanation 1
            run1='stat file2.txt'                          # Example 1
            why2="The -c option picks a format: %A letters, %a numbers, %n name."   # Explanation 2
            run2='stat -c "%A %a %n" file2.txt' ;;         # Example 2
        umask)                                             # Lesson for umask
            about="umask controls which permissions are withheld from newly created files."   # Summary
            why1="Show the current mask as a number."      # Explanation 1
            run1='umask'                                   # Example 1
            why2="The -S option shows the permissions new items may receive, in letters."   # Explanation 2
            run2='umask -S' ;;                             # Example 2
    esac                                                   # End of the case statement
}                                                          # End of the function
# ---------------- Guided exercises ----------------

guided_step() {                                            # Run one guided exercise
    local number=$1 explanation=$2 expected=$3 words typed output   # Arguments and variables
    line                                                   # Draw a divider
    echo "${bold}Guided exercise $number of 2:${reset} $explanation"   # Explain the command
    echo "Type this command:  $expected"                   # Show what to type
    echo "(skip = next step, back = command menu)"         # Shortcuts
    while true; do                                         # Repeat until handled
        ask "bashlab:${PWD##*/}\$ "                        # Shell-like prompt
        read -r -a words <<< "$answer"                     # Split into words
        typed="${words[*]}"                                # Tidy the spacing
        case $typed in                                     # Decide what to do
            back) return 2 ;;                              # Leave the lesson
            skip) return 1 ;;                              # Skip, so not completed
            "$expected")                                   # Correct command typed
                if output=$(eval "$typed" 2>&1); then      # Run in a subshell and capture output
                    echo "Output:"                         # Label the result
                    [[ -n $output ]] && echo "$output"     # Show it if there is any
                    good "The command succeeded."          # Immediate praise
                    return 0                               # Step completed
                fi                                         # Otherwise it failed
                ((failures++))                             # Record the failure
                echo "$output"                             # Show the real error message
                error "The command failed."                # Immediate feedback
                explain_failure "$output" ;;               # Give advice
            "${expected%% *}" | "${expected%% *} "*)       # Right command, wrong details
                ((failures++))                             # Record the mistake
                error "Right command, but check the options, spaces and quotes." ;;   # Feedback
            *)                                             # Wrong command
                ((failures++))                             # Record the mistake
                error "This exercise uses '${expected%% *}'." ;;   # Feedback
        esac                                               # End of case
    done                                                   # End of loop
}                                                          # End of function

teach() {                                                  # Teach one command
    local result first second                              # Exit codes of the two steps
    load_lesson "$1"                                       # Load text and examples
    line                                                   # Draw a divider
    echo "${bold}LESSON: $1${reset} - $about"              # Introduce the command
    guided_step 1 "$why1" "$run1"                          # First exercise
    first=$?                                               # Remember how it ended
    (( first == 2 )) && return                             # Learner chose back
    guided_step 2 "$why2" "$run2"                          # Second exercise
    second=$?                                              # Remember how it ended
    (( second == 2 )) && return                            # Learner chose back
    if (( first == 0 && second == 0 )); then               # Both completed
        guided_done[$1]=1                                  # Record progress
        good "Lesson '$1' completed."                      # Tell the learner
    fi                                                     # End of check
    ask "Press Enter to continue..."                       # Pause
}                                                          # End of function
# ---------------- Practical exercises ----------------

load_task() {                                              # Load a challenge: task, model answer, state check
    check=""                                               # Empty means compare the printed output
    case $1 in                                             # Choose by command
        pwd) task="Print the physical path of the current directory."; solution='pwd -P' ;;   # pwd task
        ls) task="List everything here, including hidden names and the . and .. entries."; solution='ls -a' ;;   # ls task
        cd) task="Move into the directory dir2."; solution='cd dir2'; check='pwd' ;;   # cd task
        find) task="Search from here (.) for items named file3.txt."; solution='find . -name file3.txt' ;;   # find task
        mkdir) task="Create results/week1 using one command."; solution='mkdir -p results/week1'; check='find . -type d | sort' ;;   # mkdir task
        touch) task="Create an empty file called data.txt."; solution='touch data.txt'; check='ls -A; cat data.txt' ;;   # touch task
        cp) task="Copy file2.txt to a new file called backup.txt."; solution='cp file2.txt backup.txt'; check='ls -A; cat backup.txt' ;;   # cp task
        mv) task="Rename file1.txt to renamed.txt."; solution='mv file1.txt renamed.txt'; check='ls -A' ;;   # mv task
        rm) task="Delete the directory dir2 and everything inside it."; solution='rm -r dir2'; check='ls -A' ;;   # rm task
        grep) task="Count the lines of file2.txt that contain the letter e."; solution='grep -c e file2.txt' ;;   # grep task
        sed) task="Print only line 5 of file2.txt."; solution="sed -n '5p' file2.txt" ;;   # sed task
        awk) task="Print each line of file2.txt after its line number and one space."; solution="awk '{print NR, \$0}' file2.txt" ;;   # awk task
        cut) task="Show the first four characters of each line of file2.txt."; solution='cut -c 1-4 file2.txt' ;;   # cut task
        tr) task="Show file2.txt with every letter a changed to A."; solution='tr a A < file2.txt' ;;   # tr task
        chmod) task="Let the owner read and write file1.txt, and give nobody else any access."; solution='chmod 600 file1.txt'; check='stat -c %a file1.txt' ;;   # chmod task
        chown) task="Set the owner of file1.txt to user ID $(id -u) and report what happened."; solution="chown -v $(id -u) file1.txt" ;;   # chown task
        stat) task="Show only the permission number, a space, then the name of file2.txt."; solution="stat -c '%a %n' file2.txt" ;;   # stat task
        umask) task="Set the mask to remove all access for group and others from new items."; solution='umask 077'; check='umask' ;;   # umask task
    esac                                                   # End of case
}                                                          # End of function

is_safe() {                                                # Block commands that could do harm
    local cmd=$1 text=$2 quote="" c i word words           # Required command, input and scanner variables
    [[ $cmd == tr ]] && text=${text%< file2.txt}           # Allow the one redirection tr needs
    for (( i = 0; i < ${#text}; i++ )); do                 # Examine each character
        c=${text:i:1}                                      # Current character
        if [[ -n $quote ]]; then                           # Inside quotes
            if [[ $c == "$quote" ]]; then                  # Closing quote
                quote=""                                   # Leave quoted text
            elif [[ $quote == '"' && '$`\' == *"$c"* ]]; then   # Expansion inside double quotes
                return 1                                   # Unsafe
            fi                                             # End of quoted checks
        elif [[ $c == "'" || $c == '"' ]]; then            # Opening quote
            quote=$c                                       # Remember which quote
        elif [[ ';&|<>(){}$`\~' == *"$c"* ]]; then         # Unquoted shell operator
            return 1                                       # Unsafe
        fi                                                 # End of character checks
    done                                                   # End of scan
    [[ -z $quote ]] || return 1                            # Quotes must be closed
    case $cmd in                                           # Extra rules for powerful commands
        find) [[ $text != *-exec* && $text != *-ok* && $text != *-delete* && $text != *-fp* && $text != *-fls* ]] ;;   # No actions that change things
        awk) [[ $text != *system* && $text != *'|'* && $text != *'>'* && $text != *-f* ]] ;;   # No programs or file writing
        mkdir | touch | cp | mv | rm | chmod | chown)      # Commands that change files
            read -r -a words <<< "${text//[\"\']/}"        # Split with quotes removed
            for word in "${words[@]}"; do                  # Check each argument
                [[ $word != /* && $word != *..* && $word != *=/* && $word != -t* ]] || return 1   # Stay in the folder
            done ;;                                        # End of argument checks
    esac                                                   # Status of the last test is returned
}                                                          # End of function

fresh_workspace() {                                        # Build a clean folder for one task
    [[ -d $1 ]] && chmod -R u+rwX "$1"                     # Make sure old contents can be removed
    rm -rf -- "$1"                                         # Remove only this task's old workspace
    mkdir -p "$1" && ( cd "$1" && create_examples && touch .hidden )   # Add the starting files
}                                                          # End of function

attempt() {                                                # Run command $2 inside folder $1
    (                                                      # Subshell keeps BashLab where it is
        cd "$1" || exit 1                                  # Enter the task folder
        sed() { command sed --sandbox "$@"; }              # Stop sed running programs or writing files
        eval "$2" 2>&1                                     # Run the command
        status=$?                                          # Remember success or failure
        if [[ -n $check ]]; then                           # Some tasks check the resulting state
            echo "@@STATE@@"                               # Separator
            eval "$check" 2>&1                             # Describe the state
        fi                                                 # End of check
        exit $status                                       # Report the command's status
    )                                                      # End of subshell
}                                                          # End of function

practical_task() {                                         # Let the learner solve one task
    local cmd=$1 space="exercises/$1" words typed expected result shown status   # Variables
    load_task "$cmd"                                       # Load the challenge
    line                                                   # Draw a divider
    echo "${bold}CHALLENGE ($cmd):${reset} $task"          # Present the task
    echo "(hint, solution, skip, back)"                    # Available words
    while true; do                                         # Repeat until solved or left
        fresh_workspace "$space"                           # Prepare for the model answer
        expected=$(attempt "$space" "$solution")           # Work out the correct result
        fresh_workspace "$space"                           # Prepare for the learner
        ask "bashlab:$space\$ "                            # Prompt for a command
        read -r -a words <<< "$answer"                     # Split into words
        typed="${words[*]}"                                # Tidy the spacing
        case $typed in                                     # Handle special words first
            back) return 2 ;;                              # Leave practical mode
            skip) return 1 ;;                              # Next task
            hint) echo "Hint: use '$cmd'; the model answer has ${#solution} characters."; continue ;;   # Small clue
            solution) echo "Model answer: $solution (type skip to move on, or try it)"; continue ;;   # Reveal
        esac                                               # End of special words
        if [[ ${words[0]} != "$cmd" ]]; then               # Wrong command
            error "Solve this task with '$cmd'."           # Feedback
        elif ! is_safe "$cmd" "$typed"; then               # Risky input
            error "That uses symbols or paths not allowed in practice mode."   # Feedback
        else                                               # Safe to run
            result=$(attempt "$space" "$typed")            # Run it
            status=$?                                      # Keep its status
            shown=${result%%@@STATE@@*}                    # Output printed by the command
            [[ -n $shown ]] && echo "$shown"               # Show that output
            if (( status != 0 )); then                     # Command failed
                error "The command failed (exit status $status)."   # Immediate feedback
                explain_failure "$shown"                   # Give advice
            elif [[ -n $check && ${result#*@@STATE@@} == "${expected#*@@STATE@@}" || -z $check && $result == "$expected" ]]; then   # Correct result
                good "Correct! You solved it."             # Praise
                practical_done[$cmd]=1                     # Record progress
                return 0                                   # Task finished
            else                                           # Ran, but wrong result
                error "It ran, but the result is not what the task asks."   # Feedback
            fi                                             # End of result checks
        fi                                                 # End of input checks
        ((failures++))                                     # Count the unsuccessful attempt
    done                                                   # End of loop
}                                                          # End of function

# ---------------- Menus ----------------

module_menu() {                                            # Command menu for module number $1
    local index=$1 i cmd mark commands                     # Variables
    read -r -a commands <<< "${module_commands[index]}"    # Commands in this module
    while true; do                                         # Show until back
        line                                               # Draw a divider
        echo "${bold}MODULE $((index + 1)): ${modules[index]}${reset}"   # Title
        (( index == 0 )) && echo "Paths starting with / are absolute; others start from where you are."   # Topic note
        for i in "${!commands[@]}"; do                     # List the commands
            mark=""                                        # No mark by default
            [[ -n ${guided_done[${commands[i]}]} ]] && mark="[completed - choose to revisit]"   # Completed mark
            echo "  $((i + 1))) ${commands[i]} $mark"      # Numbered choice
        done                                               # End of list
        echo "  p) Practical exercise mode"                # Practice choice
        echo "  b) Back to main menu"                      # Back choice
        ask "Your choice: "                                # Read choice
        if [[ $answer == "b" ]]; then                      # Back
            return                                         # Leave the module
        elif [[ $answer == "p" ]]; then                    # Practical mode
            for cmd in "${commands[@]}"; do                # One task per command
                practical_task "$cmd"                      # Run the task
                (( $? == 2 )) && break                     # Stop if learner chose back
            done                                           # End of tasks
        elif [[ $answer =~ ^[1-9]$ ]] && (( answer <= ${#commands[@]} )); then   # Valid number
            teach "${commands[answer - 1]}"                # Open the lesson
        else                                               # Invalid
            error "'$answer' is not a valid choice."       # Feedback
        fi                                                 # End of choice
    done                                                   # End of loop
}                                                          # End of function

main_menu() {                                              # Top-level menu
    local i celebrated=""                                  # Counter and completion flag
    while true; do                                         # Show until quit
        line                                               # Draw a divider
        echo "${bold}MAIN MENU${reset} - choose a module"  # Heading
        for i in "${!modules[@]}"; do                      # List modules
            echo "  $((i + 1))) ${modules[i]}"             # Numbered module
        done                                               # End of list
        echo "  s) Progress summary"                       # Summary choice
        echo "  q) Quit"                                   # Exit choice
        ask "Your choice: "                                # Read choice
        case $answer in                                    # Act on it
            [1-4]) module_menu $((answer - 1)) ;;          # Open a module
            s) progress ;;                                 # Show progress
            q) finish ;;                                   # Clean exit
            *) error "'$answer' is not a valid choice." ;; # Feedback
        esac                                               # End of case
        if [[ -z $celebrated ]] && (( ${#guided_done[@]} == total && ${#practical_done[@]} == total )); then   # All finished
            progress                                       # Show the summary
            good "You finished BashLab! You can revisit any lesson."   # Congratulate
            celebrated=yes                                 # Show this only once
        fi                                                 # End of check
    done                                                   # End of loop
}                                                          # End of function
# ---------------- Main program ----------------

welcome                                                    # Welcome screen
trap 'echo; finish' INT                                    # Ctrl+C also exits cleanly
setup_directory                                            # Create and enter the practice folder
create_examples                                            # Silently create the example files
echo "You are now working in: $PWD"                        # Confirm location
main_menu                                                  # Start learning
