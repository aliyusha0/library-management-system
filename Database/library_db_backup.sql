
-- PostgreSQL database dump

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: authors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.authors (
    author_id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    country character varying(50),
    birth_year integer,
    CONSTRAINT authors_birth_year_check CHECK (((birth_year >= 1000) AND (birth_year <= 2100)))
);


--
-- Name: authors_author_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.authors_author_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: authors_author_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.authors_author_id_seq OWNED BY public.authors.author_id;


--
-- Name: book_authors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.book_authors (
    book_id integer NOT NULL,
    author_id integer NOT NULL
);


--
-- Name: books; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.books (
    book_id integer NOT NULL,
    title character varying(200) NOT NULL,
    isbn character varying(20) NOT NULL,
    genre_id integer NOT NULL,
    publisher_id integer,
    publish_year integer,
    pages integer,
    total_copies integer DEFAULT 1 NOT NULL,
    available_copies integer DEFAULT 1 NOT NULL,
    description text,
    added_at date DEFAULT CURRENT_DATE NOT NULL,
    CONSTRAINT books_available_copies_check CHECK ((available_copies >= 0)),
    CONSTRAINT books_pages_check CHECK ((pages > 0)),
    CONSTRAINT books_publish_year_check CHECK (((publish_year >= 1000) AND (publish_year <= 2100))),
    CONSTRAINT books_total_copies_check CHECK ((total_copies >= 0)),
    CONSTRAINT chk_copies CHECK ((available_copies <= total_copies))
);


--
-- Name: books_book_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.books_book_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: books_book_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.books_book_id_seq OWNED BY public.books.book_id;


--
-- Name: genres; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.genres (
    genre_id integer NOT NULL,
    name character varying(50) NOT NULL
);


--
-- Name: genres_genre_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.genres_genre_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: genres_genre_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.genres_genre_id_seq OWNED BY public.genres.genre_id;


--
-- Name: loans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.loans (
    loan_id integer NOT NULL,
    user_id integer NOT NULL,
    book_id integer NOT NULL,
    request_date date DEFAULT CURRENT_DATE NOT NULL,
    issue_date date,
    due_date date,
    return_date date,
    status character varying(10) DEFAULT 'requested'::character varying NOT NULL,
    fine numeric(8,2) DEFAULT 0 NOT NULL,
    CONSTRAINT chk_due CHECK (((due_date IS NULL) OR (due_date >= issue_date))),
    CONSTRAINT chk_return CHECK (((return_date IS NULL) OR (return_date >= issue_date))),
    CONSTRAINT loans_fine_check CHECK ((fine >= (0)::numeric)),
    CONSTRAINT loans_status_check CHECK (((status)::text = ANY ((ARRAY['requested'::character varying, 'issued'::character varying, 'returned'::character varying, 'rejected'::character varying])::text[])))
);


--
-- Name: loans_loan_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.loans_loan_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: loans_loan_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.loans_loan_id_seq OWNED BY public.loans.loan_id;


--
-- Name: publishers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.publishers (
    publisher_id integer NOT NULL,
    name character varying(100) NOT NULL,
    city character varying(50),
    founded_year integer,
    CONSTRAINT publishers_founded_year_check CHECK (((founded_year >= 1500) AND (founded_year <= 2100)))
);


--
-- Name: publishers_publisher_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.publishers_publisher_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: publishers_publisher_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.publishers_publisher_id_seq OWNED BY public.publishers.publisher_id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    username character varying(50) NOT NULL,
    password character varying(50) NOT NULL,
    full_name character varying(100) NOT NULL,
    email character varying(100) NOT NULL,
    phone character varying(20),
    role character varying(10) DEFAULT 'reader'::character varying NOT NULL,
    registered_at date DEFAULT CURRENT_DATE NOT NULL,
    CONSTRAINT users_role_check CHECK (((role)::text = ANY ((ARRAY['admin'::character varying, 'reader'::character varying])::text[])))
);


--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- Name: authors author_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authors ALTER COLUMN author_id SET DEFAULT nextval('public.authors_author_id_seq'::regclass);


--
-- Name: books book_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.books ALTER COLUMN book_id SET DEFAULT nextval('public.books_book_id_seq'::regclass);


--
-- Name: genres genre_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.genres ALTER COLUMN genre_id SET DEFAULT nextval('public.genres_genre_id_seq'::regclass);


--
-- Name: loans loan_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loans ALTER COLUMN loan_id SET DEFAULT nextval('public.loans_loan_id_seq'::regclass);


--
-- Name: publishers publisher_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.publishers ALTER COLUMN publisher_id SET DEFAULT nextval('public.publishers_publisher_id_seq'::regclass);


--
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- Data for Name: authors; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.authors VALUES (1, 'Leo', 'Tolstoy', 'Russia', 1828);
INSERT INTO public.authors VALUES (2, 'Fyodor', 'Dostoevsky', 'Russia', 1821);
INSERT INTO public.authors VALUES (3, 'Abai', 'Kunanbayev', 'Kazakhstan', 1845);
INSERT INTO public.authors VALUES (4, 'Mukhtar', 'Auezov', 'Kazakhstan', 1897);
INSERT INTO public.authors VALUES (5, 'George', 'Orwell', 'UK', 1903);
INSERT INTO public.authors VALUES (6, 'Isaac', 'Asimov', 'USA', 1920);
INSERT INTO public.authors VALUES (7, 'Agatha', 'Christie', 'UK', 1890);
INSERT INTO public.authors VALUES (8, 'Arthur Conan', 'Doyle', 'UK', 1859);
INSERT INTO public.authors VALUES (9, 'J.R.R.', 'Tolkien', 'UK', 1892);
INSERT INTO public.authors VALUES (10, 'Ray', 'Bradbury', 'USA', 1920);
INSERT INTO public.authors VALUES (11, 'Stephen', 'Hawking', 'UK', 1942);
INSERT INTO public.authors VALUES (12, 'Yuval Noah', 'Harari', 'Israel', 1976);
INSERT INTO public.authors VALUES (13, 'Robert', 'Martin', 'USA', 1952);
INSERT INTO public.authors VALUES (14, 'Martin', 'Fowler', 'UK', 1963);
INSERT INTO public.authors VALUES (15, 'Kent', 'Beck', 'USA', 1961);
INSERT INTO public.authors VALUES (16, 'Olzhas', 'Suleimenov', 'Kazakhstan', 1936);
INSERT INTO public.authors VALUES (17, 'Arkady', 'Strugatsky', 'Russia', 1925);
INSERT INTO public.authors VALUES (18, 'Boris', 'Strugatsky', 'Russia', 1933);
INSERT INTO public.authors VALUES (19, 'Andrew', 'Hunt', NULL, NULL);
INSERT INTO public.authors VALUES (20, 'David', 'Thomas', NULL, NULL);


--
-- Data for Name: book_authors; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.book_authors VALUES (1, 1);
INSERT INTO public.book_authors VALUES (2, 1);
INSERT INTO public.book_authors VALUES (3, 2);
INSERT INTO public.book_authors VALUES (4, 2);
INSERT INTO public.book_authors VALUES (5, 3);
INSERT INTO public.book_authors VALUES (6, 4);
INSERT INTO public.book_authors VALUES (7, 5);
INSERT INTO public.book_authors VALUES (8, 5);
INSERT INTO public.book_authors VALUES (9, 6);
INSERT INTO public.book_authors VALUES (10, 6);
INSERT INTO public.book_authors VALUES (11, 7);
INSERT INTO public.book_authors VALUES (12, 7);
INSERT INTO public.book_authors VALUES (13, 8);
INSERT INTO public.book_authors VALUES (14, 8);
INSERT INTO public.book_authors VALUES (15, 9);
INSERT INTO public.book_authors VALUES (16, 9);
INSERT INTO public.book_authors VALUES (17, 10);
INSERT INTO public.book_authors VALUES (18, 10);
INSERT INTO public.book_authors VALUES (19, 11);
INSERT INTO public.book_authors VALUES (20, 12);
INSERT INTO public.book_authors VALUES (21, 12);
INSERT INTO public.book_authors VALUES (22, 13);
INSERT INTO public.book_authors VALUES (23, 13);
INSERT INTO public.book_authors VALUES (24, 14);
INSERT INTO public.book_authors VALUES (24, 15);
INSERT INTO public.book_authors VALUES (25, 15);
INSERT INTO public.book_authors VALUES (26, 19);
INSERT INTO public.book_authors VALUES (26, 20);
INSERT INTO public.book_authors VALUES (27, 16);
INSERT INTO public.book_authors VALUES (28, 17);
INSERT INTO public.book_authors VALUES (28, 18);
INSERT INTO public.book_authors VALUES (29, 17);
INSERT INTO public.book_authors VALUES (29, 18);
INSERT INTO public.book_authors VALUES (30, 17);
INSERT INTO public.book_authors VALUES (30, 18);
INSERT INTO public.book_authors VALUES (31, 4);


--
-- Data for Name: books; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.books VALUES (1, 'War and Peace', '978-5-04-000001-1', 5, 1, 1869, 1300, 4, 4, 'An epic novel about Russian society during the Napoleonic Wars.', '2024-01-10');
INSERT INTO public.books VALUES (2, 'Anna Karenina', '978-5-04-000002-8', 1, 1, 1877, 864, 3, 3, 'The tragic love story of a married woman.', '2024-01-29');
INSERT INTO public.books VALUES (3, 'Crime and Punishment', '978-5-17-000003-5', 5, 2, 1866, 672, 5, 5, 'A novel about the student Raskolnikov.', '2024-02-17');
INSERT INTO public.books VALUES (4, 'The Idiot', '978-5-17-000004-2', 5, 2, 1869, 640, 2, 2, NULL, '2024-03-07');
INSERT INTO public.books VALUES (5, 'Book of Words', '978-601-7-00005-9', 5, 3, 1890, 240, 6, 6, 'Philosophical reflections of Abai.', '2024-03-26');
INSERT INTO public.books VALUES (6, 'The Path of Abai', '978-601-7-00006-6', 1, 3, 1942, 1100, 4, 4, 'An epic novel about the life of Abai Kunanbayev.', '2024-04-14');
INSERT INTO public.books VALUES (7, '1984', '978-0-14-000007-3', 2, 4, 1949, 328, 5, 4, 'A dystopian novel about a totalitarian state.', '2024-05-03');
INSERT INTO public.books VALUES (8, 'Animal Farm', '978-0-14-000008-0', 1, 4, 1945, 112, 3, 3, 'A satirical allegorical novella.', '2024-05-22');
INSERT INTO public.books VALUES (9, 'Foundation', '978-0-55-000009-7', 2, 4, 1951, 255, 3, 3, 'The first book of the Foundation series.', '2024-06-10');
INSERT INTO public.books VALUES (10, 'I, Robot', '978-0-55-000010-3', 2, 4, 1950, 253, 2, 2, 'A collection of stories about robots and the Three Laws of Robotics.', '2024-06-29');
INSERT INTO public.books VALUES (11, 'Murder on the Orient Express', '978-5-04-000011-0', 3, 1, 1934, 256, 4, 4, 'A detective story featuring Hercule Poirot.', '2024-07-18');
INSERT INTO public.books VALUES (12, 'And Then There Were None', '978-5-04-000012-7', 3, 1, 1939, 288, 3, 2, NULL, '2024-08-06');
INSERT INTO public.books VALUES (13, 'The Hound of the Baskervilles', '978-5-17-000013-4', 3, 2, 1902, 256, 3, 3, 'An investigation by Sherlock Holmes.', '2024-08-25');
INSERT INTO public.books VALUES (14, 'A Study in Scarlet', '978-5-17-000014-1', 3, 2, 1887, 192, 2, 2, NULL, '2024-09-13');
INSERT INTO public.books VALUES (15, 'The Lord of the Rings', '978-5-17-000015-8', 4, 2, 1954, 1200, 5, 4, 'An epic story about the One Ring.', '2024-10-02');
INSERT INTO public.books VALUES (16, 'The Hobbit', '978-5-17-000016-5', 4, 2, 1937, 320, 4, 4, 'The journey of Bilbo Baggins.', '2024-10-21');
INSERT INTO public.books VALUES (17, 'Fahrenheit 451', '978-5-04-000017-2', 2, 1, 1953, 256, 4, 4, 'A dystopia about a world where books are burned.', '2024-11-09');
INSERT INTO public.books VALUES (18, 'The Martian Chronicles', '978-5-04-000018-9', 2, 1, 1950, 320, 2, 2, NULL, '2024-11-28');
INSERT INTO public.books VALUES (19, 'A Brief History of Time', '978-5-17-000019-6', 6, 2, 1988, 256, 3, 3, 'A popular introduction to cosmology and black holes.', '2024-12-17');
INSERT INTO public.books VALUES (20, 'Sapiens: A Brief History of Humankind', '978-5-90-000020-2', 8, 3, 2011, 512, 5, 5, 'The history of the species Homo sapiens.', '2025-01-05');
INSERT INTO public.books VALUES (21, 'Homo Deus', '978-5-90-000021-9', 6, 3, 2015, 496, 2, 1, NULL, '2025-01-24');
INSERT INTO public.books VALUES (22, 'Clean Code', '978-0-13-000022-6', 7, 5, 2008, 464, 4, 3, 'Principles of writing clean code.', '2025-02-12');
INSERT INTO public.books VALUES (23, 'Clean Architecture', '978-0-13-000023-3', 7, 5, 2017, 432, 2, 2, 'Architecture of software systems.', '2025-03-03');
INSERT INTO public.books VALUES (24, 'Refactoring', '978-0-13-000024-0', 7, 5, 1999, 448, 3, 3, 'Improving the design of existing code.', '2025-03-22');
INSERT INTO public.books VALUES (25, 'Test-Driven Development', '978-0-32-000025-7', 7, 5, 2002, 240, 2, 2, NULL, '2025-04-10');
INSERT INTO public.books VALUES (26, 'The Pragmatic Programmer', '978-0-20-000026-4', 7, 7, 1999, 352, 3, 2, 'Practical advice for software developers.', '2025-04-29');
INSERT INTO public.books VALUES (27, 'Az i Ya', '978-601-7-00027-1', 8, 6, 1975, 304, 2, 1, 'A book about The Tale of Igor''s Campaign.', '2025-05-18');
INSERT INTO public.books VALUES (28, 'Roadside Picnic', '978-5-17-000028-8', 2, 2, 1972, 256, 4, 4, 'A novel about the Zone and the stalkers.', '2025-06-06');
INSERT INTO public.books VALUES (29, 'Hard to Be a God', '978-5-17-000029-5', 2, 2, 1964, 288, 3, 3, NULL, '2025-06-25');
INSERT INTO public.books VALUES (30, 'Monday Begins on Saturday', '978-5-17-000030-1', 4, 2, 1965, 320, 2, 1, 'A fairy tale for junior research scientists.', '2025-07-14');
INSERT INTO public.books VALUES (31, 'Abai Zholy (Volume 1)', '978-601-7-00031-8', 1, 6, 1942, 560, 3, 3, NULL, '2025-08-02');
INSERT INTO public.books VALUES (32, 'Learning SQL', '978-5-49-000032-5', 7, 7, 2020, 400, 3, 3, 'An SQL textbook for beginners.', '2025-08-21');


--
-- Data for Name: genres; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.genres VALUES (1, 'Novel');
INSERT INTO public.genres VALUES (2, 'Science Fiction');
INSERT INTO public.genres VALUES (3, 'Detective');
INSERT INTO public.genres VALUES (4, 'Fantasy');
INSERT INTO public.genres VALUES (5, 'Classics');
INSERT INTO public.genres VALUES (6, 'Science');
INSERT INTO public.genres VALUES (7, 'Programming');
INSERT INTO public.genres VALUES (8, 'History');


--
-- Data for Name: loans; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.loans VALUES (1, 10, 7, '2025-01-16', '2025-01-16', '2025-01-30', '2025-02-04', 'returned', 250.00);
INSERT INTO public.loans VALUES (2, 5, 25, '2025-02-13', '2025-02-13', '2025-02-27', '2025-02-25', 'returned', 0.00);
INSERT INTO public.loans VALUES (3, 5, 15, '2025-02-16', '2025-02-17', '2025-03-03', '2025-03-03', 'returned', 0.00);
INSERT INTO public.loans VALUES (4, 6, 2, '2025-02-21', '2025-02-22', '2025-03-08', '2025-03-19', 'returned', 550.00);
INSERT INTO public.loans VALUES (5, 11, 16, '2025-03-05', '2025-03-07', '2025-03-21', '2025-03-15', 'returned', 0.00);
INSERT INTO public.loans VALUES (6, 3, 15, '2025-03-15', '2025-03-16', '2025-03-30', '2025-03-24', 'returned', 0.00);
INSERT INTO public.loans VALUES (7, 6, 23, '2025-03-16', '2025-03-17', '2025-03-31', '2025-03-30', 'returned', 0.00);
INSERT INTO public.loans VALUES (8, 3, 1, '2025-03-28', '2025-03-28', '2025-04-11', '2025-04-22', 'returned', 550.00);
INSERT INTO public.loans VALUES (9, 7, 28, '2025-04-01', '2025-04-03', '2025-04-17', '2025-04-28', 'returned', 550.00);
INSERT INTO public.loans VALUES (10, 10, 4, '2025-04-09', '2025-04-10', '2025-04-24', '2025-04-15', 'returned', 0.00);
INSERT INTO public.loans VALUES (11, 4, 25, '2025-04-14', '2025-04-15', '2025-04-29', '2025-05-10', 'returned', 550.00);
INSERT INTO public.loans VALUES (12, 7, 1, '2025-04-23', '2025-04-24', '2025-05-08', '2025-05-13', 'returned', 250.00);
INSERT INTO public.loans VALUES (13, 6, 17, '2025-05-03', '2025-05-05', '2025-05-19', '2025-05-24', 'returned', 250.00);
INSERT INTO public.loans VALUES (14, 13, 28, '2025-05-10', '2025-05-11', '2025-05-25', '2025-06-05', 'returned', 550.00);
INSERT INTO public.loans VALUES (15, 7, 30, '2025-05-15', '2025-05-17', '2025-05-31', '2025-05-22', 'returned', 0.00);
INSERT INTO public.loans VALUES (16, 2, 22, '2025-05-18', '2025-05-19', '2025-06-02', '2025-05-29', 'returned', 0.00);
INSERT INTO public.loans VALUES (17, 12, 2, '2025-05-18', '2025-05-19', '2025-06-02', '2025-05-29', 'returned', 0.00);
INSERT INTO public.loans VALUES (18, 6, 17, '2025-05-27', '2025-05-29', '2025-06-12', '2025-06-17', 'returned', 250.00);
INSERT INTO public.loans VALUES (19, 12, 28, '2025-05-27', '2025-05-28', '2025-06-11', '2025-06-16', 'returned', 250.00);
INSERT INTO public.loans VALUES (20, 4, 13, '2025-06-06', '2025-06-07', '2025-06-21', '2025-07-02', 'returned', 550.00);
INSERT INTO public.loans VALUES (21, 6, 22, '2025-06-17', '2025-06-18', '2025-07-02', '2025-07-13', 'returned', 550.00);
INSERT INTO public.loans VALUES (22, 4, 16, '2025-06-24', '2025-06-25', '2025-07-09', '2025-07-07', 'returned', 0.00);
INSERT INTO public.loans VALUES (23, 9, 11, '2025-07-05', '2025-07-05', '2025-07-19', '2025-07-15', 'returned', 0.00);
INSERT INTO public.loans VALUES (24, 6, 30, '2025-07-10', NULL, NULL, NULL, 'rejected', 0.00);
INSERT INTO public.loans VALUES (25, 2, 28, '2025-07-21', '2025-07-22', '2025-08-05', '2025-07-30', 'returned', 0.00);
INSERT INTO public.loans VALUES (26, 11, 7, '2025-07-22', '2025-07-23', '2025-08-06', '2025-08-02', 'returned', 0.00);
INSERT INTO public.loans VALUES (27, 2, 16, '2025-07-28', '2025-07-30', '2025-08-13', '2025-08-09', 'returned', 0.00);
INSERT INTO public.loans VALUES (28, 3, 23, '2025-08-08', '2025-08-10', '2025-08-24', '2025-08-18', 'returned', 0.00);
INSERT INTO public.loans VALUES (29, 5, 28, '2025-08-17', '2025-08-19', '2025-09-02', '2025-09-07', 'returned', 250.00);
INSERT INTO public.loans VALUES (30, 3, 28, '2025-08-26', '2025-08-26', '2025-09-09', '2025-09-07', 'returned', 0.00);
INSERT INTO public.loans VALUES (31, 4, 14, '2025-08-31', '2025-08-31', '2025-09-14', '2025-09-19', 'returned', 250.00);
INSERT INTO public.loans VALUES (32, 4, 11, '2025-09-02', '2025-09-04', '2025-09-18', '2025-09-16', 'returned', 0.00);
INSERT INTO public.loans VALUES (33, 15, 13, '2025-09-09', '2025-09-10', '2025-09-24', '2025-09-24', 'returned', 0.00);
INSERT INTO public.loans VALUES (34, 7, 7, '2025-09-12', '2025-09-13', '2025-09-27', '2025-09-26', 'returned', 0.00);
INSERT INTO public.loans VALUES (35, 10, 21, '2025-09-13', '2025-09-13', '2025-09-27', '2025-09-26', 'returned', 0.00);
INSERT INTO public.loans VALUES (36, 10, 30, '2025-09-17', '2025-09-17', '2025-10-01', '2025-10-03', 'returned', 100.00);
INSERT INTO public.loans VALUES (37, 12, 6, '2025-09-17', '2025-09-17', '2025-10-01', '2025-09-29', 'returned', 0.00);
INSERT INTO public.loans VALUES (38, 10, 20, '2025-09-19', '2025-09-21', '2025-10-05', '2025-10-03', 'returned', 0.00);
INSERT INTO public.loans VALUES (39, 10, 27, '2025-09-20', '2025-09-21', '2025-10-05', '2025-09-26', 'returned', 0.00);
INSERT INTO public.loans VALUES (40, 14, 4, '2025-09-25', '2025-09-26', '2025-10-10', '2025-10-09', 'returned', 0.00);
INSERT INTO public.loans VALUES (41, 8, 23, '2025-09-26', '2025-09-28', '2025-10-12', '2025-10-11', 'returned', 0.00);
INSERT INTO public.loans VALUES (42, 13, 23, '2025-09-30', '2025-10-02', '2025-10-16', '2025-10-10', 'returned', 0.00);
INSERT INTO public.loans VALUES (43, 16, 2, '2025-10-05', '2025-10-06', '2025-10-20', '2025-10-18', 'returned', 0.00);
INSERT INTO public.loans VALUES (44, 5, 2, '2025-10-13', '2025-10-13', '2025-10-27', '2025-10-21', 'returned', 0.00);
INSERT INTO public.loans VALUES (45, 5, 25, '2025-10-16', '2025-10-17', '2025-10-31', '2025-10-27', 'returned', 0.00);
INSERT INTO public.loans VALUES (46, 6, 18, '2025-10-20', '2025-10-22', '2025-11-05', '2025-11-05', 'returned', 0.00);
INSERT INTO public.loans VALUES (47, 2, 15, '2025-10-23', '2025-10-24', '2025-11-07', '2025-11-07', 'returned', 0.00);
INSERT INTO public.loans VALUES (48, 14, 21, '2025-11-12', '2025-11-13', '2025-11-27', '2025-11-27', 'returned', 0.00);
INSERT INTO public.loans VALUES (49, 5, 11, '2025-11-19', '2025-11-19', '2025-12-03', '2025-12-02', 'returned', 0.00);
INSERT INTO public.loans VALUES (50, 10, 22, '2025-11-28', '2025-11-28', '2025-12-12', '2025-12-08', 'returned', 0.00);
INSERT INTO public.loans VALUES (51, 2, 16, '2025-12-02', '2025-12-02', '2025-12-16', '2025-12-16', 'returned', 0.00);
INSERT INTO public.loans VALUES (52, 3, 26, '2025-12-18', '2025-12-18', '2026-01-01', '2025-12-30', 'returned', 0.00);
INSERT INTO public.loans VALUES (53, 10, 22, '2025-12-19', '2025-12-20', '2026-01-03', '2025-12-30', 'returned', 0.00);
INSERT INTO public.loans VALUES (54, 16, 8, '2025-12-23', '2025-12-24', '2026-01-07', '2025-12-29', 'returned', 0.00);
INSERT INTO public.loans VALUES (55, 16, 13, '2025-12-28', '2025-12-28', '2026-01-11', '2026-01-22', 'returned', 550.00);
INSERT INTO public.loans VALUES (56, 17, 10, '2026-01-06', '2026-01-06', '2026-01-20', '2026-01-31', 'returned', 550.00);
INSERT INTO public.loans VALUES (57, 16, 15, '2026-01-08', '2026-01-08', '2026-01-22', '2026-01-18', 'returned', 0.00);
INSERT INTO public.loans VALUES (58, 5, 28, '2026-01-10', '2026-01-11', '2026-01-25', '2026-01-21', 'returned', 0.00);
INSERT INTO public.loans VALUES (59, 8, 10, '2026-01-22', '2026-01-24', '2026-02-07', '2026-02-12', 'returned', 250.00);
INSERT INTO public.loans VALUES (60, 16, 23, '2026-01-22', '2026-01-22', '2026-02-05', '2026-02-03', 'returned', 0.00);
INSERT INTO public.loans VALUES (61, 4, 25, '2026-01-30', '2026-01-31', '2026-02-14', '2026-02-19', 'returned', 250.00);
INSERT INTO public.loans VALUES (62, 6, 15, '2026-02-01', '2026-02-03', '2026-02-17', '2026-02-15', 'returned', 0.00);
INSERT INTO public.loans VALUES (63, 15, 32, '2026-02-06', '2026-02-08', '2026-02-22', '2026-02-24', 'returned', 100.00);
INSERT INTO public.loans VALUES (64, 9, 17, '2026-02-14', '2026-02-16', '2026-03-02', '2026-03-01', 'returned', 0.00);
INSERT INTO public.loans VALUES (65, 3, 21, '2026-02-19', '2026-02-19', '2026-03-05', '2026-03-16', 'returned', 550.00);
INSERT INTO public.loans VALUES (66, 4, 27, '2026-02-26', '2026-02-27', '2026-03-13', '2026-03-13', 'returned', 0.00);
INSERT INTO public.loans VALUES (67, 11, 28, '2026-02-27', '2026-03-01', '2026-03-15', '2026-03-14', 'returned', 0.00);
INSERT INTO public.loans VALUES (68, 4, 30, '2026-03-05', '2026-03-07', '2026-03-21', '2026-03-19', 'returned', 0.00);
INSERT INTO public.loans VALUES (69, 3, 14, '2026-03-11', '2026-03-13', '2026-03-27', '2026-03-18', 'returned', 0.00);
INSERT INTO public.loans VALUES (70, 15, 22, '2026-03-16', '2026-03-17', '2026-03-31', '2026-03-25', 'returned', 0.00);
INSERT INTO public.loans VALUES (71, 10, 15, '2026-03-19', '2026-03-20', '2026-04-03', '2026-04-03', 'returned', 0.00);
INSERT INTO public.loans VALUES (72, 11, 14, '2026-03-21', '2026-03-23', '2026-04-06', '2026-04-06', 'returned', 0.00);
INSERT INTO public.loans VALUES (73, 16, 19, '2026-03-23', '2026-03-25', '2026-04-08', '2026-04-13', 'returned', 250.00);
INSERT INTO public.loans VALUES (74, 19, 7, '2026-03-28', '2026-03-30', '2026-04-13', '2026-04-04', 'returned', 0.00);
INSERT INTO public.loans VALUES (75, 9, 18, '2026-03-31', '2026-04-01', '2026-04-15', '2026-04-13', 'returned', 0.00);
INSERT INTO public.loans VALUES (76, 16, 29, '2026-04-02', '2026-04-04', '2026-04-18', '2026-04-20', 'returned', 100.00);
INSERT INTO public.loans VALUES (77, 13, 20, '2026-04-03', '2026-04-04', '2026-04-18', '2026-04-23', 'returned', 250.00);
INSERT INTO public.loans VALUES (78, 17, 2, '2026-04-18', '2026-04-20', '2026-05-04', '2026-05-04', 'returned', 0.00);
INSERT INTO public.loans VALUES (79, 10, 3, '2026-04-20', '2026-04-21', '2026-05-05', '2026-04-29', 'returned', 0.00);
INSERT INTO public.loans VALUES (80, 13, 7, '2026-04-20', '2026-04-22', '2026-05-06', '2026-05-02', 'returned', 0.00);
INSERT INTO public.loans VALUES (81, 9, 9, '2026-05-04', '2026-05-06', '2026-05-20', '2026-05-18', 'returned', 0.00);
INSERT INTO public.loans VALUES (82, 6, 28, '2026-05-06', '2026-05-06', '2026-05-20', '2026-05-19', 'returned', 0.00);
INSERT INTO public.loans VALUES (83, 19, 19, '2026-05-06', '2026-05-07', '2026-05-21', '2026-05-15', 'returned', 0.00);
INSERT INTO public.loans VALUES (84, 8, 14, '2026-05-15', '2026-05-17', '2026-05-31', '2026-06-05', 'returned', 250.00);
INSERT INTO public.loans VALUES (85, 4, 6, '2026-05-17', '2026-05-19', '2026-06-02', '2026-05-29', 'returned', 0.00);
INSERT INTO public.loans VALUES (86, 19, 29, '2026-05-23', '2026-05-24', '2026-06-07', '2026-06-09', 'returned', 100.00);
INSERT INTO public.loans VALUES (87, 14, 32, '2026-05-24', '2026-05-26', '2026-06-09', '2026-05-31', 'returned', 0.00);
INSERT INTO public.loans VALUES (88, 16, 4, '2026-05-31', '2026-05-31', '2026-06-14', '2026-06-16', 'returned', 100.00);
INSERT INTO public.loans VALUES (89, 18, 16, '2026-06-03', '2026-06-03', '2026-06-17', '2026-06-22', 'returned', 250.00);
INSERT INTO public.loans VALUES (90, 20, 17, '2026-06-03', '2026-06-04', '2026-06-18', '2026-06-18', 'returned', 0.00);
INSERT INTO public.loans VALUES (91, 20, 16, '2026-06-04', '2026-06-05', '2026-06-19', '2026-06-30', 'returned', 550.00);
INSERT INTO public.loans VALUES (92, 19, 9, '2026-06-09', '2026-06-10', '2026-06-24', '2026-06-20', 'returned', 0.00);
INSERT INTO public.loans VALUES (93, 9, 9, '2026-06-10', '2026-06-10', '2026-06-24', '2026-06-18', 'returned', 0.00);
INSERT INTO public.loans VALUES (94, 12, 2, '2026-06-10', '2026-06-10', '2026-06-24', '2026-06-26', 'returned', 100.00);
INSERT INTO public.loans VALUES (95, 20, 7, '2026-06-12', '2026-06-14', '2026-06-28', '2026-06-27', 'returned', 0.00);
INSERT INTO public.loans VALUES (96, 19, 16, '2026-06-23', '2026-06-24', '2026-07-08', '2026-07-08', 'returned', 0.00);
INSERT INTO public.loans VALUES (97, 11, 1, '2026-07-05', '2026-07-05', '2026-07-19', '2026-07-10', 'returned', 0.00);
INSERT INTO public.loans VALUES (98, 8, 13, '2026-07-08', '2026-07-09', '2026-07-23', '2026-07-19', 'returned', 0.00);
INSERT INTO public.loans VALUES (99, 7, 29, '2026-07-15', '2026-07-17', '2026-07-31', '2026-08-05', 'returned', 250.00);
INSERT INTO public.loans VALUES (100, 20, 7, '2026-07-22', '2026-07-22', '2026-08-05', '2026-07-30', 'returned', 0.00);
INSERT INTO public.loans VALUES (101, 12, 8, '2026-07-22', '2026-07-24', '2026-08-07', '2026-08-03', 'returned', 0.00);
INSERT INTO public.loans VALUES (102, 2, 28, '2026-07-26', '2026-07-28', '2026-08-11', '2026-08-05', 'returned', 0.00);
INSERT INTO public.loans VALUES (103, 20, 13, '2026-07-29', NULL, NULL, NULL, 'rejected', 0.00);
INSERT INTO public.loans VALUES (104, 19, 4, '2026-08-10', NULL, NULL, NULL, 'rejected', 0.00);
INSERT INTO public.loans VALUES (105, 6, 6, '2026-08-12', '2026-08-12', '2026-08-26', '2026-08-28', 'returned', 100.00);
INSERT INTO public.loans VALUES (106, 20, 3, '2026-08-13', '2026-08-13', '2026-08-27', '2026-08-27', 'returned', 0.00);
INSERT INTO public.loans VALUES (107, 16, 7, '2026-08-15', '2026-08-15', '2026-08-29', '2026-08-23', 'returned', 0.00);
INSERT INTO public.loans VALUES (108, 19, 15, '2026-08-16', '2026-08-16', '2026-08-30', '2026-08-28', 'returned', 0.00);
INSERT INTO public.loans VALUES (109, 18, 16, '2026-08-16', '2026-08-18', '2026-09-01', '2026-08-30', 'returned', 0.00);
INSERT INTO public.loans VALUES (110, 16, 1, '2026-08-23', '2026-08-24', '2026-09-07', '2026-09-12', 'returned', 250.00);
INSERT INTO public.loans VALUES (111, 11, 28, '2026-08-23', '2026-08-25', '2026-09-08', '2026-09-13', 'returned', 250.00);
INSERT INTO public.loans VALUES (112, 19, 4, '2026-08-29', '2026-08-29', '2026-09-12', '2026-09-03', 'returned', 0.00);
INSERT INTO public.loans VALUES (113, 20, 11, '2026-08-29', '2026-08-31', '2026-09-14', '2026-09-12', 'returned', 0.00);
INSERT INTO public.loans VALUES (114, 19, 19, '2026-09-04', '2026-09-06', '2026-09-20', '2026-09-14', 'returned', 0.00);
INSERT INTO public.loans VALUES (115, 20, 20, '2026-09-05', '2026-09-05', '2026-09-19', '2026-09-18', 'returned', 0.00);
INSERT INTO public.loans VALUES (116, 16, 16, '2026-09-07', '2026-09-09', '2026-09-23', '2026-09-23', 'returned', 0.00);
INSERT INTO public.loans VALUES (117, 13, 28, '2026-09-14', '2026-09-16', '2026-09-30', '2026-10-02', 'returned', 100.00);
INSERT INTO public.loans VALUES (118, 20, 25, '2026-09-24', NULL, NULL, NULL, 'rejected', 0.00);
INSERT INTO public.loans VALUES (119, 15, 27, '2026-09-26', '2026-09-26', '2026-10-10', '2026-10-04', 'returned', 0.00);
INSERT INTO public.loans VALUES (120, 20, 31, '2026-09-30', '2026-10-02', '2026-10-16', '2026-10-12', 'returned', 0.00);
INSERT INTO public.loans VALUES (121, 12, 28, '2026-10-02', '2026-10-02', '2026-10-16', '2026-10-16', 'returned', 0.00);
INSERT INTO public.loans VALUES (122, 19, 6, '2026-10-05', NULL, NULL, NULL, 'rejected', 0.00);
INSERT INTO public.loans VALUES (123, 19, 10, '2026-10-09', '2026-10-10', '2026-10-24', '2026-10-24', 'returned', 0.00);
INSERT INTO public.loans VALUES (124, 12, 29, '2026-10-09', '2026-10-11', '2026-10-25', '2026-10-25', 'returned', 0.00);
INSERT INTO public.loans VALUES (125, 4, 15, '2026-10-09', '2026-10-11', '2026-10-25', '2026-10-24', 'returned', 0.00);
INSERT INTO public.loans VALUES (126, 8, 11, '2026-10-16', '2026-10-18', '2026-11-01', '2026-11-03', 'returned', 100.00);
INSERT INTO public.loans VALUES (127, 10, 16, '2026-10-19', '2026-10-21', '2026-11-04', '2026-11-06', 'returned', 100.00);
INSERT INTO public.loans VALUES (128, 4, 7, '2026-10-20', '2026-10-20', '2026-11-03', NULL, 'issued', 0.00);
INSERT INTO public.loans VALUES (129, 10, 23, '2026-10-23', '2026-10-25', '2026-11-08', '2026-11-13', 'returned', 250.00);
INSERT INTO public.loans VALUES (130, 19, 31, '2026-10-27', '2026-10-29', '2026-11-12', '2026-11-23', 'returned', 550.00);
INSERT INTO public.loans VALUES (131, 4, 1, '2026-10-30', '2026-10-31', '2026-11-14', '2026-11-16', 'returned', 100.00);
INSERT INTO public.loans VALUES (132, 8, 5, '2026-11-01', '2026-11-02', '2026-11-16', '2026-11-14', 'returned', 0.00);
INSERT INTO public.loans VALUES (133, 9, 15, '2026-11-02', '2026-11-02', '2026-11-16', NULL, 'issued', 0.00);
INSERT INTO public.loans VALUES (134, 14, 15, '2026-11-08', '2026-11-08', '2026-11-22', '2026-11-22', 'returned', 0.00);
INSERT INTO public.loans VALUES (135, 13, 22, '2026-11-10', '2026-11-10', '2026-11-24', NULL, 'issued', 0.00);
INSERT INTO public.loans VALUES (136, 15, 1, '2026-11-19', '2026-11-21', '2026-12-05', '2026-12-03', 'returned', 0.00);
INSERT INTO public.loans VALUES (137, 6, 30, '2026-11-19', '2026-11-21', '2026-12-05', NULL, 'issued', 0.00);
INSERT INTO public.loans VALUES (138, 15, 12, '2026-11-21', '2026-11-22', '2026-12-06', NULL, 'issued', 0.00);
INSERT INTO public.loans VALUES (139, 12, 14, '2026-11-22', '2026-11-24', '2026-12-08', '2026-12-10', 'returned', 100.00);
INSERT INTO public.loans VALUES (140, 19, 1, '2026-11-22', '2026-11-22', '2026-12-06', '2026-12-04', 'returned', 0.00);
INSERT INTO public.loans VALUES (141, 11, 26, '2026-11-23', '2026-11-24', '2026-12-08', NULL, 'issued', 0.00);
INSERT INTO public.loans VALUES (142, 12, 27, '2026-12-06', '2026-12-07', '2026-12-21', NULL, 'issued', 0.00);
INSERT INTO public.loans VALUES (143, 16, 21, '2026-12-07', '2026-12-08', '2026-12-22', NULL, 'issued', 0.00);
INSERT INTO public.loans VALUES (144, 2, 9, '2026-12-08', NULL, NULL, NULL, 'requested', 0.00);
INSERT INTO public.loans VALUES (145, 5, 20, '2026-12-09', NULL, NULL, NULL, 'requested', 0.00);
INSERT INTO public.loans VALUES (146, 11, 3, '2026-12-10', NULL, NULL, NULL, 'requested', 0.00);
INSERT INTO public.loans VALUES (147, 17, 26, '2026-12-10', NULL, NULL, NULL, 'requested', 0.00);


--
-- Data for Name: publishers; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.publishers VALUES (1, 'Eksmo', 'Moscow', 1991);
INSERT INTO public.publishers VALUES (2, 'AST', 'Moscow', 1990);
INSERT INTO public.publishers VALUES (3, 'Foliant', 'Astana', 1996);
INSERT INTO public.publishers VALUES (4, 'Penguin Books', 'London', 1935);
INSERT INTO public.publishers VALUES (5, 'O''Reilly Media', 'Sebastopol', 1978);
INSERT INTO public.publishers VALUES (6, 'Mektep', 'Almaty', 1947);
INSERT INTO public.publishers VALUES (7, 'Piter', 'Saint Petersburg', 1991);


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.users VALUES (1, 'admin', 'admin123', 'Library Administrator', 'admin@library.kz', '+7-701-000-0000', 'admin', '2024-01-01');
INSERT INTO public.users VALUES (2, 'aidana', 'user123', 'Aidana Serikova', 'aidana@mail.kz', '+7-701-111-2233', 'reader', '2024-02-11');
INSERT INTO public.users VALUES (3, 'timur', 'user123', 'Timur Akhmetov', 'timur@mail.kz', '+7-702-222-3344', 'reader', '2024-03-05');
INSERT INTO public.users VALUES (4, 'dana', 'user123', 'Dana Nurlanova', 'dana@gmail.com', NULL, 'reader', '2024-03-20');
INSERT INTO public.users VALUES (5, 'arman', 'user123', 'Arman Kassymov', 'arman@gmail.com', '+7-705-444-5566', 'reader', '2024-04-14');
INSERT INTO public.users VALUES (6, 'madina', 'user123', 'Madina Zhumabayeva', 'madina@mail.kz', '+7-707-555-6677', 'reader', '2024-05-02');
INSERT INTO public.users VALUES (7, 'ivan', 'user123', 'Ivan Petrov', 'ivan.petrov@yandex.kz', '', 'reader', '2024-06-18');
INSERT INTO public.users VALUES (8, 'aruzhan', 'user123', 'Aruzhan Bekova', 'aruzhan@gmail.com', '+7-708-666-7788', 'reader', '2024-07-07');
INSERT INTO public.users VALUES (9, 'daniyar', 'user123', 'Daniyar Omarov', 'daniyar@mail.kz', NULL, 'reader', '2024-09-01');
INSERT INTO public.users VALUES (10, 'alina', 'user123', 'Alina Kim', 'alina.kim@gmail.com', '+7-701-777-8899', 'reader', '2024-09-15');
INSERT INTO public.users VALUES (11, 'nursultan', 'user123', 'Nursultan Abenov', 'nursultan@mail.kz', '+7-702-888-9900', 'reader', '2024-11-03');
INSERT INTO public.users VALUES (12, 'sofia', 'user123', 'Sofia Litvinenko', 'sofia@gmail.com', '+7-747-123-4567', 'reader', '2025-01-20');
INSERT INTO public.users VALUES (13, 'erlan', 'user123', 'Yerlan Saparov', 'erlan@mail.kz', NULL, 'reader', '2025-02-28');
INSERT INTO public.users VALUES (14, 'kamila', 'user123', 'Kamila Yessenova', 'kamila@gmail.com', '+7-776-234-5678', 'reader', '2025-04-10');
INSERT INTO public.users VALUES (15, 'ruslan', 'user123', 'Ruslan Ibrayev', 'ruslan@mail.kz', '+7-700-345-6789', 'reader', '2025-06-05');
INSERT INTO public.users VALUES (16, 'asel', 'user123', 'Asel Tulegenova', 'asel@gmail.com', '', 'reader', '2025-08-19');
INSERT INTO public.users VALUES (17, 'maxim', 'user123', 'Maxim Li', 'maxim.li@mail.kz', '+7-701-456-7890', 'reader', '2025-10-01');
INSERT INTO public.users VALUES (18, 'zhanna', 'user123', 'Zhanna Mukasheva', 'zhanna@gmail.com', NULL, 'reader', '2026-01-12');
INSERT INTO public.users VALUES (19, 'bekzat', 'user123', 'Bekzat Zhaksylykov', 'bekzat@mail.kz', '+7-705-567-8901', 'reader', '2026-03-03');
INSERT INTO public.users VALUES (20, 'ayana', 'user123', 'Ayana Seitkali', 'ayana@gmail.com', '+7-707-678-9012', 'reader', '2026-05-25');


--
-- Name: authors_author_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.authors_author_id_seq', 20, true);


--
-- Name: books_book_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.books_book_id_seq', 32, true);


--
-- Name: genres_genre_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.genres_genre_id_seq', 8, true);


--
-- Name: loans_loan_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.loans_loan_id_seq', 147, true);


--
-- Name: publishers_publisher_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.publishers_publisher_id_seq', 7, true);


--
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_user_id_seq', 20, true);


--
-- Name: authors authors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.authors
    ADD CONSTRAINT authors_pkey PRIMARY KEY (author_id);


--
-- Name: book_authors book_authors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_authors
    ADD CONSTRAINT book_authors_pkey PRIMARY KEY (book_id, author_id);


--
-- Name: books books_isbn_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.books
    ADD CONSTRAINT books_isbn_key UNIQUE (isbn);


--
-- Name: books books_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.books
    ADD CONSTRAINT books_pkey PRIMARY KEY (book_id);


--
-- Name: genres genres_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.genres
    ADD CONSTRAINT genres_name_key UNIQUE (name);


--
-- Name: genres genres_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.genres
    ADD CONSTRAINT genres_pkey PRIMARY KEY (genre_id);


--
-- Name: loans loans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loans
    ADD CONSTRAINT loans_pkey PRIMARY KEY (loan_id);


--
-- Name: publishers publishers_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.publishers
    ADD CONSTRAINT publishers_name_key UNIQUE (name);


--
-- Name: publishers publishers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.publishers
    ADD CONSTRAINT publishers_pkey PRIMARY KEY (publisher_id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: book_authors book_authors_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_authors
    ADD CONSTRAINT book_authors_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.authors(author_id) ON DELETE CASCADE;


--
-- Name: book_authors book_authors_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.book_authors
    ADD CONSTRAINT book_authors_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(book_id) ON DELETE CASCADE;


--
-- Name: books books_genre_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.books
    ADD CONSTRAINT books_genre_id_fkey FOREIGN KEY (genre_id) REFERENCES public.genres(genre_id);


--
-- Name: books books_publisher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.books
    ADD CONSTRAINT books_publisher_id_fkey FOREIGN KEY (publisher_id) REFERENCES public.publishers(publisher_id) ON DELETE SET NULL;


--
-- Name: loans loans_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loans
    ADD CONSTRAINT loans_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(book_id) ON DELETE RESTRICT;


--
-- Name: loans loans_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.loans
    ADD CONSTRAINT loans_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--


