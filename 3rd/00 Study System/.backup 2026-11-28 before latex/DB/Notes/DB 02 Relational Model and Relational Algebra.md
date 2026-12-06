---
course: Databases
lecture: 2–5
title: Relational Model (schema, instance, keys, DDL) and Relational Algebra (projection, selection, product, joins, outer joins, set operations, division)
source: WS2627/Databases/Lect/db2627_rel.pdf (cumulative version)
sheet: 2, 3 (ex. 1–2), 4 (ex. 1)
tags: [db, note]
---

# DB 02 — Relational Model and Relational Algebra

> [!abstract] The big picture
> The **relational model** (E. F. Codd, 1970s, Turing Award) stores everything as **relations** = tables. A relation is a **set** of tuples, so there is **no order and no duplicates**.
> **Relational algebra (RA)** is an **imperative** query language: a small set of **operators** that each take relations and return a relation (**closed**), so they can be nested. Internally, DBMSs use it for **query plans**.
> The operators: **π projection, σ selection, × cross product, ⋈ joins (theta, equi, natural, outer), ρ rename, ∪ ∩ \ set operations, ÷ division** (for "**all**" queries).

> [!info] Exam focus
> - **Evaluate RA expressions by hand** on small relations (sheets 2 and 3). Traps: **projection removes duplicates**; a natural join **without common attributes is a cross product**; **outer join** pads with NULL.
> - **Write RA queries** for the university schema (sheets 2–4): choose the right joins, project at the end.
> - **Division**: definition, formula, intuition ("for all"), and the dependency on the divisor's contents (**empty divisor → everything qualifies**).

---

## 1. The relational model

### 1.1 Terms
> [!definition] Relation, schema, instance
> A relational DB is a **set of relations**. A relation R has two parts:
> - **Schema:** the **structure**: the relation's name plus the **names and data types of its columns**. Notation **sch(R)** or 𝓡.
> - **Instance:** the **current content**: a table with rows and columns.
>   - each **row** = a **tuple**;
>   - each **column** = an **attribute**.
>
> Each attribute has a **domain** = its type, the set of allowed values: dom(MatrNr) = integer.
> **Cardinality** = number of tuples in the relation.

**Example:**

| MatrNr | Name | Birthday |
|---|---|---|
| 1 | Becker, Hans | 1990-10-12 |
| 2 | Graf, Anne | 1992-07-30 |
| 3 | Schulze, Iris | 1991-03-24 |

Schema in pseudo-code: `Student(MatrNr: integer, Name: string, Birthday: date)`.

> [!definition] Formal definition
> A relation (instance) is a **subset of the Cartesian product of the domains**:
> **R ⊆ D₁ × D₂ × … × Dₙ**, e.g. Student ⊆ integer × string × date.

### 1.2 Keys
> [!definition] Key, candidate key, primary key
> - **Key:** a **minimal** set of attributes whose values **uniquely identify a tuple**.
> - There can be several keys = **candidate keys**.
> - One of them is chosen as the **primary key**; it is **underlined** in the schema: Student(<u>MatrNr</u>, Name, Birthday).
> - "Minimal" means: remove any attribute and it no longer identifies tuples. {MatrNr, Name} identifies tuples too, but it is **not minimal** → not a key (a *superkey*).

**The exercise schema** (keys underlined in the sheets):
- Student(<u>MatrNr</u>, SName, Birthday, Semester)
- Lecture(<u>LectNr</u>, Title, Credits)
- Professor(<u>ProfID</u>, PName, RoomNr)
- attends(<u>MatrNr, LectNr</u>) – both together form the key
- gives(ProfID, <u>LectNr</u>) – each lecture is given by **one** professor
- Examination(ProfID, <u>LectNr, MatrNr</u>, Grade) – one exam per student and lecture

### 1.3 Defining and filling tables in SQL (DDL and DML)
The **DDL** (Data Definition Language) defines the schema and integrity constraints.
```sql
create table Professor (
  PersID integer,
  Name   varchar(80),
  RoomNr integer
);
insert into Professor values (123456, 'Schmidt', 012);
```
Full SQL details: [[DB 04 SQL Basics]].

---

## 2. Query languages
| | **Relational algebra** | **Relational calculus** |
|---|---|---|
| Style | **imperative** (a sequence of operators: *how*) | **declarative** (conditions on the result: *what*) |
| Role | used **inside the DBMS** for **query plans** | **basis for SQL** |
| Note | **set-oriented and closed**: input relations → output relation | tuple calculus: [[DB 03 Relational Tuple Calculus]] |

---

## 3. Relational algebra operators

### 3.1 Projection π — choose columns
**π_{A1,…,An}(R)** keeps only the attributes A1…An.

> [!warning] Duplicates are removed
> The relational model is **set-oriented**, so the result has **no duplicates**. π_Birthday(Student) with two students born 1992-07-30 gives that date **once**.
> **SQL is different:** it works on **bags (multisets)** and **keeps** duplicates unless you write `distinct`.

### 3.2 Selection σ — choose rows
**σ_p(R)** keeps the tuples that satisfy predicate p.
- Comparisons: =, ≠, <, ≤, >, ≥. Combine with **∧ (and), ∨ (or), ¬ (not)**.
- Example: σ_{MatrNr ≤ 3 ∧ Birthday > 1991-01-01}(Student) → Graf (2), Schulze (3).

### 3.3 Cross product ×
**R1 × R2** combines **every** tuple of R1 with **every** tuple of R2.
- Result: |R1| · |R2| tuples; attributes of both.
- Most combinations are **meaningless** (a lecture with a professor who doesn't give it) → filter with a selection.

### 3.4 Joins ⋈
> [!definition] Join = cross product + selection
> **R1 ⋈_{R1.Ai = R2.Aj} R2 = σ_{R1.Ai = R2.Aj}(R1 × R2)**
> A dedicated operator because it is frequent and can be **implemented much more efficiently** than a product.

| Join type | Join predicate |
|---|---|
| **Theta join (θ-join)** | the most general: **arbitrary comparisons** (=, ≠, <, ≤, >, ≥) |
| **Equi-join** | **only equality** |
| **Natural join** R ⋈ S | equality on **exactly the attributes with the same name**; the duplicate columns are **removed** (projection). The predicate is **implicit** |

- Lecture ⋈_{ProfPersID = PersID} Professor: all lectures with their professor.
- Natural-join version: rename first so the names match: **ρ_{PersID←ProfPersID}(Lecture) ⋈ Professor**.
- Joins are **commutative and associative**: the evaluation order of several joins doesn't change the result. Student ⋈ attends ⋈ Lecture = all students with the lectures they attend.

> [!warning] Natural join traps
> - **No common attributes** → the natural join is a **cross product** (sheet 2, j and k).
> - **All attributes in common** → the natural join is an **intersection** (sheet 2, l).
> - **Unwanted common names** (e.g. Name in Assistant and Professor) join on the wrong thing → **rename** first.

### 3.5 Rename ρ
Avoid name collisions, e.g. Assistant(PersID, Name, Area, Boss) and Professor(PersID, Name, RoomNr):
**ρ_{APersID←PersID, AName←Name}(Assistant) ⋈_{Boss = PPersID} ρ_{PPersID←PersID, PName←Name}(Professor)**

### 3.6 Outer joins
An inner join drops **"dangling" tuples** (no partner). An **outer join** keeps them and **pads the missing columns with NULL** (–).

| L (A B C) | R (C D E) |
|---|---|
| a1 b1 c1 | c1 d1 e1 |
| a2 b2 c2 | c3 d2 e2 |

| Join | Result |
|---|---|
| inner L ⋈ R | a1 b1 c1 d1 e1 |
| **left outer** L ⟕ R | a1 b1 c1 d1 e1 · **a2 b2 c2 – –** |
| **right outer** L ⟖ R | a1 b1 c1 d1 e1 · **– – c3 d2 e2** |
| **full outer** L ⟗ R | a1 b1 c1 d1 e1 · a2 b2 c2 – – · – – c3 d2 e2 |

### 3.7 Set operations ∪ ∩ \
> [!definition] Prerequisite: compatible schemas
> Same **number of attributes**, and corresponding attributes have the **same types**. (Rename if the names differ.)

Prof1 = {(1, Schmitt), (2, Maier)}, Prof2 = {(1, Schmitt), (3, Stein)}:
- **Prof1 ∪ Prof2** = (1, Schmitt), (2, Maier), (3, Stein) – no duplicates.
- **Prof1 ∩ Prof2** = (1, Schmitt).
- **Prof1 \ Prof2** = (2, Maier).

### 3.8 Division ÷ — the "for all" operator
> [!definition] Division
> Used for queries with **"all"**. Prerequisite: **𝓡2 ⊆ 𝓡1** (the divisor's attributes are part of the dividend's).
> **t ∈ R1 ÷ R2** iff for **each** v ∈ R2 there is a u ∈ R1 with u.𝓡2 = v.𝓡2 and u.(𝓡1 \ 𝓡2) = t.
> In words: keep the values t of the **remaining attributes** that appear in R1 **together with every** tuple of R2.
>
> **Formula with basic operators:**
> **R1 ÷ R2 = π_{𝓡1\𝓡2}(R1) \ π_{𝓡1\𝓡2}( (π_{𝓡1\𝓡2}(R1) × R2) \ R1 )**
> Read it as:
> 1. π_{𝓡1\𝓡2}(R1) = all **candidates** t.
> 2. × R2 = what R1 **would contain** if every candidate had every R2 value.
> 3. \ R1 = the combinations that are **missing**.
> 4. π_{𝓡1\𝓡2} of that = candidates with **at least one missing** partner.
> 5. Candidates **minus** those = the result.

> [!example]- The slides' example: "MatrNr of students who attend all lectures"
> attends(MatrNr, LectNr) = (1,1) (1,2) (2,1) (2,3) (3,1) (3,2) (3,3)
>
> | Divisor | Result | Why |
> |---|---|---|
> | Lect1 = {1, 2} | **{1, 3}** | 1 has 1 and 2; 3 has 1, 2, 3; 2 lacks 2 |
> | Lect2 = {1, 3} | **{2, 3}** | 1 lacks 3 |
> | Lect3 = {1, 2, 3} | **{3}** | only 3 has all three |
> | **∅ (empty)** | **{1, 2, 3}** | "for all of nothing" is **vacuously true** for every candidate |
>
> Formula for Lect1: candidates {1, 2, 3}; candidates × Lect1 = (1,1) (1,2) (2,1) (2,2) (3,1) (3,2); minus attends → missing (2,2); its MatrNr {2}; {1, 2, 3} \ {2} = **{1, 3}**.

> [!example]- The slides' second example: R(A, B, C) ÷ S(B, C) and ÷ T(C)
> R = (1,2,3) (1,3,2) (1,2,2) (2,2,2) (2,3,3) (3,2,1) (3,2,2) (3,2,3) · S = {(2,2), (2,3)} · T = {2, 3}
> - **R ÷ S** → attribute A; need (A,2,2) **and** (A,2,3): A = 1 ✓, A = 2 ✗ (no (2,2,3)), A = 3 ✓ → **{1, 3}**.
> - **R ÷ T** → attributes A, B; need (A,B,2) **and** (A,B,3): (1,2) ✓, (1,3) ✗, (2,2) ✗, (2,3) ✗, (3,2) ✓ → **{(1,2), (3,2)}**.

---

## 4. Worked sheets

> [!example]- Sheet 2, ex. 1: evaluate (my solutions, checked with a script)
> R(A,B) = (a,b) (c,b) (d,e) · S(B,C) = (b,c) (f,a) (b,d) · T1(C) = b, c · S1(A,B) = (b,a) (d,e) (c,d). Order a < b < c < d < e < f.
>
> | Task | Result |
> |---|---|
> | a) π_A(R) | a, c, d |
> | b) π_B(R) | **b, e** (b only once!) |
> | c) π_{A,B}(R) | = R |
> | d) σ_{A=d}(R) | (d, e) |
> | e) π_A(σ_{B=b}(R)) | a, c |
> | f) R × S | 3 · 3 = **9 tuples** (A, R.B, S.B, C) |
> | g) σ_{A=C}(R × S) | (a,b,f,a) · (c,b,b,c) · (d,e,b,d) |
> | h) R ⋈ S | (a,b,c) (a,b,d) (c,b,c) (c,b,d) |
> | i) π_A(R ⋈ S) | a, c |
> | j) π_A(R) ⋈ S | **no common attribute → cross product**: 3 · 3 = 9 tuples (a/c/d with each S tuple) |
> | k) R ⋈ T1 | **no common attribute → cross product**: 6 tuples (each R tuple with C = b and C = c) |
> | l) R ⋈ S1 | **all attributes common → intersection**: (d, e) |
> | m) θ-join R.B < C | (a,b,b,c) (a,b,b,d) (c,b,b,c) (c,b,b,d): b < c and b < d; e is not < any C |

> [!example]- Sheet 3, ex. 1: outer join, set operations, division (my solutions)
> a) **Full outer join R ⟗ S:** (a,b,c) (a,b,d) (c,b,c) (c,b,d) + **(d,e,–)** (R's dangling tuple) + **(–,f,a)** (S's dangling tuple).
> b) **R ∪ S1:** (a,b) (c,b) (d,e) (b,a) (c,d) → 5 tuples ((d,e) once).
> c) **R \ S1:** (a,b) (c,b).
> d) **S ÷ T1** (need (B,b) and (B,c)): b has c and d, not b; f has a → **empty**.
> e) **S ÷ T2** (need (B,d) and (B,c)): **b** ✓ → **{b}**.

> [!example]- RA queries on the university schema (sheets 2–4, my solutions)
> - **2.2a** Name and semester of student 4711: **π_{SName, Semester}(σ_{MatrNr=4711}(Student))**
> - **3.2a** Credits of "databases": **π_{Credits}(σ_{Title='databases'}(Lecture))**
> - **3.2b** Names of students with at least one exam: **π_{SName}(Student ⋈ Examination)** (natural join on MatrNr)
> - **3.2c** Names of students attending a 6-credit lecture: **π_{SName}(Student ⋈ attends ⋈ σ_{Credits=6}(Lecture))**
> - **4.1a** All names of professors and students, one column: **ρ_{Name←PName}(π_{PName}(Professor)) ∪ ρ_{Name←SName}(π_{SName}(Student))**
> - **4.1b** Students who passed "databases" with 2.0 or better: **π_{SName}(Student ⋈ σ_{Grade≤2.0}(Examination) ⋈ σ_{Title='databases'}(Lecture))**
> - **4.1c** Names that belong to a professor **and** a student: **ρ_{Name←PName}(π_{PName}(Professor)) ∩ ρ_{Name←SName}(π_{SName}(Student))**
> - **4.1d** MatrNr of students attending all lectures: **attends ÷ π_{LectNr}(Lecture)**
> - **4.1e** Their names: **π_{SName}(Student ⋈ (attends ÷ π_{LectNr}(Lecture)))**
>
> Why project Lecture to LectNr in 4.1d? The divisor's attributes must be a **subset** of attends' attributes. Dividing by the whole Lecture relation (LectNr, Title, Credits) is not allowed.

> [!tip] Method for writing RA queries
> 1. Which relations hold the needed data? Join them **along the keys** (natural join if the names match, else θ-join or rename).
> 2. Put **selections as early as possible** (σ directly on the base relation).
> 3. **Project last** to the requested attributes.
> 4. "all" → **division**; "both … and …" across different relations → **∩**; "either" → **∪**; "not / never" → **\**.

---

## ✍️ Practice (answers hidden)

> [!question]- 1. Define schema, instance, tuple, attribute, domain, cardinality, key, candidate key, primary key.
> See §1.1–1.2. Key = **minimal** identifying attribute set; candidate keys = all keys; primary key = the chosen one (underlined).

> [!question]- 2. Why does π_Birthday(Student) return fewer rows than `select Birthday from Student`?
> RA is **set**-based and **removes duplicates**; SQL works on **bags** and keeps them (unless `distinct`).

> [!question]- 3. R(A,B) = (1,x) (2,y) (3,x); S(B,C) = (x,5) (z,6). Compute R ⋈ S, R ⟕ S, R ⟗ S.
> R ⋈ S = (1,x,5) (3,x,5). R ⟕ S adds **(2,y,–)**. R ⟗ S adds (2,y,–) and **(–,z,6)**.

> [!question]- 4. Which natural join is a cross product and which is an intersection?
> **No common attributes → cross product. All attributes common → intersection.**

> [!question]- 5. attends = (1,1) (1,2) (2,1) (2,3) (3,1) (3,2) (3,3). Compute attends ÷ {2, 3} and attends ÷ ∅.
> {2, 3}: student 3 only (1 lacks 3, 2 lacks 2) → **{3}**. ∅ → **{1, 2, 3}** (vacuous truth).

> [!question]- 6. Write the division formula with π, ×, \ and explain each part.
> **π_X(R1) \ π_X((π_X(R1) × R2) \ R1)** with X = 𝓡1 \ 𝓡2: candidates, minus candidates with at least one missing combination.

> [!question]- 7. RA: titles of lectures given by Prof. "Hahm".
> **π_{Title}(Lecture ⋈ gives ⋈ σ_{PName='Hahm'}(Professor))**

> [!question]- 8. RA: MatrNr of students who attend **no** lecture.
> **π_{MatrNr}(Student) \ π_{MatrNr}(attends)**

> [!question]- 9. RA: ProfIDs of professors who examined every student who attends lecture 5. (Harder.)
> Divisor = π_{MatrNr}(σ_{LectNr=5}(attends)). Dividend = π_{ProfID, MatrNr}(Examination). Result = **π_{ProfID,MatrNr}(Examination) ÷ π_{MatrNr}(σ_{LectNr=5}(attends))**.

> [!question]- 10. Union compatibility: what is required, and how do you unite PName and SName?
> Same number of attributes, same types per position. **Rename** both to a common name and project to one column (sheet 4, 1a).

## ✅ Can I…?
- [ ] define all terms of the relational model and spot a non-minimal "key"
- [ ] write `create table` and `insert` for a schema
- [ ] evaluate **π, σ, ×, ⋈ (θ, equi, natural), ρ, outer joins, ∪, ∩, \, ÷** on small relations without errors
- [ ] say when a natural join degenerates into × or ∩
- [ ] explain **division** with the formula, the intuition and the **empty-divisor** case
- [ ] write RA queries for the exercise schema, including "all" with ÷

## 🔗 Sources
Slides: `WS2627/Databases/Lect/db2627_rel.pdf` · Sheets 2, 3, 4 · Previous: [[DB 01 Introduction]] · Next: [[DB 03 Relational Tuple Calculus]] · Patterns: [[DB Query Patterns]] · Plan: [[00 DB Plan]]
