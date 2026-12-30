#!/bin/bash
db_menu()
{
    clear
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
    read -p "DB Name: " NAME
    if [[ -z "$NAME" ]] || ! mkdir "$NAME" 2> /dev/null; then
        echo "already exists or empty input"
    else
        echo "DB Created"
    fi
    read -p "Enter key to go back"
    db_menu
}
list_database()
{
    clear
    ls
    read -p "Enter key to go back"
    db_menu
}
connect_database()
{
    clear
    ls
    read -p "Choose a DB: " DB
    if [[ -n "$DB" && -d "$DB" ]]; then
        ./../tables_menu.sh "$DB"
    else
        echo "Not a DB"
        read -p "Enter key to go back"
    fi
    db_menu
}
drop_database()
{
    clear
    echo "drop_database"
    read -p "Enter key to go back"
    db_menu
}

mkdir -p DBs
cd DBs
PS3="Choose an option: "
db_menu
