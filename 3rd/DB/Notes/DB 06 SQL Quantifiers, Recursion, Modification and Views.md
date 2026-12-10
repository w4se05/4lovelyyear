---
title: SQL "For All" Queries (double not exists, counting), Self-Joins and Recursion, insert/delete/update, Views, Clause Summary
aliases:
  - DB 06
course: Databases
code: DB 06
type: note
lecture: 12–14
source: WS2627/Databases/Lect/db2627_sql.pdf (complete SQL slides), last part
sheet: 7, 8
status:
up: "[[00 DB Plan]]"
prev: "[[DB 05 SQL Subqueries, Aggregation and Grouping]]"
next: "[[DB 07 ER Model and Conceptual Design]]"
clueless: "[[DB 06 SQL Quantifiers, Recursion, Modification and Views - Clueless]]"
tags:
  - db
  - note
---

# DB 06 — SQL Quantifiers, Recursion, Modification and Views

> [!nav] ↑ [[00 DB Plan|Plan]] · ← [[DB 05 SQL Subqueries, Aggregation and Grouping|DB 05]] · → [[DB 07 ER Model and Conceptual Design|DB 07]] · 🐣 [[DB 06 SQL Quantifiers, Recursion, Modification and Views - Clueless|Clueless version]]

> [!abstract] The big picture
> - **"For all" in SQL:** SQL has `exists` but **no universal quantifier**. Use the tuple-calculus rule **$\forall = \lnot\exists\lnot$** → **double `not exists`**, or **count** and compare with the total.
> - **Recursion:** a chain of unknown length (prerequisites of prerequisites, "lecture-connected" students) needs **`with recursive`**, because n levels of self-joins only reach a fixed depth.
> - **Modification (DML):** `insert`, `delete`, `update`, always in **two steps** (find the tuples, then change them).
> - **Views:** named, **virtual relations** defined by a query. Used for **structure, privacy, data independence** and **generalization**. Only simple views can be modified.

> [!info] Exam focus
> - Translate a "for all" question into **double `not exists`== (via tuple calculus) and into ==counting**. Know when the two differ (empty sets).
> - Write a ==recursive query== (sheet 7, ex. 1c).
> - ==Query equivalence== with `all`, `max`, ties and the ==empty relation== (sheet 7, ex. 2).
> - The ==two-step rule== of modifications with the prerequisite-delete example.
> - Views: syntax, the four uses, and the ==conditions for updatable views==.

---

## 1. "For all" queries

### 1.1 Exists is easy
```sql
-- professors who give at least one lecture
select p.PName from Professor p
where exists (select * from gives g where g.ProfID = p.ProfID)
```

### 1.2 From $\forall$ to double `not exists`
> [!definition] The recipe
> 1. Write the query in **tuple calculus with $\forall$** ([[DB 03 Relational Tuple Calculus]]).
> 2. Replace **$\forall t \in R (P(t))$** by **$\lnot \exists t \in R (\lnot P(t))$**. (And **$P \Rightarrow Q$** by **$\lnot P \lor Q$**, then De Morgan.)
> 3. Translate: **$\lnot\exists$ → `not exists`**, **$\exists$ → `exists`**, each with its own subquery.

^def-the-recipe

> [!example]- "Who is attending all lectures?"
> Tuple calculus:
> $$\{ s \mid s \in \text{Student} \land \lnot (\exists l \in \text{Lecture} \lnot (\exists a \in \text{attends} (a.\text{LectNr} = l.\text{LectNr} \land a.\text{MatrNr} = s.\text{MatrNr}))) \}$$
> ```sql
> select s.*
> from   Student s
> where  not exists                         -- there is no lecture ...
>        (select l.*
>         from   Lecture l
>         where  not exists                 -- ... that the student does not attend
>                (select a.*
>                 from   attends a
>                 where  a.LectNr = l.LectNr
>                   and  a.MatrNr = s.MatrNr))
> ```

> [!example]- "Who is attending all lectures with 4 credits?"
> After eliminating $\forall$ and $\Rightarrow$:
> $$\{ s \mid s \in \text{Student} \land \lnot (\exists l \in \text{Lecture} (l.\text{Credits} = 4 \land \lnot (\exists a \in \text{attends} (\dots)))) \}$$
> ```sql
> select s.*
> from   Student s
> where  not exists
>        (select l.*
>         from   Lecture l
>         where  l.Credits = 4                  -- the restriction goes into the MIDDLE level
>           and  not exists
>                (select a.*
>                 from   attends a
>                 where  a.LectNr = l.LectNr and a.MatrNr = s.MatrNr))
> ```

### 1.3 "For all" by counting
**Idea:** count how many required tuples a candidate has, and compare with the **total number** of required tuples.
```sql
-- MatrNr of students who attend all lectures
select a.MatrNr
from   attends a
group by a.MatrNr
having count(*) = (select count(*) from Lecture)
```
With a restriction (4 credits): **first restrict, then count only the remaining tuples**. The slides do it with a **subquery in `from`**:
```sql
select aFour.MatrNr, aFour.SName
from   (select s.MatrNr, s.SName, l.LectNr
        from   attends a, Lecture l, Student s
        where  a.MatrNr = s.MatrNr and a.LectNr = l.LectNr
          and  l.Credits = 4) aFour
group by aFour.MatrNr, aFour.SName
having count(*) = (select count(*) from Lecture where Credits = 4)
```

> [!warning] When do the two methods give different results?
> | Situation | double `not exists` | counting |
> |---|---|---|
> | **No lecture** (or no 4-credit lecture) exists | **every** student qualifies (vacuous truth, like $\div\,\emptyset$) | only students who appear in the group → students with **no** attends row are **missing**; with zero required lectures, `count(*) = 0` never holds for a group |
> | attends contains **duplicates** or LectNrs of **non-existing** lectures | unaffected | the count is **wrong** (count(distinct …) and a join with Lecture fix it) |
>
> Normally (keys, referential integrity, non-empty Lecture) they agree.

---

## 2. Self-joins and recursion

Schema: Lecture(LectNr, Title, Credits), prerequisite(predecessor, successor).

**Direct prerequisites of "Programming 3":**
```sql
select predecessor
from   prerequisite, Lecture
where  successor = LectNr and Title = 'Programming 3'
```

**Prerequisites of the prerequisites (level 2)**, with a subquery:
```sql
select predecessor from prerequisite
where successor in (select predecessor from prerequisite, Lecture
                    where successor = LectNr and Title = 'Programming 3')
```
… or as a **self-join** (prerequisite joined with itself):
```sql
select v1.predecessor
from   prerequisite v1, prerequisite v2, Lecture v
where  v1.successor = v2.predecessor
  and  v2.successor = v.LectNr
  and  v.Title = 'Programming 3'
```
For level n you need **n − 1 self-joins**, and you must know n in advance. To get **all levels** (the **transitive closure**) use **recursion**:

> [!definition] Recursive query
> ```sql
> with recursive <temporary relation> as (
>     <starting query>                          -- the anchor
>   union
>     <query that generates new tuples from the current temporary relation>
> )
> select * from <temporary relation>
> ```
> The DBMS repeats the second part until **no new tuples** appear. Use **`union`** (not `union all`) so duplicates are removed and cycles terminate.

^def-recursive-query

> [!example]- All (direct and indirect) prerequisites of "Programming 3"
> ```sql
> with recursive tmp (predecessor) as (
>     select predecessor
>     from   prerequisite p join Lecture l on p.successor = l.LectNr
>     where  l.Title = 'Programming 3'
>   union
>     select p.predecessor
>     from   prerequisite p, tmp t
>     where  t.predecessor = p.successor
> )
> select * from tmp
> ```
> Test (my data): P1 → P2 → P3, Logic → Algorithms → P3. Round 1: {P2, Algorithms}. Round 2 adds {P1, Logic}. Round 3 adds nothing → stop. Result **P2, Algorithms, P1, Logic**.

---

## 3. Modifying data (DML)

| Command | Syntax |
|---|---|
| **insert** one tuple | `insert into R values (…)` or `insert into R(A1, A2) values (…)` (missing → NULL or default) |
| **insert** a query result | `insert into attends select MatrNr, LectNr from Student, Lecture where Title = 'Logic'` |
| **delete** | `delete from R where <condition>` — **without `where`, all tuples are deleted!** |
| **update** | `update R set <assignments> where <condition>`, e.g. `update Professor set RoomNr = 121 where RoomNr = 123456` |

> [!definition] Two steps for every modification
> 1. **Determine** the tuples to be modified.
> 2. **Apply** the modification to exactly those tuples.
>
> This makes the result **independent of the order** in which tuples are processed.

^def-two-steps-for-every-modification

> [!example]- Why two steps matter: `delete from prerequisite where predecessor in (select successor from prerequisite)`
> prerequisite: (5001,5041) (5001,5043) (5001,5049) (5041,5216) (5043,5052) (5041,5052) (5052,5229)
> - Successors: {5041, 5043, 5049, 5216, 5052, 5229}. Rows whose predecessor is in it: (5041,5216), (5043,5052), (5041,5052), (5052,5229) → **all four deleted**. Remaining: the three 5001 rows.
> - **Wrong way** (delete immediately, top to bottom): after deleting (5043,5052) and (5041,5052), **5052 is no longer a successor**, so (5052,5229) **survives**. The result would depend on the order → wrong.

---

## 4. Views

> [!definition] View
> A **virtual relation**: it shows a specific part of the DB, tailored for an application. Only its **definition** is stored; its content is computed from the base relations.
> ```sql
> create view <name> [(<attribute names>)] as <query>
> ```
> Views can be used **like normal relations** in queries.

^def-view

**Four uses:**

| Use | Example |
|---|---|
| **Data privacy** | `create view ExamView as select MatrNr, LectNr, ProfID from Examination` → some users may see **which** exams took place but **not the grades** |
| **Simplify access / structure queries** | `create view StudProf (SName, Semester, Title, PName) as select …` (5-way join) → `select distinct Semester from StudProf where PName = 'Meier'` |
| **Data independence** | users see views; the base relations can change underneath (**logical** data independence) |
| **Model generalization** | sub- or supertypes as views (below) |

**Disadvantage:** modifications through views are often **not possible**.

> [!example]- Structuring a complex query with views
> "Names of professors who give a lecture with above-average credits **and** have more than three assistants" (Assistant(EmpNr, Name, Area, Boss)):
> ```sql
> create view AboveAverageCredit as
>   select LectNr, ProfID from Lecture, gives
>   where Lecture.LectNr = gives.LectNr
>     and Credits > (select avg(Credits) from Lecture);
>
> create view ManyAssistants as
>   select Boss from Assistant group by Boss having count(*) > 3;
>
> select PName from Professor
> where ProfID in (select ProfID from AboveAverageCredit)
>   and ProfID in (select Boss from ManyAssistants);
> ```
> Each view answers one sub-question; the final query combines them like normal relations.

> [!example]- Generalization with views
> **Variant 1: supertype as table, subtypes as views.** Tables Employee(EmpNr, Name), ProfData(EmpNr, RoomNr), AssiData(EmpNr, Area, Boss).
> ```sql
> create view Professor (ProfID, PName, RoomNr) as
>   select e.EmpNr, Name, RoomNr from Employee e, ProfData p where e.EmpNr = p.EmpNr;
> create view Assistant as
>   select e.EmpNr, Name, Area, Boss from Employee e, AssiData a where e.EmpNr = a.EmpNr;
> ```
> **Variant 2: subtypes as tables, supertype as view.** Tables Professor, Assistant, OtherEmp.
> ```sql
> create view Employee as
>   (select ProfID as EmpNr, PName as Name from Professor)
>   union (select EmpNr, Name from Assistant)
>   union (select EmpNr, Name from OtherEmp);
> ```

> [!definition] Which views can be modified?
> SQL allows modifications through a view **only if**:
> - **one** relation is used in the definition;
> - the **key** of that relation is part of the view;
> - **no aggregates, no grouping, no duplicate elimination** (`distinct`).
>
> Hierarchy: all views $\supset$ views that **theoretically** allow modification $\supset$ views that allow modification **in SQL**.
> - `ProfGrades (ProfID, AvgGrade)` with `avg … group by` → **not updatable** (which grades should change?).
> - `insert into LectureProf values ('Algebra', 2, 'Mr. X')` on a 3-table join view → **not possible**: no keys (LectNr, ProfID) are given, and a new professor/gives tuple would have to be invented.

^def-which-views-can-be-modified

---

## 5. Summary of the SQL query clauses (from the slides)

| Clause | Role | Remember |
|---|---|---|
| **select** | attributes of the result; like **$\pi$** | may compute values and aggregates; rename with `as`; **duplicates possible** → `distinct`; never mix aggregated and plain attributes (without group by) |
| **from** | used relations; like **$\times$** | becomes a join with `where`; aliases; a relation may appear **several times** (self-join); `join … on` syntax |
| **where** | conditions on **tuples**; like **$\sigma$** | $n$ relations → usually **$n - 1$ join conditions**; and/or/not; subqueries with `=, in, exists, any, all` |
| **group by** | groups of equal values | `select` may only contain grouping attributes and aggregates |
| **having** | conditions on **groups** | only after `group by`; may use aggregates |
| **order by** | sort the output | `asc` (default) / `desc`, several attributes |
| **set operations** | union / intersect / except | same schema; **remove duplicates** by default |

### 5.1 Steps to formulate a DRL query (slide checklist)
Go through these questions **in this order** every time you write a query on paper:

| # | Question | Clause |
|---|---|---|
| 1 | Which attributes do I need in the **result**? | `select` |
| 2 | Which relations do I need for the result **and** for the conditions? | `from` |
| 3 | Can I get **duplicates**, and do I want them removed? | `distinct` |
| 4 | Which conditions must the **tuples** fulfil? | `where` |
| 5 | Do I need values **calculated from several tuples**? | aggregate functions |
| 6 | Must tuples with the same value(s) be treated as a **group**? | `group by` |
| 7 | With group by: does a condition refer to **single tuples** or to **whole groups**? | `where` vs. `having` |
| 8 | Is a **subquery** advisable? Correlated or uncorrelated? | subquery |
| 9 | Is there a **universal quantifier** ("all")? → turn it into an existential one (double `not exists`) or use **counting** | [[#1. "For all" queries\|§1]] |
| 10 | Must the result be **sorted**? | `order by` |

---

## 6. Worked sheet 7 (my solutions, run on [[DB Test Database]])

> [!example]- Ex. 1a: professors who give all lectures whose title begins with "data"
> Tuple calculus:
> $$\{ p.\text{PName} \mid p \in \text{Professor} \land \forall l \in \text{Lecture} (l.\text{Title} \text{ like 'data}\%\text{'} \Rightarrow \exists g \in \text{gives} (g.\text{LectNr} = l.\text{LectNr} \land g.\text{ProfID} = p.\text{ProfID})) \}$$
> ```sql
> select p.PName
> from   Professor p
> where  not exists
>        (select * from Lecture l
>         where  l.Title like 'data%'
>           and  not exists
>                (select * from gives g
>                 where g.LectNr = l.LectNr and g.ProfID = p.ProfID))
> ```
> Counting version:
> ```sql
> select p.PName
> from   Professor p, gives g, Lecture l
> where  p.ProfID = g.ProfID and g.LectNr = l.LectNr and l.Title like 'data%'
> group by p.ProfID, p.PName
> having count(*) = (select count(*) from Lecture where Title like 'data%')
> ```
> Test data: "databases" and "data mining" are both given by Klingemann → **Klingemann**. If no lecture starts with "data", the `not exists` version returns **all** professors.

> [!example]- Ex. 1b: students who passed no exam with a grade better than 3.0
> "Better than 3.0" = **Grade < 3.0** (such a grade is automatically a pass).
> ```sql
> select s.SName
> from   Student s
> where  not exists (select * from Examination e
>                    where e.MatrNr = s.MatrNr and e.Grade < 3.0)
> ```
> Includes students **without any exam** and students who **only failed** (5.0). No `distinct` needed (one row per student).

> [!example]- Ex. 1c: students lecture-connected to "Smith" (recursion)
> $n \geq 1$ means the chain may have length 1 → **Smith is connected to Smith**.
> ```sql
> with recursive conn (MatrNr) as (
>     select MatrNr from Student where SName = 'Smith'
>   union
>     select a2.MatrNr
>     from   conn c, attends a1, attends a2
>     where  a1.MatrNr = c.MatrNr          -- a student already in the chain ...
>       and  a1.LectNr = a2.LectNr         -- ... shares a lecture with a2's student
> )
> select SName from Student where MatrNr in (select MatrNr from conn)
> ```
> Test data: Smith → (databases, networks) → Becker, Meier → … → everyone except **Petersen** (attends nothing). `union` guarantees termination.

> [!example]- Ex. 2: are Q1, Q2, Q3 equivalent? (T(A, B), A key, no NULLs)
> - **Q1** `select B from T where B >= all (select B from T)` → the maximum B, **once per row that has it** (ties → several rows).
> - **Q2** `select B from T as T1 where B > all (select B from T as T2 where T2.A <> T1.A)` → B of a row that is **strictly greater than all other rows** → nothing if the maximum is **tied**; with **one row**, the subquery is empty → `> all ∅` is true → returns it.
> - **Q3** `select max(B) from T` → **always exactly one row**; for an **empty T** it is **NULL**.
>
> **No pair is equivalent:**
>
> | Pair | Counter-instance | Results |
> |---|---|---|
> | Q1 vs. Q2 | $T = \{(1, 5), (2, 5)\}$ | $Q_1 = \{5, 5\}$, $Q_2 = \boldsymbol{\emptyset}$ |
> | Q1 vs. Q3 | $T = \emptyset$ | $Q_1 = \boldsymbol{\emptyset}$, $Q_3 = \boldsymbol{\{}\textbf{NULL}\boldsymbol{\}}$ |
> | Q2 vs. Q3 | $T = \{(1, 5), (2, 5)\}$ (or $T = \emptyset$) | $Q_2 = \emptyset$, $Q_3 = \{5\}$ |
>
> (For **non-empty** T and **set** semantics, Q1 and Q3 both give {max}. The empty relation and the duplicate rows break it. Method: always test **empty**, **one tuple**, and **ties**.)

---

## 7. Worked sheet 8 (my solutions, run on [[DB Test Database]])

Same schema as sheet 7. "No duplicates" is required, so for every query ask: **can this produce duplicates?**

> [!example]- Ex. 1a: each student's name and the number of students that are older
> "Older" = born **earlier** = smaller `Birthday`.
> ```sql
> select s.SName,
>        (select count(*) from Student s2
>         where  s2.Birthday < s.Birthday) as NumOlder
> from   Student s
> ```
> Same with an outer join:
> ```sql
> select   s1.SName, count(s2.MatrNr) as NumOlder
> from     Student s1 left outer join Student s2
>          on s2.Birthday < s1.Birthday
> group by s1.MatrNr, s1.SName
> ```
> - **No `distinct` needed:** one row per student (names are unique).
> - **Trap:** an inner join (`from Student s1, Student s2 where s2.Birthday < s1.Birthday group by …`) **loses the oldest student**, who has no older partner. With the outer join, write **`count(s2.MatrNr)`**, not `count(*)`: `count(*)` would count the NULL-padded row as 1.
> - Equal birthdays are **not** older (strict `<`). A student with a NULL birthday gets 0 and is never counted (comparison with NULL is unknown).
>
> Test data: Schulze 0, Becker 1, Meier 2, Smith 3, Jones 4, Petersen 5, Graf 6.

> [!example]- Ex. 1b: the student with the best average grade
> **Best = lowest number** (1.0 is best). Aggregates can't be nested (`min(avg(…))` is illegal), so compare with **all** averages:
> ```sql
> select   s.SName
> from     Student s, Examination e
> where    s.MatrNr = e.MatrNr
> group by s.MatrNr, s.SName
> having   avg(e.Grade) <= all (select   avg(Grade)
>                               from     Examination
>                               group by MatrNr)
> ```
> - Students **without exams** have no average and are not candidates (my reading; the task gives no rule for them).
> - Ties → several names, which is correct ("the student" assumes one winner).
> - Failed exams (5.0) count in the average, as the task says "average grade" without restriction.
>
> Test data averages: Becker 1.65, Smith 2.5, Meier 2.65, Schulze 2.7, Graf 5.0 → **Becker**.

> [!example]- Ex. 1c: for each semester the student with the best average grade in that semester
> Same idea, but the subquery is **correlated on the semester**:
> ```sql
> select   s.Semester, s.SName
> from     Student s, Examination e
> where    s.MatrNr = e.MatrNr
> group by s.MatrNr, s.SName, s.Semester
> having   avg(e.Grade) <= all
>          (select   avg(e2.Grade)
>           from     Student s2, Examination e2
>           where    s2.MatrNr = e2.MatrNr
>             and    s2.Semester = s.Semester      -- same semester as the outer group
>           group by s2.MatrNr)
> order by s.Semester
> ```
> - `s.Semester` may be used inside `having`'s subquery because it is a **grouping attribute** of the outer query.
> - Test data has only one student with exams per semester, so every one of them wins (Graf 1, Smith 3, Meier 4, Becker 5, Schulze 7). Add a second student in semester 3 with a better average to see the filter work.

> [!example]- Ex. 2: modifications
> a) Every student one semester up:
> ```sql
> update Student set Semester = Semester + 1
> ```
> No `where` → **all** tuples. The right side uses the **old** value of each tuple (two-step rule, [[#3. Modifying data (DML)|§3]]).
>
> b) Delete all `gives` tuples of Prof. Müller:
> ```sql
> delete from gives
> where  ProfID in (select ProfID from Professor where PName = 'Müller')
> ```
> `gives` holds only the **ProfID**, so the name has to be looked up with a subquery. (Test data has no Müller → 0 rows deleted; try it with 'Meier'.)

> [!example]- Ex. 3: view "name + total number of attended lectures". Updatable?
> ```sql
> create view StudLectures (SName, NumLectures) as
>   select   s.SName, count(a.LectNr)
>   from     Student s left outer join attends a on s.MatrNr = a.MatrNr
>   group by s.MatrNr, s.SName
> ```
> - Outer join + `count(a.LectNr)` so students attending **nothing** appear with **0** (Petersen).
> - **Not updatable**, neither in SQL nor in theory: it uses **two relations**, **grouping** and an **aggregate**, and the key MatrNr is not in the view. `update StudLectures set NumLectures = 3 where SName = 'Graf'` has no meaning: which lectures should be added?
>
> Test data: Petersen 0, Jones 1, Graf 1, Schulze 2, Smith 2, Meier 3, Becker 6.

> [!example]- Ex. 4: generalization Vehicle / Bus / Truck with tables and views
> This is variant 1 of [[#4. Views|§4]] (**supertype as table, subtype data as tables, subtypes as views**). The **key of the supertype (VID)** is the key of every subtype table and a **foreign key** to Vehicle.
> ```sql
> create table Vehicle (
>   VID         integer primary key,
>   EnginePower integer);
>
> create table BusData (
>   VID   integer primary key references Vehicle(VID),
>   Seats integer);
>
> create table TruckData (
>   VID           integer primary key references Vehicle(VID),
>   CargoCapacity integer);
>
> create view Bus (VID, EnginePower, Seats) as
>   select v.VID, v.EnginePower, b.Seats
>   from   Vehicle v, BusData b
>   where  v.VID = b.VID;
>
> create view Truck (VID, EnginePower, CargoCapacity) as
>   select v.VID, v.EnginePower, t.CargoCapacity
>   from   Vehicle v, TruckData t
>   where  v.VID = t.VID;
> ```
> - Common attributes (EnginePower) are stored **once**, in Vehicle. A vehicle that is neither bus nor truck simply has no BusData/TruckData row.
> - The views `Bus` and `Truck` are joins of two tables → **not updatable in SQL**; insert a new bus with two inserts (Vehicle first, then BusData).
> - Checked: Vehicle (1, 300), (2, 450), (3, 90), BusData (1, 50), TruckData (2, 18000) → `Bus` = (1, 300, 50), `Truck` = (2, 450, 18000).
> - This is the ER **is_a** construct of [[DB 07 ER Model and Conceptual Design#7.2 Generalization (is_a)|DB 07 §7.2]] turned into tables.

---

## ✍️ Practice (answers hidden)

> [!question]- 1. Why can't SQL write "for all" directly, and what are the two workarounds?
> SQL has **no $\forall$**. Use **$\forall = \lnot\exists\lnot$ → double `not exists`**, or **count and compare** with the total.

> [!question]- 2. Write "students who attend all lectures given by Prof. Hahm" with double not exists.
> ```sql
> select s.SName from Student s
> where not exists (select * from gives g, Professor p
>                   where g.ProfID = p.ProfID and p.PName = 'Hahm'
>                     and not exists (select * from attends a
>                                     where a.LectNr = g.LectNr and a.MatrNr = s.MatrNr))
> ```

> [!question]- 3. When do the counting and the not-exists solution differ?
> When the set of required tuples is **empty** (not exists: everyone; counting: nobody / only grouped rows), or when there are **duplicates / dangling references** in the counted table.

> [!question]- 4. Why is recursion needed for "all prerequisites", and why use union instead of union all?
> Self-joins reach only a **fixed depth**; recursion computes the **transitive closure**. `union` removes duplicates so cycles **terminate**.

> [!question]- 5. What are the two steps of a modification, and what goes wrong without them?
> **Determine** the tuples, then **apply**. Without it the result depends on processing **order** (prerequisite delete keeps (5052, 5229)).

> [!question]- 6. What happens with `delete from Professor`?
> **All** professors are deleted.

> [!question]- 7. Give the four uses of views and the conditions for an updatable view.
> Privacy, structuring/simplifying queries, data independence, generalization. Updatable: **one relation, key included, no aggregate/grouping/distinct**.

> [!question]- 8. Raise all 4-credit lectures to 5 credits; insert a student 8 'Kim' with unknown birthday in semester 1.
> `update Lecture set Credits = 5 where Credits = 4` · `insert into Student(MatrNr, SName, Semester) values (8, 'Kim', 1)` (Birthday → NULL).

> [!question]- 9. Create a view with each professor's name and number of lectures given. Can you insert into it?
> `create view ProfLoad (PName, NumLect) as select p.PName, count(*) from Professor p, gives g where p.ProfID = g.ProfID group by p.ProfID, p.PName` — **not updatable** (grouping, aggregate, two relations).

> [!question]- 10. Are `select max(B) from T` and `select B from T where B >= all (select B from T)` equivalent?
> **No**: empty T (NULL row vs. empty) and ties (one row vs. several).

> [!question]- 11. For each student: name and number of students who are older. Why is a plain join + group by wrong here?
> `select s.SName, (select count(*) from Student s2 where s2.Birthday < s.Birthday) from Student s` — a plain inner join drops the **oldest** student (0 older students → no join partner). Use a correlated subquery or a **left outer join** with `count(s2.MatrNr)`.

> [!question]- 12. "Best average grade per semester": why `<= all` and not `= min(avg(...))`?
> Aggregates **can't be nested** in SQL (`min(avg(Grade))` is not allowed). Compare each group's `avg` with **all** averages of the same semester (`<= all`, correlated on Semester), or nest a subquery in `from`. Best = **smallest** number (German grades).

> [!question]- 13. Is a view "name + number of attended lectures" updatable? Why not?
> **No**: two relations, **grouping** and an **aggregate**. What would `update … set NumLect = 5` even mean? Which attends tuples should appear?

## ✅ Can I…?
- [ ] turn any "for all" question into tuple calculus → double `not exists`, with the restriction in the right level
- [ ] write the counting version and say when it differs
- [ ] write level-n self-joins and a `with recursive` query (prerequisites, lecture-connected)
- [ ] use insert (3 forms), delete, update; explain the two-step rule
- [ ] create views; name the four uses and the updatability conditions
- [ ] test query equivalence with **empty / one tuple / ties / NULL** and give counter-instances
- [ ] write "best per group" queries with `<= all` and keep the oldest/zero-count rows with a correlated count or outer join (sheet 8)
- [ ] store a generalization with one supertype table, subtype data tables and **views** (sheet 8 ex. 4)

## 🔗 Sources
Slides: [db2627_sql.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Lect/db2627_sql.pdf) (complete SQL slides; replaces sql18) · Sheets 7, 8 · Previous: [[DB 05 SQL Subqueries, Aggregation and Grouping]] · Next: [[DB 07 ER Model and Conceptual Design]] · Patterns: [[DB Query Patterns]] · Test data: [[DB Test Database]] · Plan: [[00 DB Plan]]
