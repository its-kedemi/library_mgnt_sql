-- ============================================================
-- Library Management System (MySQL)
-- Schema-only deliverable: CREATE TABLE statements + constraints
-- Relationships covered:
--   * 1–1: Members <-> MemberCards (PK = FK)
--   * 1–M: Books -> Copies, Members -> Loans
--   * M–M: Books <-> Authors, Books <-> Categories (via junction tables)
-- ============================================================

-- Create and use database (optional if your environment provides one)
CREATE DATABASE IF NOT EXISTS library_mgnt
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;
USE library_mgnt;

-- ------------------------------
-- Core reference tables
-- ------------------------------

-- Authors: one author can write many books (via junction table)
CREATE TABLE Authors (
  AuthorID      INT AUTO_INCREMENT PRIMARY KEY,
  FullName      VARCHAR(150) NOT NULL,
  BirthYear     YEAR NULL,
  Country       VARCHAR(80) NULL,
  CreatedAt     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_authors_fullname (FullName)
) ENGINE=InnoDB;

-- Books: does not store author directly (supports M–M via BookAuthors)
CREATE TABLE Books (
  BookID        INT AUTO_INCREMENT PRIMARY KEY,
  ISBN          VARCHAR(20) NOT NULL,
  Title         VARCHAR(200) NOT NULL,
  PublishedYear YEAR NULL,
  Genre         VARCHAR(80) NULL,
  Language      VARCHAR(60) NULL,
  Pages         INT NULL CHECK (Pages IS NULL OR Pages > 0),
  Publisher     VARCHAR(120) NULL,
  CreatedAt     TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_books_isbn (ISBN),
  KEY idx_books_title (Title)
) ENGINE=InnoDB;

-- M–M junction: a book can have many authors; an author can write many books
CREATE TABLE BookAuthors (
  BookID   INT NOT NULL,
  AuthorID INT NOT NULL,
  PRIMARY KEY (BookID, AuthorID),
  CONSTRAINT fk_bookauthors_book
    FOREIGN KEY (BookID) REFERENCES Books (BookID)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_bookauthors_author
    FOREIGN KEY (AuthorID) REFERENCES Authors (AuthorID)
    ON DELETE CASCADE ON UPDATE CASCADE,
  KEY idx_bookauthors_author (AuthorID)
) ENGINE=InnoDB;

-- Categories: optional tagging for books (M–M via BookCategories)
CREATE TABLE Categories (
  CategoryID INT AUTO_INCREMENT PRIMARY KEY,
  Name       VARCHAR(100) NOT NULL,
  UNIQUE KEY uq_categories_name (Name)
) ENGINE=InnoDB;

CREATE TABLE BookCategories (
  BookID     INT NOT NULL,
  CategoryID INT NOT NULL,
  PRIMARY KEY (BookID, CategoryID),
  CONSTRAINT fk_bookcategories_book
    FOREIGN KEY (BookID) REFERENCES Books (BookID)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_bookcategories_category
    FOREIGN KEY (CategoryID) REFERENCES Categories (CategoryID)
    ON DELETE CASCADE ON UPDATE CASCADE,
  KEY idx_bookcategories_category (CategoryID)
) ENGINE=InnoDB;

-- ------------------------------
-- Inventory & lending
-- ------------------------------

-- Copies: physical copies of a book (1 book -> many copies)
CREATE TABLE Copies (
  CopyID          INT AUTO_INCREMENT PRIMARY KEY,
  BookID          INT NOT NULL,
  AcquisitionDate DATE NULL,
  CopyCondition   VARCHAR(40) NULL,   -- e.g., New, Good, Worn, Damaged
  ShelfCode       VARCHAR(40) NULL,
  CreatedAt       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_copies_book
    FOREIGN KEY (BookID) REFERENCES Books (BookID)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY idx_copies_book (BookID),
  KEY idx_copies_shelf (ShelfCode)
) ENGINE=InnoDB;

-- Members: patrons who can borrow
CREATE TABLE Members (
  MemberID   INT AUTO_INCREMENT PRIMARY KEY,
  FullName   VARCHAR(150) NOT NULL,
  Email      VARCHAR(150) NOT NULL,
  Phone      VARCHAR(30)  NULL,
  Address    VARCHAR(255) NULL,
  Status     ENUM('active','suspended') NOT NULL DEFAULT 'active',
  JoinedAt   DATE NOT NULL DEFAULT (CURRENT_DATE),
  CreatedAt  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_members_email (Email)
) ENGINE=InnoDB;

-- 1–1 relation: exactly one card per member (PK is also FK)
CREATE TABLE MemberCards (
  MemberID    INT PRIMARY KEY,  -- PK = FK enforces 1–1
  CardNumber  VARCHAR(40) NOT NULL,
  IssuedAt    DATE NOT NULL DEFAULT (CURRENT_DATE),
  ExpiresAt   DATE NULL,
  UNIQUE KEY uq_membercards_cardnumber (CardNumber),
  CONSTRAINT fk_membercards_member
    FOREIGN KEY (MemberID) REFERENCES Members (MemberID)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Loans: a member borrows a copy (1 member -> many loans; 1 copy -> many loans over time)
CREATE TABLE Loans (
  LoanID     INT AUTO_INCREMENT PRIMARY KEY,
  CopyID     INT NOT NULL,
  MemberID   INT NOT NULL,
  LoanDate   DATE NOT NULL,
  DueDate    DATE NOT NULL,
  ReturnDate DATE NULL,
  CreatedAt  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_loans_copy
    FOREIGN KEY (CopyID) REFERENCES Copies (CopyID)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_loans_member
    FOREIGN KEY (MemberID) REFERENCES Members (MemberID)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  KEY idx_loans_member (MemberID),
  KEY idx_loans_copy (CopyID),
  KEY idx_loans_duedate (DueDate)
) ENGINE=InnoDB;

-- Optional 1–1 with Loans (one fine per loan)
CREATE TABLE Fines (
  FineID     INT AUTO_INCREMENT PRIMARY KEY,
  LoanID     INT NOT NULL,
  Amount     DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
  AssessedAt DATE NOT NULL DEFAULT (CURRENT_DATE),
  PaidAt     DATE NULL,
  CONSTRAINT fk_fines_loan
    FOREIGN KEY (LoanID) REFERENCES Loans (LoanID)
    ON DELETE CASCADE ON UPDATE CASCADE,
  UNIQUE KEY uq_fines_loan (LoanID)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- ------------------------------------------------------------
