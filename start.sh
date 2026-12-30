#!/bin/bash
#Starts at ./
#continues at ./DBs
db_menu()
{
    select item in "Create Database" "List Database" "Connect to Database" "Drop Database"; do
        case "$REPLY" in
            1)
                create_database
                ;;
            2)
                list_database
                ;;
            3)
                connect_database
                ;;
            4)
                drop_database
                ;;
            *)
                echo "Choose between 1 & 4"
                ;;
        esac
    done
}
create_database()
{
    clear
    local NAME
    read -p "DB Name: " NAME
    if [[ -z "$NAME" ]] || ! mkdir "$NAME" 2> /dev/null; then
        echo "already exists or empty input"
    else
        echo "DB Created"
    fi
    read -p "Enter key to go back"
    clear
}
list_database()
{
    clear
    ls
    read -p "Enter key to go back"
    clear
}
connect_database()
{
    clear
    ls
    local DB
    read -p "Choose a DB: " DB
    if [[ -n "$DB" && -d "$DB" ]]; then
        cd $DB
        ./../../tables_menu.sh #Calls from $DB
    else
        echo "Not a DB"
        read -p "Enter key to go back"
    fi
    clear
}
drop_database()
{
    clear
    ls
    local DB
    read -p "Choose a DB: " DB
    if [[ -n "$DB" && -d "$DB" ]]; then
        #Delete DB
        local SURE
        read -p "Deleting $DB, are you sure?(y/n)" SURE
        if [[ "${SURE,,}" == "y" ]]; then
            rm -rf $DB
            echo "$DB deleted successfully"
        else
            echo Not deleted
        fi
    else
        echo "Not a DB"
    fi
    read -p "Enter key to go back"
    clear
}
clear
mkdir -p DBs
cd DBs
PS3="Choose an option: "
db_menu