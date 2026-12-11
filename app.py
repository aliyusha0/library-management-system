"""
Library Management System
Flask + PostgreSQL (psycopg2).

Launch:  python3 app.py   ->   http://127.0.0.1:5001
"""
import os
import psycopg2
import psycopg2.extras
from flask import Flask, render_template, request, redirect, url_for, session, flash

app = Flask(__name__)
app.secret_key = "library-secret-key-change-me"

# Status names shown in templates
app.jinja_env.globals["STATUS"] = {
    "requested": "Requested",
    "issued": "Issued",
    "returned": "Returned",
    "rejected": "Rejected",
}

# ---------------------------------------------------------------------
# PostgreSQL connection settings (change the password to yours)
# ---------------------------------------------------------------------
DB_CONFIG = {
    "host": os.environ.get("DB_HOST", "localhost"),
    "port": os.environ.get("DB_PORT", "5432"),
    "dbname": os.environ.get("DB_NAME", "library.db"),
    "user": os.environ.get("DB_USER", "postgres"),
    "password": os.environ.get("DB_PASSWORD", "postgres"),
}


# ---------------------------------------------------------------------
# Database helpers
# ---------------------------------------------------------------------
def get_connection():
    return psycopg2.connect(**DB_CONFIG)


def query_all(sql, params=()):
    """SELECT -> list of rows (each row is a dictionary)."""
    conn = get_connection()
    cur = conn.cursor(cursor_factory=psycopg2.extras.RealDictCursor)
    cur.execute(sql, params)
    rows = cur.fetchall()
    conn.close()
    return rows


def query_one(sql, params=()):
    """SELECT -> one row or None."""
    rows = query_all(sql, params)
    if rows:
        return rows[0]
    return None


def execute(sql, params=()):
    """INSERT / UPDATE / DELETE. Returns True on success, otherwise the error text."""
    conn = get_connection()
    cur = conn.cursor()
    try:
        cur.execute(sql, params)
        conn.commit()
        return True
    except psycopg2.Error as e:
        conn.rollback()
        return str(e.diag.message_primary)
    finally:
        conn.close()


# ---------------------------------------------------------------------
# Access checks (server side)
# ---------------------------------------------------------------------
def is_logged_in():
    return "user_id" in session


def is_admin():
    return session.get("role") == "admin"


# ---------------------------------------------------------------------
# Authentication: login, registration, logout
# ---------------------------------------------------------------------
@app.route("/")
def index():
    if not is_logged_in():
        return redirect(url_for("login"))
    if is_admin():
        return redirect(url_for("admin_dashboard"))
    return redirect(url_for("catalog"))


@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        username = request.form["username"].strip()
        password = request.form["password"]
        user = query_one("SELECT * FROM users WHERE username = %s", (username,))
        if user and user["password"] == password:
            session["user_id"] = user["user_id"]
            session["username"] = user["username"]
            session["full_name"] = user["full_name"]
            session["role"] = user["role"]
            return redirect(url_for("index"))
        flash("Invalid username or password", "error")
    return render_template("login.html")


@app.route("/register", methods=["GET", "POST"])
def register():
    if request.method == "POST":
        username = request.form["username"].strip()
        full_name = request.form["full_name"].strip()
        email = request.form["email"].strip()
        phone = request.form["phone"].strip() or None
        password = request.form["password"]

        if len(password) < 4:
            flash("Password must be at least 4 characters long", "error")
            return render_template("register.html")

        result = execute(
            """INSERT INTO users (username, password, full_name, email, phone, role)
               VALUES (%s, %s, %s, %s, %s, 'reader')""",
            (username, password, full_name, email, phone),
        )
        if result is True:
            flash("Registration successful. Please log in.", "success")
            return redirect(url_for("login"))
        flash("Error: username or email is already taken", "error")
    return render_template("register.html")


@app.route("/logout")
def logout():
    session.clear()
    return redirect(url_for("login"))


# =====================================================================
#                       CUSTOMER / USER PANEL
# =====================================================================
@app.route("/catalog")
def catalog():
    if not is_logged_in():
        return redirect(url_for("login"))

    search = request.args.get("search", "").strip()
    genre_id = request.args.get("genre_id", "")
    only_available = request.args.get("available", "")

    sql = """
        SELECT b.book_id, b.title, b.publish_year, b.available_copies, g.name AS genre,
               COALESCE(STRING_AGG(a.first_name || ' ' || a.last_name, ', '), 'Unknown author') AS authors
        FROM books b
        JOIN genres g ON g.genre_id = b.genre_id
        LEFT JOIN book_authors ba ON ba.book_id = b.book_id
        LEFT JOIN authors a ON a.author_id = ba.author_id
        WHERE 1 = 1
    """
    params = []
    if search:
        sql += """ AND (b.title ILIKE %s OR b.book_id IN (
                        SELECT ba2.book_id FROM book_authors ba2
                        JOIN authors a2 ON a2.author_id = ba2.author_id
                        WHERE a2.first_name || ' ' || a2.last_name ILIKE %s))"""
        params += ["%" + search + "%"] * 2
    if genre_id:
        sql += " AND b.genre_id = %s"
        params.append(genre_id)
    if only_available:
        sql += " AND b.available_copies > 0"
    sql += " GROUP BY b.book_id, g.name ORDER BY b.title"

    books = query_all(sql, params)
    genres = query_all("SELECT * FROM genres ORDER BY name")
    return render_template("user/catalog.html", books=books, genres=genres,
                           search=search, genre_id=genre_id, only_available=only_available)


@app.route("/book/<int:book_id>")
def book_detail(book_id):
    if not is_logged_in():
        return redirect(url_for("login"))
    book = query_one("""
        SELECT b.*, g.name AS genre, p.name AS publisher, p.city
        FROM books b
        JOIN genres g ON g.genre_id = b.genre_id
        LEFT JOIN publishers p ON p.publisher_id = b.publisher_id
        WHERE b.book_id = %s""", (book_id,))
    if book is None:
        flash("Book not found", "error")
        return redirect(url_for("catalog"))
    authors = query_all("""
        SELECT a.* FROM authors a
        JOIN book_authors ba ON ba.author_id = a.author_id
        WHERE ba.book_id = %s""", (book_id,))
    stats = query_one("""
        SELECT COUNT(*) AS times_taken
        FROM loans WHERE book_id = %s AND status IN ('issued', 'returned')""", (book_id,))
    return render_template("user/book_detail.html", book=book, authors=authors, stats=stats)


@app.route("/book/<int:book_id>/request", methods=["POST"])
def request_book(book_id):
    """User action: request to borrow a book."""
    if not is_logged_in() or is_admin():
        return redirect(url_for("login"))
    user_id = session["user_id"]

    book = query_one("SELECT available_copies FROM books WHERE book_id = %s", (book_id,))
    if book is None or book["available_copies"] <= 0:
        flash("No copies available", "error")
        return redirect(url_for("book_detail", book_id=book_id))

    already = query_one("""
        SELECT loan_id FROM loans
        WHERE user_id = %s AND book_id = %s AND status IN ('requested', 'issued')""",
                        (user_id, book_id))
    if already:
        flash("You already have an active request or loan for this book", "error")
        return redirect(url_for("book_detail", book_id=book_id))

    execute("INSERT INTO loans (user_id, book_id) VALUES (%s, %s)", (user_id, book_id))
    flash("Request sent. Please wait for the librarian's approval.", "success")
    return redirect(url_for("my_loans"))


@app.route("/my-loans")
def my_loans():
    if not is_logged_in():
        return redirect(url_for("login"))
    # The user sees ONLY their own records (filtered by user_id from the session)
    loans = query_all("""
        SELECT l.*, b.title,
               CASE WHEN l.status = 'issued' AND l.due_date < CURRENT_DATE
                    THEN TRUE ELSE FALSE END AS is_overdue
        FROM loans l
        JOIN books b ON b.book_id = l.book_id
        WHERE l.user_id = %s
        ORDER BY l.request_date DESC, l.loan_id DESC""", (session["user_id"],))
    return render_template("user/my_loans.html", loans=loans)


@app.route("/my-loans/<int:loan_id>/cancel", methods=["POST"])
def cancel_loan(loan_id):
    if not is_logged_in():
        return redirect(url_for("login"))
    # A user can delete only their own request and only with status 'requested'
    execute("DELETE FROM loans WHERE loan_id = %s AND user_id = %s AND status = 'requested'",
            (loan_id, session["user_id"]))
    flash("Request cancelled", "success")
    return redirect(url_for("my_loans"))


@app.route("/profile", methods=["GET", "POST"])
def profile():
    if not is_logged_in():
        return redirect(url_for("login"))
    user_id = session["user_id"]

    if request.method == "POST":
        full_name = request.form["full_name"].strip()
        email = request.form["email"].strip()
        phone = request.form["phone"].strip() or None
        new_password = request.form["new_password"]

        result = execute("UPDATE users SET full_name = %s, email = %s, phone = %s WHERE user_id = %s",
                         (full_name, email, phone, user_id))
        if result is True and new_password:
            execute("UPDATE users SET password = %s WHERE user_id = %s",
                    (new_password, user_id))
        if result is True:
            session["full_name"] = full_name
            flash("Profile updated", "success")
        else:
            flash("Error: this email is already in use", "error")
        return redirect(url_for("profile"))

    user = query_one("SELECT * FROM users WHERE user_id = %s", (user_id,))
    return render_template("user/profile.html", user=user)


# =====================================================================
#                             ADMIN PANEL
# =====================================================================

# ---------------- Dashboard ----------------
@app.route("/admin")
@app.route("/admin/dashboard")
def admin_dashboard():
    if not is_admin():
        return redirect(url_for("login"))

    # Filters: year and genre (empty value = all)
    year = request.args.get("year", "")
    genre_id = request.args.get("genre_id", "")

    # Common filter condition for loan queries
    where = " WHERE 1 = 1"
    params = []
    if year:
        where += " AND EXTRACT(YEAR FROM l.request_date) = %s"
        params.append(year)
    if genre_id:
        where += " AND b.genre_id = %s"
        params.append(genre_id)

    # KPI cards
    kpi = query_one("""
        SELECT COUNT(*)                                             AS total_loans,
               COUNT(*) FILTER (WHERE l.status = 'issued')          AS active_loans,
               COUNT(DISTINCT l.user_id)                            AS active_readers,
               COALESCE(SUM(l.fine), 0)                             AS total_fines,
               COUNT(*) FILTER (WHERE l.status = 'issued'
                                  AND l.due_date < CURRENT_DATE)    AS overdue_loans
        FROM loans l JOIN books b ON b.book_id = l.book_id""" + where, params)

    # Library stock (genre filter only)
    book_where = ""
    book_params = []
    if genre_id:
        book_where = " WHERE genre_id = %s"
        book_params.append(genre_id)
    fund = query_one("""
        SELECT COUNT(*) AS titles, COALESCE(SUM(total_copies), 0) AS copies,
               COALESCE(SUM(available_copies), 0) AS available
        FROM books""" + book_where, book_params)

    # Chart 1: number of loans per month
    by_month = query_all("""
        SELECT TO_CHAR(DATE_TRUNC('month', l.request_date), 'YYYY-MM') AS month,
               COUNT(*) AS cnt
        FROM loans l JOIN books b ON b.book_id = l.book_id""" + where + """
        GROUP BY DATE_TRUNC('month', l.request_date)
        ORDER BY DATE_TRUNC('month', l.request_date)""", params)

    # Chart 2: loans by genre (only the year filter is applied)
    genre_where = " WHERE 1 = 1"
    genre_params = []
    if year:
        genre_where += " AND EXTRACT(YEAR FROM l.request_date) = %s"
        genre_params.append(year)
    by_genre = query_all("""
        SELECT g.name AS genre, COUNT(l.loan_id) AS cnt
        FROM loans l
        JOIN books b  ON b.book_id = l.book_id
        JOIN genres g ON g.genre_id = b.genre_id""" + genre_where + """
        GROUP BY g.name
        ORDER BY cnt DESC""", genre_params)

    # Analytical table: top books (GROUP BY + HAVING + aggregates)
    top_books = query_all("""
        SELECT b.title, g.name AS genre,
               COUNT(*)                                       AS loans_count,
               COUNT(DISTINCT l.user_id)                      AS readers,
               ROUND(AVG(l.return_date - l.issue_date), 1)    AS avg_days,
               MAX(l.request_date)                            AS last_request,
               SUM(l.fine)                                    AS fines
        FROM loans l
        JOIN books b  ON b.book_id = l.book_id
        JOIN genres g ON g.genre_id = b.genre_id""" + where + """
          AND l.status IN ('issued', 'returned')
        GROUP BY b.book_id, b.title, g.name
        HAVING COUNT(*) >= 2
        ORDER BY loans_count DESC, b.title
        LIMIT 10""", params)

    years = query_all("""
        SELECT DISTINCT EXTRACT(YEAR FROM request_date)::INT AS y
        FROM loans ORDER BY y DESC""")
    genres = query_all("SELECT * FROM genres ORDER BY name")

    return render_template("admin/dashboard.html", kpi=kpi, fund=fund,
                           by_month=by_month, by_genre=by_genre, top_books=top_books,
                           years=years, genres=genres, year=year, genre_id=genre_id)


# ---------------- Books (CRUD) ----------------
@app.route("/admin/books")
def admin_books():
    if not is_admin():
        return redirect(url_for("login"))

    search = request.args.get("search", "").strip()
    genre_id = request.args.get("genre_id", "")

    sql = """
        SELECT b.*, g.name AS genre, p.name AS publisher,
               STRING_AGG(a.last_name, ', ') AS authors
        FROM books b
        JOIN genres g ON g.genre_id = b.genre_id
        LEFT JOIN publishers p ON p.publisher_id = b.publisher_id
        LEFT JOIN book_authors ba ON ba.book_id = b.book_id
        LEFT JOIN authors a ON a.author_id = ba.author_id
        WHERE 1 = 1
    """
    params = []
    if search:
        sql += """ AND (b.title ILIKE %s OR b.isbn ILIKE %s OR b.book_id IN (
                        SELECT ba2.book_id FROM book_authors ba2
                        JOIN authors a2 ON a2.author_id = ba2.author_id
                        WHERE a2.last_name ILIKE %s))"""
        params += ["%" + search + "%"] * 3
    if genre_id:
        sql += " AND b.genre_id = %s"
        params.append(genre_id)
    sql += " GROUP BY b.book_id, g.name, p.name ORDER BY b.book_id"

    books = query_all(sql, params)
    genres = query_all("SELECT * FROM genres ORDER BY name")
    return render_template("admin/books.html", books=books, genres=genres,
                           search=search, genre_id=genre_id)


def book_form_data():
    """Read book fields from the form."""
    f = request.form
    return (
        f["title"].strip(),
        f["isbn"].strip(),
        f["genre_id"],
        f["publisher_id"] or None,
        f["publish_year"] or None,
        f["pages"] or None,
        f["total_copies"] or 1,
        f["description"].strip() or None,
    )


def save_book_authors(book_id):
    execute("DELETE FROM book_authors WHERE book_id = %s", (book_id,))
    for author_id in request.form.getlist("author_ids"):
        execute("INSERT INTO book_authors (book_id, author_id) VALUES (%s, %s)", (book_id, author_id))


@app.route("/admin/books/add", methods=["GET", "POST"])
def admin_book_add():
    if not is_admin():
        return redirect(url_for("login"))

    if request.method == "POST":
        data = book_form_data()
        total = data[6]
        result = execute("""
            INSERT INTO books (title, isbn, genre_id, publisher_id, publish_year, pages,
                               total_copies, description, available_copies)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)""", data + (total,))
        if result is True:
            new_book = query_one("SELECT book_id FROM books WHERE isbn = %s", (data[1],))
            save_book_authors(new_book["book_id"])
            flash("Book added", "success")
            return redirect(url_for("admin_books"))
        flash("Error: " + result, "error")

    return render_template("admin/book_form.html", book=None, book_author_ids=[],
                           genres=query_all("SELECT * FROM genres ORDER BY name"),
                           publishers=query_all("SELECT * FROM publishers ORDER BY name"),
                           authors=query_all("SELECT * FROM authors ORDER BY last_name"))


@app.route("/admin/books/<int:book_id>/edit", methods=["GET", "POST"])
def admin_book_edit(book_id):
    if not is_admin():
        return redirect(url_for("login"))

    if request.method == "POST":
        data = book_form_data()
        # When the total number of copies changes, recalculate available copies:
        # available = total - currently issued
        result = execute("""
            UPDATE books SET title = %s, isbn = %s, genre_id = %s, publisher_id = %s,
                   publish_year = %s, pages = %s, total_copies = %s, description = %s,
                   available_copies = %s - (SELECT COUNT(*) FROM loans
                                            WHERE book_id = %s AND status = 'issued')
            WHERE book_id = %s""", data + (data[6], book_id, book_id))
        if result is True:
            save_book_authors(book_id)
            flash("Book updated", "success")
            return redirect(url_for("admin_books"))
        flash("Error: " + result, "error")

    book = query_one("SELECT * FROM books WHERE book_id = %s", (book_id,))
    ids = [r["author_id"] for r in query_all("SELECT author_id FROM book_authors WHERE book_id = %s", (book_id,))]
    return render_template("admin/book_form.html", book=book, book_author_ids=ids,
                           genres=query_all("SELECT * FROM genres ORDER BY name"),
                           publishers=query_all("SELECT * FROM publishers ORDER BY name"),
                           authors=query_all("SELECT * FROM authors ORDER BY last_name"))


@app.route("/admin/books/<int:book_id>/delete", methods=["POST"])
def admin_book_delete(book_id):
    if not is_admin():
        return redirect(url_for("login"))
    result = execute("DELETE FROM books WHERE book_id = %s", (book_id,))
    if result is True:
        flash("Book deleted", "success")
    else:
        flash("Cannot delete the book: it has loan history", "error")
    return redirect(url_for("admin_books"))


# ---------------- Loans / requests ----------------
@app.route("/admin/loans")
def admin_loans():
    if not is_admin():
        return redirect(url_for("login"))

    status = request.args.get("status", "")
    search = request.args.get("search", "").strip()

    sql = """
        SELECT l.*, b.title, u.full_name, u.username,
               CASE WHEN l.status = 'issued' AND l.due_date < CURRENT_DATE
                    THEN TRUE ELSE FALSE END AS is_overdue
        FROM loans l
        JOIN books b ON b.book_id = l.book_id
        JOIN users u ON u.user_id = l.user_id
        WHERE 1 = 1
    """
    params = []
    if status == "overdue":
        sql += " AND l.status = 'issued' AND l.due_date < CURRENT_DATE"
    elif status:
        sql += " AND l.status = %s"
        params.append(status)
    if search:
        sql += " AND (u.full_name ILIKE %s OR b.title ILIKE %s)"
        params += ["%" + search + "%"] * 2
    sql += """ ORDER BY CASE l.status WHEN 'requested' THEN 1 WHEN 'issued' THEN 2 ELSE 3 END,
                        l.request_date DESC, l.loan_id DESC"""

    loans = query_all(sql, params)
    return render_template("admin/loans.html", loans=loans, status=status, search=search)


@app.route("/admin/loans/<int:loan_id>/<action>", methods=["POST"])
def admin_loan_action(loan_id, action):
    """Change status: issue, reject, return."""
    if not is_admin():
        return redirect(url_for("login"))

    loan = query_one("SELECT * FROM loans WHERE loan_id = %s", (loan_id,))
    if loan is None:
        return redirect(url_for("admin_loans"))

    if action == "issue" and loan["status"] == "requested":
        book = query_one("SELECT available_copies FROM books WHERE book_id = %s", (loan["book_id"],))
        if book["available_copies"] <= 0:
            flash("No free copies available to issue", "error")
        else:
            execute("""UPDATE loans SET status = 'issued', issue_date = CURRENT_DATE,
                              due_date = CURRENT_DATE + 14
                       WHERE loan_id = %s""", (loan_id,))
            execute("UPDATE books SET available_copies = available_copies - 1 WHERE book_id = %s",
                    (loan["book_id"],))
            flash("Book issued (loan period: 14 days)", "success")

    elif action == "reject" and loan["status"] == "requested":
        execute("UPDATE loans SET status = 'rejected' WHERE loan_id = %s", (loan_id,))
        flash("Request rejected", "success")

    elif action == "return" and loan["status"] == "issued":
        # Fine: 50 KZT for each overdue day
        execute("""UPDATE loans SET status = 'returned', return_date = CURRENT_DATE,
                          fine = GREATEST(CURRENT_DATE - due_date, 0) * 50
                   WHERE loan_id = %s""", (loan_id,))
        execute("UPDATE books SET available_copies = available_copies + 1 WHERE book_id = %s",
                (loan["book_id"],))
        flash("Book returned", "success")

    return redirect(request.referrer or url_for("admin_loans"))


if __name__ == "__main__":
    app.run(debug=True, port=5001)
