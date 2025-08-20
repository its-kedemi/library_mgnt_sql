# 📚 Library Management System (MySQL)

A relational database schema for managing books, authors, categories, copies, members, loans, and fines.  
Designed to demonstrate **good normalization** and **clear relationships** (1–1, 1–M, M–M).

## ✅ Features
- **1–1**: `Members` ↔ `MemberCards` (PK = FK)
- **1–M**: `Books` → `Copies`, `Members` → `Loans`
- **M–M**: `Books` ↔ `Authors`, `Books` ↔ `Categories`
- Constraints: **PK**, **FK**, **NOT NULL**, **UNIQUE**, and sensible indexes.

## 🛠 How to Run / Import
1. Make sure MySQL is installed and running.
2. In a terminal, run:
   ```bash
   mysql -u <your_user> -p < library_management.sql
