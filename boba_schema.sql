--  BOBA TEA FRANCHISE OS

DROP DATABASE IF EXISTS boba_os_db;
CREATE DATABASE boba_os_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE boba_os_db;


--  TABLES


CREATE TABLE FRANCHISE (
    franchise_id   INT          NOT NULL AUTO_INCREMENT,
    location       VARCHAR(100) NOT NULL,
    f_phone        VARCHAR(20)  NOT NULL,
    PRIMARY KEY (franchise_id)
);

CREATE TABLE EMPLOYEE (
    employee_id    INT          NOT NULL AUTO_INCREMENT,
    e_name         VARCHAR(100) NOT NULL,
    role           VARCHAR(50)  NOT NULL,
    e_phone        VARCHAR(20)  NOT NULL,
    franchise_id   INT          NOT NULL,
    PRIMARY KEY (employee_id),
    CONSTRAINT fk_emp_franchise
        FOREIGN KEY (franchise_id) REFERENCES FRANCHISE(franchise_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE CUSTOMER (
    customer_id    INT          NOT NULL AUTO_INCREMENT,
    c_name         VARCHAR(100) NOT NULL,
    c_phone        VARCHAR(20)  NOT NULL,
    email          VARCHAR(150) NOT NULL UNIQUE,
    PRIMARY KEY (customer_id)
);

CREATE TABLE CATEGORY (
    category_id    INT          NOT NULL AUTO_INCREMENT,
    c_name         VARCHAR(50)  NOT NULL UNIQUE,
    PRIMARY KEY (category_id)
);

CREATE TABLE PRODUCT (
    product_id     INT            NOT NULL AUTO_INCREMENT,
    p_name         VARCHAR(100)   NOT NULL,
    category_id    INT            NOT NULL,
    base_price     DECIMAL(8,2)   NOT NULL,
    PRIMARY KEY (product_id),
    CONSTRAINT fk_product_category
        FOREIGN KEY (category_id) REFERENCES CATEGORY(category_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE OFFER (
    offer_id         INT            NOT NULL AUTO_INCREMENT,
    offer_name       VARCHAR(100)   NOT NULL,
    discount_percent DECIMAL(5,2)   NOT NULL,
    valid_from       DATE           NOT NULL,
    valid_to         DATE           NOT NULL,
    PRIMARY KEY (offer_id)
);

CREATE TABLE ORDERS (
    order_id        INT            NOT NULL AUTO_INCREMENT,
    customer_id     INT            NOT NULL,
    franchise_id    INT            NOT NULL,
    offer_id        INT            NULL,
    order_time      DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount    DECIMAL(10,2)  NOT NULL,
    payment_method  VARCHAR(30)    NOT NULL,
    PRIMARY KEY (order_id),
    CONSTRAINT fk_order_customer
        FOREIGN KEY (customer_id)  REFERENCES CUSTOMER(customer_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_order_franchise
        FOREIGN KEY (franchise_id) REFERENCES FRANCHISE(franchise_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_order_offer
        FOREIGN KEY (offer_id)     REFERENCES OFFER(offer_id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- Note: price_at_purchase added to ensure strict 3NF (no update anomalies)
CREATE TABLE ORDER_ITEMS (
    order_item_id     INT            NOT NULL AUTO_INCREMENT,
    order_id          INT            NOT NULL,
    product_id        INT            NOT NULL,
    oi_quantity       INT            NOT NULL DEFAULT 1,
    price_at_purchase DECIMAL(8,2)   NOT NULL, 
    PRIMARY KEY (order_item_id),
    CONSTRAINT fk_oi_order
        FOREIGN KEY (order_id)   REFERENCES ORDERS(order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_oi_product
        FOREIGN KEY (product_id) REFERENCES PRODUCT(product_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE INGREDIENT (
    ingredient_id  INT          NOT NULL AUTO_INCREMENT,
    i_name         VARCHAR(100) NOT NULL,
    unit           VARCHAR(20)  NOT NULL,
    PRIMARY KEY (ingredient_id)
);

CREATE TABLE RECIPE (
    recipe_id          INT            NOT NULL AUTO_INCREMENT,
    product_id         INT            NOT NULL,
    ingredient_id      INT            NOT NULL,
    quantity_required  DECIMAL(10,3)  NOT NULL,
    PRIMARY KEY (recipe_id),
    UNIQUE KEY uq_recipe (product_id, ingredient_id),
    CONSTRAINT fk_recipe_product
        FOREIGN KEY (product_id)    REFERENCES PRODUCT(product_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_recipe_ingredient
        FOREIGN KEY (ingredient_id) REFERENCES INGREDIENT(ingredient_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE INVENTORY (
    inventory_id    INT            NOT NULL AUTO_INCREMENT,
    franchise_id    INT            NOT NULL,
    ingredient_id   INT            NOT NULL,
    stock_quantity  DECIMAL(10,2)  NOT NULL DEFAULT 0,
    PRIMARY KEY (inventory_id),
    UNIQUE KEY uq_inventory (franchise_id, ingredient_id),
    CONSTRAINT fk_inv_franchise
        FOREIGN KEY (franchise_id)  REFERENCES FRANCHISE(franchise_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_inv_ingredient
        FOREIGN KEY (ingredient_id) REFERENCES INGREDIENT(ingredient_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE SUPPLIER (
    supplier_id  INT          NOT NULL AUTO_INCREMENT,
    s_name       VARCHAR(100) NOT NULL,
    s_phone      VARCHAR(20)  NOT NULL,
    address      VARCHAR(200) NOT NULL,
    PRIMARY KEY (supplier_id)
);

CREATE TABLE SUPPLY_ORDER (
    supply_order_id  INT           NOT NULL AUTO_INCREMENT,
    supplier_id      INT           NOT NULL,
    ingredient_id    INT           NOT NULL,
    order_date       DATE          NOT NULL,
    so_quantity      DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (supply_order_id),
    CONSTRAINT fk_so_supplier
        FOREIGN KEY (supplier_id)   REFERENCES SUPPLIER(supplier_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_so_ingredient
        FOREIGN KEY (ingredient_id) REFERENCES INGREDIENT(ingredient_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE FEEDBACK (
    feedback_id    INT          NOT NULL AUTO_INCREMENT,
    customer_id    INT          NOT NULL,
    franchise_id   INT          NOT NULL,
    rating         TINYINT      NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comments       TEXT         NULL,
    feedback_date  DATE         NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (feedback_id),
    CONSTRAINT fk_fb_customer
        FOREIGN KEY (customer_id)  REFERENCES CUSTOMER(customer_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_fb_franchise
        FOREIGN KEY (franchise_id) REFERENCES FRANCHISE(franchise_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- ─────────────────────────────────────────────────────────────
--  SAMPLE DATA 
-- ─────────────────────────────────────────────────────────────

INSERT INTO FRANCHISE (location, f_phone) VALUES
    ('Mumbai - Andheri West',  '022-11112222'),
    ('Mumbai - Bandra',        '022-33334444'),
    ('Pune - Koregaon Park',   '020-55556666'),
    ('Bangalore - Indiranagar','080-77778888'),
    ('Delhi - Connaught Place','011-99990000');

INSERT INTO EMPLOYEE (e_name, role, e_phone, franchise_id) VALUES
    ('Rohan Mehta',    'Manager',  '9876543210', 1),
    ('Priya Sharma',   'Manager',  '9765432109', 2),
    ('Arjun Nair',     'Staff',    '9654321098', 1),
    ('Sneha Kulkarni', 'Manager',  '9543210987', 3),
    ('Vikram Singh',   'Manager',  '9432109876', 4),
    ('Divya Reddy',    'Staff',    '9321098765', 2),
    ('Kabir Khan',     'Manager',  '9210987654', 5),
    ('Meera Joshi',    'Staff',    '9109876543', 3);

INSERT INTO CUSTOMER (c_name, c_phone, email) VALUES
    ('Aisha Khan',      '9001122334', 'aisha@email.com'),
    ('Rahul Gupta',     '9112233445', 'rahul@email.com'),
    ('Tanvi Desai',     '9223344556', 'tanvi@email.com'),
    ('Nikhil Bose',     '9334455667', 'nikhil@email.com'),
    ('Pooja Verma',     '9445566778', 'pooja@email.com'),
    ('Sameer Patel',    '9556677889', 'sameer@email.com');

INSERT INTO CATEGORY (c_name) VALUES
    ('Milk Tea'), ('Fruit Tea'), ('Specialty'), ('Latte'), ('Slush');

INSERT INTO PRODUCT (p_name, category_id, base_price) VALUES
    ('Classic Milk Tea',      1, 120.00),
    ('Taro Milk Tea',         1, 140.00),
    ('Mango Fruit Tea',       2, 130.00),
    ('Brown Sugar Boba',      3, 160.00),
    ('Matcha Latte',          4, 150.00),
    ('Strawberry Slush',      5, 110.00);

INSERT INTO OFFER (offer_name, discount_percent, valid_from, valid_to) VALUES
    ('Summer Special',    15.00, '2025-04-01', '2025-06-30'),
    ('Happy Hours',       10.00, '2025-01-01', '2025-12-31'),
    ('Weekend Treat',     20.00, '2025-03-01', '2025-03-31'),
    ('New Member',         5.00, '2025-01-01', '2025-12-31'),
    ('Festival Bonanza',  25.00, '2025-10-01', '2025-11-15');

INSERT INTO ORDERS (customer_id, franchise_id, offer_id, order_time, total_amount, payment_method) VALUES
    (1, 1, 2,    '2025-04-10 10:30:00', 252.00,  'UPI'),
    (2, 2, NULL, '2025-04-10 11:00:00', 280.00,  'Cash'),
    (3, 1, 1,    '2025-04-11 14:15:00', 221.00,  'Card'),
    (4, 3, NULL, '2025-04-11 16:00:00', 160.00,  'UPI'),
    (5, 4, 4,    '2025-04-12 09:45:00', 304.00,  'Card'),
    (6, 5, 3,    '2025-04-12 13:30:00', 208.00,  'Cash');

INSERT INTO ORDER_ITEMS (order_id, product_id, oi_quantity, price_at_purchase) VALUES
    (1, 1, 2, 120.00),
    (1, 4, 1, 160.00),
    (2, 2, 2, 140.00),
    (3, 3, 1, 130.00),
    (3, 5, 1, 150.00),
    (4, 4, 1, 160.00),
    (5, 5, 2, 150.00),
    (6, 6, 2, 110.00);

INSERT INTO INGREDIENT (i_name, unit) VALUES
    ('Black Tea Leaves',  'grams'), ('Taro Powder',       'grams'),
    ('Tapioca Pearls',    'grams'), ('Whole Milk',        'ml'),
    ('Brown Sugar',       'grams'), ('Matcha Powder',     'grams'),
    ('Mango Pulp',        'ml'),    ('Strawberry Syrup',  'ml');

INSERT INTO RECIPE (product_id, ingredient_id, quantity_required) VALUES
    (1, 1,  10), (1, 4, 200), (1, 3,  50),
    (2, 2,  30), (2, 4, 200), (2, 3,  50),
    (3, 7, 150), (4, 5,  40), (4, 3,  60),
    (5, 6,  20), (5, 4, 200), (6, 8, 100);

INSERT INTO INVENTORY (franchise_id, ingredient_id, stock_quantity) VALUES
    (1, 1, 500),  (1, 3,  40),  (1, 4, 800),  (1, 5, 200),  (1, 6, 150),
    (2, 1, 300),  (2, 3,  20),  (2, 4, 600),  (2, 7, 400),  (2, 8, 250),
    (3, 1, 450),  (3, 2, 100),  (3, 3,  30),  (3, 4, 700),  (3, 5, 180),
    (4, 1, 550),  (4, 4, 900),  (4, 6,  45),  (4, 7, 500),  (4, 8, 300),
    (5, 1, 200),  (5, 3,  10),  (5, 5,  25),  (5, 6, 100),  (5, 8, 180);

INSERT INTO SUPPLIER (s_name, s_phone, address) VALUES
    ('TeaLeaf Traders',     '02244556677', '12 MG Road, Mumbai'),
    ('DairyBest Co.',       '02088990011', '5 Dairy Complex, Pune'),
    ('Pearl World Exports', '08033445566', '78 Silk Board, Bangalore'),
    ('SweetRoot Supplies',  '01155667788', '33 Chandni Chowk, Delhi'),
    ('FruitFusion Pvt Ltd', '04466778899', '19 RA Puram, Chennai');

INSERT INTO SUPPLY_ORDER (supplier_id, ingredient_id, order_date, so_quantity) VALUES
    (1, 1, '2025-04-01', 2000), (2, 4, '2025-04-02', 5000),
    (3, 3, '2025-04-03', 1500), (4, 5, '2025-04-05', 3000),
    (5, 7, '2025-04-06', 2500), (1, 6, '2025-04-07',  500),
    (5, 8, '2025-04-08', 1000);

INSERT INTO FEEDBACK (customer_id, franchise_id, rating, comments, feedback_date) VALUES
    (1, 1, 5, 'Absolutely loved the Brown Sugar Boba!',        '2025-04-10'),
    (2, 2, 4, 'Great taste, slightly long wait.',              '2025-04-10'),
    (3, 1, 5, 'Perfect blend of mango and tea.',               '2025-04-11'),
    (4, 3, 3, 'Good but could improve seating.',               '2025-04-11'),
    (5, 4, 5, 'Best matcha in Bangalore hands down.',          '2025-04-12'),
    (6, 5, 4, 'Nice ambiance and tasty drinks.',               '2025-04-12');

--  COMPLEX SQL QUERIES 

-- Q1: Revenue Analytics
SELECT F.franchise_id, F.location AS franchise_location,
       COUNT(DISTINCT O.order_id) AS total_orders,
       SUM(OI.oi_quantity * OI.price_at_purchase) AS gross_revenue,
       SUM(O.total_amount) AS net_revenue_after_discounts
FROM FRANCHISE F
JOIN ORDERS O  ON O.franchise_id = F.franchise_id
JOIN ORDER_ITEMS OI ON OI.order_id = O.order_id
GROUP BY F.franchise_id, F.location
ORDER BY net_revenue_after_discounts DESC;

-- BONUS: Top-Selling Products
SELECT P.p_name, C.c_name AS category,
       SUM(OI.oi_quantity) AS total_units_sold,
       SUM(OI.oi_quantity * OI.price_at_purchase) AS total_revenue
FROM PRODUCT P
JOIN CATEGORY C ON C.category_id = P.category_id
JOIN ORDER_ITEMS OI ON OI.product_id = P.product_id
GROUP BY P.product_id, P.p_name, C.c_name
ORDER BY total_units_sold DESC;

-- Q5: Customer Lifetime Value (CLV)
SELECT C.customer_id, C.c_name AS customer_name,
       COUNT(O.order_id) AS total_orders_placed,
       SUM(O.total_amount) AS lifetime_spent,
       RANK() OVER (ORDER BY SUM(O.total_amount) DESC) AS VIP_Rank
FROM CUSTOMER C
JOIN ORDERS O ON C.customer_id = O.customer_id
GROUP BY C.customer_id, C.c_name;

-- Q6: Franchise Performance vs Network Average
WITH FranchiseRevenue AS (
    SELECT franchise_id, SUM(total_amount) AS store_revenue
    FROM ORDERS
    GROUP BY franchise_id
),
NetworkAverage AS (
    SELECT AVG(store_revenue) AS avg_revenue FROM FranchiseRevenue
)
SELECT F.location, FR.store_revenue,
       ROUND(NA.avg_revenue, 2) AS network_average,
       CASE 
           WHEN FR.store_revenue >= NA.avg_revenue THEN 'Above Average'
           ELSE 'Below Average'
       END AS performance_status
FROM FRANCHISE F
JOIN FranchiseRevenue FR ON F.franchise_id = FR.franchise_id
CROSS JOIN NetworkAverage NA
ORDER BY FR.store_revenue DESC;

-- Q7: Menu Complexity Analysis
SELECT P.p_name AS product_name, C.c_name AS category,
       COUNT(R.ingredient_id) AS total_ingredients_required,
       GROUP_CONCAT(I.i_name SEPARATOR ', ') AS ingredient_list
FROM PRODUCT P
JOIN CATEGORY C ON P.category_id = C.category_id
JOIN RECIPE R ON P.product_id = R.product_id
JOIN INGREDIENT I ON R.ingredient_id = I.ingredient_id
GROUP BY P.product_id, P.p_name, C.c_name
HAVING COUNT(R.ingredient_id) >= 3
ORDER BY total_ingredients_required DESC;

-- Q8: Supplier Action List for Low Stock
SELECT DISTINCT F.location AS franchise_location,
       I.i_name AS needed_ingredient,
       INV.stock_quantity AS current_stock,
       S.s_name AS supplier_to_contact,
       S.s_phone AS supplier_phone
FROM INVENTORY INV
JOIN FRANCHISE F ON INV.franchise_id = F.franchise_id
JOIN INGREDIENT I ON INV.ingredient_id = I.ingredient_id
JOIN SUPPLY_ORDER SO ON SO.ingredient_id = I.ingredient_id
JOIN SUPPLIER S ON SO.supplier_id = S.supplier_id
WHERE INV.stock_quantity < 30
ORDER BY INV.stock_quantity ASC;