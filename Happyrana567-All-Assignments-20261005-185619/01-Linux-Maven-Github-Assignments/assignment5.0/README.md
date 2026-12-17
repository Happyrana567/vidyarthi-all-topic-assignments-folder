## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# Assignment 5.0
# Linux Shell Scripting – Template Engine & Text Editor Utility

---

# Table of Contents

1. Introduction
2. Assignment Objectives
3. Technologies Used
4. Linux Commands Used
5. Project Directory Structure
6. Part A – Template Engine
7. Theory of Template Engine
8. Workflow of Template Engine
9. Script Explanation
10. Execution Steps
11. Testing
12. Sample Output
13. Conclusion

---

# Introduction

This assignment focuses on developing two Linux shell scripting utilities.

The first utility is a Template Engine that reads a template file and dynamically replaces placeholders using variables passed through the command line.

The second utility is a Text Editor command-line tool capable of performing multiple editing operations on text files such as adding lines, deleting lines, replacing words, and inserting words.

The objective of this assignment is to strengthen Bash scripting concepts while learning practical Linux text-processing utilities such as sed, parameter expansion, command-line arguments, loops, and file manipulation.

---

# Assignment Objectives

## Part A

Develop a Template Engine capable of:

- Reading a template file
- Accepting unlimited key=value arguments
- Replacing placeholders
- Printing the final generated content

Example:

Template

```
{{fname}} is trainer of {{topic}}
```

Command

```bash
./templateEngine.sh trainer.template fname=Happy topic=Linux
```

Output

```
Happy is trainer of Linux
```

---

## Part B

Develop a Linux Text Editor Utility capable of

- Adding a line at top
- Adding a line at bottom
- Adding a line at any position
- Replacing first occurrence
- Replacing all occurrences
- Inserting words
- Deleting a line
- Deleting line containing a word

---

# Technologies Used

- Ubuntu Linux
- Bash Shell
- GNU sed
- Nano Editor
- Linux Command Line

---

# Linux Commands Used

| Command | Purpose |
|----------|----------|
| chmod | Make script executable |
| cat | Display file contents |
| sed | Text replacement and editing |
| echo | Print output |
| touch | Create files |
| nano | Edit files |
| shift | Remove first command-line argument |
| for | Iterate through arguments |

---

# Project Directory Structure

```
assignment5.0/
│
├── templateEngine.sh
├── otTextEditor
├── trainer.template
├── test.txt
└── assignment_5.0_readme.md
```

---

# Part A – Template Engine

## What is a Template Engine?

A Template Engine is a software component that generates dynamic text by replacing placeholders with actual values.

Instead of writing the same content repeatedly, placeholders are inserted inside a template.

Example

```
Hello {{name}}

Welcome to {{company}}
```

Variables supplied during execution replace the placeholders.

Result

```
Hello Happy

Welcome to DevOps Ninja
```

Template Engines are widely used in

- Email generation
- HTML generation
- Kubernetes YAML generation
- Terraform configuration
- Helm Charts
- Configuration management
- CI/CD Pipelines

---

# Working Principle

Step 1

Read the template file.

```
{{fname}} is trainer of {{topic}}
```

↓

Step 2

Read command-line variables.

```
fname=Happy

topic=Linux
```

↓

Step 3

Extract

```
key = fname

value = Happy
```

↓

Step 4

Replace

```
{{fname}}
```

↓

```
Happy
```

↓

Step 5

Print final output.

```
Happy is trainer of Linux
```

---

# Flow Diagram

```
          Template File

{{fname}} is trainer of {{topic}}

                │

                ▼

        templateEngine.sh

                │

     Read command-line arguments

                │

      fname=Happy

      topic=Linux

                │

                ▼

 Replace placeholders dynamically

                │

                ▼

 Happy is trainer of Linux
```

---

# Script Explanation

The script begins with

```bash
#!/bin/bash
```

which tells Linux to execute the script using the Bash shell.

The first command-line argument is treated as the template filename.

```
templateFile="$1"
```

The script checks whether the template file exists.

```
if [[ ! -f "$templateFile" ]]
```

If the file does not exist, execution stops with an error.

The template file is then read into memory.

```
content=$(cat "$templateFile")
```

The command

```
shift
```

removes the template filename from the argument list.

Only key=value pairs remain.

The script loops through every remaining argument.

```
for arg in "$@"
```

For every variable

```
fname=Happy
```

the key is extracted using

```
${arg%%=*}
```

Result

```
fname
```

The value is extracted using

```
${arg#*=}
```

Result

```
Happy
```

Finally sed replaces every placeholder.

```
{{fname}}

↓

Happy
```

The modified content is printed on the screen.

---

# Steps to Execute

Create template.

```bash
nano trainer.template
```

Add

```
{{fname}} is trainer of {{topic}}
```

Save.

Create script.

```bash
nano templateEngine.sh
```

Make executable.

```bash
chmod +x templateEngine.sh
```

Run

```bash
./templateEngine.sh trainer.template fname=Happy topic=Linux
```

---

# Sample Output

Input

```
{{fname}} is trainer of {{topic}}
```

Command

```bash
./templateEngine.sh trainer.template fname=Happy topic=Linux
```

Output

```
Happy is trainer of Linux
```

---

# Concepts Learned

During Part A the following concepts were learned.

- Command-line arguments
- Bash variables
- Parameter Expansion
- Loops
- Dynamic text replacement
- sed
- File handling
- String manipulation

---

# Conclusion

The Template Engine successfully generated dynamic output by replacing placeholders with user-supplied values. This demonstrates how Bash scripting can automate repetitive text generation tasks. The concepts learned in this section are commonly used in DevOps for configuration management, deployment automation, YAML generation, and Infrastructure as Code templates.

---

# Detailed Execution of Part A – Template Engine

This section demonstrates the complete execution process of the Template Engine utility, from project setup to successful placeholder replacement.

---

# Step 1 – Create Project Directory

Navigate to the assignment directory.

```bash
cd ~/assignment
```

Create a new directory.

```bash
mkdir assignment5.0
```

Move into the directory.

```bash
cd assignment5.0
```

---

# Step 2 – Create Required Files

Create the required files.

```bash
touch templateEngine.sh
touch trainer.template
touch assignment_5.0_readme.md
```

Make the shell script executable.

```bash
chmod +x templateEngine.sh
```

Verify the files.

```bash
ls -l
```

Expected Output

```
assignment_5.0_readme.md
templateEngine.sh
trainer.template
```

---

# Step 3 – Create Template File

Open the template.

```bash
nano trainer.template
```

Write

```
{{fname}} is trainer of {{topic}}
```

Save the file.

---

# Step 4 – Develop the Script

The Template Engine script follows these major phases.

### Phase 1

Read the template filename.

```
templateFile="$1"
```

---

### Phase 2

Verify the template exists.

```
if [[ ! -f "$templateFile" ]]
```

If the file is missing, the script terminates with an error.

---

### Phase 3

Read template contents.

```
content=$(cat "$templateFile")
```

Example

Template

```
{{fname}} is trainer of {{topic}}
```

Variable

```
content
```

contains

```
{{fname}} is trainer of {{topic}}
```

---

### Phase 4

Remove the first command-line argument.

```
shift
```

Initially

```
$1 trainer.template

$2 fname=Happy

$3 topic=Linux
```

After shift

```
$1 fname=Happy

$2 topic=Linux
```

This allows processing only the key=value arguments.

---

### Phase 5

Loop through every argument.

```
for arg in "$@"
```

Iteration 1

```
fname=Happy
```

Iteration 2

```
topic=Linux
```

The loop automatically supports any number of variables.

---

### Phase 6

Extract Key

```
key="${arg%%=*}"
```

Example

```
fname=Happy
```

becomes

```
fname
```

This is called **Parameter Expansion**.

It removes everything from the first "=" onward.

---

### Phase 7

Extract Value

```
value="${arg#*=}"
```

Example

```
fname=Happy
```

becomes

```
Happy
```

This removes everything before "=".

---

### Phase 8

Replace Placeholder

```
content=$(echo "$content" | sed "s|{{${key}}}|${value}|g")
```

Suppose

```
content

{{fname}} is trainer of {{topic}}
```

First iteration

```
key=fname

value=Happy
```

Result

```
Happy is trainer of {{topic}}
```

Second iteration

```
key=topic

value=Linux
```

Result

```
Happy is trainer of Linux
```

---

### Phase 9

Print Final Output

```
echo "$content"
```

Output

```
Happy is trainer of Linux
```

---

# Internal Working of sed

The replacement command

```bash
sed "s|{{${key}}}|${value}|g"
```

consists of four parts.

```
s

Search command
```

```
{{${key}}}

Text to search
```

```
${value}

Replacement text
```

```
g

Replace every occurrence.
```

Example

Input

```
Welcome {{fname}}

Good Morning {{fname}}
```

Output

```
Welcome Happy

Good Morning Happy
```

Without the **g** option only the first occurrence would be replaced.

---

# Why "|" instead of "/"?

Most sed examples use

```bash
sed "s/old/new/g"
```

This assignment uses

```bash
sed "s|old|new|g"
```

because replacement values may contain "/" characters.

Example

```
/usr/local/bin
```

Using "|" avoids escaping forward slashes and improves readability.

---

## Execution Evidence

The following screenshot verifies the completed Template Engine execution using the actual `templateEngine.sh` and `trainer.template` files.

![Part A — Template Engine Execution](screenshots/part-a-template-engine.png)

# Testing the Script

## Test Case 1

Template

```
{{fname}} is trainer of {{topic}}
```

Command

```bash
./templateEngine.sh trainer.template fname=Happy topic=Linux
```

Output

```
Happy is trainer of Linux
```

Result

PASS

---

## Test Case 2

Template

```
{{fname}} is trainer of {{topic}}
```

Command

```bash
./templateEngine.sh trainer.template fname=Sandeep topic=AWS
```

Output

```
Sandeep is trainer of AWS
```

Result

PASS

---

## Test Case 3

Template

```
Welcome {{fname}}

Today's topic is {{topic}}

Good Luck {{fname}}
```

Command

```bash
./templateEngine.sh trainer.template fname=Happy topic=DevOps
```

Output

```
Welcome Happy

Today's topic is DevOps

Good Luck Happy
```

Result

PASS

---

## Test Case 4

Command

```bash
./templateEngine.sh
```

Output

```
Usage: ./templateEngine.sh <template-file> key=value [key=value ...]
```

Result

PASS

---

## Test Case 5

Command

```bash
./templateEngine.sh sample.template fname=Happy
```

Output

```
Error: Template file 'sample.template' not found.
```

Result

PASS

---

# Practical Applications of Template Engine

Template engines are extensively used in DevOps and Cloud Engineering.

Examples include:

- Kubernetes YAML generation
- Docker Compose generation
- Terraform variable substitution
- Ansible inventory generation
- CI/CD pipeline configuration
- Email template generation
- HTML page generation
- Configuration management
- Infrastructure automation
- Dynamic documentation generation

---

# Concepts Learned

During Part A, the following Bash concepts were learned:

- Bash Variables
- Positional Parameters
- Command-Line Arguments
- File Validation
- Parameter Expansion
- Loops
- String Manipulation
- sed Stream Editor
- Dynamic Placeholder Replacement
- Shell Script Execution
- File Reading
- Bash Functions
- Error Handling
- Linux Permissions
- Bash Automation

---

# Interview Questions

### What is a Template Engine?

A Template Engine generates dynamic text by replacing placeholders with actual values provided during execution.

---

### What is Parameter Expansion?

Parameter Expansion is a Bash feature used to manipulate strings stored in variables without calling external commands.

---

### What does shift do?

The shift command removes the first positional parameter and shifts the remaining arguments one position to the left.

---

### Why was sed used?

sed performs efficient in-place and stream-based text replacement, making it ideal for template processing.

---

### Why was the g option used?

The g (global) flag replaces every occurrence of a placeholder instead of only the first occurrence.

---

# Summary

The Template Engine successfully demonstrates how Bash scripting can automate dynamic text generation using template files and command-line variables. It combines Linux file handling, parameter expansion, loops, and the powerful sed utility to create reusable and scalable text-generation workflows. These concepts are widely used in modern DevOps practices for configuration management, infrastructure automation, and deployment pipelines.

---
---

# Part B – Linux Text Editor Utility

## Introduction

The second part of this assignment focuses on developing a command-line Text Editor Utility using Bash Shell Scripting. The objective is to perform common text editing operations directly from the Linux terminal without opening an interactive editor such as Nano or Vim.

The utility accepts command-line arguments and performs different operations on a text file based on the command provided by the user.

The project demonstrates the power of Bash scripting combined with the GNU Stream Editor (`sed`) to automate text manipulation tasks.

---

# Objective of Part B

Develop a Linux shell script capable of performing the following operations:

- Add a line at the beginning of a file
- Add a line at the end of a file
- Insert a line at a specific line number
- Replace the first occurrence of a word
- Replace all occurrences of a word
- Insert a word between two existing words
- Delete a line by line number
- Delete every line containing a specific word

---

# What is a Text Editor Utility?

A Text Editor Utility is a program that modifies text files without requiring manual editing.

Instead of opening a text editor and making changes manually, commands are executed directly from the terminal.

For example

Instead of

```
nano test.txt
```

editing manually,

we simply execute

```bash
./otTextEditor addLineTop test.txt Ubuntu
```

and the file is modified automatically.

This type of automation is widely used in DevOps, Linux Administration, Cloud Computing and Configuration Management.

---

# Why is a Text Editor Utility Important?

System Administrators and DevOps Engineers frequently automate configuration changes.

Examples include

- Editing nginx.conf
- Updating Apache configuration
- Modifying Kubernetes YAML files
- Editing Docker Compose files
- Updating Jenkins configuration
- Changing application.properties
- Editing SSH configuration
- Updating inventory files

Rather than editing manually, scripts perform modifications automatically.

---

# Linux Utility Used

This assignment primarily uses

```
sed
```

which stands for

**Stream Editor**

A Stream Editor processes text line-by-line and performs operations such as

- Searching
- Replacing
- Deleting
- Inserting
- Appending

without opening the file in an editor.

---

# Working Principle

```
          User

            │

            ▼

./otTextEditor Command

            │

      Read Operation

            │

     Read File Name

            │

 Execute Required sed Command

            │

     Modify File Content

            │

            ▼

      Updated File
```

---

# Execution Steps

## Step 1

Navigate to assignment directory.

```bash
cd ~/assignment/assignment5.0
```

---

## Step 2

Create the script.

```bash
touch otTextEditor
```

---

## Step 3

Provide execute permission.

```bash
chmod +x otTextEditor
```

---

## Step 4

Create a test file.

```bash
touch test.txt
```

---

## Step 5

Open the script.

```bash
nano otTextEditor
```

Paste the script.

Save.

Exit.

---

# Operation 1

## Add Line at Top

### Command

```bash
./otTextEditor addLineTop test.txt Ubuntu
```

### Internal Working

The script executes

```bash
sed -i "1i Ubuntu" test.txt
```

Explanation

```
1

First line
```

```
i

Insert
```

Result

Before

```
Linux

AWS

Docker
```

After

```
Ubuntu

Linux

AWS

Docker
```

---

# Operation 2

## Add Line at Bottom

Command

```bash
./otTextEditor addLineBottom test.txt Kubernetes
```

Working

```
echo "Kubernetes" >> test.txt
```

The

```
>>
```

operator appends text to the end of the file.

Before

```
Linux

AWS
```

After

```
Linux

AWS

Kubernetes
```

---

# Operation 3

## Add Line at Specific Position

Command

```bash
./otTextEditor addLineAt test.txt 3 Jenkins
```

Working

```
sed -i "3i Jenkins" test.txt
```

Explanation

```
3

Third line
```

```
i

Insert
```

Before

```
Ubuntu

Linux

AWS

Docker
```

After

```
Ubuntu

Linux

Jenkins

AWS

Docker
```

---

## Execution Evidence

The following screenshot provides execution evidence for `addLineTop`, `addLineBottom`, and `addLineAt`.

![Part B — Line Operations](screenshots/part-b-text-editor-lines.png)

# Operation 4

## Replace First Occurrence

Command

```bash
./otTextEditor updateFirstWord test.txt Linux RHEL
```

Working

```bash
sed -i "0,/Linux/s//RHEL/" test.txt
```

Explanation

```
0,

Search from beginning.
```

```
/Linux/

Search pattern.
```

```
s

Substitute.
```

Only the first occurrence is replaced.

Example

Before

```
Linux

AWS

Linux

Docker
```

After

```
RHEL

AWS

Linux

Docker
```

---

# Operation 5

## Replace All Occurrences

Command

```bash
./otTextEditor updateAllWords test.txt Linux Ubuntu
```

Working

```bash
sed -i "s/Linux/Ubuntu/g" test.txt
```

Explanation

```
g

Global replacement.
```

Before

```
Linux

AWS

Linux

Docker

Linux
```

After

```
Ubuntu

AWS

Ubuntu

Docker

Ubuntu
```

---

# Operation 6

## Insert Word

Command

```bash
./otTextEditor insertWord test.txt love Linux learning
```

Working

The script searches

```
love Linux
```

and changes it to

```
love learning Linux
```

Example

Before

```
I love Linux
```

After

```
I love learning Linux
```

This demonstrates pattern matching and replacement using sed.

---

## Execution Evidence

The following screenshot provides execution evidence for `updateFirstWord`, `updateAllWords`, and `insertWord`.

![Part B — Update and Insert Operations](screenshots/part-b-text-editor-update-insert.png)

# Operation 7

## Delete Line

Command

```bash
./otTextEditor deleteLine test.txt 3
```

Working

```bash
sed -i "3d" test.txt
```

Explanation

```
d

Delete line
```

Before

```
Ubuntu

Linux

AWS

Docker
```

After

```
Ubuntu

Linux

Docker
```

---

# Operation 8

## Delete Line Containing Word

Command

```bash
./otTextEditor deleteLineContainingWord test.txt Docker
```

Working

```bash
sed -i "/Docker/d" test.txt
```

The script searches every line.

If the word

```
Docker
```

is found,

that entire line is deleted.

Before

```
Ubuntu

Linux

Docker

AWS

Docker Compose

Kubernetes
```

After

```
Ubuntu

Linux

AWS

Kubernetes
```

---

## Execution Evidence

The following screenshot provides execution evidence for `deleteLine` and `deleteLineContainingWord`.

![Part B — Delete Operations](screenshots/part-b-text-editor-delete.png)

# Complete Testing Summary

| Command | Status |
|----------|--------|
| addLineTop | PASS |
| addLineBottom | PASS |
| addLineAt | PASS |
| updateFirstWord | PASS |
| updateAllWords | PASS |
| insertWord | PASS |
| deleteLine | PASS |
| deleteLineContainingWord | PASS |

All required commands executed successfully.

---

# Linux Commands Used

| Command | Purpose |
|----------|----------|
| sed | Edit text files |
| echo | Append text |
| chmod | Make script executable |
| cat | Display file |
| nano | Edit files |
| touch | Create files |

---

# Concepts Learned

This assignment helped understand

- Bash Shell Scripting
- Case Statement
- Positional Parameters
- Linux Text Processing
- GNU sed
- File Manipulation
- Pattern Matching
- Stream Editing
- String Replacement
- Command-Line Utilities
- Automation
- Linux File Editing

---

# Real World Applications

The same concepts are used for

- Editing nginx.conf
- Updating Apache configuration
- Modifying Kubernetes YAML
- Editing Docker Compose files
- Updating Jenkins configuration
- Modifying application.properties
- Infrastructure Automation
- CI/CD Pipelines
- Configuration Management
- Server Administration

---

# Interview Questions

## What is sed?

sed is a Linux Stream Editor used to search, replace, insert and delete text from files without opening them.

---

## What does -i mean?

The -i option edits the file in-place, permanently modifying the original file.

---

## Difference between i and a?

```
i

Insert before line.
```

```
a

Append after line.
```

---

## What does d do?

The d command deletes matching lines.

---

## What does g mean in sed?

The g option performs global replacement by replacing every occurrence instead of only the first occurrence.

---

# Summary

The Text Editor Utility successfully demonstrates how Bash scripting and the GNU Stream Editor (sed) can automate text file manipulation. The utility performs multiple editing operations through command-line arguments, eliminating the need for manual editing. These concepts are fundamental in Linux Administration, DevOps Engineering, Configuration Management, and Infrastructure Automation, where automated file modification is a common requirement.

---
---

# Code Walkthrough

This section provides a high-level overview of both scripts developed during this assignment.

---

# Template Engine Script Flow

```
User executes command

↓

Read template filename

↓

Verify file exists

↓

Read template contents

↓

Read key=value arguments

↓

Extract key and value

↓

Replace placeholders using sed

↓

Print generated output
```

---

# Text Editor Utility Flow

```
User executes command

↓

Read operation name

↓

Read filename

↓

Match operation using case statement

↓

Execute corresponding sed/echo command

↓

Modify file

↓

Display updated result
```

---

# Bash Concepts Used

The assignment combines multiple Bash scripting concepts.

| Concept | Description |
|----------|-------------|
| Shebang | Executes the script using Bash |
| Variables | Store filenames, commands and user input |
| Positional Parameters | Read command-line arguments |
| shift | Removes processed arguments |
| for Loop | Iterates through multiple arguments |
| Case Statement | Executes different commands based on user input |
| Parameter Expansion | Extracts key and value from key=value |
| Command Substitution | Stores command output in variables |
| Condition Statements | Validates files and input |
| sed | Performs text manipulation |
| echo | Displays output and appends data |

---

# Linux Commands Learned

During this assignment the following Linux commands were used.

| Command | Purpose |
|----------|----------|
| cat | Display file contents |
| nano | Edit files |
| touch | Create files |
| chmod | Make scripts executable |
| echo | Print text |
| sed | Search and edit text |
| ls | Display directory contents |
| cd | Change directory |

---

# Best Practices Followed

The following scripting practices were followed while developing the assignment.

- Proper directory structure
- Separate scripts for different utilities
- Meaningful file names
- Executable shell scripts
- Command-line argument handling
- Error handling for invalid input
- Simple and readable code
- Modular implementation using case statements
- Reusable shell scripting techniques
- Consistent naming conventions

---

# Error Handling

The scripts include basic validation to prevent unexpected behavior.

## Template Engine

Handled cases include:

- Missing template file
- Invalid filename
- Missing arguments

Example

```bash
./templateEngine.sh
```

Output

```
Usage: ./templateEngine.sh <template-file> key=value [key=value ...]
```

---

If the template file does not exist

```bash
./templateEngine.sh abc.template
```

Output

```
Error: Template file 'abc.template' not found.
```

---

## Text Editor Utility

If an invalid command is entered

```bash
./otTextEditor abc test.txt
```

Output

```
Invalid command.

Available Commands

addLineTop
addLineBottom
addLineAt
updateFirstWord
updateAllWords
insertWord
deleteLine
deleteLineContainingWord
```

This helps users identify supported operations.

---

# Advantages of Template Engine

- Dynamic content generation
- Eliminates repetitive typing
- Easy to maintain
- Supports unlimited variables
- Reusable templates
- Lightweight implementation
- Useful in DevOps automation
- Reduces manual errors

---

# Advantages of Text Editor Utility

- Fast text editing
- Command-line based automation
- Easy integration with shell scripts
- Useful for configuration management
- Saves administrative time
- Can be extended with additional features
- Supports automation in CI/CD pipelines

---

# Limitations

Current implementation has a few limitations.

Template Engine

- Does not generate an output file.
- Only prints generated content to the terminal.
- Placeholder names must exactly match the supplied keys.

Text Editor Utility

- Does not create automatic backups.
- Assumes valid input parameters.
- Limited to implemented operations.
- Does not support undo functionality.

These limitations can be addressed in future versions.

---

# Future Enhancements

The following improvements can be implemented.

## Template Engine

- Save generated output into a file
- Support default values
- Support nested placeholders
- Read values from a configuration file
- Generate YAML automatically
- Generate JSON automatically
- Generate HTML pages
- Generate Kubernetes manifests

---

## Text Editor Utility

Additional commands may include

- Copy line
- Move line
- Sort file
- Remove duplicate lines
- Convert text to uppercase
- Convert text to lowercase
- Count words
- Count characters
- Search text
- Replace using regular expressions
- Create automatic backup before editing
- Undo previous operation

---

# Real World DevOps Use Cases

The concepts learned in this assignment are directly applicable in DevOps environments.

Template Engine is commonly used for

- Helm Charts
- Kubernetes YAML generation
- Terraform templates
- Ansible templates
- Jenkins pipeline generation
- Docker Compose generation
- Configuration management
- Email automation

---

Text Editor Utility concepts are useful for

- Editing nginx.conf
- Updating Apache configuration
- Editing SSH configuration
- Modifying system configuration files
- Updating Docker Compose files
- Editing Kubernetes manifests
- Updating application.properties
- Automating server configuration

---

# Learning Outcomes

After completing Assignment 5, the following skills were gained.

- Bash scripting fundamentals
- Linux command-line programming
- File manipulation
- Stream editing using sed
- Parameter expansion
- Command-line argument handling
- String manipulation
- Dynamic template generation
- Automation using shell scripts
- Error handling
- Linux text processing
- Writing reusable utilities

---

# Conclusion

Assignment 5 provided hands-on experience in developing two practical Linux command-line utilities using Bash Shell Scripting.

The first utility, the Template Engine, demonstrated how dynamic content can be generated by replacing placeholders with user-supplied values. This concept is widely used in DevOps for configuration management, Infrastructure as Code (IaC), and deployment automation.

The second utility, the Text Editor, demonstrated how Linux text-processing tools such as `sed` can automate common editing tasks without opening an interactive text editor. Such automation is essential for system administrators and DevOps engineers who regularly modify configuration files across multiple servers.

Throughout this assignment, important Bash scripting concepts such as variables, loops, case statements, parameter expansion, command-line arguments, file handling, and stream editing were applied in a practical environment.

Overall, this assignment significantly improved understanding of Linux shell scripting and demonstrated how automation can simplify repetitive administrative tasks while increasing efficiency, consistency, and reliability.

---

# References

The following resources were referred to while completing this assignment.

- Linux Manual Pages (`man bash`)
- Linux Manual Pages (`man sed`)
- GNU Bash Documentation
- GNU sed Documentation
- Ubuntu Linux Documentation
- Shell Scripting Best Practices
- Linux Command Line Reference

---

# Acknowledgement

I would like to thank my trainer and the DevOps learning program for providing this assignment. It offered practical exposure to Bash scripting, Linux text processing, and automation techniques that are highly relevant in real-world DevOps and System Administration environments.

---

# End of Assignment 5.0
