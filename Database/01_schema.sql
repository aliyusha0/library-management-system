-- =====================================================================
-- Library Management System
-- File 1: database structure (DDL)
-- =====================================================================

DROP TABLE IF EXISTS loans        CASCADE;
DROP TABLE IF EXISTS book_authors CASCADE;
DROP TABLE IF EXISTS books        CASCADE;
DROP TABLE IF EXISTS authors      CASCADE;
DROP TABLE IF EXISTS publishers   CASCADE;
DROP TABLE IF EXISTS genres       CASCADE;
DROP TABLE IF EXISTS users        CASCADE;

-- 1. Genres
CREATE TABLE genres (
    genre_id   SERIAL       PRIMARY KEY,
    name       VARCHAR(50)  NOT NULL UNIQUE
);

-- 2. Publishers
CREATE TABLE publishers (
    publisher_id  SERIAL       PRIMARY KEY,
    name          VARCHAR(100) NOT NULL UNIQUE,
    city          VARCHAR(50),
    founded_year  INT CHECK (founded_year BETWEEN 1500 AND 2100)
);

-- 3. Authors
CREATE TABLE authors (
    author_id   SERIAL       PRIMARY KEY,
    first_name  VARCHAR(50)  NOT NULL,
    last_name   VARCHAR(50)  NOT NULL,
    country     VARCHAR(50),
    birth_year  INT CHECK (birth_year BETWEEN 1000 AND 2100)
);

-- 4. Books
CREATE TABLE books (
    book_id           SERIAL       PRIMARY KEY,
    title             VARCHAR(200) NOT NULL,
    isbn              VARCHAR(20)  NOT NULL UNIQUE,
    genre_id          INT          NOT NULL REFERENCES genres(genre_id),
    publisher_id      INT          REFERENCES publishers(publisher_id) ON DELETE SET NULL,
    publish_year      INT CHECK (publish_year BETWEEN 1000 AND 2100),
    pages             INT CHECK (pages > 0),
    total_copies      INT          NOT NULL DEFAULT 1 CHECK (total_copies >= 0),
    available_copies  INT          NOT NULL DEFAULT 1 CHECK (available_copies >= 0),
    description       TEXT,
    added_at          DATE         NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT chk_copies CHECK (available_copies <= total_copies)
);

-- 5. Book-author link (many-to-many)
CREATE TABLE book_authors (
    book_id    INT NOT NULL REFERENCES books(book_id)     ON DELETE CASCADE,
    author_id  INT NOT NULL REFERENCES authors(author_id) ON DELETE CASCADE,
    PRIMARY KEY (book_id, author_id)
);

-- 6. Users (admins and readers)
CREATE TABLE users (
    user_id        SERIAL       PRIMARY KEY,
    username       VARCHAR(50)  NOT NULL UNIQUE,
    password       VARCHAR(50)  NOT NULL,
    full_name      VARCHAR(100) NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    phone          VARCHAR(20),
    role           VARCHAR(10)  NOT NULL DEFAULT 'reader'
                   CHECK (role IN ('admin', 'reader')),
    registered_at  DATE         NOT NULL DEFAULT CURRENT_DATE
);

-- 7. Loans (reader request -> issue -> return)
CREATE TABLE loans (
    loan_id       SERIAL       PRIMARY KEY,
    user_id       INT          NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    book_id       INT          NOT NULL REFERENCES books(book_id) ON DELETE RESTRICT,
    request_date  DATE         NOT NULL DEFAULT CURRENT_DATE,
    issue_date    DATE,
    due_date      DATE,
    return_date   DATE,
    status        VARCHAR(10)  NOT NULL DEFAULT 'requested'
                  CHECK (status IN ('requested', 'issued', 'returned', 'rejected')),
    fine          NUMERIC(8,2) NOT NULL DEFAULT 0 CHECK (fine >= 0),
    CONSTRAINT chk_due    CHECK (due_date IS NULL OR due_date >= issue_date),
    CONSTRAINT chk_return CHECK (return_date IS NULL OR return_date >= issue_date)
);
