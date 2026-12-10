---
title: SQL Quantifiers, Recursion, Modification and Views (explained from zero)
aliases:
  - DB 06 Clueless
course: Databases
code: DB 06
type: clueless
companion-to: "[[DB 06 SQL Quantifiers, Recursion, Modification and Views]]"
assumes: DB 01–05, original and Clueless versions
up: "[[00 DB Plan]]"
prev: "[[DB 05 SQL Subqueries, Aggregation and Grouping - Clueless]]"
next: "[[DB 07 ER Model and Conceptual Design - Clueless]]"
tags:
  - db
  - clueless
---

# DB 06 — SQL "For All", Recursion, Modification and Views, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[DB 06 SQL Quantifiers, Recursion, Modification and Views]] · **Assumes you know:** DB 01–05 (the university tables, tuple calculus with $\forall = \lnot\exists\lnot$, `exists`, `all`, grouping, `having`, NULL).
> 1. Read **[[#0. New ideas for this lecture|§0]]** first: a few new words (chains, keys pointing to other tables, "equivalent" queries).
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[DB 05 SQL Subqueries, Aggregation and Grouping - Clueless]] · Next: [[DB 07 ER Model and Conceptual Design - Clueless]]

---

## 0. New ideas for this lecture

### 0.1 Chains and the "transitive closure"
- A **prerequisite** is a course you must pass before another one ("Programming 1 before Programming 2"). The table **prerequisite(predecessor, successor)** stores such pairs: "predecessor must come before successor".
- Prerequisites form **chains**: P1 before P2, P2 before P3. So P1 is an **indirect** prerequisite of P3.
- The **transitive closure** = **all** the direct **and** indirect connections, however long the chain. (Like "all your ancestors": parents, grandparents, great-grandparents… not just your parents.)

### 0.2 Foreign keys
- A **foreign key** is a column whose values must match the **key of another table** (the "referential integrity" of [[DB 01 Introduction#6. Data integrity|DB 01 §6]]). In attends, MatrNr is a foreign key to Student: every MatrNr in attends must belong to an existing student.
- In SQL it's written `references OtherTable(Column)`; a table's own key is declared with `primary key`.

### 0.3 Equivalent queries and counter-examples
- Two queries are **equivalent** if they give the **same result on every possible table content**, not just on today's data.
- To prove two queries are **not** equivalent, one example is enough: a small table (a **counter-instance**) on which they give different results. Good candidates are almost always: an **empty** table, a table with **one row**, **ties** (two rows with the same value), and **NULL**.

### 0.4 Supertypes and subtypes
- Some things are **special kinds** of other things: a professor **is an** employee; a bus **is a** vehicle. The general thing (Employee, Vehicle) is the **supertype**, the special kinds (Professor, Bus) are **subtypes**. Describing this is called **generalization** (DB 07 calls it **is_a**).

---

## The two opening boxes, decoded
- **"For all" in SQL** ([[#1. "For all" queries|§1]]): SQL has `exists` but **no "for all"**. So you use the tuple-calculus rule from DB 03, $\forall = \lnot\exists\lnot$ ("everyone did X" = "nobody didn't do X"), which becomes a **double `not exists`**. Or you **count**: "attends as many lectures as there are lectures in total".
- **Recursion** ([[#2. Self-joins and recursion|§2]]): for a chain of **unknown length** (prerequisites of prerequisites of…), a fixed number of self-joins isn't enough; you need **`with recursive`**.
- **Modification** ([[#3. Modifying data (DML)|§3]]): `insert`, `delete`, `update`, which always work in **two steps**: first find all rows to change, then change them.
- **Views** ([[#4. Views|§4]]): **saved queries** with a name, which then behave like **virtual tables**. Used for structure, privacy, data independence and generalization. Only simple views can be changed through.
- **Exam focus:** "for all" both ways and when they differ; a recursive query; checking whether queries are equivalent; the two-step rule; views and when they're updatable.

---

## 1. "For all" queries

### 1.1 `exists` is the easy direction
"Professors who give **at least one** lecture" = "professors for whom **there is** a gives row" → one `exists` (DB 05).

### 1.2 From $\forall$ to double `not exists`
**The recipe:**
1. Write the question in tuple calculus with $\forall$ (DB 03).
2. Turn $\forall$ into $\lnot\exists\lnot$ (and, if there's a restriction, $P \Rightarrow Q$ into $\lnot P \lor Q$ and apply De Morgan, exactly as in [[DB 03 Relational Tuple Calculus#2. Transformation rules|DB 03 §2]]).
3. Translate word by word: $\lnot\exists$ → `not exists (subquery)`, $\exists$ → `exists (subquery)`.

**"Who attends all lectures?", decoded.** The sentence becomes: "students for whom **there is no** lecture **that they don't** attend". The SQL has three levels, like Russian dolls:
- **Outer:** go through the students `s`.
- **Middle:** `not exists (select … from Lecture l …)` = "there is no lecture l such that…"
- **Inner:** `not exists (select … from attends a where a.LectNr = l.LectNr and a.MatrNr = s.MatrNr)` = "…there's no attends row linking this student to this lecture".
- Together: "no lecture exists that this student lacks" = the student attends all.

**"Who attends all lectures with 4 credits?"** Same shape, but the restriction `l.Credits = 4` goes into the **middle** level, next to the lecture it describes: "there is no **4-credit** lecture that the student doesn't attend". (Why the middle: that's where [[DB 03 Relational Tuple Calculus#2. Transformation rules|DB 03 §2]]'s rewrite moved the condition.)

### 1.3 "For all" by counting
- **Idea:** a student attends **all** lectures if the **number** of lectures they attend equals the **total number** of lectures.
- `group by a.MatrNr having count(*) = (select count(*) from Lecture)`: one stack per student in attends; keep stacks whose size equals the number of lectures.
- **With a restriction** (only 4-credit lectures): **first** cut both sides down to 4-credit lectures, **then** count. The slides build the cut-down list with a **subquery in `from`** (named `aFour`: each student paired with each 4-credit lecture they attend), group it per student, and compare each count with the number of 4-credit lectures.

**When the two methods disagree** (the warning table, explained):
- **There's no (4-credit) lecture at all:**
  - double `not exists`: "there's no required lecture that the student lacks" is **true for everyone** (vacuous truth, like dividing by the empty set in DB 02 §3.8);
  - counting: only students who **appear in attends** are grouped at all, and a group always has at least one row, so `count(*) = 0` can never match → **nobody** (or not everyone) qualifies.
- **Messy data:** if attends contains the same pair twice, or lecture numbers that don't exist in Lecture, the counts are **off**. `count(distinct …)` plus a join with Lecture fixes that. `not exists` isn't affected.
- With clean data (keys, foreign keys, at least one lecture) both give the same answer.

---

## 2. Self-joins and recursion
Tables: Lecture(LectNr, Title, Credits) and prerequisite(predecessor, successor) ([[#0.1 Chains and the "transitive closure"|§0.1]]).

**Level 1, direct prerequisites of "Programming 3":** join prerequisite with Lecture to find P3's number, then list its predecessors.

**Level 2, prerequisites of those prerequisites:**
- with a subquery: "predecessors of anything that is a predecessor of P3";
- or as a **self-join**: prerequisite joined with **itself** (two copies, `v1` and `v2`): `v1.successor = v2.predecessor` links two chain links end-to-start, and `v2.successor` must be P3.

**The problem:** level $n$ needs $n - 1$ self-joins, and you must **know $n$ in advance**. "**All** prerequisites at any depth" (the transitive closure, [[#0.1 Chains and the "transitive closure"|§0.1]]) can't be written that way.

**The solution: a recursive query.**
```sql
with recursive <temporary relation> as (
    <starting query>
  union
    <query that generates new tuples from the current temporary relation>
)
select * from <temporary relation>
```
- `with recursive tmp as (…)` creates a **temporary table** named tmp that only exists during this query.
- The **starting query** (the **anchor**) fills it with the first rows: the direct prerequisites.
- The **second part** takes what's in tmp **so far** and finds **one more link** of the chain: the prerequisites of those.
- The DBMS **repeats** the second part, adding the new rows each round, until a round **adds nothing new**. Then the final `select` shows tmp.
- **`union`, not `union all`:** `union` throws away rows already present. If prerequisites ever formed a **cycle** (A before B before A), `union all` would keep re-adding the same rows forever; `union` stops when nothing *new* appears.

**The worked example, round by round.** Chains: P1 → P2 → P3 and Logic → Algorithms → P3 (arrow = "is a prerequisite of").
- Round 1 (anchor): direct prerequisites of P3 = {P2, Algorithms}.
- Round 2: prerequisites of P2 and of Algorithms = {P1, Logic} → added.
- Round 3: prerequisites of P1 and Logic = none → nothing new → stop.
- Result: P2, Algorithms, P1, Logic.

---

## 3. Modifying data (DML)

| Command | Plain meaning |
|---|---|
| `insert into R values (…)` | add one row (values in column order); with `R(A1, A2)` only some columns, the rest become NULL or a default |
| `insert into attends select …` | add **all rows produced by a query** ([[DB 04 SQL Basics#7.2 insert\|DB 04 §7.2]]) |
| `delete from R where <condition>` | delete the rows meeting the condition. **Without `where`, every row is deleted!** |
| `update R set <assignments> where <condition>` | change values in the matching rows. `update Professor set RoomNr = 121 where RoomNr = 123456` = move everyone in room 123456 to room 121 |

**The two-step rule:** every modification works like this:
1. **Find** all rows that must change (using the data **as it was before** the command).
2. **Change** exactly those rows.
- That makes the result **independent of the order** in which the rows happen to be processed.

**The prerequisite delete, decoded:** `delete from prerequisite where predecessor in (select successor from prerequisite)` = "delete every pair whose predecessor is itself the successor of something" (i.e. remove all links that aren't at the start of a chain).
- **Correct (two steps):** first collect all successors: {5041, 5043, 5049, 5216, 5052, 5229}. Then mark every row whose predecessor is in that set: (5041, 5216), (5043, 5052), (5041, 5052), (5052, 5229). Then delete those four. The three rows starting with 5001 remain.
- **Wrong (delete while scanning, top to bottom):** by the time you reach (5052, 5229), you've already deleted the two rows that had 5052 as successor. So 5052 no longer "is a successor", and (5052, 5229) **survives**. The result would depend on the row order, which is why SQL forbids working that way.

---

## 4. Views
- A **view** = a **saved query with a name**. It behaves like a table ("**virtual relation**"), but only its **definition** is stored; its content is computed fresh from the real tables (the **base relations**) whenever you use it.
- `create view <name> [(<column names>)] as <query>`: square brackets = optional (DB 04 [[#0.2 Foreign keys|§0.2]]): you may name the view's columns yourself.

**The four uses:**

| Use | Plain explanation |
|---|---|
| **Data privacy** | `ExamView` shows MatrNr, LectNr and ProfID of Examination **but not the Grade**. Give some users access only to the view: they see **which** exams happened, not the **grades** |
| **Simplifying / structuring queries** | `StudProf` hides a long 5-table join (student, attends, lecture, gives, professor). Users then just write `select distinct Semester from StudProf where PName = 'Meier'` |
| **Data independence** | users work with views; the real tables underneath can be reorganised and the views adjusted, so users notice nothing ([[DB 01 Introduction#3. Data independence and the three-level architecture\|DB 01 §3]]: **logical** data independence) |
| **Generalization** | supertypes and subtypes ([[#0.4 Supertypes and subtypes\|§0.4]]) as views, see below |

**Drawback:** you often **can't change data through a view** (see the end of [[#4. Views|§4]]).

**Structuring a complex query with views, decoded:** "professors who give a lecture with above-average credits **and** have more than three assistants".
- View 1 `AboveAverageCredit`: pairs (lecture, professor) for lectures with more credits than average.
- View 2 `ManyAssistants`: bosses with more than 3 assistants (group the Assistant table by Boss, keep groups of size > 3).
- Final query: professors whose ID is **in** view 1 **and** **in** view 2. Each view answers one sub-question; the final query just combines them, which is easier to write and check.

**Generalization with views, decoded** (Professor and Assistant are both kinds of Employee):
- **Variant 1: the supertype is a real table, subtypes are views.** Employee(EmpNr, Name) holds what all employees share; ProfData and AssiData hold the extra columns of each kind. The views Professor and Assistant **join** Employee with the extra data to look like complete tables.
- **Variant 2: the subtypes are real tables, the supertype is a view.** Professor, Assistant and OtherEmp are separate tables; the view Employee glues their common columns together with `union` (renaming ProfID to EmpNr etc. with `as` so the columns match).

**Which views can be changed through?** SQL allows `insert`/`update`/`delete` on a view **only if**:
- it uses **one** table;
- it includes that table's **key**;
- it uses **no aggregates, no grouping, no `distinct`**.
- **Why:** a change to the view must translate into **one clear change** to the real table. Examples:
  - `ProfGrades(ProfID, AvgGrade)` shows an **average**. "Set this average to 2.0" — which of the underlying grades should change, and how? There's no clear answer → not updatable.
  - Inserting ('Algebra', 2, 'Mr. X') into a view joining three tables: the keys (LectNr, ProfID) are missing, and a new professor and a new gives row would have to be **invented** → not possible.
- **The hierarchy** ($\supset$ = "contains more than"): all views ⊃ views that could **in theory** be updated ⊃ views SQL **actually lets** you update. SQL is stricter than strictly necessary.

---

## 5. The SQL clause summary, decoded
The table repeats DB 04–05 in one place: `select` ≈ $\pi$ (columns; may compute values; watch duplicates; don't mix aggregates and plain columns) · `from` ≈ $\times$ (tables; aliases; self-joins; `join … on`) · `where` ≈ $\sigma$ (row conditions; $n - 1$ join conditions; subqueries) · `group by` (stacks; only grouping columns and aggregates in select) · `having` (stack conditions) · `order by` (sorting) · set operations (same schema; remove duplicates by default).

### 5.1 The 10-question checklist, decoded
It's a routine for writing any query on paper. In plain words:
1. What should the answer **show**? → `select`.
2. Which tables hold that data **and** the data the conditions need? → `from`.
3. Could the same row come out twice, and should it? → `distinct`.
4. What must each **row** satisfy? → `where`.
5. Do I need numbers computed **from many rows** (counts, averages)? → aggregates.
6. Must rows with equal values be **treated together**? → `group by`.
7. Is each condition about **one row** (`where`) or a **whole group** (`having`)?
8. Would a **subquery** help? Does it depend on the outer row (correlated)?
9. Does the question say "**all**"? → double `not exists` or counting ([[#1. "For all" queries|§1]]).
10. Must the answer be **sorted**? → `order by`.

---

## 6. Sheet 7, decoded

**Ex. 1a: professors who give **all** lectures whose title begins with "data".**
- `like 'data%'` = title starting with "data" (DB 04 §2.2).
- *Double not exists:* "there is no 'data…' lecture that this professor doesn't give". The restriction `l.Title like 'data%'` sits in the **middle** level (§1.2).
- *Counting:* join Professor–gives–Lecture keeping only 'data…' lectures, group per professor, and compare the count with the total number of 'data…' lectures.
- In the test data, Klingemann gives both "databases" and "data mining" → Klingemann. If **no** lecture started with "data", the `not exists` version would return **every** professor (vacuous truth, [[#1.3 "For all" by counting|§1.3]]).

**Ex. 1b: students who passed **no** exam with a grade better than 3.0.**
- "Better than 3.0" = a **smaller** number: Grade < 3.0 (and such a grade is automatically a pass).
- "No exam such that…" → `not exists (exam of this student with Grade < 3.0)`.
- This includes students with **no exams at all** and students who only **failed**. One row per student → no `distinct`.

**Ex. 1c: students "lecture-connected" to Smith (recursion).**
- Two students are connected if they **share a lecture**; and connections chain: if Smith shares a lecture with Becker, and Becker shares one with Meier, then Meier is connected to Smith too.
- The task's "$n \geq 1$" means a chain may have length 1, so **Smith counts as connected to himself** (he's the anchor).
- *Anchor:* Smith's number. *Recursive step:* take a student already in the set (`conn c`); find an attends row of theirs (`a1`); find **another** attends row with the **same lecture** (`a2`); add a2's student.
- In the test data everyone ends up connected **except Petersen**, who attends nothing. `union` makes sure it stops.

**Ex. 2: are Q1, Q2, Q3 equivalent?** (T(A, B): A is the key; no NULLs.)
- **Q1** `B >= all (all B values)`: the maximum B, listed **once for every row that has it** (two rows with the max → it appears twice).
- **Q2** `B > all (B of all **other** rows)`: a B **strictly bigger than every other row's B**. With a **tie** at the top, nobody is strictly bigger → **empty**. With a **single row**, "the other rows" is an empty list, and `> all (empty)` is **true** ([[DB 05 SQL Subqueries, Aggregation and Grouping#1.1 Three kinds of subquery results|DB 05 §1.1]]) → that row is returned.
- **Q3** `select max(B)`: always **exactly one** row: the maximum, or **NULL** if T is empty.
- **No two are equivalent** ([[#0.3 Equivalent queries and counter-examples|§0.3]]): a tie {(1,5), (2,5)} gives Q1 = {5, 5}, Q2 = empty, Q3 = {5}; an empty T gives Q1 = empty but Q3 = {NULL}.
- **Method to remember:** always try **empty**, **one row**, **ties**.

---

## 7. Sheet 8, decoded

**Ex. 1a: each student with the number of **older** students.**
- Older = born **earlier** = smaller Birthday.
- *With a correlated subquery in `select`* (DB 05 [[#1.3 "For all" by counting|§1.3]]): for each student, count the students with an earlier birthday.
- *With a left outer join:* pair each student `s1` with every older student `s2`, group per `s1`, count.
- **The traps:**
  - An **inner** join loses the **oldest** student: nobody is older, so they have no partner and vanish. The outer join keeps them, with NULLs in the `s2` columns.
  - Count **`count(s2.MatrNr)`**, not `count(*)`: `count(*)` would count that NULL-filled row as 1, but `count(s2.MatrNr)` skips the NULL and gives the correct 0 ([[DB 05 SQL Subqueries, Aggregation and Grouping#2. Aggregate functions|DB 05 §2]]).
  - Equal birthdays aren't "older" (strict `<`). A NULL birthday is compared as unknown, so it's never counted and gets 0 itself.

**Ex. 1b: the student with the best average grade.**
- Best = **lowest** number (1.0 is top).
- You **can't nest aggregates** in SQL: `min(avg(Grade))` is not allowed.
- Instead: compute each student's average (group per student) and keep the group whose average is **`<= all`** the averages (a subquery that lists every student's average).
- Students with no exams have no average, so they're not candidates. A tie returns several names, which is right.

**Ex. 1c: the best student per semester.**
- The same, but the inner list of averages only contains students of the **same semester** as the outer group (`s2.Semester = s.Semester`): a **correlated** subquery inside `having`.
- Allowed because `s.Semester` is a **grouping column** of the outer query, so it has one well-defined value per group.

**Ex. 2: modifications.**
- **a)** `update Student set Semester = Semester + 1`: no `where`, so **every** student moves up one semester. The right side uses each row's **old** value (two-step rule).
- **b)** delete Prof. Müller's gives rows: gives only stores the **ProfID**, not the name, so a subquery looks up Müller's ID first.

**Ex. 3: a view "name + number of attended lectures". Updatable?**
- Built with a left outer join and `count(a.LectNr)`, so students attending nothing show 0.
- **Not updatable**: two tables, grouping, an aggregate, and the key MatrNr isn't in it. "Set Graf's number to 3" has no meaning: which lectures should appear?

**Ex. 4: Vehicle / Bus / Truck.**
- Variant 1 of [[#4. Views|§4]]: a **Vehicle** table with what every vehicle has (VID, EnginePower); **BusData** (Seats) and **TruckData** (CargoCapacity) with the extras.
- In BusData and TruckData, `VID integer primary key references Vehicle(VID)`: VID is that table's **key** and also a **foreign key** ([[#0.2 Foreign keys|§0.2]]) pointing to Vehicle. So every bus is also a vehicle.
- The views **Bus** and **Truck** join Vehicle with the extra data and look like complete tables. Being joins of two tables, they **can't be updated** in SQL: to add a bus, insert into Vehicle first, then into BusData.
- This is DB 07's **is_a** turned into tables.

---

## ✍️ The practice questions, decoded
1. **No "for all" in SQL → two workarounds** → [[#1. "For all" queries|§1]].
2. **"All lectures given by Prof. Hahm"** → double `not exists`; the restriction (lectures of Hahm, found via gives and Professor) goes in the **middle** level; the inner level checks attends.
3. **When counting and not exists differ** → [[#1.3 "For all" by counting|§1.3]] (empty requirement set, messy data).
4. **Why recursion, why `union`** → [[#2. Self-joins and recursion|§2]].
5. **The two-step rule** → [[#3. Modifying data (DML)|§3]].
6. **`delete from Professor`** → no `where` → **all** professors deleted.
7. **Four uses of views, updatability** → [[#4. Views|§4]].
8. **`update` 4 → 5 credits; insert Kim with unknown birthday** → `update … set … where`; insert naming only MatrNr, SName, Semester, so Birthday becomes NULL.
9. **View with each professor's lecture count, insertable?** → no: grouping, aggregate, two tables.
10. **`max(B)` vs. `>= all`** → [[#6. Sheet 7, decoded|§6]], ex. 2: empty table and ties break it.
11. **Number of older students** → [[#7. Sheet 8, decoded|§7]], ex. 1a.
12. **Why `<= all` and not `min(avg(…))`** → aggregates can't be nested ([[#7. Sheet 8, decoded|§7]], ex. 1b).
13. **Updatable "name + count" view?** → [[#7. Sheet 8, decoded|§7]], ex. 3.

## ✅ The "Can I…?" list, decoded
"For all" both ways → [[#1. "For all" queries|§1]] · recursion → [[#2. Self-joins and recursion|§2]] · insert/delete/update and the two-step rule → [[#3. Modifying data (DML)|§3]] · views → [[#4. Views|§4]] · query equivalence → [[#6. Sheet 7, decoded|§6]] ex. 2 · best-per-group and keeping zero rows → [[#7. Sheet 8, decoded|§7]] ex. 1 · generalization as tables and views → [[#7. Sheet 8, decoded|§7]] ex. 4.

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Anchor | the starting query of a recursion |
| Base relation | a real stored table (as opposed to a view) |
| Counter-instance | example data on which two queries differ |
| Cycle | a chain that comes back to its start |
| Double `not exists` | SQL's way of writing "for all" |
| Equivalent queries | same result on every possible data |
| Foreign key, `references` | column that must match another table's key |
| Generalization, supertype, subtype | "a professor is an employee": general and special kinds |
| is_a | DB 07's name for the supertype–subtype link |
| Prerequisite | a course required before another |
| `primary key` | declares a table's key in SQL |
| Recursive query, `with recursive` | query that repeats until no new rows appear |
| Self-join | a table joined with a copy of itself |
| Temporary relation | a table existing only during one query |
| Termination | the recursion stopping |
| Transitive closure | all direct and indirect connections |
| Two-step rule | find all rows first, then change them |
| `update … set` | change values in rows |
| Updatable view | a view you can change data through (one table, key included, no grouping/aggregates/distinct) |
| View, `create view` | a saved, named query used like a table |
| Virtual relation | a table that isn't stored but computed when used |

---
➡️ Now open [[DB 06 SQL Quantifiers, Recursion, Modification and Views]] and read it from the top. Next companion: [[DB 07 ER Model and Conceptual Design - Clueless]]
