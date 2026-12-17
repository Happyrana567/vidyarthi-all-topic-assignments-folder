## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# Assignment 1.2 - FileManager Utility

## Overview

This project is a Bash Shell Scripting utility named **FileManager.sh**. It performs various directory and file management operations using basic Linux commands.

**Note:** As per the assignment instructions, the `sed` command has **not** been used. All operations are implemented using basic Linux commands.

---

# Features

## Directory Operations

- Create a directory
- Delete a directory
- List directory contents
- List only files
- List only directories
- List all files and directories

---

## File Operations

- Create an empty file
- Create a file with initial content
- Append content to a file
- Add content at the beginning of a file
- Display first N lines of a file
- Display last N lines of a file
- Display content of a specific line
- Display content between a line range
- Move a file
- Copy a file
- Clear file contents
- Delete a file

---

# Technologies Used

- Bash Shell Scripting
- Linux Commands

---

# Linux Commands Used

- mkdir
- rmdir
- ls
- find
- touch
- echo
- cat
- head
- tail
- cp
- mv
- rm
- mktemp

---

# Usage

Give execute permission:

```bash
chmod +x FileManager.sh
```

Run the script:

```bash
./FileManager.sh <command> [arguments]
```

---

# Directory Commands

Create Directory

```bash
./FileManager.sh addDir /tmp dir1
```

Delete Directory

```bash
./FileManager.sh deleteDir /tmp dir1
```

List Directory Contents

```bash
./FileManager.sh listContent /tmp
```

List Only Files

```bash
./FileManager.sh listFiles /tmp
```

List Only Directories

```bash
./FileManager.sh listDirs /tmp
```

List All

```bash
./FileManager.sh listAll /tmp
```

---

# File Commands

Create Empty File

```bash
./FileManager.sh addFile /tmp/dir1 file1.txt
```

Create File with Content

```bash
./FileManager.sh addFile /tmp/dir1 file2.txt "Hello World"
```

Append Content

```bash
./FileManager.sh addContentToFile /tmp/dir1 file2.txt "Welcome to Linux"
```

Add Content at Beginning

```bash
./FileManager.sh addContentToFileBegining /tmp/dir1 file2.txt "First Line"
```

Show First N Lines

```bash
./FileManager.sh showFileBeginingContent /tmp/dir1 file2.txt 5
```

Show Last N Lines

```bash
./FileManager.sh showFileEndContent /tmp/dir1 file2.txt 5
```

Show Specific Line

```bash
./FileManager.sh showFileContentAtLine /tmp/dir1 file2.txt 2
```

Show Line Range

```bash
./FileManager.sh showFileContentForLineRange /tmp/dir1 file2.txt 2 5
```

Move File

```bash
./FileManager.sh moveFile /tmp/dir1/file2.txt /tmp/dir2/file2.txt
```

Copy File

```bash
./FileManager.sh copyFile /tmp/dir2/file2.txt /tmp/dir1/
```

Clear File Content

```bash
./FileManager.sh clearFileContent /tmp/dir1 file2.txt
```

Delete File

```bash
./FileManager.sh deleteFile /tmp/dir1 file2.txt
```

---

# Project Structure

```
assignment1.2/
│
├── FileManager.sh
└── README.md
```

---

# Learning Outcomes

After completing this assignment, I learned:

- Bash Shell Scripting
- Case Statement
- Positional Parameters
- File Handling
- Directory Handling
- Linux File Permissions
- Input Validation
- Basic Linux Commands
- File Manipulation
- Shell Script Execution

---

# Notes

- This project uses only basic Linux commands.
- The `sed` command has intentionally not been used as per the assignment requirement.
- Temporary files are created safely using `mktemp` while adding content at the beginning of a file.

---

# Author

**Happy Rana**

Cloud & DevOps Engineer (Learner)
