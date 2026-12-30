#!/bin/bash
#Starts at DBs/$DB
#Continues at DBS/$DB
TABLE=$1
table_menu()
{
    select item in "Insert Rows" "Select Rows" "Delete Rows" "Update Row" "Back"; do
        case "$REPLY" in
            1)
                insert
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
            5)
                clear
                cd ..
                ./../tables.sh #Calls from DB
                ;;
            *)
                clear
                echo "Choose between 1 & 5"
                ;;
        esac
    done
}
insert(){
    clear
    echo insert to "$TABLE"
    read -p "Enter to go back"
    clear
}
select_from(){
    clear
    echo select from $TABLE
    read -p "Enter to go back"
    clear
}
delete(){
    clear
    echo delete from $TABLE
    read -p "Enter to go back"
    clear
}
update(){
    clear
    echo update in $TABLE
    read -p "Enter to go back"
    clear
}
clear
PS3="Choose an option: "
table_menu
