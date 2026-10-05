#!/bin/bash

# Automatically run with sudo if not already root
if [ "$EUID" -ne 0 ]; then
    exec sudo "$0" "$@"
fi

usage() {
    echo "Usage:"
    echo "  ./UserManager.sh addTeam <team>"
    echo "  ./UserManager.sh addUser <user> <team>"
    echo "  ./UserManager.sh changePasswd <user>"
    echo "  ./UserManager.sh changeShell <user> <shell>"
    echo "  ./UserManager.sh delUser <user>"
    echo "  ./UserManager.sh delTeam <team>"
    echo "  ./UserManager.sh ls User|Team"
    exit 1
}

case "$1" in

addTeam)
    [ -z "$2" ] && usage

    if getent group "$2" >/dev/null; then
        echo "Team $2 already exists."
    else
        groupadd "$2"
        echo "Team $2 created successfully."
    fi
    ;;

addUser)
    [ -z "$2" ] || [ -z "$3" ] && usage

    if id "$2" &>/dev/null; then
        echo "User $2 already exists."
        exit 1
    fi

    if ! getent group "$3" >/dev/null; then
        echo "Team $3 does not exist."
        echo "Please create the Team first."
        exit 1
    fi

    # Create ninja group if it doesn't exist
    getent group ninja >/dev/null || groupadd ninja

    # Create user with TEAM as primary group and ninja as secondary group
    useradd -m -g "$3" -G ninja -s /bin/bash "$2"

    chown "$2:$3" "/home/$2"
    chmod 751 "/home/$2"

    mkdir "/home/$2/team"
    mkdir "/home/$2/ninja"

    chown "$2:$3" "/home/$2/team"
    chmod 2770 "/home/$2/team"

    chown "$2:ninja" "/home/$2/ninja"
    chmod 2770 "/home/$2/ninja"

    echo "User $2 is added successfully to team $3."
    ;;

changePasswd)
    [ -z "$2" ] && usage

    if id "$2" &>/dev/null; then
        passwd "$2"
    else
        echo "User $2 does not exist."
    fi
    ;;

changeShell)
    [ -z "$2" ] || [ -z "$3" ] && usage

    if ! id "$2" &>/dev/null; then
        echo "User $2 does not exist."
        exit 1
    fi

    # Validate shell
    if ! grep -qx "$3" /etc/shells; then
        echo "Invalid shell: $3"
        exit 1
    fi

    usermod -s "$3" "$2"
    echo "Shell for $2 changed to $3."
    ;;

delUser)
    [ -z "$2" ] && usage

    if id "$2" &>/dev/null; then
        userdel -r "$2"
        echo "User $2 deleted successfully."
    else
        echo "User $2 does not exist."
    fi
    ;;

delTeam)
    [ -z "$2" ] && usage

    if getent group "$2" >/dev/null; then

        members=$(getent group "$2" | awk -F: '{print $4}')

        if [ -n "$members" ]; then
            echo "Warning: Team '$2' still has members: $members"
            read -p "Delete team anyway? [y/N]: " confirm

            [[ "$confirm" != "y" && "$confirm" != "Y" ]] && {
                echo "Aborted."
                exit 0
            }
        fi

        groupdel "$2"
        echo "Team $2 deleted successfully."

    else
        echo "Team $2 does not exist."
    fi
    ;;

ls)
    if [ "$2" = "User" ]; then
        getent passwd | awk -F: '$3>=1000 && $3<65534 {print $1}'

    elif [ "$2" = "Team" ]; then
        getent group | awk -F: '$3>=1000 && $3<65534 && $1!="ninja" {print $1}'

    else
        usage
    fi
    ;;

*)
    usage
    ;;
esac
