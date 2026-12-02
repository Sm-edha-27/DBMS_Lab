drop database if exists sailors;
create database sailors;
use sailors;
create table if not exists Sailors (
sid int primary key,
sname varchar (35) not null,
rating float not null,
age int not null
);
create table if not exists Boat (
bid int primary key,
bname varchar (35) not null,
color varchar (25) not null
);
create table if not exists reserves (
sid int not null,
bid int not null,
sdate date not null,
foreign key (sid) references Sailors(sid) on delete cascade,
foreign key (bid) references Boat(bid) on delete cascade
);
insert into Sailors values
(1,"Albert", 5.0, 40),
(2, "Nakul", 5.0, 49),
(3, "Darshan", 9, 18),
(4, "Astorm Gowda", 2, 68),
(5, "Armstormin", 7, 19);
insert into Boat values
(1,"Boat_1", "Green"),
(2,"Boat_2", "Red"),
(103,"Boat_3", "Blue"),
(104,"Boat_4","Pink");
insert into reserves values
(1,103,"2023-01-01"),
(1,2,"2023-02-01"),
(2,1,"2023-02-05"),
(3,2,"2023-03-06"),
(5,103,"2023-03-06"),
(1,1,"2023-03-06"),
(1,104,"2023-12-12"); 

select * from Sailors;

select * from Boat;

select * from reserves;

--Find the colours of the boats reserved by Albert
select color 
from Sailors s, Boat b, reserves r 
where s.sid=r.sid and b.bid=r.bid and s.sname="Albert";

--Find all the sailor sids who have rating atleast 8 or reserved boat 103
(select sid
from Sailors where Sailors.rating>=8)
UNION
(select sid
from reserves
where reserves.bid=103);

--Find the names of the sailor who have not reserved a boat whose name contains the string  "storm". Order the name in the ascending order
SELECT s.sname
FROM Sailors s
WHERE s.sid NOT IN
(
    SELECT r.sid
    FROM reserves r
    JOIN Boat b ON r.bid = b.bid
    WHERE b.bname LIKE '%storm%'
)
ORDER BY s.sname ASC;

--Find the name of the sailors who have reserved all boats
select sname from Sailors s where not exists
(select * from Boat b where not exists
(select * from reserves r where r.sid=s.sid and b.bid=r.bid));

--Find the name and age of the oldest sailor
select sname, age
from Sailors where age in (select max(age) from Sailors);

--For each boat which was reserved by atleast 2 sailors with age >= 40, find the bid and average age of such sailors
SELECT b.bid, AVG(s.age) AS average_age
FROM Sailors s, Boat b, reserves r
WHERE r.sid = s.sid
AND r.bid = b.bid
AND s.age >= 40
GROUP BY b.bid
HAVING COUNT(DISTINCT r.sid) >= 5;

-- Create a view that shows the names and colours of all the boats that have been reserved by a sailor with a specific rating.
create view ReservedBoatsWithRatedSailor as
select distinct bname, color
from Sailors s, Boat b, reserves r
where s.sid=r.sid and b.bid=r.bid and s.rating=5;
select * from ReservedBoatsWithRatedSailor;

-- Trigger that prevents boats from being deleted if they have active reservation
USE sailors;
DROP TRIGGER IF EXISTS CheckAndDelete;
DELIMITER //
CREATE TRIGGER CheckAndDelete
BEFORE DELETE ON Boat
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT *
        FROM reserves
        WHERE bid = OLD.bid
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
        'Boat is reserved and cannot be deleted';
    END IF;
END //
DELIMITER ;

--Testing: 
DELETE FROM Boat WHERE bid = 103;