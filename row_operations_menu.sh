#!/bin/bash
TABLE=$1
table_operations_menu()
{
    clear
    select item in "Insert Rows" "Select Rows" "Delete Rows" "Update Row" "Back"; do
        case "$REPLY" in
            1)
                insert_into_table
                ;;
            2)
                select_from
                ;;
            3)
                delete_row
                ;;
            4)
                update_row
                ;;
            5)
                clear
                ./../../tables_menu.sh #Calls from DB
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
insert_into_table(){
    clear
    local data="$TABLE"
    local meta="${TABLE}.m"

    
    IFS=';' read -ra header < "$data"
    local -a columns=("${header[@]:1}")

    IFS=';' read -ra meta_fields < "$meta"
    local -a types=("${meta_fields[@]:2}")

    local row=""
    for (( i = 0; i < ${#columns[@]}; i++ )); do
        local name="${columns[i]}"
        local type="${types[i]}"
        local value

        while true; do
            read -r -p "Enter $name {$type}: " value
            if [[ "$type" == "Digit" ]]; then
                [[ "$value" =~ ^[0-9]+$ ]] && break
                echo "Value must be digits."
            else
                [[ -n "$value" && ! "$value" =~ ^[0-9]+$ ]] && break
                echo "Value must be a non-numeric string."
            fi
        done

        [[ -n "$row" ]] && row+=";"
        row+="$value"
    done

    echo "$row" >> "$data"
    echo "Row inserted."
    read -r -p "Enter to go back"
    clear
}


select_from(){
    clear
    echo "Select from $TABLE"

    display_table

    echo "Choose a column to search by"

    IFS=';' read -ra header < "$TABLE"
    local -a data=("${header[@]:1}")

    select choice in "${data[@]}"
    do
        if [[ -n "$choice" ]]; then
            choose_operations_for_select "$REPLY"
            break
        else
            echo "Invalid choice. Try again."
        fi
    done

    read -r -p "Enter to go back"
    clear
}
delete_row(){
    clear
    echo delete from $TABLE
    read -p "Enter to go back"
    clear
}
update_row(){

    clear
    echo "Update row"
    display_table
    echo "Select a column to search by"

    IFS=';' read -ra header < "$TABLE"
    local -a data=("${header[@]:1}")

    select choice in "${data[@]}"
    do
        if [[ -n "$choice" ]]; then
            choose_operations "$REPLY"
            break
        fi
    done

    read -r -p "Enter to go back"
    clear
}



#helpers i made eyad not ai (not all comments are AI me eyad made themmmmmmm

choose_operations_for_select(){

    local column="$1"

    local meta="${TABLE}.m"
    IFS=';' read -ra meta_fields < "$meta"
    local -a types=("${meta_fields[@]:2}")
    local type="${types[$((column - 1))]}"

    local -a ops
    if [[ "$type" == "Digit" ]]; then
        ops=("==" "!=" ">" "<" ">=" "<=")
    else
        ops=("==" "!=")
    fi

    select choice in "${ops[@]}"
    do
        case "$choice" in
            "=="|"!="|">"|"<"|">="|"<=")

                while true; do
                    read -r -p "Enter value to search for: " val
                    if [[ "$type" == "Digit" ]]; then
                        [[ "$val" =~ ^[0-9]+$ ]] && break
                        echo "Value must be digits."
                    else
                        [[ -n "$val" && ! "$val" =~ ^[0-9]+$ ]] && break
                        echo "Value must be a non-numeric string."
                    fi
                done
                clear
                awk -F';' -v col="$column" -v val="$val" \
                    -v op="$choice" '

                BEGIN { OFS=";" }

                NR == 1 {
                    print
                    next
                }

                {
                    matched = 0

                    if (op == "==") matched = ($col == val)
                    if (op == "!=") matched = ($col != val)
                    if (op == ">")  matched = ($col > val)
                    if (op == "<")  matched = ($col < val)
                    if (op == ">=") matched = ($col >= val)
                    if (op == "<=") matched = ($col <= val)

                    if (matched) {
                        print
                    }
                }

                ' "$TABLE"
                echo "========================================"
                echo "Select completed."
                break
                ;;

            *)
                echo "Choose between 1 & ${#ops[@]}"
                ;;
        esac
    done
}

choose_operations(){

    local column="$1"

    local meta="${TABLE}.m"
    IFS=';' read -ra meta_fields < "$meta"
    local -a types=("${meta_fields[@]:2}")
    local type="${types[$((column - 1))]}"

    local -a ops
    if [[ "$type" == "Digit" ]]; then
        ops=("==" "!=" ">" "<" ">=" "<=")
    else
        ops=("==" "!=")
    fi

    select choice in "${ops[@]}"
    do
        case "$choice" in
            "=="|"!="|">"|"<"|">="|"<=")

                while true; do
                    read -r -p "Enter value to search for: " val
                    if [[ "$type" == "Digit" ]]; then
                        [[ "$val" =~ ^[0-9]+$ ]] && break
                        echo "Value must be digits."
                    else
                        [[ -n "$val" && ! "$val" =~ ^[0-9]+$ ]] && break
                        echo "Value must be a non-numeric string."
                    fi
                done

                IFS=';' read -r colNum newVal < <(choose_column_to_update)

                awk -F';' -v col="$column" -v val="$val" \
                    -v updateCol="$colNum" -v newVal="$newVal" \
                    -v op="$choice" '
                BEGIN { OFS=";" }

                NR == 1 { print; next }

                {
                    matched = 0

                    if (op == "==") matched = ($col == val)
                    if (op == "!=") matched = ($col != val)
                    if (op == ">")  matched = ($col > val)
                    if (op == "<")  matched = ($col < val)
                    if (op == ">=") matched = ($col >= val)
                    if (op == "<=") matched = ($col <= val)

                    if (matched)
                        $updateCol = newVal

                    print
                }
                ' "$TABLE" > "${TABLE}.tmp" && mv "${TABLE}.tmp" "$TABLE"

                echo "Update completed."
                break
                ;;

            *)
                echo "Choose between 1 & ${#ops[@]}"
                ;;
        esac
    done
}
choose_column_to_update(){

    local meta="${TABLE}.m"
    IFS=';' read -ra header < "$TABLE"
    local -a data=("${header[@]:1}")
    IFS=';' read -ra meta_fields < "$meta"
    local -a types=("${meta_fields[@]:2}")

    echo "Choose a column to update" >&2

    select choice in "${data[@]}"
    do
        if [[ -n "$choice" ]]; then
            local colNum="$REPLY"
            local type="${types[$((REPLY - 1))]}"

            while true; do
                read -r -p "Enter new value for $choice {$type}: " newVal
                if [[ "$type" == "Digit" ]]; then
                    [[ "$newVal" =~ ^[0-9]+$ ]] && break
                    echo "Value must be digits." >&2
                else
                    [[ -n "$newVal" && ! "$newVal" =~ ^[0-9]+$ ]] && break
                    echo "Value must be a non-numeric string." >&2
                fi
            done

            echo "$colNum;$newVal"
            break
        else
            echo "Invalid choice. Try again." >&2
        fi
    done
}


display_table(){
   clear
   local data="$TABLE"
   local meta="${TABLE}.m"

    IFS=';' read -ra header < $data
    IFS=';' read -ra metaData < $meta

    local -a columns=("${header[@]:1}")
    local -a types=("${metaData[@]:2}")

    local row=""
    for((i=0;i<${#columns[@]};i++));do
    row+="${columns[i]}"
    row+=":"
    row+="${types[i]}"
    row+=" "

    done

    echo $row
}
PS3="Choose an option: "
table_operations_menu
