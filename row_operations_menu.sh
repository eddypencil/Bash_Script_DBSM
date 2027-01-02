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

    local pk_val="${row%%;*}"
    if awk -F';' -v pk="$pk_val" '
        NR > 1 && ($1 "") == (pk "") { found = 1 }
        END { exit !found }
    ' "$data"; then
        echo "Primary key '$pk_val' already exists. Row not inserted."
    else
        echo "$row" >> "$data"
        echo "Row inserted."
    fi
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
            choose_condition "$REPLY"
            break
        else
            echo "Invalid choice. Try again."
        fi
    done

    clear
    awk -F';' -v col="$COND_COL" -v val="$COND_VAL" -v op="$COND_OP" '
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
        if (matched) print
    }
    ' "$TABLE"
    echo "========================================"
    echo "Select completed."

    read -r -p "Enter to go back"
    clear
}
delete_row(){
    clear
    echo "Delete from $TABLE"

    display_table
    echo "Choose a column to search by"

    IFS=';' read -ra header < "$TABLE"
    local -a data=("${header[@]:1}")

    select choice in "${data[@]}"
    do
        if [[ -n "$choice" ]]; then
            choose_condition "$REPLY"
            break
        else
            echo "Invalid choice. Try again."
        fi
    done

    local matched_rows
    matched_rows=$(awk -F';' -v col="$COND_COL" -v val="$COND_VAL" -v op="$COND_OP" '
    NR == 1 { next }
    {
        matched = 0
        if (op == "==") matched = ($col == val)
        if (op == "!=") matched = ($col != val)
        if (op == ">")  matched = ($col > val)
        if (op == "<")  matched = ($col < val)
        if (op == ">=") matched = ($col >= val)
        if (op == "<=") matched = ($col <= val)
        if (matched) print
    }
    ' "$TABLE")

    if [[ -z "$matched_rows" ]]; then
        echo "No matching rows."
        read -r -p "Enter to go back"
        clear
        return
    fi

    local matches
    matches=$(printf '%s\n' "$matched_rows" | wc -l)

    echo "Matching rows:"
    printf '%s\n' "$matched_rows"

    local SURE
    read -r -p "Delete $matches row(s)? (y/n): " SURE
    if [[ "${SURE,,}" == "y" ]]; then
        if awk -F';' -v col="$COND_COL" -v val="$COND_VAL" -v op="$COND_OP" '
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
                if (matched) next
                print
            }
        ' "$TABLE" > "${TABLE}.tmp" && mv "${TABLE}.tmp" "$TABLE"; then
            echo "Deleted $matches row(s)."
        else
            echo "Delete failed."
        fi
    else
        echo "Not deleted"
    fi
    read -r -p "Enter to go back"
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



choose_condition(){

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

                COND_COL="$column"
                COND_OP="$choice"
                COND_VAL="$val"
                return
                ;;

            *)
                echo "Choose between 1 & ${#ops[@]}"
                ;;
        esac
    done
}

choose_operations(){

    local column="$1"

    choose_condition "$column"
    choose_column_to_update

    awk -F';' -v col="$COND_COL" -v val="$COND_VAL" \
        -v updateCol="$UPDATE_COL" -v newVal="$UPDATE_VAL" \
        -v op="$COND_OP" '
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
}
choose_column_to_update(){

    local meta="${TABLE}.m"
    IFS=';' read -ra header < "$TABLE"
    local -a data=("${header[@]:1}")
    IFS=';' read -ra meta_fields < "$meta"
    local -a types=("${meta_fields[@]:2}")

    echo "Choose a column to update"

    select choice in "${data[@]}"
    do
        if [[ -n "$choice" ]]; then
            local colNum="$REPLY"
            if [[ "$colNum" == "1" ]]; then
                echo "Primary key column cannot be updated. Choose another column."
                continue
            fi
            local type="${types[$((REPLY - 1))]}"
            local newVal

            while true; do
                read -r -p "Enter new value for $choice {$type}: " newVal
                if [[ "$type" == "Digit" ]]; then
                    [[ "$newVal" =~ ^[0-9]+$ ]] && break
                    echo "Value must be digits."
                else
                    [[ -n "$newVal" && ! "$newVal" =~ ^[0-9]+$ ]] && break
                    echo "Value must be a non-numeric string."
                fi
            done

            UPDATE_COL="$colNum"
            UPDATE_VAL="$newVal"
            return
        else
            echo "Invalid choice. Try again."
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
