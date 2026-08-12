create database practice1
go
use practice1
go

--Task1

CREATE TABLE customers (
    customer_id VARCHAR(10) PRIMARY KEY,
    name        VARCHAR(50),
    signup_date DATE
);

CREATE TABLE subscriptions (
    customer_id VARCHAR(10) REFERENCES customers(customer_id),
    product     VARCHAR(50),
    start_date  DATE,
    end_date    DATE,
    PRIMARY KEY (customer_id, product, start_date)
);

INSERT INTO customers VALUES
('C1', 'Alice', '2024-01-01'),
('C2', 'Bob',   '2024-01-15'),
('C3', 'Carol', '2024-02-01'),
('C4', 'Dave',  '2024-02-10'),
('C5', 'Eve',   '2024-03-01');

INSERT INTO subscriptions VALUES
('C1', 'Basic',     '2024-01-01', '2024-03-31'),
('C1', 'Analytics', '2024-02-01', '2024-04-30'),
('C1', 'Storage',   '2024-03-01', NULL),
('C2', 'Basic',     '2024-01-15', '2024-02-28'),
('C2', 'Pro',       '2024-03-01', NULL),
('C3', 'Basic',     '2024-02-01', NULL),
('C3', 'Analytics', '2024-02-15', NULL),
('C4', 'Pro',       '2024-02-10', NULL),
('C5', 'Basic',     '2024-03-01', NULL);

select * from customers
select * from subscriptions

select c.name, 
	count(distinct s.product) as total_products,
	count(distinct case 
	when s.end_date IS NULL OR s.end_date >'2024-04-30'
	then s.product
	end) as active_products,
	DATEDIFF(day, c.signup_date, '2024-04-30') as days_as_customer,
	(
    SELECT TOP 1 s2.product
    FROM subscriptions s2
    WHERE s2.customer_id = c.customer_id
    ORDER BY s2.start_date ASC, s2.product ASC
	) AS first_product,
	CASE
        WHEN COUNT(DISTINCT CASE
                WHEN s.end_date IS NULL OR s.end_date > '2024-04-30'
                THEN s.product
             END) > 1
        THEN 'Yes' ELSE 'No'
    END AS upsell_flag
from customers c
join subscriptions s
on s.customer_id=c.customer_id
group by c.name, c.customer_id,c.signup_date
order by c.customer_id

--Task2

CREATE TABLE Recipes (
    recipe_id INT PRIMARY KEY,
    recipe_name VARCHAR(100)
);

INSERT INTO Recipes VALUES
(1, 'Pancakes'),
(2, 'Omelette'),
(3, 'French Toast'),
(4, 'Cake'),
(5, 'Fruit Salad');

CREATE TABLE RecipeIngredients (
    recipe_id INT,
    ingredient VARCHAR(50),
    required_qty INT
);

INSERT INTO RecipeIngredients VALUES
-- Pancakes
(1,'Egg',2),
(1,'Milk',1),
(1,'Flour',2),

-- Omelette
(2,'Egg',3),
(2,'Milk',1),
(2,'Cheese',1),

-- French Toast
(3,'Egg',2),
(3,'Milk',1),
(3,'Bread',2),

-- Cake
(4,'Egg',4),
(4,'Milk',2),
(4,'Flour',3),
(4,'Sugar',2),

-- Fruit Salad
(5,'Apple',2),
(5,'Banana',1),
(5,'Orange',2);

CREATE TABLE Fridge (
    ingredient VARCHAR(50),
    available_qty INT
);

INSERT INTO Fridge VALUES
('Egg',4),
('Milk',2),
('Flour',2),
('Bread',2),
('Apple',2),
('Banana',1),
('Orange',1);

select * from Recipes
select * from RecipeIngredients
select * from Fridge

--Solution

 SELECT
    r.recipe_name,
    CASE
        WHEN NOT EXISTS (
            SELECT 1
            FROM RecipeIngredients ri
            LEFT JOIN Fridge f ON f.ingredient = ri.ingredient
            WHERE ri.recipe_id = r.recipe_id
              AND COALESCE(f.available_qty, 0) < ri.required_qty
        )
        THEN 'Can Cook'
        ELSE 'Missing Ingredients'
    END AS Status
FROM Recipes r
ORDER BY r.recipe_id;