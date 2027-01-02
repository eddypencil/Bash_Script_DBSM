# Bash Shell Script Database Management System (DBMS)

A lightweight, menu-driven Database Management System written in Bash. It lets you create and manage databases, tables, and rows directly from the terminal, with all data persisted on disk.

## Features

- Create, list, connect to, and drop databases
- Create, list, drop, and choose tables inside a database
- Insert, select, update, and delete rows
- Metadata and raw data stored in separate files
- Column data types with input validation (`Digit` and `String`)
- Primary key support (first column)
- Conditional `SELECT`, `UPDATE`, and `DELETE` using comparison operators
- No external dependencies beyond standard Unix tools

## Requirements

- `bash`
- `awk`
- Standard coreutils (`ls`, `mkdir`, `rm`, `mv`, `wc`)

## Getting Started

Make the scripts executable:

```bash
chmod +x start.sh tables_menu.sh row_operations_menu.sh
```

Run the application from the project root:

```bash
./start.sh
```

## Project Structure

```text
bash_dbsm/
├── start.sh                  # Main menu and database operations
├── tables_menu.sh            # Table menu and table operations
├── row_operations_menu.sh    # Row operations (insert, select, delete, update)
├── DBs/                      # All databases are stored here
│   └── <database>/
│       ├── <table>           # Raw table data
│       └── <table>.m         # Table metadata
├── project.txt
└── README.md
```

## Application Flow

```mermaid
flowchart TD
    START([./start.sh]) --> DB[Database Menu]

    DB -->|1| CREATE_DB[Create Database]
    DB -->|2| LIST_DB[List Databases]
    DB -->|3| CONNECT[Connect to Database]
    DB -->|4| DROP_DB[Drop Database]

    CREATE_DB --> DB
    LIST_DB --> DB
    DROP_DB --> DB

    CONNECT --> TABLES[Tables Menu]

    TABLES -->|1| CREATE_T[Create Table]
    TABLES -->|2| LIST_T[List Tables]
    TABLES -->|3| DROP_T[Drop Table]
    TABLES -->|4| CHOOSE_T[Choose Table]
    TABLES -->|5| BACK[Back to Database Menu]

    CREATE_T --> TABLES
    LIST_T --> TABLES
    DROP_T --> TABLES

    CHOOSE_T --> ROWS[Row Operations Menu]

    ROWS -->|1| INSERT[Insert Rows]
    ROWS -->|2| SELECT[Select Rows]
    ROWS -->|3| DELETE[Delete Rows]
    ROWS -->|4| UPDATE[Update Row]
    ROWS -->|5| BACK_T[Back to Tables Menu]

    INSERT --> ROWS
    SELECT --> ROWS
    DELETE --> ROWS
    UPDATE --> ROWS

    BACK_T --> TABLES
    BACK --> DB
```

## Data Storage

Each database is a directory inside `DBs/`. Each table is stored as two files inside its database directory:

- `<table>` — the raw data
- `<table>.m` — the metadata (table name, column count, and column types)

### Raw Data Format

The first line is the header, and every following line is a row. Fields are separated by semicolons (`;`).

```text
2;id;name;gender
123;eyad;male
10;sara;female
```

The header contains an internal leading ID followed by the column names. Data rows contain only the column values, in the same order.

### Metadata Format

```text
<table_name>;<column_count>;<type_1>;<type_2>;...
```

Example:

```text
students;3;Digit;String;Digit
```

### Storage Model

```mermaid
erDiagram
    DATABASE ||--o{ TABLE : contains
    TABLE ||--|| METADATA : describes
    TABLE ||--o{ ROW : stores

    DATABASE {
        string name
    }
    TABLE {
        string header
    }
    METADATA {
        string table_name
        int column_count
        string types
    }
    ROW {
        string primary_key
        string values
    }
```

### Primary Key

The **first data column** is the primary key:

- Its value must be unique when inserting a new row.
- It cannot be changed by the update operation.

## Usage Guide

### 1. Create a Database

From the Database Menu choose **1**, then enter a name:

```text
Choose an option: 1
DB Name: school
DB Created
```

### 2. Connect to a Database

Choose **3**, then enter the database name:

```text
Choose an option: 3
school
```

You are now in the **Tables Menu**.

### 3. Create a Table

Choose **1**, enter the table name, then define columns one by one. For each column, enter its name and type (`d` for Digit, `s` for String). Leave the name empty to finish.

```text
Table Name: students
Column number 1
Name (leave empty to finish): id
Is it Digit or String (d/s): d
Column number 2
Name (leave empty to finish): name
Is it Digit or String (d/s): s
Column number 3
Name (leave empty to finish): age
Is it Digit or String (d/s): d
Column number 4
Name (leave empty to finish):
Table Created
```

### 4. Change Table

From the Tables Menu choose **4** (`Choose Table`), then enter the table name:

```text
Choose a Table to work on: students
```

You are now in the **Row Operations Menu**.

### 5. Insert Rows

Choose **1** and provide a value for each column:

```text
Enter id {Digit}: 1
Enter name {String}: ali
Enter age {Digit}: 20
Row inserted.
```

Input rules:

- `Digit` columns accept digits only.
- `String` columns accept non-empty, non-numeric text.
- The first column (primary key) must not already exist.

### 6. Select Rows

Choose **2**:

1. Choose the column to filter by.
2. Choose an operator.
3. Enter a value.

Available operators:

| Column Type | Operators                  |
| ----------- | -------------------------- |
| `Digit`     | `==`, `!=`, `>`, `<`, `>=`, `<=` |
| `String`    | `==`, `!=`                 |

Example:

```text
Select from students
Choose an option: 2
Choose an option: 3      # age column
Choose an option: 5      # >=
Enter value to search for: 18
```

All matching rows are printed to the terminal.

### 7. Delete Rows

Choose **3**:

1. Choose the column to filter by.
2. Choose an operator.
3. Enter a value.
4. The matching rows are displayed.
5. Confirm with `y` to delete them.

### 8. Update Rows

Choose **4**:

1. Choose the column to filter by.
2. Choose an operator.
3. Enter a value.
4. Choose the column to update.
5. Enter the new value.

All matching rows are updated.

### 9. Going Back

- From the Row Operations Menu choose **5** to return to the Tables Menu.
- From the Tables Menu choose **5** to return to the Database Menu.

### 10. Exit

Press `Ctrl+C` to exit the application.

## Row Operation Pipeline

```mermaid
sequenceDiagram
    participant User
    participant RowMenu as Row Operations
    participant Data as Table Files

    User->>RowMenu: Choose operation
    RowMenu->>User: Choose column
    RowMenu->>User: Choose operator
    RowMenu->>User: Enter value
    RowMenu->>RowMenu: Validate value against type
    RowMenu->>Data: Read table and apply condition
    alt Select
        Data-->>User: Print matching rows
    else Delete
        Data-->>User: Show matching rows
        User->>RowMenu: Confirm y/n
        RowMenu->>Data: Rewrite table without matches
    else Update
        User->>RowMenu: Choose column and new value
        RowMenu->>Data: Rewrite table with updated rows
    else Insert
        RowMenu->>Data: Check PK uniqueness and append row
    end
```

## Menu Reference

### Database Menu

| Option | Action              |
| ------ | ------------------- |
| 1      | Create Database     |
| 2      | List Databases      |
| 3      | Connect to Database |
| 4      | Drop Database       |

### Tables Menu

| Option | Action       |
| ------ | ------------ |
| 1      | Create Table |
| 2      | List Tables  |
| 3      | Drop Table   |
| 4      | Choose Table |
| 5      | Back         |

### Row Operations Menu

| Option | Action       |
| ------ | ------------ |
| 1      | Insert Rows  |
| 2      | Select Rows  |
| 3      | Delete Rows  |
| 4      | Update Row   |
| 5      | Back         |

## Tips

- Use simple names for databases, tables, and columns (letters, digits, underscores).
- Do not use semicolons inside column names or values, since `;` is the field separator.
- Dropping a database or table permanently deletes its file(s).
