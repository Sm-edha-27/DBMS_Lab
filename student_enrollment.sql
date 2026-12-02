drop database if exists enrollment;

create database enrollment;
use enrollment;

create table Student(
    regno varchar(13) primary key,
    name varchar(25) not null,
    major varchar(25) not null,
    bdate date not null
);

create table Course(
    course int primary key,
    cname varchar(30) not null,
    dept varchar(100) not null
);

CREATE TABLE Enroll(
    regno VARCHAR(13),
    course INT,
    sem INT NOT NULL,
    marks INT NOT NULL,
    PRIMARY KEY(regno, course, sem),
    FOREIGN KEY(regno) REFERENCES Student(regno) ON DELETE CASCADE,
    FOREIGN KEY(course) REFERENCES Course(course) ON DELETE CASCADE
);

create table TextBook(
    bookIsbn int not null,
    book_title varchar(40) not null,
    publisher varchar(25) not null,
    author varchar(25) not null,
    primary key(bookIsbn)
);

CREATE TABLE BookAdoption(
    course INT NOT NULL,
    sem INT NOT NULL,
    bookIsbn INT NOT NULL,
    PRIMARY KEY(course, sem, bookIsbn),
    FOREIGN KEY(bookIsbn) REFERENCES TextBook(bookIsbn) ON DELETE CASCADE,
    FOREIGN KEY(course) REFERENCES Course(course) ON DELETE CASCADE
);

INSERT INTO Student VALUES
("01HF235", "Student_1", "CSE", "2001-05-15"),
("01HF354", "Student_2", "Literature", "2002-06-10"),
("01HF254", "Student_3", "Philosophy", "2000-04-04"),
("01HF653", "Student_4", "History", "2003-10-12"),
("01HF234", "Student_5", "Computer Economics", "2001-10-10");

INSERT INTO Course VALUES
(001, "DBMS", "CS"),
(002, "Literature", "English"),
(003, "Philosophy", "Philosphy"),
(004, "History", "Social Science"),
(005, "Computer Economics", "CS");

INSERT INTO Enroll VALUES
("01HF235", 001, 5, 85),
("01HF354", 002, 6, 87),
("01HF254", 003, 3, 95),
("01HF653", 004, 3, 80),
("01HF234", 005, 5, 75);

INSERT INTO TextBook VALUES
(241563, "Operating Systems", "Pearson", "Silberschatz"),
(532678, "Complete Works of Shakesphere", "Oxford", "Shakesphere"),
(453723, "Immanuel Kant", "Delphi Classics", "Immanuel Kant"),
(278345, "History of the world", "The Times", "Richard Overy"),
(426784, "Behavioural Economics", "Pearson", "David Orrel");

INSERT INTO BookAdoption VALUES
(001, 5, 241563),
(002, 6, 532678),
(003, 3, 453723),
(004, 3, 278345),
(001, 6, 426784);

-- Demonstrate how you add a new text book to the database and make this book be adopted by some
-- department

insert into TextBook values
(123456, "Chandan The Autobiography", "Pearson", "Chandan");

insert into BookAdoption values
(001, 5, 123456);

-- Produce a list of text books (include Course #, Book-ISBN, Book-title) in the alphabetical
-- order for courses offered by the ‘CS’ department that use more than two books.

SELECT c.course,t.bookIsbn,t.book_title
FROM Course c,BookAdoption ba,TextBook t
WHERE c.course=ba.course
AND ba.bookIsbn=t.bookIsbn
AND c.dept='CS'
AND 2<(
SELECT COUNT(bookIsbn)
FROM BookAdoption b
WHERE c.course=b.course)
ORDER BY t.book_title;

-- List any department that has all its adopted books published by a specific publisher.

SELECT DISTINCT c.dept
FROM Course c
WHERE c.dept IN
( SELECT c.dept
FROM Course c,BookAdoption b,TextBook t
WHERE c.course=b.course
AND t.bookIsbn=b.bookIsbn
AND t.publisher='PEARSON')
AND c.dept NOT IN
( SELECT c.dept
FROM Course c, BookAdoption b, TextBook t
WHERE c.course=b.course
AND t.bookIsbn=b.bookIsbn
AND t.publisher!='PEARSON');

-- List the students who have scored maximum marks in ‘DBMS’ course.

select name from Student s, Enroll e, Course c
where s.regno=e.regno and e.course=c.course and c.cname="DBMS" and e.marks in (select
max(marks) from Enroll e1, Course c1 where c1.cname="DBMS" and c1.course=e1.course);

-- Create a view to display all the courses opted by a student along with marks obtained.
DROP VIEW IF EXISTS CoursesOptedByStudent;
create view CoursesOptedByStudent as
select c.cname, e.marks from Course c, Enroll e
where e.course=c.course and e.regno="01HF235";

select * from CoursesOptedByStudent;

-- Create a trigger that prevents a student from enrolling in a course if the marks pre_requisit is
-- less than the given threshold

DROP TRIGGER IF EXISTS PreventEnrollment;

DELIMITER //

CREATE TRIGGER PreventEnrollment
BEFORE INSERT ON Enroll
FOR EACH ROW
BEGIN
    IF NEW.marks < 40 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Marks below threshold';
    END IF;
END //

DELIMITER ;

-- Trigger testing code

INSERT INTO Enroll VALUES
("01HF235", 002, 5, 5);