DROP DATABASE IF EXISTS insurance;
CREATE DATABASE insurance;
USE insurance;

-- PERSON TABLE
CREATE TABLE person (
    driver_id VARCHAR(255) NOT NULL,
    driver_name TEXT NOT NULL,
    address TEXT NOT NULL,
    PRIMARY KEY (driver_id)
);

-- CAR TABLE
CREATE TABLE car (
    reg_no VARCHAR(255) NOT NULL,
    model TEXT NOT NULL,
    c_year INTEGER,
    PRIMARY KEY (reg_no)
);

-- ACCIDENT TABLE
CREATE TABLE accident (
    report_no INTEGER NOT NULL,
    accident_date DATE,
    location TEXT,
    PRIMARY KEY (report_no)
);

-- OWNS TABLE
CREATE TABLE owns (
    driver_id VARCHAR(255) NOT NULL,
    reg_no VARCHAR(255) NOT NULL,
    PRIMARY KEY (driver_id, reg_no),
    FOREIGN KEY (driver_id) REFERENCES person(driver_id)
        ON DELETE CASCADE,
    FOREIGN KEY (reg_no) REFERENCES car(reg_no)
        ON DELETE CASCADE
);

-- PARTICIPATED TABLE
CREATE TABLE participated (
    driver_id VARCHAR(255) NOT NULL,
    reg_no VARCHAR(255) NOT NULL,
    report_no INTEGER NOT NULL,
    damage_amount FLOAT NOT NULL,
    PRIMARY KEY (driver_id, reg_no, report_no),
    FOREIGN KEY (driver_id) REFERENCES person(driver_id)
        ON DELETE CASCADE,
    FOREIGN KEY (reg_no) REFERENCES car(reg_no)
        ON DELETE CASCADE,
    FOREIGN KEY (report_no) REFERENCES accident(report_no)
        ON DELETE CASCADE
);
-- PERSON
INSERT INTO person VALUES
('D111', 'Driver_1', 'Kuvempunagar, Mysuru'),
('D222', 'Smith', 'JP Nagar, Mysuru'),
('D333', 'Driver_3', 'Udaygiri, Mysuru'),
('D444', 'Driver_4', 'Rajivnagar, Mysuru'),
('D555', 'Driver_5', 'Vijayanagar, Mysore');

-- CAR
INSERT INTO car VALUES
('KA-20-AB-4223', 'Swift', 2020),
('KA-20-BC-5674', 'Mazda', 2017),
('KA-21-AC-5473', 'Alto', 2015),
('KA-21-BD-4728', 'Triber', 2019),
('KA-09-MA-1234', 'Tiago', 2018);

-- ACCIDENT
INSERT INTO accident VALUES
(43627, '2020-04-05', 'Nazarbad, Mysuru'),
(56345, '2019-12-16', 'Gokulam, Mysuru'),
(63744, '2020-05-14', 'Vijaynagar, Mysuru'),
(54634, '2019-08-30', 'Kuvempunagar, Mysuru'),
(65738, '2021-01-21', 'JSS Layout, Mysuru'),
(66666, '2021-01-21', 'JSS Layout, Mysuru');

-- OWNS
INSERT INTO owns VALUES
('D111', 'KA-20-AB-4223'),
('D222', 'KA-20-BC-5674'),
('D333', 'KA-21-AC-5473'),
('D444', 'KA-21-BD-4728'),
('D222', 'KA-09-MA-1234');

-- PARTICIPATED
INSERT INTO participated VALUES
('D111', 'KA-20-AB-4223', 43627, 20000),
('D222', 'KA-20-BC-5674', 56345, 49500),
('D333', 'KA-21-AC-5473', 63744, 15000),
('D444', 'KA-21-BD-4728', 54634, 5000),
('D222', 'KA-09-MA-1234', 65738, 25000);
SELECT * FROM person;
SELECT * FROM car;
SELECT * FROM accident;
SELECT * FROM owns;
SELECT * FROM participated;
--Find the total number of people who owned a car that was involved in accidents in 2021
SELECT COUNT(DISTINCT o.driver_id)
FROM owns o
JOIN participated p ON o.reg_no = p.reg_no
JOIN accident a ON p.report_no = a.report_no
WHERE YEAR(a.accident_date) = 2021;
--Find the number of accidents in which cars belonging to Smith were involved
SELECT COUNT(DISTINCT a.report_no)
FROM accident a
WHERE EXISTS
(
    SELECT *
    FROM person p, owns o, participated pt
    WHERE p.driver_id = o.driver_id
    AND o.reg_no = pt.reg_no
    AND p.driver_name = 'Smith'
    AND a.report_no = pt.report_no
);
--Add a new accident to the database
INSERT INTO accident VALUES
(45562, '2024-04-05', 'Mandya');

SELECT * FROM accident;

INSERT INTO participated VALUES
('D222', 'KA-21-BD-4728', 45562, 50000);

SELECT * FROM participated;
--Delete the Mazda belonging to Smith
DELETE FROM car
WHERE model = 'Mazda'
AND reg_no IN
(
    SELECT reg_no
    FROM owns
    WHERE driver_id IN
    (
        SELECT driver_id
        FROM person
        WHERE driver_name = 'Smith'
    )
);

SELECT * FROM car;
--Update the damage amount
UPDATE participated
SET damage_amount = 10000
WHERE report_no = 65738
AND reg_no = 'KA-09-MA-1234';

SELECT * FROM participated;
--Create a view showing car models and years involved in accidents
CREATE VIEW CarsInAccident AS
SELECT DISTINCT model, c_year
FROM car c
JOIN participated p ON c.reg_no = p.reg_no;

SELECT * FROM CarsInAccident;
--Trigger: Prevent a driver from participating in more than 3 accidents in a given year
DROP TRIGGER IF EXISTS PreventParticipation;

DELIMITER //

CREATE TRIGGER PreventParticipation
BEFORE INSERT ON participated
FOR EACH ROW
BEGIN
    DECLARE new_year INT;
    DECLARE accident_count INT;

    -- Find the year of the new accident
    SELECT YEAR(accident_date)
    INTO new_year
    FROM accident
    WHERE report_no = NEW.report_no;

    -- Count existing accidents for the driver in that year
    SELECT COUNT(DISTINCT p.report_no)
    INTO accident_count
    FROM participated p
    JOIN accident a
        ON p.report_no = a.report_no
    WHERE p.driver_id = NEW.driver_id
    AND YEAR(a.accident_date) = new_year;

    -- Prevent participation if already involved in 3 accidents
    IF accident_count >= 3 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Driver has already participated in 3 accidents in this year';
    END IF;

END//

DELIMITER ;
--Test the trigger
INSERT INTO accident VALUES
(77777, '2021-06-15', 'Mysuru'),
(88888, '2021-08-15', 'Bangalore');
-- 1st accident
INSERT INTO participated VALUES
('D333', 'KA-21-AC-5473', 65738, 10000);

-- 2nd accident
INSERT INTO participated VALUES
('D333', 'KA-21-AC-5473', 66666, 15000);

-- 3rd accident
INSERT INTO participated VALUES
('D333', 'KA-21-AC-5473', 77777, 20000);

-- 4th accident (should generate an error)
INSERT INTO participated VALUES
('D333', 'KA-21-AC-5473', 88888, 25000);