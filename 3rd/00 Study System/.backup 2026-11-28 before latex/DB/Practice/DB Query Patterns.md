---
course: Databases
type: practice
title: Pattern book: every query type in relational algebra, tuple calculus and SQL, plus the traps
tags: [db, practice, patterns]
---

# DB Query Patterns

> [!info] How to use this
> - The exam (120 min, **on paper**) asks you to **write queries in three languages** and to **evaluate / compare** queries. This page is the pattern list from the plan: one row per question type, the same query in **RA, tuple calculus (TC) and SQL**.
> - Drill: cover the RA/TC/SQL columns, read the question, write all three on paper, then check. Run the SQL on [[DB Test Database]].
> - Every new mistake → a line in the **Traps** section and in the Error Log.

Schema: Student(<u>MatrNr</u>, SName, Birthday, Semester) · Lecture(<u>LectNr</u>, Title, Credits) · Professor(<u>ProfID</u>, PName, RoomNr) · attends(<u>MatrNr, LectNr</u>) · gives(ProfID, <u>LectNr</u>) · Examination(ProfID, <u>LectNr, MatrNr</u>, Grade)

---

## 1. The ten patterns

### P1 — Select and project ("name of student 4711")
- **RA:** π_{SName}(σ_{MatrNr=4711}(Student))
- **TC:** { s.SName | s ∈ Student ∧ s.MatrNr = 4711 }
- **SQL:** `select SName from Student where MatrNr = 4711`

### P2 — Join along keys, "at least one" ("students with a 6-credit lecture")
- **RA:** π_{SName}(Student ⋈ attends ⋈ σ_{Credits=6}(Lecture))
- **TC:** { s.SName | s ∈ Student ∧ ∃a ∈ attends (a.MatrNr = s.MatrNr ∧ ∃l ∈ Lecture (l.LectNr = a.LectNr ∧ l.Credits = 6)) }
- **SQL (join):** `select distinct s.SName from Student s, attends a, Lecture l where s.MatrNr = a.MatrNr and a.LectNr = l.LectNr and l.Credits = 6`
- **SQL (subquery, no distinct needed):** `select SName from Student where MatrNr in (select a.MatrNr from attends a, Lecture l where a.LectNr = l.LectNr and l.Credits = 6)`

### P3 — Negation, "no / never" ("students who attend no lecture")
- **RA:** π_{MatrNr}(Student) \ π_{MatrNr}(attends) (then ⋈ Student for names)
- **TC:** { s.SName | s ∈ Student ∧ ¬∃a ∈ attends (a.MatrNr = s.MatrNr) }
- **SQL:** `select SName from Student s where not exists (select * from attends a where a.MatrNr = s.MatrNr)`
  - or `… where MatrNr not in (select MatrNr from attends)` (careful if the subquery can contain NULL!)

### P4 — "Both" across relations ("names of a professor and a student")
- **RA:** ρ_{N←PName}(π_{PName}(Professor)) ∩ ρ_{N←SName}(π_{SName}(Student))
- **TC:** { p.PName | p ∈ Professor ∧ ∃s ∈ Student (s.SName = p.PName) }
- **SQL:** `select PName from Professor intersect select SName from Student`

### P5 — "Either" in one column ("all names of professors and students")
- **RA:** ρ_{N←PName}(π_{PName}(Professor)) ∪ ρ_{N←SName}(π_{SName}(Student))
- **TC:** not in one simple { t | … } form with two relations; use RA/SQL.
- **SQL:** `select PName from Professor union select SName from Student`

### P6 — "For all" ("students attending all lectures")
- **RA:** π_{SName}(Student ⋈ (attends ÷ π_{LectNr}(Lecture)))
- **TC:** { s.SName | s ∈ Student ∧ ∀l ∈ Lecture (∃a ∈ attends (a.LectNr = l.LectNr ∧ a.MatrNr = s.MatrNr)) }
- **SQL (double not exists):**
  ```sql
  select s.SName from Student s
  where not exists (select * from Lecture l
                    where not exists (select * from attends a
                                      where a.LectNr = l.LectNr and a.MatrNr = s.MatrNr))
  ```
- **SQL (counting):** `select MatrNr from attends group by MatrNr having count(*) = (select count(*) from Lecture)`

### P7 — "For all with a property" ("all 4-credit lectures")
- **RA:** attends ÷ π_{LectNr}(σ_{Credits=4}(Lecture))
- **TC:** ∀l ∈ Lecture (**l.Credits = 4 ⇒** ∃a …) → ¬∃l ∈ Lecture (**l.Credits = 4 ∧** ¬∃a …)
- **SQL:** the restriction goes into the **middle** `not exists`: `… where l.Credits = 4 and not exists (…)`

### P8 — Extreme value ("student(s) with the highest MatrNr / smallest birthday")
- **SQL (subquery):** `select SName from Student where Birthday = (select min(Birthday) from Student)`
- **SQL (all):** `… where Birthday <= all (select Birthday from Student where Birthday is not null)`
- **SQL (not exists):** `… s where not exists (select * from Student s2 where s2.Birthday < s.Birthday)` (+ `and s.Birthday is not null`)
- **Never:** `select SName, min(Birthday) from Student`

### P9 — Aggregate per group, filter groups ("professors with avg grade, ≥ 2 exams, sorted")
```sql
select p.PName, avg(e.Grade) as AvgGrade
from   Professor p, Examination e
where  p.ProfID = e.ProfID          -- row filter (e.g. and e.Grade < 5)
group by p.ProfID, p.PName
having count(*) >= 2                -- group filter
order by AvgGrade
```

### P10 — Chains of unknown length (recursion)
```sql
with recursive conn (MatrNr) as (
    select MatrNr from Student where SName = 'Smith'
  union
    select a2.MatrNr from conn c, attends a1, attends a2
    where a1.MatrNr = c.MatrNr and a1.LectNr = a2.LectNr)
select SName from Student where MatrNr in (select MatrNr from conn)
```

### Bonus patterns
- **Same value as another row** (self-join): `from Professor p1, Professor p2 where p1.RoomNr = p2.RoomNr and p1.ProfID <> p2.ProfID` + `distinct`.
- **Median / rank by counting:** `where (select count(*) … < s.x) = (select count(*) … > s.x)`.
- **Compare with an average:** `where Credits > (select avg(Credits) from Lecture)`.
- **Count including zero:** `left outer join` + `count(col)`.

---

## 2. Translation table

| Logic / words | RA | TC | SQL |
|---|---|---|---|
| choose rows | σ | condition in P | `where` |
| choose columns | π (removes duplicates) | { t.A \| … } | `select` (+ `distinct`) |
| combine relations | ⋈, × | ∃x ∈ R (join cond. ∧ …) | `from R, S where …` / `exists` / `in` |
| "at least one" | ⋈ then π | ∃ | `exists`, `in`, join + `distinct` |
| "no", "never" | \ | ¬∃ | `not exists`, `not in`, `except` |
| "and" across relations | ∩ | ∃ with equality | `intersect`, `in` |
| "or" | ∪ | ∨ | `union`, `or` |
| "all" | ÷ | ∀ (→ ¬∃¬) | double `not exists`, counting |
| "how many / average" | — (not in basic RA) | — | `count/avg … group by … having` |

---

## 3. Traps (each one costs points)

1. **RA projection removes duplicates; SQL doesn't.** Decide `distinct` for every SQL answer (the sheets ask for "no duplicates").
2. **Natural join without common attributes = cross product**; with all attributes common = intersection.
3. **Joining n relations needs n − 1 join conditions.** A missing one = a silent cross product.
4. **NULL:** `= NULL` is never true → `is null`. Arithmetic with NULL → NULL. Only **true** rows are returned (unknown is dropped).
5. **`not in` with a NULL** in the subquery → **never true** → empty result. Prefer `not exists`.
6. **`x θ all (∅)` is true, `x θ any (∅)` is false.** `>= all` with a NULL in the list → never true.
7. **Aggregate + plain column** without group by → error. Fix with a subquery.
8. **group by:** select only grouping attributes and aggregates. Group by the **key + name**, not just the name (names could repeat).
9. **where vs. having:** row conditions (Grade < 5) in **where**; aggregate conditions in **having**.
10. **`count(*)` counts rows, `count(A)` non-NULL values**, `count(distinct A)` different values.
11. **Division / not exists with an empty divisor** → everyone qualifies. Counting → nobody.
12. **"For all X with property p"** → p goes **into the middle level** with ∧ (from ⇒).
13. **`between` is inclusive.** `like` is case-sensitive; `_` = exactly one char.
14. **Equivalence questions:** always test **empty relation, one tuple, ties, NULL**, and give a concrete counter-instance.
15. **`max` on an empty table returns one row with NULL**; a `where … = (select max …)` query returns no rows.
16. **Set operations remove duplicates**, `select` doesn't; `union all` keeps them.

---

## 4. Paper drill plan (from the sheets)
| Sheet | Practise |
|---|---|
| 1 | concepts: data independence, declarative query, user roles → [[DB 01 Introduction]] |
| 2–3 | evaluate RA on R, S, T1, T2, S1; first RA queries → [[DB 02 Relational Model and Relational Algebra]] |
| 4 | RA with ∪, ∩, ÷; first tuple calculus; first SQL → [[DB 02 Relational Model and Relational Algebra]], [[DB 03 Relational Tuple Calculus]], [[DB 04 SQL Basics]] |
| 5 | TC with ∀; SQL subqueries, avg ranking, not in → [[DB 03 Relational Tuple Calculus]], [[DB 05 SQL Subqueries, Aggregation and Grouping]] |
| 6 | group by / having, self-join, median, `all` → [[DB 05 SQL Subqueries, Aggregation and Grouping]] |
| 7 | for all, no-exam, recursion, equivalence → [[DB 06 SQL Quantifiers, Recursion, Modification and Views]] |

**Mini-marathon (30 min, paper):** P2, P3, P6 (both SQL versions), P7, P8 (three versions), P9, P10. Then run them.

## 🔗 Links
[[DB 01 Introduction]] · [[DB 02 Relational Model and Relational Algebra]] · [[DB 03 Relational Tuple Calculus]] · [[DB 04 SQL Basics]] · [[DB 05 SQL Subqueries, Aggregation and Grouping]] · [[DB 06 SQL Quantifiers, Recursion, Modification and Views]] · [[DB Test Database]] · [[00 DB Plan]]
