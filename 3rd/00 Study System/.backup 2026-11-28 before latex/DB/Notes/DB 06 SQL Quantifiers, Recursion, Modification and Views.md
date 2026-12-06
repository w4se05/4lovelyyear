---
course: Databases
lecture: 12–14
title: SQL "For All" Queries (double not exists, counting), Self-Joins and Recursion, insert/delete/update, Views, Clause Summary
source: WS2627/Databases/Lect/db2627_sql18.pdf (cumulative SQL 1–8), last part
sheet: 7
tags: [db, note]
---

# DB 06 — SQL Quantifiers, Recursion, Modification and Views

> [!abstract] The big picture
> - **"For all" in SQL:** SQL has `exists` but **no universal quantifier**. Use the tuple-calculus rule **∀ = ¬∃¬** → **double `not exists`**, or **count** and compare with the total.
> - **Recursion:** a chain of unknown length (prerequisites of prerequisites, "lecture-connected" students) needs **`with recursive`**, because n levels of self-joins only reach a fixed depth.
> - **Modification (DML):** `insert`, `delete`, `update`, always in **two steps** (find the tuples, then change them).
> - **Views:** named, **virtual relations** defined by a query. Used for **structure, privacy, data independence** and **generalization**. Only simple views can be modified.

> [!info] Exam focus
> - Translate a "for all" question into **double `not exists`** (via tuple calculus) and into **counting**. Know when the two differ (empty sets).
> - Write a **recursive query** (sheet 7, ex. 1c).
> - **Query equivalence** with `all`, `max`, ties and the **empty relation** (sheet 7, ex. 2).
> - The **two-step rule** of modifications with the prerequisite-delete example.
> - Views: syntax, the four uses, and the **conditions for updatable views**.

---

## 1. "For all" queries

### 1.1 Exists is easy
```sql
-- professors who give at least one lecture
select p.PName from Professor p
where exists (select * from gives g where g.ProfID = p.ProfID)
```

### 1.2 From ∀ to double `not exists`
> [!definition] The recipe
> 1. Write the query in **tuple calculus with ∀** ([[DB 03 Relational Tuple Calculus]]).
> 2. Replace **∀t ∈ R (P(t))** by **¬∃t ∈ R (¬P(t))**. (And **P ⇒ Q** by **¬P ∨ Q**, then De Morgan.)
> 3. Translate: **¬∃ → `not exists`**, **∃ → `exists`**, each with its own subquery.

> [!example] "Who is attending all lectures?"
> Tuple calculus: { s | s ∈ Student ∧ ¬(∃l ∈ Lecture ¬(∃a ∈ attends (a.LectNr = l.LectNr ∧ a.MatrNr = s.MatrNr))) }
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

> [!example] "Who is attending all lectures with 4 credits?"
> After eliminating ∀ and ⇒: { s | s ∈ Student ∧ ¬(∃l ∈ Lecture (l.Credits = 4 ∧ ¬(∃a ∈ attends (…)))) }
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
> | **No lecture** (or no 4-credit lecture) exists | **every** student qualifies (vacuous truth, like ÷ ∅) | only students who appear in the group → students with **no** attends row are **missing**; with zero required lectures, `count(*) = 0` never holds for a group |
> | attends contains **duplicates** or LectNrs of **non-existing** lectures | unaffected | the count is **wrong** (count(distinct …) and a join with Lecture fix it) |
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

> [!example] All (direct and indirect) prerequisites of "Programming 3"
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
> Hierarchy: all views ⊃ views that **theoretically** allow modification ⊃ views that allow modification **in SQL**.
> - `ProfGrades (ProfID, AvgGrade)` with `avg … group by` → **not updatable** (which grades should change?).
> - `insert into LectureProf values ('Algebra', 2, 'Mr. X')` on a 3-table join view → **not possible**: no keys (LectNr, ProfID) are given, and a new professor/gives tuple would have to be invented.

---

## 5. Summary of the SQL query clauses (from the slides)

| Clause | Role | Remember |
|---|---|---|
| **select** | attributes of the result; like **π** | may compute values and aggregates; rename with `as`; **duplicates possible** → `distinct`; never mix aggregated and plain attributes (without group by) |
| **from** | used relations; like **×** | becomes a join with `where`; aliases; a relation may appear **several times** (self-join); `join … on` syntax |
| **where** | conditions on **tuples**; like **σ** | n relations → usually **n − 1 join conditions**; and/or/not; subqueries with `=, in, exists, any, all` |
| **group by** | groups of equal values | `select` may only contain grouping attributes and aggregates |
| **having** | conditions on **groups** | only after `group by`; may use aggregates |
| **order by** | sort the output | `asc` (default) / `desc`, several attributes |
| **set operations** | union / intersect / except | same schema; **remove duplicates** by default |

---

## 6. Worked sheet 7 (my solutions, run on [[DB Test Database]])

> [!example]- Ex. 1a: professors who give all lectures whose title begins with "data"
> Tuple calculus: { p.PName | p ∈ Professor ∧ ∀l ∈ Lecture (l.Title like 'data%' ⇒ ∃g ∈ gives (g.LectNr = l.LectNr ∧ g.ProfID = p.ProfID)) }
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
> n ≥ 1 means the chain may have length 1 → **Smith is connected to Smith**.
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
> | Pair | Counter-instance | Results |
> |---|---|---|
> | Q1 vs. Q2 | T = {(1, 5), (2, 5)} | Q1 = {5, 5}, Q2 = **∅** |
> | Q1 vs. Q3 | T = ∅ | Q1 = **∅**, Q3 = **{NULL}** |
> | Q2 vs. Q3 | T = {(1, 5), (2, 5)} (or T = ∅) | Q2 = ∅, Q3 = {5} |
>
> (For **non-empty** T and **set** semantics, Q1 and Q3 both give {max}. The empty relation and the duplicate rows break it. Method: always test **empty**, **one tuple**, and **ties**.)

---

## ✍️ Practice (answers hidden)

> [!question]- 1. Why can't SQL write "for all" directly, and what are the two workarounds?
> SQL has **no ∀**. Use **∀ = ¬∃¬ → double `not exists`**, or **count and compare** with the total.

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

## ✅ Can I…?
- [ ] turn any "for all" question into tuple calculus → double `not exists`, with the restriction in the right level
- [ ] write the counting version and say when it differs
- [ ] write level-n self-joins and a `with recursive` query (prerequisites, lecture-connected)
- [ ] use insert (3 forms), delete, update; explain the two-step rule
- [ ] create views; name the four uses and the updatability conditions
- [ ] test query equivalence with **empty / one tuple / ties / NULL** and give counter-instances

## 🔗 Sources
Slides: `WS2627/Databases/Lect/db2627_sql18.pdf` · Sheet 7 · Previous: [[DB 05 SQL Subqueries, Aggregation and Grouping]] · Patterns: [[DB Query Patterns]] · Test data: [[DB Test Database]] · Plan: [[00 DB Plan]]
