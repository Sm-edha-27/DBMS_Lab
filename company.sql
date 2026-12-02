drop database if exists company;

create database company;
use company;

create table if not exists Employee(
    ssn varchar(35) primary key,
    name varchar(35) not null,
    address varchar(255) not null,
    sex varchar(7) not null,
    salary int not null,
    super_ssn varchar(35),
    d_no int,
    foreign key (super_ssn) references Employee(ssn) on delete set null
);

create table if not exists Department(
    d_no int primary key,
    dname varchar(100) not null,
    mgr_ssn varchar(35),
    mgr_start_date date,
    foreign key (mgr_ssn) references Employee(ssn) on delete set null
);

create table if not exists DLocation(
    d_no int not null,
    d_loc varchar(100) not null,
    foreign key (d_no) references Department(d_no) on delete cascade
);

create table if not exists Project(
    p_no int primary key,
    p_name varchar(25) not null,
    p_loc varchar(25) not null,
    d_no int not null,
    foreign key (d_no) references Department(d_no) on delete cascade
);

create table if not exists WorksOn(
    ssn varchar(35) not null,
    p_no int not null,
    hours int not null default 0,
    foreign key (ssn) references Employee(ssn) on delete cascade,
    foreign key (p_no) references Project(p_no) on delete cascade
);

INSERT INTO Employee VALUES
("01NB235", "Scott","Siddartha Nagar, Mysuru", "Male", 1500000, "01NB235", 5),
("01NB354", "Employee_2", "Lakshmipuram, Mysuru", "Female", 1200000,"01NB235", 2),
("02NB254", "Employee_3", "Pune, Maharashtra", "Male", 1000000,"01NB235", 4),
("03NB653", "Employee_4", "Hyderabad, Telangana", "Male", 2500000, "01NB354", 5),
("04NB234", "Employee_5", "JP Nagar, Bengaluru", "Female", 1700000, "01NB354", 1);

INSERT INTO Department VALUES
(001, "Human Resources", "01NB235", "2020-10-21"),
(002, "Quality Assesment", "03NB653", "2020-10-19"),
(003,"System assesment","04NB234","2020-10-27"),
(005,"Production","02NB254","2020-08-16"),
(004,"Accounts","01NB354","2020-09-4");

INSERT INTO DLocation VALUES
(001, "Jaynagar, Bengaluru"),
(002, "Vijaynagar, Mysuru"),
(003, "Chennai, Tamil Nadu"),
(004, "Mumbai, Maharashtra"),
(005, "Kuvempunagar, Mysuru");

INSERT INTO Project VALUES
(241563, "System Testing", "Mumbai, Maharashtra", 004),
(532678, "IOT", "JP Nagar, Bengaluru", 001),
(453723, "Product Optimization", "Hyderabad, Telangana", 005),
(278345, "Yeild Increase", "Kuvempunagar, Mysuru", 005),
(426784, "Product Refinement", "Saraswatipuram, Mysuru", 002);

INSERT INTO WorksOn VALUES
("01NB235", 278345, 5),
("01NB354", 426784, 6),
("04NB234", 532678, 3),
("02NB254", 241563, 3),
("03NB653", 453723, 6);

-- Make a list of all project numbers for projects that involve an employee whose last name is
-- ‘Scott’, either as a worker or as a manager of the department that controls the project.
SELECT DISTINCT p.p_no
FROM Project p
JOIN WorksOn w ON p.p_no = w.p_no
JOIN Employee e ON w.ssn = e.ssn
WHERE e.name LIKE '%Scott'

UNION

SELECT DISTINCT p.p_no
FROM Project p
JOIN Department d ON p.d_no = d.d_no
JOIN Employee e ON d.mgr_ssn = e.ssn
WHERE e.name LIKE '%Scott';

-- Show the resulting salaries if every employee working on the ‘IoT’ project is given a 10
-- percent raise.

SELECT w.ssn, e.name,
       e.salary AS old_salary,
       e.salary * 1.1 AS new_salary
FROM WorksOn w
JOIN Employee e ON w.ssn = e.ssn
WHERE w.p_no = (
    SELECT p_no
    FROM Project
    WHERE p_name = 'IOT'
);

-- Find the sum of the salaries of all employees of the ‘Accounts’ department, as well as the
-- maximum salary, the minimum salary, and the average salary in this department.

select sum(salary) as sal_sum, max(salary) as sal_max,min(salary) as sal_min,avg(salary) as
sal_avg
from Employee e join Department d on e.d_no=d.d_no where d.dname="Accounts";

-- -- Retrieve the name of each employee who works on all the projects controlled by department number 5 (use NOT EXISTS).

SELECT e.name
FROM Employee e
WHERE NOT EXISTS (
    SELECT p.p_no
    FROM Project p
    WHERE p.d_no = 5
    AND NOT EXISTS (
        SELECT w.p_no
        FROM WorksOn w
        WHERE w.ssn = e.ssn
        AND w.p_no = p.p_no
    )
);

---- For each department that has more than five employees, retrieve the department number and
-- the number of its employees who are making more than Rs. 6,00,000.

SELECT d.d_no,
       SUM(CASE WHEN e.salary > 600000 THEN 1 ELSE 0 END) AS emp_count
FROM Department d
JOIN Employee e ON e.d_no = d.d_no
GROUP BY d.d_no
HAVING COUNT(e.ssn) > 5;

-- Create a view that shows name, dept name and location of all employees
DROP VIEW IF EXISTS emp_details;
create view emp_details as
select name,dname,d_loc from Employee e join Department d on e.d_no=d.d_no join
DLocation dl on
d.d_no=dl.d_no;

select * from emp_details;

-- Create a trigger that prevents a project from being deleted if it is currently being worked by
-- any employee.

DROP TRIGGER IF EXISTS PreventDelete;

DELIMITER //

CREATE TRIGGER PreventDelete
BEFORE DELETE ON Project
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM WorksOn
        WHERE p_no = OLD.p_no
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'This project has an employee assigned';
    END IF;
END //

DELIMITER ;

-- Trigger testing code

delete from Project where p_no=241563;