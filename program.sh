#!/bin/bash
create_database()
{
    read -p "DB Name: " NAME
    pwd
    cd DBs
    mkdir $NAME 2> /dev/null
    if [ $? -ne 0 ] ; then
        echo Already exists
    else
        echo DB Created
    fi
}
list_database()
{
    cd DBs
    ls
}
connect_database()
{
    local OPTIONS=$(list_database)
    cd DBs
    ls
    read -p "Choose a DB: " CHOICE
    echo $CHOICE
    if [[ " $OPTIONS " == *" $CHOICE "* ]]; then
        echo $DB
        cd $DB
        pwd
        break
    else
        echo Not a DB
    fi

}
drop_database()
{
    echo "drop_database"
}
PS3="Choose an option: "
select item in "Create Database" "List Database" "Connect to Database" "Drop Database"; do
    case "$REPLY" in
        1)
            echo create
            create_database
            ;;
        2)
            echo list
            list_database
            ;;
        3)
            echo connect
            connect_database
            ;;
        4)
            echo drop
            drop_database
            ;;
        *)
            echo "Choose between 1 & 4"
            ;;
    esac
done