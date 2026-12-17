# BashLab: An Interactive Linux Command-Line Learning Environment

BashLab is an offline, terminal-based tutorial that teaches beginners basic Linux commands through guided exercises and practical challenges. It was developed for the Master of Science in Bioinformatics Bio-Unix and Shell Scripting Group Project 2026 at Makerere University, Uganda.

## Requirements

- Linux, or Windows with WSL
- Bash 4 or newer (check with `bash --version`)
- Standard GNU tools (`grep`, `sed`, `awk`, `find`, `stat` and others)

No internet connection, installation or administrator rights are needed on a standard Linux system.

## Getting started

```bash
bash bash_tutorial.sh
```

1. Enter a name for your practice directory. Use a new or empty directory, or one BashLab created earlier.
2. Choose a module from the main menu.
3. Choose a command, or `p` for practical exercises.

BashLab creates the practice directory inside the folder you run it from.

## Learning modules

| Module | Commands |
|---|---|
| 1. Linux file system and paths | `pwd`, `ls`, `cd`, `find` |
| 2. Files and directories | `mkdir`, `touch`, `cp`, `mv`, `rm` |
| 3. Text processing | `grep`, `sed`, `awk`, `cut`, `tr` |
| 4. File permissions | `chmod`, `chown`, `stat`, `umask` |

## Learning modes

**Guided exercises.** Each command has two examples with explanations. Type the command exactly as shown to see its output.

**Practical exercises.** You are given a task and write the command yourself. Answers are checked by their result.

## Controls

| Input | Where | Action |
|---|---|---|
| `1` to `5` | Menus | Select a module or command |
| `p` | Module menu | Start practical exercises |
| `s` | Main menu | Show the progress summary |
| `b` | Module menu | Return to the main menu |
| `q` | Main menu | Quit |
| `skip` | Exercises | Go to the next exercise |
| `back` | Exercises | Return to the module menu |
| `hint`, `solution` | Practical exercises | Get help |
| Ctrl+C or Ctrl+D | Anywhere | Show the summary and exit |

## Practice files

```
your_directory/
├── file1.txt        (empty)
├── file2.txt        (10 animal names)
├── dir1/
├── dir2/
│   └── file3.txt    (10 plant names)
└── exercises/       (created by practical mode)
```

A hidden `.bash_tutorial` file marks the directory as a BashLab folder.

Your files are kept when you exit. Each folder inside `exercises/` is reset when you attempt that challenge again, so do not store your own work there.

## Progress

Progress lasts for the current session only. Practice files remain after you quit, but completion marks start again on the next run.

A guided lesson counts as complete when both examples succeed without being skipped.

## Safety

Guided mode runs only the command shown. Practical mode blocks command chaining and other risky input. These checks protect beginners from common mistakes but are not a full security sandbox. Do not run BashLab as `root`.

## Troubleshooting

| Problem | Solution |
|---|---|
| `declare: -A: invalid option` | Your Bash is older than version 4. |
| "holds other files" message | Choose a new or empty directory name. |
| `$'\r': command not found` | The file has Windows line endings. Run `sed -i 's/\r$//' bash_tutorial.sh`. |

## Authors

| Name | Student number | Registration number | Email |
|---|---|---|---|
| Momodou Jallow| 2600723463 | 2026/HD07/23463X | galleh.mj@gmail.com|
| Logose Doreen Sandra | 2600723475| 2026/HD07/23475U | logosedoreensandra@gmail.com|
| David Nkurunziza| 2600732310 | 2026/HD07/32310U| davidkizere@gmail.com|
