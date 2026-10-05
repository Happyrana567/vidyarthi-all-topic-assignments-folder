## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# Assignment 4 - OTSSH (Open Terminal SSH Utility)

## Overview

`otssh` is a Bash utility developed to simplify SSH connection management. Instead of remembering long SSH commands, users can save server connection details using a friendly name and later connect using that name.

The utility stores server information in a local database (`servers.db`) and supports adding, listing, updating, deleting, and connecting to remote Linux servers.

---

# Objective

Develop a command-line utility named **otssh** that provides the following features:

- Add SSH connection
- List saved SSH connections
- Display SSH connection details
- Update an existing SSH connection
- Delete an SSH connection
- Connect to a remote server using its saved name

---

# Features

- Store multiple SSH server configurations
- Support default and custom SSH ports
- Support SSH private key authentication
- Update existing server information
- Delete saved connections
- Connect using only the server name
- Display user-friendly error messages
- Prevent duplicate server names

---

# Project Structure

```
assignment4.0/
│
├── otssh
├── servers.db
└── README.md
```

---

# Database Structure

All server information is stored inside **servers.db**.

Each record is stored in the following format:

```
ServerName|Host|Username|Port|PrivateKey
```

Example:

```
server1|54.226.47.167|kirti|22|/home/happy123/Downloads/server1.pem
server2|54.81.170.182|kirti|2022|/home/happy123/Downloads/server2.pem
server3|13.222.184.251|ubuntu|2022|/home/happy123/Downloads/server3.pem
```

---

# Script Workflow

The utility performs the following sequence:

```
User Command
      │
      ▼
Argument Parsing
      │
      ▼
Selected Function
      │
      ▼
Read / Update servers.db
      │
      ▼
Display Result / Execute SSH
```

---

# Code Breakdown

## 1. Global Variables

```bash
DB_FILE="servers.db"
DEFAULT_PORT=22
```

- `DB_FILE` stores all server configurations.
- `DEFAULT_PORT` is used when the user does not specify a custom port.

---

## 2. usage()

Displays all supported commands and their syntax.

Example:

```
otssh -a -n server1 -h host -u user
otssh ls
otssh ls -d
otssh update
otssh rm
otssh server1
```

---

## 3. add_server()

### Purpose

Adds a new SSH connection into the database.

### Working

- Reads command-line arguments.
- Validates mandatory fields.
- Checks duplicate server names.
- Stores connection information in `servers.db`.

Example database entry:

```
server1|54.226.47.167|kirti|22|/home/user/server1.pem
```

---

## 4. list_servers()

### Purpose

Displays only the names of all saved servers.

Example

```
server1
server2
server3
```

---

## 5. list_servers_details()

### Purpose

Displays complete SSH command information.

Example

```
server1: ssh -i key.pem kirti@54.226.47.167

server2: ssh -i key.pem -p 2022 kirti@54.81.170.182

server3: ssh -i key.pem -p 2022 ubuntu@13.222.184.251
```

---

## 6. update_server()

### Purpose

Updates an existing server configuration.

### Working

- Finds the requested server.
- Updates only the supplied fields.
- Keeps remaining values unchanged.
- Rewrites the updated database.

---

## 7. delete_server()

### Purpose

Deletes a saved SSH connection.

### Working

- Searches the requested server.
- Copies all remaining entries into a temporary file.
- Replaces the original database.

---

## 8. connect_server()

### Purpose

Creates an SSH session using the saved server configuration.

### Working

- Reads server information from the database.
- Builds the SSH command.
- Uses custom port when required.
- Uses private key when available.
- Starts the SSH session.

Example:

```
ssh -i server3.pem -p 2022 ubuntu@13.222.184.251
```

---

# Execution Flow

## Step 1

Create a clean database.

```bash
rm -f servers.db
touch servers.db
```

---

## Step 2

Add SSH connections.

```bash
./otssh -a -n server1 -h 54.226.47.167 -u kirti -i /home/happy123/Downloads/server1.pem

./otssh -a -n server2 -h 54.81.170.182 -u kirti -p 2022 -i /home/happy123/Downloads/server2.pem

./otssh -a -n server3 -h 13.222.184.251 -u ubuntu -p 2022 -i /home/happy123/Downloads/server3.pem
```

---

## Step 3

List all saved servers.

```bash
./otssh ls
```

Output

```
server1
server2
server3
```

---

## Step 4

Display connection details.

```bash
./otssh ls -d
```

---

## Step 5

Update an existing connection.

```bash
./otssh update -n server1 -h ec2-54-226-47-167.compute-1.amazonaws.com -u kirti
```

---

## Step 6

Verify updated information.

```bash
./otssh ls -d
```

---

## Step 7

Delete server entries.

```bash
./otssh rm server1

./otssh rm server2
```

---

## Step 8

Verify remaining entries.

```bash
./otssh ls -d
```

Expected

```
server3
```

---

## Step 9

Connect to deleted servers.

```bash
./otssh server1
```

Output

```
[ERROR]: Server information is not available, please add server first.
```

---

```bash
./otssh server2
```

Output

```
[ERROR]: Server information is not available, please add server first.
```

---

## Step 10

Connect to the remaining server.

```bash
./otssh server3
```

Example

```
Connecting to server3 on 2022 port as ubuntu...
```

The SSH session is then established using the stored configuration.

---

# Error Handling

The utility handles several common error conditions.

- Duplicate server names are rejected.
- Mandatory fields are validated.
- Non-existent server updates are prevented.
- Deleting an unknown server displays an error.
- Connecting to an unknown server displays an error.
- Default SSH port (22) is automatically assigned when no custom port is specified.

---

# Technologies Used

- Bash Shell Scripting
- Linux
- OpenSSH
- SSH Key Authentication
- File Handling
- Temporary Files
- Conditional Statements
- Loops
- Functions
- Command-line Argument Parsing

---

# Learning Outcomes

After completing this assignment, the following concepts were learned:

- Bash scripting fundamentals
- Function-based script design
- Command-line argument parsing
- File handling in Bash
- SSH authentication
- SSH key management
- Linux automation
- Error handling
- Temporary file usage
- Real-world SSH utility development

---

# Conclusion

The **otssh** utility demonstrates how Bash scripting can automate repetitive SSH operations by storing connection details in a local database and providing simple commands for managing and connecting to remote Linux servers. The project also introduces best practices such as modular functions, input validation, duplicate checking, and secure SSH key-based authentication.
