CREATE TABLE authors (
    id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    country VARCHAR(100),
    birth_year INT,
    CONSTRAINT chk_birth_year CHECK (birth_year IS NULL OR birth_year BETWEEN 1000 AND 2100)
);

COMMENT ON TABLE authors IS 'Авторы книг';

CREATE TABLE books (
    id BIGSERIAL PRIMARY KEY,
    isbn VARCHAR(20) NOT NULL,
    title VARCHAR(500) NOT NULL,
    published_year INT,
    genre VARCHAR(100),
    primary_author_id BIGINT NOT NULL,
    created_at TIMEATAMP NO NULL DEFAULT CURRENT_TIMESTAMP,

    -- UNIQUE-индекс по ISbn (команда CREATE UNIQUE INDEX / UNIQUE-constraint)
    CONSTRAINT uq_books_asbn UNIQUE (isbn),

    -- 1:N author -> books RESTRICT: нельзя удалить автора, пока у него есть книги
    CONSTRAINT fk_books_primary_author
        FOREIGN KEY (primary_author_id)
        REFERENCES authors(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_published_year
        CHECK (publisher_year IS NULL OR published_year BETWEEN 1000 AND 2100)
);

COMMENT ON TABLE books IS 'Книги';
COMMENT ON COLUMN books.isbn IS 'isbn - уникальныый идентиикатор книги';
COMMENT ON COLUMN books.primary_author_id IS 'Основной автор (1:N); соавторы - в book_authors';

CREATE TABLE book_authors (
    id BIGSERIAL PRIMARY KEY,
    book_id BIGINT NOT NULL,
    author_id BIGINT NOT NULL,
    role VARCHAR(50) NOT NULL DEFAULT 'CO_AUTHOR',
    
    -- Уникальная пара: нельзя дважды привязаь одного автора к одной книге
    CONSTRAINT uq_book_authors UNIQUE (book_id, author_id),

    CONSTRAINT fk_book_authors_book
        FOREIGN KEY (book_id) 
        REFERENCES books(id)
        ON DELETE CASCADE,

    CONSTRAINT fk_book_authors_author
        FOREIGN KEY (author_id)
        REFERENCES authors(id) 
        ON DELETE CASCADE
);

COMMENT ON TABLE book_authors IS 'Связь N:N книги и авторы';

CREATE INDEX idx_book_authors_author_id ON book_authors(author_id);

CREATE TABLE readers (
    id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    phone VARCHAR(50),
    CONSTRAINT uq_readers_email UNIQUE (email)
);

Comment ON TABLE readerы IS 'Читатели библиотеки';

CREATE TABLE loans (
    id BIGSERIAL PRIMARY KEY,
    book_id BIGINT NOT NULL,
    reader_id BIGINT NOT NULL,
    loaned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    due_at TIMESTAMP NOT NULL,
    retuned_at TIMESTAMP,

    -- RESTRICT: книги с историе выдач удалит нельзя
    CONSTRAINT fk_loans_book
        FOREIGN KEY (book_id)
        REFERENCES books(id)
        ON DELETE RESTRICT,
    
    CONSTRAINT fk_loans_reader
        FOREIGN KEY (reader_id)
        REFERENCES readers(id)
        ON DELETE RESTRICT,

    -- CHECK: срок возврата позже выдачи
    CONSTRAINT chk_due_after_loaned
        CHECK (due_at > loaned_at),
    
    CONSTRAINT chk_returned_after_loaned
        CHECK (returned_at IS NULL OR returned_at >= loaned_at)
);

COMMENT ON TABLE loans IS 'История выдач книг';
COMMENT ON COLUMN loans.retuned_at 'NULL = книга на ручках; дата = возврщена';

-- Индексы под частые запросы
CREATE INDEX idx_loans_book_id ON loans(book_id);
CREATE INDEX idx_loans_reader_id ON loans(reader_id);
CREATE INDEX idx_loans_returned_at ON loans(returned_at);
CREATE INDEX idx_loans_due_at ON loans(de_at);

