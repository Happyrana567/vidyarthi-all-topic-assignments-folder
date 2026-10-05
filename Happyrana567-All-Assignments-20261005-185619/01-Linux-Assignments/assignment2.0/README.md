## Author

**Happy Rana**  
- GitHub: [@Happyrana567](https://github.com/Happyrana567)  
- Email: [happyrana567@gmail.com](mailto:happyrana567@gmail.com) 
- LinkedIn: [https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android](https://www.linkedin.com/in/happy-rana-75043345?utm_source=share_via&utm_content=profile&utm_medium=member_android)


# UserManager Utility

## Overview

**UserManager** is a Bash-based Linux utility developed to simplify user and team management. It provides commands to create and manage teams (Linux groups), create users with predefined permissions, manage passwords and login shells, delete users/teams, and list existing users or teams.

The utility automatically creates shared directories for collaboration while maintaining secure Linux permission standards.

---

# Features

- Create a Team (Linux Group)
- Create a User under a Team
- Automatically create **team** and **ninja** shared directories
- Set secure home directory permissions
- Create **ninja** group automatically (if not present)
- Change user password
- Change user login shell
- Delete users
- Delete teams
- List users
- List teams
- Validate user/team existence before operations

---

# Requirements

- Ubuntu / Linux
- Bash
- Root privileges (Script automatically requests sudo)

---

# Usage

```bash
./UserManager.sh addTeam <team>

./UserManager.sh addUser <user> <team>

./UserManager.sh changePasswd <user>

./UserManager.sh changeShell <user> <shell>

./UserManager.sh delUser <user>

./UserManager.sh delTeam <team>

./UserManager.sh ls User

./UserManager.sh ls Team
```

---

# Example

## Create Teams

```bash
./UserManager.sh addTeam amigo
./UserManager.sh addTeam unixkings
```

---

## Add Users

```bash
./UserManager.sh addUser Rahul amigo
./UserManager.sh addUser Sandeep unixkings
```

---

## Change Password

```bash
./UserManager.sh changePasswd Rahul
```

---

## Change Login Shell

```bash
./UserManager.sh changeShell Rahul /bin/bash
```

---

## List Users

```bash
./UserManager.sh ls User
```

---

## List Teams

```bash
./UserManager.sh ls Team
```

---

## Delete User

```bash
./UserManager.sh delUser Rahul
```

---

## Delete Team

```bash
./UserManager.sh delTeam amigo
```

---

# Directory Structure

After creating a user:

```text
/home
 ├── Rahul
 │   ├── team
 │   └── ninja
 │
 └── Sandeep
     ├── team
     └── ninja
```

---

# Permission Model

## Home Directory

| Owner | Team | Others |
|-------|------|--------|
| rwx | r-x | --x |

Permission:

```text
751
```

---

## Team Directory

| Owner | Team | Others |
|-------|------|--------|
| rwx | rwx | --- |

Permission:

```text
2770
```

SGID is enabled so that newly created files inherit the team group automatically.

---

## Ninja Directory

| Owner | Ninja Group | Others |
|-------------|------------|--------|
| rwx | rwx | --- |

Permission:

```text
2770
```

---

# Validation

The utility validates:

- Team already exists
- User already exists
- Team existence before user creation
- Valid login shell
- User existence before modification
- User existence before deletion
- Team existence before deletion
- Team member warning before deletion

---

# Technologies Used

- Bash Scripting
- Linux User Management
- Linux Groups
- chmod
- chown
- useradd
- groupadd
- usermod
- passwd
- awk
- getent

---

# Learning Objectives

This project demonstrates:

- Bash scripting
- Linux user management
- Linux permission model
- Group management
- File ownership
- SGID
- Input validation
- Command-line utility development

---

# Author

Happy Rana

Cloud & DevOps Learner
