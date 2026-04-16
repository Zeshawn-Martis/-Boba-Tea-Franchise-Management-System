# 🧋 Boba Tea Franchise Management System

A full-stack Database Management System (DBMS) designed to streamline operations for a growing boba tea franchise. This system centralizes data management across multiple store locations, handling everything from customer orders and employee tracking to dynamic ingredient inventory and supplier management.

## 👥 Project Team
* **Harshi Chaudhari** (C105)
* **Aditya Parameswar** (C115)
* **Zeshawn Martis** (C118)

**Institution:** SVKM’s NMIMS, School of Technology Management & Engineering  
**Course:** Database Management Systems (A.Y. 2023 - 24)

---

## 🛠️ Tech Stack
* **Database:** MySQL (Fully normalized to 3NF)
* **Backend:** Node.js with Express.js
* **Frontend:**Html Js
* **Styling:** Custom CSS3

---

## ✨ Key Features
* **Dynamic Point-of-Sale (POS):** A sleek, grid-based Angular frontend for staff to process customer orders and calculate totals in real time.
* **Automated Inventory Tracking:** When a drink is ordered, the backend automatically queries the recipe and deducts the exact raw ingredients from the franchise's inventory.
* **Complex Business Analytics:** Advanced SQL queries (utilizing JOINs, Aggregations, and HAVING clauses) to track revenue trends, identify popular menu items, and monitor low-stock warnings.
* **Complete Supply Chain Management:** Tracks entities from the supplier down to the finished product through a robust 13-table relational schema.

---

## 🗄️ Database Schema
The database (`BobaTeaDB`) consists of 13 interconnected tables designed to prevent data redundancy and maintain referential integrity:
1. `FRANCHISE`
2. `EMPLOYEE`
3. `CUSTOMER`
4. `PRODUCT`
5. `OFFER`
6. `ORDERS`
7. `ORDER_ITEMS`
8. `INGREDIENT`
9. `RECIPE`
10. `INVENTORY`
11. `SUPPLIER`
12. `SUPPLY_ORDER`
13. `FEEDBACK`

---

## 🚀 How to Run the Project Locally

### 1. Database Setup (MySQL)
1. Open MySQL Workbench, XAMPP, or your preferred SQL client.
2. Run the provided SQL script to create the `BobaTeaDB` database, initialize the 13 tables, and populate the dummy data.

### 2. Backend Setup (Node.js)
1. Open a terminal and navigate to server.js and run node server.js
