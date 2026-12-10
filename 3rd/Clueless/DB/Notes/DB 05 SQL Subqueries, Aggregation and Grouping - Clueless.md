---
title: SQL Subqueries, Aggregation and Grouping (explained from zero)
aliases:
  - DB 05 Clueless
course: Databases
code: DB 05
type: clueless
companion-to: "[[DB 05 SQL Subqueries, Aggregation and Grouping]]"
assumes: DB 01–04, original and Clueless versions
up: "[[00 DB Plan]]"
prev: "[[DB 04 SQL Basics - Clueless]]"
next: "[[DB 06 SQL Quantifiers, Recursion, Modification and Views - Clueless]]"
tags:
  - db
  - clueless
---

# DB 05 — SQL Subqueries, Aggregation and Grouping, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[DB 05 SQL Subqueries, Aggregation and Grouping]] · **Assumes you know:** DB 01–04 (the university tables, select-from-where, aliases, `distinct`, NULL and unknown, `in`).
> 1. Read **[[#0. Two small ideas first|§0]]** first: two small ideas (column aliases with `as`, and what a median is).
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[DB 04 SQL Basics - Clueless]] · Next: [[DB 06 SQL Quantifiers, Recursion, Modification and Views - Clueless]]

---

## 0. Two small ideas first

### 0.1 Naming a result column with `as`
- `count(*) as NumParticipants` = "compute `count(*)` and **call that result column** NumParticipants". Without a name, the column would get an ugly automatic title.
- You can then refer to that name later, e.g. `order by NumParticipants`.
- `as` can also name a table-like result (`… ) as t` or just `… ) t`), like a table alias ([[DB 04 SQL Basics#4.2 Qualified names and aliases|DB 04 §4.2]]).

### 0.2 Average, median, maximum
- **Average** (`avg`): add all values, divide by how many there are. Grades 1.0, 2.0, 3.0 → average 2.0.
- **Median**: sort the values and take the **middle** one. With 7 students sorted by age, the median is the 4th: 3 are older, 3 are younger.
- **Maximum / minimum**: the largest / smallest value.

### 0.3 A reminder about grades
In the exercises, grades are German: **1.0 is best**, 4.0 is the last pass, **5.0 = failed**. So "better grade" = **smaller number**, and "passed" = grade below 5.

---

## The two opening boxes, decoded
- **Big picture:** three tools make SQL far more powerful than a single select-from-where:
  1. **Subqueries** ([[#1. Nested queries (subqueries)|§1]]): a query **inside** another query. The inner one produces a value or a small table, which the outer one uses, mostly in its `where`. You test against it with a comparison, `exists`, `in`, `any` or `all`.
  2. **Aggregate functions** ([[#2. Aggregate functions|§2]]): `count`, `sum`, `avg`, `max`, `min` squeeze a whole column into **one number**.
  3. **Grouping** ([[#3. group by and having|§3]]): `group by` splits the rows into groups and computes those numbers **per group**; `having` then keeps or drops **whole groups** (while `where` keeps or drops **single rows**).
- **The evaluation order**, i.e. the order in which the DBMS mentally works through a query: **from → where → group by → having → select → order by**. Take the tables, drop rows, form groups, drop groups, pick the output columns, sort. It explains almost every rule in this note.
- **Exam focus:** correlated vs. uncorrelated ([[#1. Nested queries (subqueries)|§1]]); the `max` mistake ([[#2. Aggregate functions|§2]]); counting with NULLs ([[#2. Aggregate functions|§2]]); the group-by rule and where vs. having ([[#3. group by and having|§3]]); the traps of `all`/`any` with empty results and NULL ([[#1.1 Three kinds of subquery results|§1.1]]); the sheet tasks ([[#4. The worked sheets, decoded|§4]]).

---

## 1. Nested queries (subqueries)
- A **subquery** is a full `select … from … where …` written **inside brackets** inside another query. Most often in `where`, but also in `from` or `select` (§1.3). Subqueries can be nested several levels deep.
- The inner query **produces a result** (a value or a table) that the outer query uses.

### Correlated vs. uncorrelated, with a picture
A teacher wants the names of students who attend lecture 5.
- **Uncorrelated:** she first prints **one list** of all student numbers attending lecture 5. Then she goes through the class register and ticks each student who's on that list. The inner query uses **only its own tables**, so it's computed **once**.
- **Correlated:** she goes through the register and, **for each student**, asks: "is there an attends entry for **this student** and lecture 5?". The inner query mentions a column of the **outer** query (the current student's number), so its answer is **different for every student**, and it's (in principle) re-run **once per outer row**.

**The two SQL versions in the original, decoded:**
- *Uncorrelated (`in`):* `where S.MatrNr in (select A.MatrNr from attends A where A.LectNr = 5)`. The inner query lists the student numbers of lecture 5; the outer one keeps students whose number is **in** that list.
- *Correlated (`exists`):* `where exists (select * from attends A where A.LectNr = 5 and A.MatrNr = S.MatrNr)`. The inner query mentions `S.MatrNr` from outside. For each student it asks "is there at least one such attends row?".
- **`exists R`** is true **exactly when R has at least one row** (whatever is in it; that's why `select *` is fine there).

### 1.1 Three kinds of subquery results

**(1) One single value** → compare with `=`, `<`, `>` …
- `where Grade < (select avg(Grade) from Examination)`: the inner query computes **one number** (the average grade); the outer keeps exams with a smaller (= better) grade.

**(2) A whole column or table** → four operators (each can get a `not` in front):

| Operator | True exactly when… | Everyday version |
|---|---|---|
| `exists R` | R is **not empty** | "is there anyone at all?" |
| `s in R` | the value s **appears** in R | "is s on the list?" |
| `s θ any R` | the comparison holds for **at least one** value in R | "is s bigger than **someone** on the list?" |
| `s θ all R` | the comparison holds for **every** value in R | "is s bigger than **everyone** on the list?" |

($\theta$ stands for any comparison: `=`, `<>`, `<`, `>`, …)

**The two examples, decoded:**
- *Students with a younger professor:* `exists (select * from Professor P where P.Birthday > S.Birthday)`. A **later** birthday means **younger**. For each student: "is there a professor born after this student?". It's correlated (`S.Birthday`).
- *Students in the highest semester:* `Semester >= all (select Semester from Student)` = "my semester is at least as big as **every** student's semester" = I'm in the top semester (ties included).

**Warning 1: `all` is not the "for all" of "students who attend **all** lectures".** `>= all` compares **one value** with **a column of values**. "Attends all lectures" is a relationship between a student and **every row** of another table; that needs the double `not exists` or counting tricks of DB 06.

**Warning 2: the edge cases (exam favourites).**
- **Empty inner result:**
  - `x > all (empty)` is **true**: "bigger than everyone on an empty list" can't be violated (vacuous truth, DB 02 §0.4).
  - `x > any (empty)` is **false**: "bigger than someone on an empty list": there's nobody to be bigger than.
- **NULL in the inner result:**
  - `x >= all (3, NULL)` means "x >= 3 **and** x >= NULL". The second part is unknown ([[DB 04 SQL Basics#3. NULL and three-valued logic|DB 04 §3]]), so the whole thing can be at best **unknown**, never true → the row is **dropped**.
  - `x not in (3, NULL)` means "x <> 3 **and** x <> NULL" → at best unknown → **never true**. So a single NULL in a `not in` list makes it return **nothing**.
- **Two shortcuts:** `= any` means the same as `in` ("equal to someone on the list"); `<> all` means the same as `not in` ("different from everyone on the list").

**(3) A row of several values** → compare a bracketed list with a multi-column subquery:
- `where (SName, Birthday) in (select PName, Birthday from Professor)` = students whose name **and** birthday **together** match some professor's name and birthday.

### 1.2 `in` vs. `exists`
- `in` is convenient but adds **no new power**: every `in` can be rewritten as an `exists`. The recipe: move the comparison into the inner `where` ("…and t1 = t2"), and replace `t1 in (select t2 …)` by `exists (select * …)`. (Watch out that the inner and outer queries don't use the same alias names.)

### 1.3 Subqueries outside `where`
- **In `select`:** a correlated subquery that produces **one value per output row**, shown as an extra column. The original's example lists each professor plus the **sum of credits** of the lectures they give (`teach_load`: their teaching load), computed by a little query that looks up that professor's lectures.
- **In `from`:** a query's result is a table, so it can stand where a table name stands (give it a name after the bracket). Old SQL (SQL-86) didn't allow it; today it's allowed but used rarely. Example in [[DB 06 SQL Quantifiers, Recursion, Modification and Views#2. Self-joins and recursion|DB 06 §2]].

---

## 2. Aggregate functions
**Aggregate** = "gather into one". These functions take a **whole column** and return **one value**:

| Function | Result |
|---|---|
| `count(*)` | number of **rows** |
| `count(A)` | number of rows where A is **not NULL** |
| `count(distinct A)` | number of **different** non-NULL values of A |
| `sum(A)`, `avg(A)` | sum, average of the non-NULL values |
| `max(A)`, `min(A)` | largest, smallest value |

**The birthday example, decoded** (1990-10-12, 1992-07-30, NULL, 1992-07-30):
- `count(*)` = 4 rows.
- `count(Birthday)` = 3: the NULL is skipped.
- `count(distinct Birthday)` = 2: 1990-10-12 and 1992-07-30 (counted once).

**The classic error:** `select SName, max(MatrNr) from Student`.
- `max(MatrNr)` turns the whole MatrNr column into **one** number. But `SName` is a whole **column** of names, and nothing tells the DBMS **which one** name to show next to that single number. Mixing "one value" and "a column of values" in the same `select` doesn't work.
- **The fix:** first find the biggest number with a subquery, then fetch the row(s) that have it:
  `select SName, MatrNr from Student where MatrNr = (select max(MatrNr) from Student)`.

---

## 3. group by and having

### 3.1 group by
**Picture:** you have a pile of exam papers and want the average per lecture. You sort the pile into **stacks, one per lecture**, then compute an average **for each stack**. `group by` builds the stacks; aggregate functions are then computed **per stack**.
- `group by A` = put rows with the **same value of A** into the same group.

**The example, decoded:** attends rows (1,1) (1,2) (2,1) (2,3) (4,1) (4,2) (4,3) as (MatrNr, LectNr). `group by LectNr` makes three stacks:
- lecture 1: students 1, 2, 4 → `count(*)` = **3**;
- lecture 2: students 1, 4 → **2**;
- lecture 3: students 2, 4 → **2**.

**The group-by rule:** after grouping, each group becomes **one output row**. So `select` may only contain:
- the **grouping columns** (the same for every row in the stack, so they're well defined), and
- **aggregates** (one value per stack).
- Anything else is ambiguous: `select Semester, Birthday, count(*) … group by Semester` fails because a semester stack holds many different birthdays. Same problem as the `max` error in [[#2. Aggregate functions|§2]].
- **Tip:** to show each student's name per group, group by the **key and the name** (`group by s.MatrNr, s.SName`). The key makes the groups correct (two students named "Müller" stay separate), and the name is then allowed in `select`.

### 3.2 having
- **`where`** works **before** the stacks are built: it throws out single **rows**.
- **`having`** works **after**: it throws out whole **stacks**, and can therefore use aggregates (`count(*) > 3`). It only makes sense after a `group by`.
- *Professors who give more than three lectures:* group the gives rows per professor, count each stack, keep stacks with more than 3.

**The R(A, B, C) exercise, decoded:**
- `group by A`: stacks by the value of A. A = 5 has three rows with C = 1, 4, 3 → count 3, sum 8. Same for the others.
- `group by B`: stacks by B instead → three stacks of three rows each.
- `where C > 2 group by A`: **first** rows with C ≤ 2 are removed (they never reach any stack). A = 4's only row has C = 2, so stack 4 **never forms**. A = 5 keeps only C = 4 and 3 → sum 7.
- `group by A having count(*) > 1`: stacks are built from all rows, then stacks with only one row (A = 1 and A = 4) are dropped.
- Both: `where C > 2` first, then grouping, then `having sum(C) > 5` keeps stacks 2 (sum 10) and 5 (sum 7); stack 7 (sum 5) and stack 1 (sum 3) fail.

---

## 4. The worked sheets, decoded

**Sheet 5, ex. 2:**
- **a) Students with at least one exam, no duplicates:** with `exists`, each student is checked once → no duplicates. The join version produces one row per exam → needs `distinct` (DB 04 §2.1).
- **b) Students attending "networks":** an uncorrelated `in`: the inner query joins attends and Lecture to list the numbers of students in "networks".
- **c) Lectures with more credits than average:** a single-value subquery computes the average.
- **d) Professors ranked by average grade:** join Professor and Examination, group per professor (key + name), compute `avg(e.Grade)`, name it AvgGrade, sort ascending (best average first).
- **e) Count only passed exams:** passed = grade < 5. This is a condition on **single exams** (rows), so it goes into **`where`**, before averaging. In `having` it would be wrong: having judges whole stacks, not single exams.
- **f) Students in "databases":** a join of attends and Lecture. No `distinct` needed: a student attends a lecture at most once (the pair is attends' key), and only one lecture has that title.
- **g) Students NOT in "databases":** `not in` with f as the inner query. This also includes students who attend **nothing**. Safe from the NULL trap of [[#1.1 Three kinds of subquery results|§1.1]], because MatrNr in attends is never NULL.

**Sheet 6, ex. 1:**
- **a)** a filter (`<> 1`) and a sort (`desc`).
- **b)** one row per student with their lecture count: join, group by key + name, `count(*)`. Students with **no** lectures **vanish** with an inner join; to show them with 0, use a left outer join and `count(a.LectNr)` (DB 04 §4.3).
- **c)** excluding 1st-semester students is a **row** condition → `where`.
- **d)** "at least three lectures" is a condition on the **count of a stack** → `having count(*) >= 3`.
- **e)** two conditions joined with `or`.
- **f) Professors sharing a room with another professor:** a **self-join** (two copies of Professor): same room, **different** professors (`p1.ProfID <> p2.ProfID`, so nobody matches themself). `distinct` because with three professors in one room, each would appear twice.
- **g) The median age:** "the student with as many students born **before** them as **after** them" ([[#0.2 Average, median, maximum|§0.2]]). Two correlated subqueries count, for the current student, how many have an earlier and how many a later birthday; keep the student where the two counts are equal. With 7 students, it's the 4th (3 before, 3 after).

**Sheet 6, ex. 2: the oldest student (smallest birthday):**
- *With `all`:* `Birthday <= all (… where Birthday is not null)`. The `is not null` is essential: one NULL birthday in the list would make `<= all` never true ([[#1.1 Three kinds of subquery results|§1.1]]), and the result would be empty.
- *Without `all`:* `Birthday = (select min(Birthday) from Student)`; `min` ignores NULLs anyway.
- *With `not exists`:* "students for whom **no** other student has an earlier birthday". The catch: for a student whose own birthday is NULL, every comparison "earlier than NULL" is unknown, so "no earlier student exists" comes out **true**, and they're wrongly included. Adding `and s.Birthday is not null` fixes it.

---

## ✍️ The practice questions, decoded
1. **Correlated or not?** The inner query uses `s.MatrNr` from outside → **correlated** ([[#1. Nested queries (subqueries)|§1]]).
2. **Counting grades 1.3, 2.0, NULL, 1.3** → 4 rows, 3 non-NULL, 2 different ([[#2. Aggregate functions|§2]]).
3. **The `max(Semester)` error and fix** → [[#2. Aggregate functions|§2]]: a subquery finds the top semester, the outer query fetches who has it.
4. **where vs. having** → [[#3.2 having|§3.2]].
5. **`5 > all (empty)` = true, `5 > any (empty)` = false, `5 > all (3, NULL)` = unknown** → [[#1.1 Three kinds of subquery results|§1.1]].
6. **Lectures with more participants than lecture 1** → group attends per lecture, and in `having` compare each stack's count with a single-value subquery counting lecture 1.
7. **Professors with at least 2 exams, most first** → join, group (key + name), `having count(*) >= 2`, `order by … desc`.
8. **`in` → `exists`** → the recipe in §1.2.
9. **Average number of lectures among students who attend at least one** → a subquery **in `from`** first builds a little table (one row per student with their count); the outer query averages that column.
10. **Students older than all professors** → `Birthday < all (…)` with `is not null` inside, for the NULL reason in [[#1.1 Three kinds of subquery results|§1.1]].

## ✅ The "Can I…?" list, decoded
Correlated vs. uncorrelated, `in` ↔ `exists` → [[#1. Nested queries (subqueries)|§1]], §1.2 · the three result kinds → [[#1.1 Three kinds of subquery results|§1.1]] · empty/NULL traps → [[#1.1 Three kinds of subquery results|§1.1]] · counting with NULLs → [[#2. Aggregate functions|§2]] · the `max` fix → [[#2. Aggregate functions|§2]] · grouping, where vs. having → [[#3. group by and having|§3]] · the sheets → [[#4. The worked sheets, decoded|§4]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Aggregate function | turns a column into one value (`count`, `sum`, `avg`, `max`, `min`) |
| `all` / `any` | compare with every value / at least one value of a list |
| `as` | name a result column or a sub-result |
| `avg` | average |
| `count(*)` / `count(A)` / `count(distinct A)` | rows / non-NULL values / different non-NULL values |
| Correlated subquery | inner query that uses a column of the outer query; re-run per outer row |
| Evaluation order | from → where → group by → having → select → order by |
| `exists` | true if the inner result has at least one row |
| `group by` | put rows with equal values into groups ("stacks") |
| Group-by rule | in `select` only grouping columns and aggregates |
| `having` | keep or drop whole groups (may use aggregates) |
| `in` / `not in` | value is / isn't in the inner list (`not in` breaks on NULL) |
| Median | the middle value after sorting |
| Subquery | a query inside brackets inside another query |
| Teaching load | sum of credits a professor teaches |
| Tuple subquery | comparing several columns at once: `(a, b) in (…)` |
| Uncorrelated subquery | inner query using only its own tables; computed once |

---
➡️ Now open [[DB 05 SQL Subqueries, Aggregation and Grouping]] and read it from the top. Next companion: [[DB 06 SQL Quantifiers, Recursion, Modification and Views - Clueless]]
