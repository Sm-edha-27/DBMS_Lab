DROP DATABASE IF EXISTS order;
CREATE DATABASE order;
USE order;

-- TABLE CREATION

CREATE TABLE Customer (
    custno INT PRIMARY KEY,
    cname VARCHAR(35) NOT NULL,
    city VARCHAR(35)
);

CREATE TABLE `Order` (
    orderno INT PRIMARY KEY,
    odate DATE,
    custno INT,
    order_amt INT DEFAULT 0,
    FOREIGN KEY (custno) REFERENCES Customer(custno) ON DELETE CASCADE
);

CREATE TABLE Item (
    itemno INT PRIMARY KEY,
    unitprice INT
);

CREATE TABLE `Order-item` (
    orderno INT,
    itemno INT,
    qty INT,
    PRIMARY KEY (orderno, itemno),
    FOREIGN KEY (orderno) REFERENCES `Order`(orderno) ON DELETE CASCADE,
    FOREIGN KEY (itemno) REFERENCES Item(itemno) ON DELETE CASCADE
);

CREATE TABLE Warehouse (
    warehouseno INT PRIMARY KEY,
    city VARCHAR(35)
);

CREATE TABLE Shipment (
    orderno INT,
    warehouseno INT,
    ship_date DATE,
    PRIMARY KEY (orderno, warehouseno),
    FOREIGN KEY (orderno) REFERENCES `Order`(orderno) ON DELETE CASCADE,
    FOREIGN KEY (warehouseno) REFERENCES Warehouse(warehouseno) ON DELETE CASCADE
);

-- INSERT VALUES (5 entries in each table)

INSERT INTO Customer VALUES
(1, 'Kumar', 'Mysore'),
(2, 'Ramesh', 'Bengaluru'),
(3, 'Anil', 'Mandya'),
(4, 'Suresh', 'Hassan'),
(5, 'Meena', 'Mysore');

INSERT INTO `Order` VALUES
(1001, '2026-01-05', 1, 0),
(1002, '2026-01-07', 2, 0),
(1003, '2026-01-09', 3, 0),
(1004, '2026-01-11', 4, 0),
(1005, '2026-01-13', 5, 0);

INSERT INTO Item VALUES
(201, 100),
(202, 250),
(203, 75),
(204, 500),
(205, 150);

INSERT INTO `Order-item` VALUES
(1001, 201, 2),
(1002, 202, 1),
(1003, 203, 5),
(1004, 204, 1),
(1005, 205, 3);

INSERT INTO Warehouse VALUES
(1, 'Mysore'),
(2, 'Bengaluru'),
(3, 'Mandya'),
(4, 'Hassan'),
(5, 'Tumakuru');

INSERT INTO Shipment VALUES
(1001, 2, '2026-01-06'),
(1002, 1, '2026-01-08'),
(1003, 2, '2026-01-10'),
(1004, 3, '2026-01-12'),
(1005, 5, '2026-01-14');


-- 1. List the Order number and Ship_Date for all orders shipped
--    from Warehouse W2 (warehouse number 2).

SELECT orderno, ship_date
FROM Shipment
WHERE warehouseno = 2;


-- 2. List the Warehouse information from which customer Kumar
--    was supplied his orders.

SELECT o.orderno, w.warehouseno, w.city
FROM Warehouse w, Shipment s, `Order` o, Customer c
WHERE w.warehouseno = s.warehouseno
AND s.orderno = o.orderno
AND o.custno = c.custno
AND c.cname = 'Kumar';


-- 3. Display customer name, number of orders and average order amount.

SELECT c.cname,
       COUNT(o.orderno) AS NoOfOrders,
       AVG(o.order_amt) AS Avg_Order_Amt
FROM Customer c
LEFT JOIN `Order` o ON c.custno = o.custno
GROUP BY c.custno, c.cname;


-- 4. Delete all orders for customer named Kumar.
--    Related Order-item and Shipment rows are deleted using CASCADE.

DELETE FROM `Order`
WHERE custno IN
(
    SELECT custno
    FROM Customer
    WHERE cname = 'Kumar'
);


-- 5. Find the item with the maximum unit price.

SELECT *
FROM Item
WHERE unitprice = (SELECT MAX(unitprice) FROM Item);


-- 6. Trigger that updates order_amt based on quantity and unitprice
--    whenever an order item is inserted.

DELIMITER //
CREATE TRIGGER UpdateOrderAmount
AFTER INSERT ON `Order-item`
FOR EACH ROW
BEGIN
    UPDATE `Order`
    SET order_amt =
    (
        SELECT SUM(oi.qty * i.unitprice)
        FROM `Order-item` oi, Item i
        WHERE oi.itemno = i.itemno
        AND oi.orderno = NEW.orderno
    )
    WHERE orderno = NEW.orderno;
END//
DELIMITER ;
SELECT * FROM `Order`
WHERE orderno = 1001;
INSERT INTO `Order-item`
VALUES (1001, 202, 1);
SELECT * FROM `Order`
WHERE orderno = 1001;

-- Calculate totals for the five sample orders already inserted.
UPDATE `Order` o
SET order_amt =
(
    SELECT SUM(oi.qty * i.unitprice)
    FROM `Order-item` oi, Item i
    WHERE oi.itemno = i.itemno
    AND oi.orderno = o.orderno
);


-- 7. Create a view to display order ID and shipment date of all
--    orders shipped from warehouse 5.

CREATE VIEW Warehouse5Shipments AS
SELECT orderno, ship_date
FROM Shipment
WHERE warehouseno = 5;

SELECT * FROM Warehouse5Shipments;
