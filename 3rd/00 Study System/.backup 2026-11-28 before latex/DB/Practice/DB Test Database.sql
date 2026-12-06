-- DB Test Database: the exercise schema with small, tricky test data.
-- Paste into HSQLDB (Database Manager → Execute) or any SQL tool.
-- Built-in traps: a student with no lectures (Petersen), a student who attends ALL lectures (Becker),
-- a failed exam (5.0), a professor and a student with the same name (Meier),
-- two professors sharing a room (101), a student born before 1970, a semester > 20,
-- a chain of "lecture-connected" students, and NULL-free data (add your own NULL to test NULL rules).

drop table Examination if exists;
drop table gives if exists;
drop table attends if exists;
drop table Professor if exists;
drop table Lecture if exists;
drop table Student if exists;

create table Student (MatrNr int, SName varchar(50), Birthday date, Semester int);
create table Lecture (LectNr int, Title varchar(50), Credits int);
create table Professor (ProfID int, PName varchar(50), RoomNr int);
create table attends (MatrNr int, LectNr int);
create table gives (ProfID int, LectNr int);
create table Examination (ProfID int, LectNr int, MatrNr int, Grade decimal(2,1));

insert into Student values (1, 'Smith', '2001-03-14', 3);
insert into Student values (2, 'Becker', '1999-11-02', 5);
insert into Student values (3, 'Graf', '2003-07-30', 1);
insert into Student values (4, 'Schulze', '1968-05-24', 7);
insert into Student values (5, 'Petersen', '2002-01-09', 22);
insert into Student values (4711, 'Meier', '2000-06-01', 4);
insert into Student values (7, 'Jones', '2001-09-17', 2);

insert into Lecture values (1, 'databases', 6);
insert into Lecture values (2, 'networks', 5);
insert into Lecture values (3, 'data mining', 4);
insert into Lecture values (4, 'logic', 4);
insert into Lecture values (5, 'statistics', 6);
insert into Lecture values (6, 'algorithms', 6);

insert into Professor values (10, 'Klingemann', 101);
insert into Professor values (11, 'Hahm', 102);
insert into Professor values (12, 'Meier', 101);
insert into Professor values (13, 'Stein', 103);

insert into gives values (10, 1);
insert into gives values (10, 3);
insert into gives values (11, 2);
insert into gives values (12, 4);
insert into gives values (13, 5);
insert into gives values (12, 6);

insert into attends values (1, 1);
insert into attends values (1, 2);
insert into attends values (2, 1);
insert into attends values (2, 2);
insert into attends values (2, 3);
insert into attends values (2, 4);
insert into attends values (2, 5);
insert into attends values (2, 6);
insert into attends values (3, 4);
insert into attends values (4, 3);
insert into attends values (4, 5);
insert into attends values (4711, 1);
insert into attends values (4711, 3);
insert into attends values (4711, 4);
insert into attends values (7, 6);

insert into Examination values (10, 1, 1, 1.7);
insert into Examination values (11, 2, 1, 3.3);
insert into Examination values (10, 1, 2, 2.3);
insert into Examination values (10, 3, 2, 1.0);
insert into Examination values (12, 4, 3, 5.0);
insert into Examination values (13, 5, 4, 2.7);
insert into Examination values (10, 1, 4711, 4.0);
insert into Examination values (12, 4, 4711, 1.3);
