---
title: 'SQL Basics: Parts of SQL, select-from-where, Duplicates, Predicates, NULL and Three-Valued Logic, Joins, Set Operations, Sorting, DDL and Data Types'
aliases:
  - DB 04
course: Databases
code: DB 04
type: note
lecture: 7–9
source: WS2627/Databases/Lect/db2627_sql.pdf (complete SQL slides), first part
sheet: 3 (ex. 3), 4 (ex. 3–4)
status:
up: "[[00 DB Plan]]"
prev: "[[DB 03 Relational Tuple Calculus]]"
next: "[[DB 05 SQL Subqueries, Aggregation and Grouping]]"
clueless: "[[DB 04 SQL Basics - Clueless]]"
cards:
  - "[[DB-2 SQL]]"
tags:
  - db
  - note
---

# DB 04 — SQL Basics

> [!nav] ↑ [[00 DB Plan|Plan]] · ← [[DB 03 Relational Tuple Calculus|DB 03]] · → [[DB 05 SQL Subqueries, Aggregation and Grouping|DB 05]] · 🐣 [[DB 04 SQL Basics - Clueless|Clueless version]] · 🃏 [[DB-2 SQL|Cards DB-2]]

> [!abstract] The big picture
> **SQL** (Structured Query Language, formerly **SEQUEL**) is the standardized, **declarative** query language of relational DBMSs (SQL-89, SQL-92, SQL-99, SQL-2011/2016/2019…).
> A basic query is **select – from – where**, which maps directly to RA: **from = $\times$**, **where = $\sigma$**, **select = $\pi$**. But SQL differs from RA in two important ways:
> 1. SQL works on **bags (multisets)**: **duplicates are kept** unless you write `distinct`.
> 2. SQL has **NULL** and a **three-valued logic** (true, false, unknown).
>
> This note covers single-block queries, joins, set operations, sorting, and creating and filling tables. Subqueries and grouping are in [[DB 05 SQL Subqueries, Aggregation and Grouping]].

> [!info] Exam focus
> - Writing correct ==select-from-where== queries on paper with ==joins on all keys== (n relations → n − 1 join conditions).
> - **When is `distinct` needed?** (joins produce duplicates; `in`-subqueries do not).
> - ==NULL==: `is null`, arithmetic with NULL, the ==three-valued truth tables==; only rows where the condition is ==true== are returned.
> - `between` (inclusive), `like` with `%` and `_`, string and date constants in `'…'`.
> - Set operations ==eliminate duplicates== by default (`union all` keeps them), opposite to `select`.

---

## 1. The four parts of SQL

| Part | Purpose | Commands |
|---|---|---|
| **DRL** Data Retrieval Language | **queries** | `select` |
| **DML** Data Manipulation Language | insert, delete, change data | `insert`, `delete`, `update` |
| **DDL** Data Definition Language | define the **schema** and **integrity constraints** | `create table`, `create view`, `drop` |
| **DCL** Data Control Language | access rights | `grant`, `revoke` |

---

## 2. select – from – where

```sql
select <list of attributes>     -- like π (projection)
from   <list of relations>      -- like × (cross product)
where  <condition>              -- like σ (selection), optional
```

| Query | SQL |
|---|---|
| All information about all students | `select * from Student` |
| MatrNr and name of all students | `select MatrNr, SName from Student` |
| Students with MatrNr < 3 | `select * from Student where MatrNr < 3` |

### 2.1 Duplicates and `distinct`
> [!warning] SQL keeps duplicates
> `select Birthday from Student` returns 1992-07-30 **twice** if two students share it. `select distinct Birthday from Student` returns it once.
> RA would remove the duplicate automatically; SQL does **not**.

**When do duplicates appear?** (from the summary slides)
- Projecting away the key: different tuples, **equal attribute values**.
- **Joins** often produce duplicates:
  ```sql
  select s.SName from Student s, attends a where s.MatrNr = a.MatrNr   -- one row per attended lecture!
  ```
- **No** duplicates (if SName is unique) with a subquery, because each student row is tested once:
  ```sql
  select SName from Student where MatrNr in (select MatrNr from attends)
  ```

### 2.2 Predicates in `where`
- Logical operators: **and, or, not**.
- Comparisons: **=, <>, <, <=, >, >=, between, like**.
- **String and date constants** go in **single quotes**: `'Schulze'`, `'1992-01-01'`.

> [!definition] between and like
> - **`x between a and b`** ≡ `x >= a and x <= b` → **inclusive** at both ends.
>   ```sql
>   select SName from Student where Birthday between '1992-01-01' and '1994-01-01'
>   ```
> - **`like`** with wildcards: **`_` = exactly one character**, **`%` = any sequence, also empty**.
>   ```sql
>   select * from Student where SName like 'P%'      -- starts with P
>   select PName from Professor where PName like '%t%'  -- contains a t (case-sensitive!)
>   ```

^def-between-and-like

---

## 3. NULL and three-valued logic

> [!definition] NULL
> **NULL** is a special value that exists for **all data types**. It means **unknown or not existing**.
> - Test with **`is null` / `is not null`**. Never with `= NULL` (that is never true).
>   ```sql
>   select SName from Student where Birthday is null
>   ```
> - **Arithmetic:** if at least one operand is NULL, the result is **NULL** ($5 + \text{NULL} = \text{NULL}$).
> - **Comparisons** with NULL (`=, <, >…`) give **unknown (u)**.

^def-null

> [!definition] Three-valued logic (t = true, u = unknown, f = false)
> | not | |
> |---|---|
> | t | f |
> | u | **u** |
> | f | t |
>
> | and | t | u | f |
> |---|---|---|---|
> | **t** | t | u | f |
> | **u** | u | u | **f** |
> | **f** | f | **f** | f |
>
> | or | t | u | f |
> |---|---|---|---|
> | **t** | t | **t** | t |
> | **u** | **t** | u | u |
> | **f** | t | u | f |
>
> Memory hook: **f wins in `and`, t wins in `or`**, otherwise unknown spreads.
>
> **A query returns only the rows whose `where` condition is TRUE.** Rows with **unknown** are dropped, just like false.

^def-three-valued-logic-t-true-u-unknown-f-fa

> [!example]- NULL in action
> Student 3 has Birthday NULL.
> - `where Birthday > '1991-01-01'` → u for student 3 → **not returned**.
> - `where not (Birthday > '1991-01-01')` → not u = u → **still not returned**. So the two queries together do **not** cover all students!
> - `where Birthday > '1991-01-01' or MatrNr = 3` → u or t = **t** → returned.
> - `where Birthday > '1991-01-01' and MatrNr = 3` → u and t = u → not returned.

---

## 4. Several relations and joins

### 4.1 Cross product and join conditions
More than one relation in `from` = **cross product**. You almost always need **join conditions** in `where`:
```sql
select * from Student, Professor                     -- cross product
select * from Student, Professor where SName = PName -- a join
```
**Rule of thumb:** joining **n** relations needs **n − 1** join conditions.

### 4.2 Qualified names and aliases
Attributes with the same name in several relations must be **qualified** with the relation name, or with a short **alias**:
```sql
select *
from   Student s, attends a, Lecture l
where  s.MatrNr = a.MatrNr
  and  a.LectNr = l.LectNr
```
A relation may appear **several times** with different aliases (**self-join**):
```sql
-- students that share their name with another student
select distinct s1.SName
from   Student s1, Student s2
where  s1.MatrNr <> s2.MatrNr and s1.SName = s2.SName
```

### 4.3 The `join` keyword and outer joins
Join conditions can also be written in `from`. This also allows **outer joins**:
```sql
select s.SName, a.LectNr
from   Student s join attends a on s.MatrNr = a.MatrNr            -- inner join

select s.SName, count(a.LectNr)
from   Student s left outer join attends a on s.MatrNr = a.MatrNr -- keeps students with no lecture (LectNr = NULL)
group by s.MatrNr, s.SName
```
Also `right outer join` and `full outer join` (meaning as in [[DB 02 Relational Model and Relational Algebra#3.6 Outer joins|DB 02 §3.6]]).

---

## 5. Set operations

| SQL | RA | Default |
|---|---|---|
| `union` | $\cup$ | **eliminates duplicates** |
| `intersect` | $\cap$ | eliminates duplicates |
| `except` | \ | eliminates duplicates |
| `union all` | | **keeps** duplicates |

- Prerequisite: **compatible schemas** (same number of columns, same types).
- Note the **opposite defaults**: `select` keeps duplicates, set operations remove them.
```sql
select * from Prof1 union     select * from Prof2   -- (1,Schmitt) (2,Maier) (3,Stein)
select * from Prof1 intersect select * from Prof2   -- (1,Schmitt)
select * from Prof1 except    select * from Prof2   -- (2,Maier)
```

---

## 6. Sorting: `order by`
- Tuples in a relation have **no order**. To display them sorted: **`order by`**.
- Several attributes: ties in the first are decided by the next.
- **Default ascending** (`asc`); `desc` for descending.
```sql
select * from Student order by Birthday desc, SName
-- Graf (1992-07-30), Petersen (1992-07-30), Schulze (1991), Becker (1990)
```

---

## 7. DDL: creating tables, types, inserting

### 7.1 create table
```sql
create table <name> (
  <column name> <data type> [<constraints>],
  ...
)
```

| Type | Meaning |
|---|---|
| `char(n)` / `character(n)` | **fixed** number of characters |
| `varchar(n)` / `character varying(n)` | **at most** n characters |
| `integer` / `int` | integer |
| `numeric(p, s)` | **p** total digits, **s** after the decimal point (default s = 0) |
| `real`, `double precision` | floating point |
| `date` | calendar date, `'2010-05-20'` |
| `blob` / `raw` | large binary data |
| `clob` | large character data |

Constraints such as `not null` come later in the course.

**Type casts:** integer division truncates, so cast first:
```sql
select cast(a.number as real) / cast(b.number as real)
from a, b where a.id = b.id
```

> [!example]- Sheet 3, ex. 3b: create the exercise tables (my solution)
> ```sql
> create table Student     (MatrNr int, SName varchar(50), Birthday date, Semester int);
> create table Lecture     (LectNr int, Title varchar(50), Credits int);
> create table Professor   (ProfID int, PName varchar(50), RoomNr int);
> create table attends     (MatrNr int, LectNr int);
> create table gives       (ProfID int, LectNr int);
> create table Examination (ProfID int, LectNr int, MatrNr int, Grade decimal(2,1));
> ```
> Grade needs decimals (1.3, 2.7) → `decimal(2,1)` (or `numeric(2,1)`, `real`), **not int**.

### 7.2 insert
```sql
insert into Professor values (123456, 'Schmidt', 012);            -- all attributes in order
insert into Professor(ProfID, PName) values (123456, 'Schmidt');  -- missing ones get NULL / default
insert into attends select MatrNr, LectNr from Student, Lecture where Title = 'Logic';  -- query result
```
More on modification: [[DB 06 SQL Quantifiers, Recursion, Modification and Views]].

> [!tip] Sheet 4, ex. 3: test data
> Use [[DB Test Database]] (`Practice/DB Test Database.sql`): it creates the six tables with data that exercises every sheet task and the usual traps.

---

## 8. Worked sheet 4, ex. 4 (my solutions, run on the test database)

> [!example]- a) Name and semester of student 4711
> ```sql
> select SName, Semester from Student where MatrNr = 4711
> ```
> No `distinct`: MatrNr is the key → at most one row.

> [!example]- b) Names of students with semester between 2 and 4
> ```sql
> select SName from Student where Semester between 2 and 4
> ```
> No `distinct`: names are unique (given) and we read one table without a join.

> [!example]- c) Names of professors whose name contains a 't'
> ```sql
> select PName from Professor where PName like '%t%'
> ```
> `like` is **case-sensitive**: 'Thomas' would not match '%t%'. To catch both: `where lower(PName) like '%t%'`.

---

## ✍️ Practice (answers hidden)

> [!question]- 1. Name the four parts of SQL with one command each.
> **DRL** select · **DML** insert/delete/update · **DDL** create table · **DCL** grant.

> [!question]- 2. Map select, from, where to RA operators. What is the big difference?
> select = **$\pi$**, from = **$\times$**, where = **$\sigma$**. SQL keeps **duplicates** (bags) and has **NULL**.

> [!question]- 3. Evaluate: NULL + 3; u and f; u or t; not u; NULL = NULL.
> **NULL; f; t; u; u** (not true!).

> [!question]- 4. Student 3 has Birthday NULL. Which of these return student 3? (a) Birthday < '2000-01-01' (b) not (Birthday < '2000-01-01') (c) Birthday is null (d) Birthday < '2000-01-01' or Semester > 0 (Semester = 3)
> Only **(c)** and **(d)**.

> [!question]- 5. Does this need `distinct`? (a) names of students with at least one exam, via a join (b) the same via `in` (c) all birthdays
> (a) **yes** (one row per exam) · (b) **no** (each student once) · (c) **yes** if you want each date once.

> [!question]- 6. Write: titles and professor names of all lectures with more than 4 credits, sorted by title.
> ```sql
> select l.Title, p.PName
> from Lecture l, gives g, Professor p
> where l.LectNr = g.LectNr and g.ProfID = p.ProfID and l.Credits > 4
> order by l.Title
> ```

> [!question]- 7. Names of all students whose name has exactly 5 letters and starts with S.
> `select SName from Student where SName like 'S____'` (S + four `_`).

> [!question]- 8. Names that belong to both a professor and a student, in SQL.
> `select PName from Professor intersect select SName from Student`

> [!question]- 9. All names of professors and students in one column, with and without duplicates.
> `select PName from Professor union select SName from Student` (no duplicates); `union all` keeps them.

> [!question]- 10. Show every student with the number of lectures attended, including students who attend none.
> ```sql
> select s.SName, count(a.LectNr)
> from Student s left outer join attends a on s.MatrNr = a.MatrNr
> group by s.MatrNr, s.SName
> ```
> `count(a.LectNr)` counts only non-NULL values → 0 for students without lectures.

## ✅ Can I…?
- [ ] write select-from-where with correct join conditions (n − 1 for n relations) and aliases
- [ ] decide when `distinct` is needed
- [ ] use `between`, `like` (`%`, `_`), quotes for strings and dates
- [ ] apply the **three-valued logic** tables and `is null` correctly
- [ ] use `join … on` and outer joins
- [ ] use union / intersect / except and know their duplicate behaviour
- [ ] sort with `order by … desc, …`
- [ ] write `create table` with suitable types and all three forms of `insert`

## 🔗 Sources
Slides: [db2627_sql.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Lect/db2627_sql.pdf) · Sheets 3, 4 · Previous: [[DB 03 Relational Tuple Calculus]] · Next: [[DB 05 SQL Subqueries, Aggregation and Grouping]] · Patterns: [[DB Query Patterns]] · Test data: [[DB Test Database]] · Plan: [[00 DB Plan]]
