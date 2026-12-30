#!/bin/bash
#Starts in DBs
#continues at DBs/DB
DB=$1
tables_menu()
{
    select item in "Create Table" "List Tables" "Drop Table" "Choose Table" "Back"; do
        case "$REPLY" in
            1)
                create_table
                ;;
            2)
                list_tables
                ;;
            3)
                drop_table
                ;;
            4)
                choose_table
                ;;
            5)
                clear
                #cd ../.. #Goes to home
                pwd 
                read
                ./db.sh
                ;;
            *)
                clear
                echo "Choose between 1 & 5"
                read -p "Enter to go back"
                clear
                ;;
        esac
    done
}
create_table()
{
    clear
    read -p "Table Name: " NAME
    if [[ -z "$NAME" || -e "$NAME" ]]; then
        echo "already exists or empty input"
    else
        local COLUMNS=""
        local TYPES=""
        local COUNT=0
        while true; do
            # get columns
            clear
            echo "Column number $(( COUNT + 1 ))"
            read -p "Name (leave empty to finish): " N
            if [[ -n "$N" ]]; then # not empty
                read -p "Is it Digit or String (d/s): " T
                if [[ "${T,,}" == "d" ]]; then
                    if (( COUNT != 0 )); then
                        TYPES+=';'
                        COLUMNS+=';'
                    fi
                    TYPES+="Digit"
                    COLUMNS+="$N"
                    (( COUNT++ ))
                elif [[ "${T,,}" == "s" ]]; then
                    if (( COUNT != 0 )); then
                        TYPES+=';'
                        COLUMNS+=';'
                    fi
                    TYPES+="String"
                    COLUMNS+="$N"
                    (( COUNT++ ))
                else
                    read -p "Choose between d or s. (Enter to continue)"
                fi
            else # empty
                break
            fi
        done

        if (( COUNT > 0 )); then
            ID=$(( $(ls -1 | grep -v "$.m" | wc -l) ))
            echo "${ID};${COLUMNS}" > "$NAME"
            echo "${NAME};${COUNT};${TYPES}" > "${NAME}.m"
            echo "Table Created"
        fi
    fi
    read -p "Enter key to go back"
    clear
}
list_tables()
{
    clear
    if ! (ls | grep -v '\.m$' 2> /dev/null); then
        echo "No tables yet."
    fi
    read -p "Enter to go back"
    clear
}
drop_table()
{
    clear
    if ls | grep -v '\.m$' 2> /dev/null; then
        read -p "Choose a Table to drop: " CHOSEN_TABLE
        if [[ -n "$CHOSEN_TABLE" && -f "$CHOSEN_TABLE" && "$CHOSEN_TABLE" != *.m ]]; then
            #calls from DBs
            local SURE
            read -p "Deleting $CHOSEN_TABLE, are you sure?(y/n)" SURE
            if [[ "${SURE,,}" == "y" ]]; then
                rm -f $CHOSEN_TABLE ${CHOSEN_TABLE}.m
                echo "Table $CHOSEN_TABLE deleted successfully"
            else
                echo Not deleted
            fi
        else
            echo "Not a table"
        fi
    else
        echo "No tables yet."
    fi
    read -p "Enter to go back"
    clear
}
choose_table()
{
    clear
    if ls | grep -v '\.m$' 2> /dev/null; then
        read -p "Choose a Table to work on: " CHOSEN_TABLE
        if [[ -n "$CHOSEN_TABLE" && -f "$CHOSEN_TABLE" && "$CHOSEN_TABLE" != *.m ]]; then
            ./../../table.sh "$CHOSEN_TABLE" #calls from DBs
        else
            echo "Not a table"
            read -p "Enter to go back"
        fi
    else
        echo "No tables yet."
        read -p "Enter to go back"
    fi
    clear
}
clear
cd ${DB}
PS3="Choose an option: "
tables_menu
