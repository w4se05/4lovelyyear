---
title: SQL Basics (explained from zero)
aliases:
  - DB 04 Clueless
course: Databases
code: DB 04
type: clueless
companion-to: "[[DB 04 SQL Basics]]"
assumes: DB 01–03, original and Clueless versions
up: "[[00 DB Plan]]"
prev: "[[DB 03 Relational Tuple Calculus - Clueless]]"
next: "[[DB 05 SQL Subqueries, Aggregation and Grouping - Clueless]]"
tags:
  - db
  - clueless
---

# DB 04 — SQL Basics, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[DB 04 SQL Basics]] · **Assumes you know:** DB 01–03 (tables, the university schema, relational algebra $\pi$ $\sigma$ $\times$ $\bowtie$, sets vs. bags, and/or/not, truth tables).
> 1. Read **[[#0. How to read SQL code|§0]]** first: how to read SQL code and the placeholder notation the slides use.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[DB 03 Relational Tuple Calculus - Clueless]] · Next: [[DB 05 SQL Subqueries, Aggregation and Grouping - Clueless]]

---

## 0. How to read SQL code

### 0.1 SQL looks like English
- SQL is typed as text. A query is one "sentence" built from **keywords** (`select`, `from`, `where`…) and the names of your tables and columns. Upper or lower case doesn't matter for keywords: `SELECT` = `select`.
- Line breaks and indentation are only for readability. The DBMS reads it all as one sentence.

### 0.2 Symbols in the code

| You see | Meaning |
|---|---|
| `-- some text` | a **comment**: a note for humans; the DBMS ignores everything after `--` on that line |
| `*` (in `select *`) | "**all columns**" |
| `'text'` | a **text or date value** goes in **single quotes**: `'Schulze'`, `'1992-01-01'` |
| `<list of attributes>` | the angle brackets mark a **placeholder**: fill in something real, without the brackets |
| `[<constraints>]` | square brackets mark something **optional**: you may leave it out |
| `;` | ends a command (needed when several commands follow each other) |
| `<>` | **not equal** (SQL's way of writing $\neq$) |
| `<=`, `>=` | $\leq$, $\geq$ |

### 0.3 Rows that come out
A query's answer is itself a table (the **result**), shown on the screen. Nothing in the database changes when you run a `select`.

---

## The two opening boxes, decoded
- **Big picture:** **SQL** (*Structured Query Language*; first called **SEQUEL**) is the standard, **declarative** ([[DB 01 Introduction#4. Declarative vs. imperative queries|DB 01 §4]]) language for relational databases. It has been updated in versions named by year (SQL-89, SQL-92, …, SQL-2019).
  A basic query has three parts that match relational algebra (DB 02): **`from`** = which tables (a cross product $\times$), **`where`** = which rows (a selection $\sigma$), **`select`** = which columns (a projection $\pi$).
  Two big differences from RA: (1) SQL works with **bags**, so **duplicate rows are kept** unless you say `distinct`; (2) SQL has **NULL** ("no value") and a **three-valued logic** (true, false, *unknown*).
- **Exam focus:** writing correct queries on paper, joining tables on **all** their keys (n tables need n − 1 join conditions); knowing when `distinct` is needed; NULL and its truth tables; `between`, `like`, quotes; and the opposite duplicate behaviour of set operations.

---

## 1. The four parts of SQL

| Part | Stands for | Plain job | Commands |
|---|---|---|---|
| **DRL** | Data Retrieval Language | **ask questions** (read data) | `select` |
| **DML** | Data Manipulation Language | **change the content**: add, remove, edit rows | `insert`, `delete`, `update` |
| **DDL** | Data Definition Language | **define the structure** (tables, views) and its rules | `create table`, `create view`, `drop` (delete a table entirely) |
| **DCL** | Data Control Language | **who may do what** (permissions) | `grant` (give a right), `revoke` (take it away) |

---

## 2. select – from – where
```sql
select <list of attributes>     -- like π (projection)
from   <list of relations>      -- like × (cross product)
where  <condition>              -- like σ (selection), optional
```
- **Read it in the order the DBMS thinks:** first **from** (take these tables, combined), then **where** (keep only rows meeting the condition), then **select** (show these columns).
- `where` is optional: without it, all rows are kept.

**The three examples, decoded:**
- `select * from Student` = all columns of all students = the whole table.
- `select MatrNr, SName from Student` = only those two columns.
- `select * from Student where MatrNr < 3` = all columns, but only students with a number below 3.

### 2.1 Duplicates and `distinct`
- RA (a set language) removes duplicate rows automatically. **SQL doesn't** (it's a bag language, DB 02 [[#0.1 SQL looks like English|§0.1]]).
- `select Birthday from Student`: if two students share a birthday, that date appears **twice**.
- `select distinct Birthday from Student`: `distinct` = "**remove duplicates**" → each date once.

**When do duplicates show up?**
- When you **drop the key column**: two different students can share a name or birthday, and without the MatrNr their rows look identical.
- **In joins.** `select s.SName from Student s, attends a where s.MatrNr = a.MatrNr` pairs each student with **each** attends row of theirs. A student attending 3 lectures produces 3 rows, so their name appears 3 times. (The letters `s` and `a` are short nicknames, [[#4.2 Qualified names and aliases|§4.2]].)
- **Not** with `in`: `select SName from Student where MatrNr in (select MatrNr from attends)`. Here the inner query (in brackets) makes a list of student numbers that appear in attends, and each **student row is checked once**: "is my number in that list?". So each student appears at most once (assuming names are unique). More on this in DB 05.

### 2.2 Conditions ("predicates") in `where`
- Combine conditions with **`and`, `or`, `not`**.
- Compare with `=`, `<>` (not equal), `<`, `<=`, `>`, `>=`, plus `between` and `like`.
- Text and dates go in **single quotes**.

**`between`:** `x between a and b` means `x >= a and x <= b`. **Inclusive**: both ends count. `Birthday between '1992-01-01' and '1994-01-01'` includes someone born exactly on either date.

**`like`:** pattern matching on text, with two **wildcards** (placeholders):
- `_` (underscore) = **exactly one** character, any character;
- `%` = **any number** of characters, **including none**.
- `SName like 'P%'` = starts with P (P followed by anything). `PName like '%t%'` = contains a t somewhere (anything, t, anything).
- **Case-sensitive**: a lowercase `t` doesn't match a capital `T`.

---

## 3. NULL and three-valued logic

### 3.1 NULL
- **NULL** is a special marker that can sit in **any** column, whatever its type. It means "**unknown**" or "**doesn't exist**": we don't know the student's birthday, or a professor has no room.
- NULL is **not** 0 and **not** empty text. It's "nothing known".
- **Testing for it:** write `is null` / `is not null`. Never `= NULL`: comparing anything with an unknown gives "unknown", never true ([[#3.2 Three-valued logic|§3.2]]), so `= NULL` never finds anything.
- **Arithmetic:** anything combined with NULL gives NULL. $5 + \text{NULL} = \text{NULL}$: "5 plus something unknown" is unknown.
- **Comparisons:** `Birthday > '1991-01-01'` when the birthday is NULL → the answer is **unknown**.

### 3.2 Three-valued logic
Normal logic has two answers, true and false. SQL adds a third: **unknown (u)**. Picture a question "is the student born after 1991?" about a student whose birthday nobody knows.

The original's three tables, explained (t = true, u = unknown, f = false):
- **not:** not true = false; not false = true; **not unknown = unknown** ("not *I don't know*" is still "I don't know").
- **and:** "A and B" needs both to be true.
  - If **one side is false**, the whole thing is **false**, whatever the other side is ("**f wins in `and`**").
  - Otherwise, if anything is unknown, the result is unknown.
- **or:** "A or B" needs at least one true.
  - If **one side is true**, the whole thing is **true** ("**t wins in `or`**").
  - Otherwise, if anything is unknown, the result is unknown.

**The golden rule:** a query only returns rows whose `where` condition is **true**. Rows with **unknown** are thrown out **just like false** ones.

**"NULL in action", decoded** (student 3's birthday is NULL):
- `Birthday > '1991-01-01'` → unknown → **not** returned.
- `not (Birthday > '1991-01-01')` → not unknown = unknown → **also not** returned. So "born after 1991" and "**not** born after 1991" together **miss** student 3. Surprising, but that's three-valued logic.
- `… or MatrNr = 3` → unknown or true = **true** (t wins in or) → returned.
- `… and MatrNr = 3` → unknown and true = unknown → not returned.

---

## 4. Several tables and joins

### 4.1 Cross product and join conditions
- Listing several tables in `from` builds the **cross product** (DB 02 §3.3): every row with every row.
- Add **join conditions** in `where` to keep only the matching pairs. That's a join written by hand.
  - `select * from Student, Professor` → every student next to every professor (the product).
  - `select * from Student, Professor where SName = PName` → only pairs where the names are equal.
- **Rule of thumb:** joining **n** tables needs **n − 1** join conditions, like **n** train carriages need n − 1 couplings. Forget one and part of your result becomes a pointless cross product.

### 4.2 Qualified names and aliases
- If two tables have a column with the same name (Student and attends both have MatrNr), you must say **whose** column you mean: `Student.MatrNr`. That's a **qualified** name.
- To save typing, give each table a short **alias** (nickname) right after its name in `from`: `Student s`. Then write `s.MatrNr`.
- The three-table example: `from Student s, attends a, Lecture l` with `where s.MatrNr = a.MatrNr and a.LectNr = l.LectNr` = 3 tables, 2 join conditions (n − 1), linking students to the lectures they attend.

**Self-join** = the same table used twice, under two different aliases, as if you had two copies.
- "Students who share their name with **another** student": take two copies, `Student s1, Student s2`; pair rows with **different** MatrNr (`s1.MatrNr <> s2.MatrNr`, so a student isn't paired with themself) but the **same** name. `distinct` is needed because three students named "Müller" would produce several pairs.

### 4.3 The `join` keyword and outer joins
- You can also write the join condition **in `from`**: `Student s join attends a on s.MatrNr = a.MatrNr` = join Student and attends **on** (= matching by) MatrNr. Same result as the `where` version; it's just tidier.
- This form also allows **outer joins** ([[DB 02 Relational Model and Relational Algebra#3.6 Outer joins|DB 02 §3.6]]): `Student s left outer join attends a on …` keeps **every** student, even those with no attends row; their attends columns are filled with NULL.
- The second example also counts lectures per student: `count(a.LectNr)` counts the **non-NULL** values, and `group by s.MatrNr, s.SName` makes the counting happen **per student**. (Grouping is explained properly in DB 05.) Thanks to the outer join, a student with no lectures appears with a count of **0** instead of vanishing.
- `right outer join` and `full outer join` work like in DB 02.

---

## 5. Set operations

| SQL | RA | Duplicates |
|---|---|---|
| `union` | $\cup$ | **removed** |
| `intersect` | $\cap$ | removed |
| `except` | $\setminus$ | removed |
| `union all` | — | **kept** |

- Each combines the results of **two whole queries**: `select … union select …`.
- **Prerequisite:** the two results must be **compatible**: same number of columns, same types (DB 02 §3.7).
- **The opposite defaults:** a plain `select` **keeps** duplicates (you add `distinct` to remove them); set operations **remove** them (you add `all` to keep them).
- The Prof1/Prof2 examples give the same results as in DB 02 §3.7.

---

## 6. Sorting: `order by`
- A table's rows have **no order** (it's a set/bag). If you want them displayed sorted, say so at the end: `order by`.
- `asc` = ascending (A→Z, small→big, old→new dates), the **default**. `desc` = descending.
- Several columns: the second only decides **ties** in the first.
- `order by Birthday desc, SName`: youngest first (latest birthday); Graf and Petersen share 1992-07-30, so their tie is broken alphabetically: Graf before Petersen.

---

## 7. DDL: creating tables, types, inserting

### 7.1 create table
```sql
create table <name> (
  <column name> <data type> [<constraints>],
  ...
)
```
= "create a table called `<name>` with these columns, each with a type and optionally some rules".

**The data types, decoded:**

| Type | Plain meaning |
|---|---|
| `char(n)` / `character(n)` | text of **exactly** n characters (shorter text is padded with spaces) |
| `varchar(n)` / `character varying(n)` | text of **up to** n characters |
| `integer` / `int` | whole number |
| `numeric(p, s)` | exact decimal number with **p** digits in total, **s** of them after the decimal point. `numeric(2,1)` holds 1.3, 2.7, up to 9.9 (without s it means 0 decimals) |
| `real`, `double precision` | **floating-point** numbers: decimals stored approximately (like a calculator); `double` is more precise |
| `date` | a calendar date, written `'2010-05-20'` (year-month-day) |
| `blob` / `raw` | *binary large object*: big chunks of raw data (images, files) |
| `clob` | *character large object*: very long text |

**Rules** ("constraints") such as `not null` (= this column may never be NULL) come later in the course.

**Type casts:** dividing two integers **chops off** the decimals (`7 / 2` gives `3`). To get 3.5, first turn the values into decimal numbers: `cast(a.number as real) / cast(b.number as real)`. **`cast(x as type)`** = "treat x as this type".

**Sheet 3, ex. 3b, explained:** one `create table` per table of the university schema ([[DB 02 Relational Model and Relational Algebra#1.2 Keys|DB 02 §1.2]]). Names get `varchar(50)`, numbers `int`, the birthday `date`. **Grade** needs decimals (1.3, 2.7), so `int` would be wrong: `decimal(2,1)` (`decimal` is another name for `numeric`) or `real`.

### 7.2 insert
Three ways to add rows:
- `insert into Professor values (123456, 'Schmidt', 012);` → one row, values in **column order**.
- `insert into Professor(ProfID, PName) values (123456, 'Schmidt');` → name only some columns; the others get NULL (or a preset **default** value).
- `insert into attends select MatrNr, LectNr from Student, Lecture where Title = 'Logic';` → insert the **result of a query**: here every student paired with the lecture "Logic" = enrol everyone in Logic.

**Sheet 4, ex. 3:** the file [[DB Test Database]] (a ready-made `.sql` script) creates the six tables and fills them with sample data designed to trigger every sheet task's traps, so you can run your answers and check them.

---

## 8. Sheet 4, ex. 4, decoded
- **a)** `select SName, Semester from Student where MatrNr = 4711`. No `distinct` needed: MatrNr is the key, so at most one row can match.
- **b)** `where Semester between 2 and 4`: semesters 2, 3 and 4 (inclusive). No `distinct`: one table, no join, and the sheet says names are unique.
- **c)** `where PName like '%t%'`: names containing a lowercase t. Because `like` is case-sensitive, "Thomas" (capital T, no other t) wouldn't match. `lower(PName)` turns the name into lowercase first, so both get caught.

---

## ✍️ The practice questions, decoded
1. **Four parts** → [[#1. The four parts of SQL|§1]].
2. **select/from/where ↔ RA, and the big differences** → [[#2. select – from – where|§2]] and the opening box.
3. **NULL drills:** NULL + 3 = NULL ([[#3.1 NULL|§3.1]]) · u and f = f (f wins) · u or t = t (t wins) · not u = u · NULL = NULL → **unknown**, not true: two unknown values can't be confirmed equal.
4. **Which conditions return student 3** (birthday NULL, semester 3): (a) unknown → no · (b) not unknown = unknown → no · (c) `is null` → yes · (d) unknown or true = true → yes.
5. **`distinct` needed?** (a) a join gives one row per exam → yes · (b) `in` checks each student once → no · (c) birthdays can repeat → yes, if you want each date once (§2.1).
6. **Titles and professors of lectures over 4 credits, sorted** → 3 tables (Lecture, gives, Professor), 2 join conditions, one filter, `order by`.
7. **5-letter names starting with S** → `'S____'`: S plus exactly four `_`.
8. **Names in both tables** → `intersect` ([[#5. Set operations|§5]]).
9. **All names in one column** → `union` (no duplicates) / `union all` (with duplicates).
10. **Students with their lecture count, including zero** → left outer join + `count` + `group by` (§4.3).

## ✅ The "Can I…?" list, decoded
select-from-where, joins, aliases → [[#2. select – from – where|§2]], [[#4. Several tables and joins|§4]] · `distinct` → §2.1 · `between`, `like`, quotes → §2.2 · three-valued logic → [[#3. NULL and three-valued logic|§3]] · `join … on`, outer joins → §4.3 · set operations → [[#5. Set operations|§5]] · `order by` → §6 · `create table`, types, `insert` → [[#7. DDL creating tables, types, inserting|§7]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| `--` | comment (ignored by the DBMS) |
| `*` | all columns |
| `<>` | not equal |
| Alias | short nickname for a table in a query (`Student s`) |
| `asc` / `desc` | ascending / descending order |
| `between a and b` | from a to b, both included |
| `blob`, `clob` | big binary data / big text |
| `cast(x as type)` | treat a value as another type |
| `char(n)` / `varchar(n)` | text of exactly / at most n characters |
| Constraint | a rule a column must follow (e.g. `not null`) |
| `count(x)` | number of non-NULL values (DB 05) |
| `create table` / `drop` | make / delete a table |
| DCL, `grant`, `revoke` | permissions; give / take away a right |
| DDL, DML, DRL | define structure / change content / read data |
| Default value | the value a column gets when none is given |
| `distinct` | remove duplicate rows |
| `except`, `intersect`, `union`, `union all` | difference, intersection, union (without / with duplicates) |
| Floating point (`real`, `double precision`) | approximate decimal numbers |
| `group by` | do calculations per group (DB 05) |
| `in (…)` | "is in the list produced by this inner query" |
| `insert into … values` | add a row |
| Join condition | the `where` comparison linking two tables |
| `join … on`, `left outer join` | join written in `from`; outer version keeping partnerless rows |
| `like`, `%`, `_` | pattern match; any number of characters; exactly one character |
| `lower(x)` | text turned into lowercase |
| NULL, `is null` | "no value / unknown"; the right way to test for it |
| `numeric(p, s)` / `decimal` | exact decimal: p digits, s after the point |
| `order by` | sort the result |
| Predicate | a condition in `where` |
| Qualified name | column name with its table in front (`s.MatrNr`) |
| Self-join | a table joined with a copy of itself |
| SEQUEL | SQL's original name |
| Three-valued logic | true / false / unknown |
| Wildcard | placeholder character in a pattern |

---
➡️ Now open [[DB 04 SQL Basics]] and read it from the top. Next companion: [[DB 05 SQL Subqueries, Aggregation and Grouping - Clueless]]
