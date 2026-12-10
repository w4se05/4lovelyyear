---
title: SQL Subqueries (correlated and uncorrelated; exists, in, any, all; tuples; in select and from), Aggregate Functions, group by and having
aliases:
  - DB 05
course: Databases
code: DB 05
type: note
lecture: 9–12
source: WS2627/Databases/Lect/db2627_sql.pdf (complete SQL slides), middle part
sheet: 5 (ex. 2), 6
status:
up: "[[00 DB Plan]]"
prev: "[[DB 04 SQL Basics]]"
next: "[[DB 06 SQL Quantifiers, Recursion, Modification and Views]]"
clueless: "[[DB 05 SQL Subqueries, Aggregation and Grouping - Clueless]]"
tags:
  - db
  - note
---

# DB 05 — SQL Subqueries, Aggregation and Grouping

> [!nav] ↑ [[00 DB Plan|Plan]] · ← [[DB 04 SQL Basics|DB 04]] · → [[DB 06 SQL Quantifiers, Recursion, Modification and Views|DB 06]] · 🐣 [[DB 05 SQL Subqueries, Aggregation and Grouping - Clueless|Clueless version]]

> [!abstract] The big picture
> Three tools make SQL much more powerful than one select-from-where block:
> 1. **Subqueries** (nested queries): an inner query produces a value or a relation that the outer query uses, usually in `where`. Tested with **comparison, `exists`, `in`, `any`, `all`**.
> 2. **Aggregate functions** (`count, sum, avg, max, min`) reduce a column to **one value**.
> 3. **`group by`** splits the rows into groups and aggregates **per group**; **`having`** filters **groups** (while `where` filters **rows**).
>
> Evaluation order to keep in mind: **from → where → group by → having → select → order by**.

> [!info] Exam focus
> - ==Correlated vs. uncorrelated== subqueries; `exists` vs. `in`.
> - The =="select SName, max(MatrNr)" error== and its fix with a subquery.
> - **`count(*)` vs. `count(attr)` vs. `count(distinct attr)`** with NULLs.
> - ==group by rules==: in `select` only grouping attributes and aggregates. ==where vs. having==.
> - **`all` / `any`== semantics, including the ==empty subquery== and ==NULL** traps (sheet 6, ex. 2 and sheet 7, ex. 2).
> - Sheet 5 ex. 2 and sheet 6: ranking with `avg`, "not in", median by counting, same room as another professor.

---

## 1. Nested queries (subqueries)
- A query inside another query, usually in **`where`**, but also in **`from`** or **`select`**. Several levels of nesting are allowed.
- Idea: the inner query **generates a relation** that the outer query uses.

> [!definition] Correlated vs. uncorrelated
> - **Uncorrelated:** the subquery uses **only attributes of its own `from`**. It is computed **once**; then each outer tuple is checked against its result.
> - **Correlated:** the subquery **also references attributes of the outer query**. Its result is **different for each outer tuple**, so it is (conceptually) evaluated **once per outer tuple**.

^def-correlated-vs-uncorrelated

> [!example]- Same question, both styles: "names of students who attend lecture 5"
> ```sql
> -- uncorrelated (in)
> select S.SName
> from   Student S
> where  S.MatrNr in (select A.MatrNr
>                     from   attends A
>                     where  A.LectNr = 5)
>
> -- correlated (exists): S.MatrNr comes from the outer query
> select S.SName
> from   Student S
> where  exists (select *
>                from   attends A
>                where  A.LectNr = 5
>                  and  A.MatrNr = S.MatrNr)
> ```
> **`exists R`** is true **iff R contains at least one tuple**.

### 1.1 Three kinds of subquery results

**(1) A single value** → use a normal comparison operator:
```sql
-- exams with a grade better (smaller) than the average
select * from Examination
where  Grade < (select avg(Grade) from Examination)
```

**(2) A relation** → four operators, each can be negated with `not`:

| Operator | True exactly if… |
|---|---|
| **`exists R`** | R is **not empty** |
| **`s in R`** | the tuple/value s **equals a tuple of R** |
| **`s θ any R`** | the comparison $s \;\theta\; r$ is true for **at least one** $r \in R$ |
| **`s θ all R`** | the comparison $s \;\theta\; r$ is true for **all** $r \in R$ |

```sql
-- students for whom there is a professor born later (= a younger professor)
select * from Student S
where exists (select * from Professor P where P.Birthday > S.Birthday)

-- students in the highest semester
select SName from Student
where  Semester >= all (select Semester from Student)
```

> [!warning] `all` is NOT a universal quantifier for "for all" queries
> `θ all` compares **one value** with **all values of a column**. It cannot express "students who attend all lectures" (that needs double `not exists` or counting: [[DB 06 SQL Quantifiers, Recursion, Modification and Views]]).

> [!warning] Edge cases of `all` / `any` (exam favourites)
> - **Empty subquery:** `x > all (∅)` is **true** (nothing to violate); `x > any (∅)` is **false**.
> - **NULL in the subquery:** `x >= all (…, NULL)` can never be **true** (x >= NULL is unknown) → the row is dropped. `not in (…, NULL)` likewise is never true!
> - `= any` is the same as **`in`**; `<> all` is the same as **`not in`**.

**(3) A tuple** → compare a list of values with a multi-column subquery:
```sql
select SName from Student
where  (SName, Birthday) in (select PName, Birthday from Professor)
```

### 1.2 `in` vs. `exists`
- `in` is handy but **does not add expressive power**: every `in` can be rewritten with `exists` (if name collisions are avoided):
  ```sql
  t1 in (select t2 from R1 X1, …, Rn Xn where <condition>)
  ≡ exists (select * from R1 X1, …, Rn Xn where <condition> and t1 = t2)
  ```

### 1.3 Subqueries outside `where`
- **In `select`** (correlated, one value per result row):
  ```sql
  select ProfID, PName,
         (select sum(Credits)
          from   Lecture l, gives g
          where  g.ProfID = p.ProfID and g.LectNr = l.LectNr) as teach_load
  from   Professor p
  ```
- **In `from`**: the result of a query is a relation, so it can be used like a table. Not allowed up to SQL-86; allowed now, but **rarely used**. Example in [[DB 06 SQL Quantifiers, Recursion, Modification and Views#2. Self-joins and recursion|DB 06 §2]].

---

## 2. Aggregate functions

| Function | Result |
|---|---|
| **`count(*)`** | number of **tuples** |
| **`count(A)`** | number of **non-NULL values** of A |
| **`count(distinct A)`** | number of **different non-NULL** values of A |
| `sum(A)`, `avg(A)` | sum, average of the non-NULL values |
| `max(A)`, `min(A)` | maximum, minimum |

> [!example]- Student with Birthdays 1990-10-12, 1992-07-30, **NULL**, 1992-07-30
> - `count(*)` = **4**
> - `count(Birthday)` = **3** (NULL ignored)
> - `count(distinct Birthday)` = **2**

> [!warning] The classic error: mixing aggregated and plain columns
> ```sql
> select SName, max(MatrNr) from Student     -- does NOT work
> ```
> `max` reduces MatrNr to **one** value, but the DBMS has no rule to reduce **all names** to one.
> **Fix with a subquery:**
> ```sql
> select SName, MatrNr
> from   Student
> where  MatrNr = (select max(MatrNr) from Student)
> ```

---

## 3. group by and having

### 3.1 group by
**`group by A`** forms groups of tuples with the **same value(s)** of A, and the aggregates are computed **per group**.
```sql
-- each lecture with its number of participants
select LectNr, count(*) as NumParticipants
from   attends
group by LectNr
```
attends (1,1) (1,2) (2,1) (2,3) (4,1) (4,2) (4,3) → LectNr 1: **3**, 2: **2**, 3: **2**.

> [!definition] The group-by rule
> In `select`, only **grouping attributes** and **aggregated values** may appear.
> ```sql
> select Semester, Birthday, count(*) from Student group by Semester   -- WRONG: Birthday is neither
> ```
> Tip: if you want the name of each student per group, group by the **key and the name**: `group by s.MatrNr, s.SName`.

^def-the-group-by-rule

### 3.2 having
- **`where` is evaluated before grouping** → it selects **rows**.
- **`having`** decides which **groups** go into the result → it may use **aggregates**. It can only appear after a `group by`.
```sql
-- professors who give more than three lectures
select ProfID, count(*) as NumLect
from   gives
group by ProfID
having count(*) > 3
```

> [!example]- Work through it: the slides' relation R(A, B, C)
> R = (7,1,5) (1,3,3) (2,3,4) (5,2,1) (4,1,2) (5,2,4) (2,3,6) (5,2,3) (7,1,1)
>
> | Query | Result |
> |---|---|
> | `select A, count(*), sum(C) from R group by A` | (1,1,3) (2,2,10) (4,1,2) (5,3,8) (7,2,6) |
> | `select B, count(*), sum(C) from R group by B` | (1,3,8) (2,3,8) (3,3,13) |
> | `select A, sum(C) from R where C > 2 group by A` | (1,3) (2,10) (5,7) (7,5) — **rows with $C \leq 2$ removed first**, group 4 disappears |
> | `select A, sum(C) from R group by A having count(*) > 1` | (2,10) (5,8) (7,6) — **groups** with one row removed |
> | `select A, sum(C) from R where C > 2 group by A having sum(C) > 5` | (2,10) (5,7) |
>
> Checked with a script.

---

## 4. Worked sheets (my solutions, run on [[DB Test Database]])

> [!example]- Sheet 5, ex. 2
> **a) Students with at least one exam** (no duplicates):
> ```sql
> select SName from Student s
> where exists (select * from Examination e where e.MatrNr = s.MatrNr)
> ```
> (Join version needs `distinct`: `select distinct s.SName from Student s, Examination e where s.MatrNr = e.MatrNr`.)
>
> **b) Students attending "networks":**
> ```sql
> select s.SName from Student s
> where s.MatrNr in (select a.MatrNr from attends a, Lecture l
>                    where a.LectNr = l.LectNr and l.Title = 'networks')
> ```
>
> **c) Lectures with more credits than average:**
> ```sql
> select Title from Lecture
> where Credits > (select avg(Credits) from Lecture)
> ```
>
> **d) Professor ranking by average grade, ascending:**
> ```sql
> select p.PName, avg(e.Grade) as AvgGrade
> from   Professor p, Examination e
> where  p.ProfID = e.ProfID
> group by p.ProfID, p.PName
> order by AvgGrade asc
> ```
>
> **e) Only passed exams (grade < 5):** add `and e.Grade < 5` to the **where** (filter **rows before** averaging, not `having`).
>
> **f) MatrNr of students attending "databases":**
> ```sql
> select a.MatrNr from attends a, Lecture l
> where a.LectNr = l.LectNr and l.Title = 'databases'
> ```
> No `distinct`: (MatrNr, LectNr) is the key of attends and there is one lecture with this title.
>
> **g) Students who do NOT attend "databases"** (use f as subquery):
> ```sql
> select SName from Student
> where MatrNr not in (select a.MatrNr from attends a, Lecture l
>                      where a.LectNr = l.LectNr and l.Title = 'databases')
> ```
> Includes students who attend nothing. (Safe here because MatrNr in attends is never NULL.)

> [!example]- Sheet 6, ex. 1
> **a) Names and semesters except 1st semester, highest semester first:**
> ```sql
> select SName, Semester from Student where Semester <> 1 order by Semester desc
> ```
>
> **b) Each student with the number of attended lectures:**
> ```sql
> select s.SName, count(*) as NumLect
> from   Student s, attends a
> where  s.MatrNr = a.MatrNr
> group by s.MatrNr, s.SName
> ```
> Students with 0 lectures don't appear (inner join). To show them with 0: `left outer join` + `count(a.LectNr)`.
>
> **c) Without 1st-semester students:** add `and s.Semester <> 1` to **where**.
>
> **d) Only students with at least three lectures:** add `having count(*) >= 3`.
>
> **e) Born before 1970 or semester > 20:**
> ```sql
> select SName from Student where Birthday < '1970-01-01' or Semester > 20
> ```
>
> **f) Professors who share their room with another professor:**
> ```sql
> select distinct p1.PName
> from   Professor p1, Professor p2
> where  p1.RoomNr = p2.RoomNr and p1.ProfID <> p2.ProfID
> ```
> `distinct` needed: with three professors in one room each appears twice. `p1.ProfID <> p2.ProfID` stops a professor from matching **themselves**.
>
> **g) Median age** (odd number of students, no shared birthdays): the student with as many students born before as after:
> ```sql
> select s.SName from Student s
> where (select count(*) from Student s2 where s2.Birthday < s.Birthday)
>     = (select count(*) from Student s3 where s3.Birthday > s.Birthday)
> ```
> Two **correlated** count-subqueries. Test data: 7 students → the 4th oldest (3 before, 3 after).

> [!example]- Sheet 6, ex. 2: students with the smallest birthday, with and without `all`
> **With `all`:**
> ```sql
> select SName from Student
> where Birthday <= all (select Birthday from Student where Birthday is not null)
> ```
> Without the `is not null`, a single NULL birthday makes `<= all` **never true** → empty result.
>
> **Without `all`:**
> ```sql
> select SName from Student
> where Birthday = (select min(Birthday) from Student)
> ```
> (`min` ignores NULLs.) Or with `not exists`:
> ```sql
> select s.SName from Student s
> where not exists (select * from Student s2 where s2.Birthday < s.Birthday)
> ```
> Careful: this version **also returns students whose Birthday is NULL** (for them `s2.Birthday < NULL` is never true, so no row "exists"). Add `and s.Birthday is not null` to be exact.

---

## ✍️ Practice (answers hidden)

> [!question]- 1. Correlated vs. uncorrelated: define, and say which one this is: `where exists (select * from attends a where a.MatrNr = s.MatrNr)`.
> Uncorrelated = only own attributes, computed once; correlated = uses outer attributes, evaluated per outer tuple. The example is **correlated** (s.MatrNr).

> [!question]- 2. count(*), count(Grade), count(distinct Grade) on grades 1.3, 2.0, NULL, 1.3?
> **4, 3, 2.**

> [!question]- 3. Why does `select SName, max(Semester) from Student` fail, and how do you fix it?
> Mixing aggregated and non-aggregated columns. Fix: `select SName, Semester from Student where Semester = (select max(Semester) from Student)`.

> [!question]- 4. where vs. having: which filters what, and when is each evaluated?
> **where filters rows before grouping**; **having filters groups after grouping** and may use aggregates.

> [!question]- 5. What do `5 > all (empty)`, `5 > any (empty)`, `5 > all (3, NULL)` return?
> **true, false, unknown** (→ row not returned).

> [!question]- 6. Lectures with more participants than lecture 1 (use a single-value subquery).
> ```sql
> select LectNr from attends group by LectNr
> having count(*) > (select count(*) from attends where LectNr = 1)
> ```

> [!question]- 7. For each professor: name and number of exams graded, only professors with $\geq 2$ exams, most exams first.
> ```sql
> select p.PName, count(*) as NumExams
> from Professor p, Examination e
> where p.ProfID = e.ProfID
> group by p.ProfID, p.PName
> having count(*) >= 2
> order by NumExams desc
> ```

> [!question]- 8. Rewrite with exists: `select SName from Student where MatrNr in (select MatrNr from Examination where Grade = 1.0)`.
> `select s.SName from Student s where exists (select * from Examination e where e.Grade = 1.0 and e.MatrNr = s.MatrNr)`

> [!question]- 9. Average number of lectures per student who attends at least one (subquery in from).
> `select avg(n) from (select MatrNr, count(*) as n from attends group by MatrNr) t`

> [!question]- 10. Students older than all professors.
> `select SName from Student where Birthday < all (select Birthday from Professor where Birthday is not null)`

## ✅ Can I…?
- [ ] tell correlated from uncorrelated subqueries and translate `in` ↔ `exists`
- [ ] use single-value, relation (`exists, in, any, all`) and tuple subqueries
- [ ] state the **empty set** and **NULL** behaviour of `all`, `any`, `not in`
- [ ] use `count(*)`, `count(A)`, `count(distinct A)` correctly with NULLs
- [ ] fix the "aggregate + plain column" error with a subquery
- [ ] write `group by` + `having` correctly and choose **where vs. having**
- [ ] solve sheet 5 ex. 2 and sheet 6 on paper, including the median and the self-join

## 🔗 Sources
Slides: [db2627_sql.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Lect/db2627_sql.pdf) · Sheets 5, 6 · Previous: [[DB 04 SQL Basics]] · Next: [[DB 06 SQL Quantifiers, Recursion, Modification and Views]] · Patterns: [[DB Query Patterns]] · Test data: [[DB Test Database]] · Plan: [[00 DB Plan]]
