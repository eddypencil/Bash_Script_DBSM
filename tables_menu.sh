#!/bin/bash
DB=$1
tables_menu()
{
    clear
    pwd
    select item in "Create Table" "List Tables" "Drop Table" "Choose Table"; do
        case "$REPLY" in
            1)
                create_table
                ;;
            2)
                echo list_table
                read -p "Enter to go back"
                ;;
            3)
                echo connect_table
                read -p "Enter to go back"
                ;;
            4)
                clear
                if ls | grep -v '\.m$' 2> /dev/null; then
                    read -p "Choose a Table to work on: " CHOSEN_TABLE
                    if [[ -n "$CHOSEN_TABLE" && -f "$CHOSEN_TABLE" && "$CHOSEN_TABLE" != *.m ]]; then
                        ./../../row_operations_menu.sh "$CHOSEN_TABLE"
                    else
                        echo "Not a table"
                        read -p "Enter to go back"
                    fi
                else
                    echo "No tables yet."
                    read -p "Enter to go back"
                fi
                tables_menu
                ;;
            *)
                clear
                echo "Choose between 1 & 4"
                read -p "Enter to go back"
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
    tables_menu
}

cd "$DB"
PS3="Choose an option: "
tables_menu
