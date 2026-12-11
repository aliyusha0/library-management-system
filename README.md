# Library Management System

A web application for a library: readers browse the catalog and request books, and the administrator manages books, loans and fines.
Built with **PostgreSQL**, **Python (Flask)** and **Chart.js**.

---

## Project structure

```
проект sql/
├── app.py                          Flask web application
├── requirements.txt                Python libraries
├── README.md                       this file
├── Database/
│   ├── 01_schema.sql               database structure (7 tables)
│   ├── 02_data.sql                 test data
│   ├── 03_queries.sql              30 SQL queries
│   └── library_db_backup.sql       full database dump (structure + data)
├── ER_Diagram_and_Normalization/
│   ├── er_diagram.png              ER diagram
│   ├── Normalization_Diagram.png   UNF → 1NF → 2NF → 3NF
│   ├── Normalization_Tables.xlsx   example tables for every step
│   └── Normalization_Explanation.pdf
├── templates/                      HTML pages (user and admin)
└── static/                         style.css, chart.umd.min.js
```

---

## What you need

- **Visual Studio Code** — https://code.visualstudio.com
- **Python 3** — https://www.python.org/downloads
  (Windows: tick **"Add Python to PATH"** during installation)
- **PostgreSQL** with pgAdmin — https://www.postgresql.org/download
  (remember the password of the user `postgres`)

---

## How to run (VS Code, macOS and Windows)

Shortcuts are written as **Mac / Windows**.

### 1. Open the project in VS Code

**File → Open Folder…** → choose the project folder (the one with `app.py`).

### 2. Install the Python extension

Open **Extensions** (`Cmd+Shift+X` / `Ctrl+Shift+X`), find **Python** by Microsoft, click **Install**.

### 3. Open the terminal

Menu **Terminal → New Terminal**.
The terminal opens at the bottom, already inside the project folder.

### 4. Install the libraries

Type in the terminal and press Enter:

| macOS | Windows |
|-------|---------|
| `pip3 install -r requirements.txt` | `pip install -r requirements.txt` |

If you see `Requirement already satisfied`, the libraries are already installed — this is fine.
A line `[notice] A new release of pip is available` can be ignored.

### 5. Create the database (only the first time)

Open **pgAdmin**:

1. Right-click **Databases** → **Create** → **Database…**, name: `library.db`, click **Save**.
2. Select `library.db` → **Tools → Query Tool**.
3. **Open File** → `Database/01_schema.sql` → **Run** (▶).
4. **Open File** → `Database/02_data.sql` → **Run** (▶).

First the structure, then the data.

### 6. Write your PostgreSQL password (only the first time)

Open `app.py`, find `DB_CONFIG` (around line 31) and put your password:

```python
"password": os.environ.get("DB_PASSWORD", "your_password"),
```

Save the file (`Cmd+S` / `Ctrl+S`).

### 7. Start the app

Type in the terminal:

| macOS | Windows |
|-------|---------|
| `python3 app.py` | `python app.py` |

(Or open `app.py` and click **▶ Run Python File** in the top right corner.)

You will see:

```
 * Running on http://127.0.0.1:5001
```

Hold `Cmd` / `Ctrl` and click the link, or open **http://127.0.0.1:5001** in the browser.

### 8. Stop the app

Click in the terminal and press `Ctrl + C`.

### Next time

Only steps **1, 3 and 7** are needed.

---

## Test accounts

| Role          | Login                                  | Password   |
|---------------|----------------------------------------|------------|
| Administrator | `admin`                                | `admin123` |
| Reader        | any reader username from `02_data.sql` | `user123`  |

A new reader can also register on the **Register** page.

---

## Common problems

| Error in the terminal | Solution |
|-----------------------|----------|
| `No module named 'flask'` | Repeat step 4. |
| `'python' is not recognized` (Windows) | Use `py app.py`, or reinstall Python with **"Add Python to PATH"**. |
| `password authentication failed` | Wrong password in step 6. |
| `database "library.db" does not exist` | Do step 5. |
| `relation "books" does not exist` | The database is empty: run `01_schema.sql`, then `02_data.sql` (step 5). |
| `connection refused` | PostgreSQL is not running. Start it (Mac: Postgres.app; Windows: Services → postgresql → Start). |
| `Address already in use` | The app is already running in another terminal. Stop it with `Ctrl + C`. |
