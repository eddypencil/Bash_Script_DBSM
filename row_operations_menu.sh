#!/bin/bash
TABLE=$1
table_operations_menu()
{
    clear
    select item in "Insert Rows" "Select Rows" "Delete Rows" "Update Row"; do
        case "$REPLY" in
            1)
                insert_into_table
                ;;
            2)
                select_from
                ;;
            3)
                delete
                ;;
            4)
                update
                ;;
            *)
                clear
                echo "Choose between 1 & 4"
                ;;
        esac
    done
}
insert_into_table(){
    clear
    
    
    
}
select_from(){
    clear
    echo select from $TABLE
    read -p "Enter to go back"
    table_operations_menu
}
delete(){
    clear
    echo delete from $TABLE
    read -p "Enter to go back"
    table_operations_menu
}
update(){
    clear
    echo update in $TABLE
    read -p "Enter to go back"
    table_operations_menu
}

PS3="Choose an option: "
table_operations_menu
