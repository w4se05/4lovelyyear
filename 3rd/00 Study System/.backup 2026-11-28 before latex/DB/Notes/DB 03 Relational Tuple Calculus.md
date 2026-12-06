---
course: Databases
lecture: 5–6
title: Relational Tuple Calculus: Atoms, Formulas, Quantifiers, Transformation Rules, Safety, Expressive Power
source: WS2627/Databases/Lect/db2627_rel.pdf (last part)
sheet: 4 (ex. 2), 5 (ex. 1)
tags: [db, note]
---

# DB 03 — Relational Tuple Calculus

> [!abstract] The big picture
> **Relational calculus** is **declarative**: you describe the **result tuples** by a condition in **first-order predicate logic**, not the operators to compute them. It is the **basis of SQL**.
> Two variants: **tuple calculus** (variables range over tuples; **our topic**) and **domain calculus** (variables range over values; not in this course).
> A query has the form **{ t | P(t) }**: "all tuples t for which formula P holds".
> The key skills: write queries with **∃** (joins) and **∀** (division), and **transform ∀ into ¬∃¬**, because SQL only has `exists` ([[DB 06 SQL Quantifiers, Recursion, Modification and Views]]).

> [!info] Exam focus
> - Write tuple-calculus queries for the exercise schema (sheets 4 and 5): **nested ∃** for "at least one", **∀** for "all".
> - The **transformation rules**: ∀ ↔ ¬∃¬, De Morgan, P ⇒ Q = ¬P ∨ Q. Use them to turn a ∀-query into SQL.
> - **Safety**: why {n | ¬(n ∈ Professor)} is not allowed.
> - **Expressive power**: RA = safe tuple calculus = safe domain calculus.

---

## 1. Syntax

### 1.1 Queries
**{ t | P(t) }**: t is a **tuple variable**, P a **formula**.
- Instead of t you may write **t.A** (an attribute or a list of attributes) to return only those columns: { s.SName | … }.
- Several tuple variables may appear, alone or with attributes: { s.SName, l.Title | … }.

### 1.2 Atoms
| Atom | Meaning |
|---|---|
| **s ∈ R** | s is a tuple of relation R |
| **s.A φ t.B** | compare attributes of two tuple variables; φ ∈ {=, ≠, <, ≤, >, ≥} |
| **s.A φ c** | compare an attribute with a **constant** |

### 1.3 Formulas
- Every **atom** is a formula.
- If P is a formula, then **¬P** and **(P)** are formulas.
- If P1, P2 are formulas, then **P1 ∧ P2, P1 ∨ P2, P1 ⇒ P2** are formulas.
- If P(t) is a formula with free variable t, then **∃t ∈ R (P(t))** and **∀t ∈ R (P(t))** are formulas.

**Quantifiers:** ∃ "there exists", ∀ "for all". Quantifiers **bind** variables; a variable not bound by a quantifier is **free**. In { t | P(t) } the result variable t is the **only free** variable.

> [!example] Two slide examples
> - **All professors in room 201:** { p | p ∈ Professor ∧ p.RoomNr = 201 }
> - **Students who attend at least one lecture of Prof. Schmitt:**
>   { s | s ∈ Student
>   ∧ ∃a ∈ attends (s.MatrNr = a.MatrNr
>   ∧ ∃g ∈ gives (a.LectNr = g.LectNr
>   ∧ ∃p ∈ Professor (p.ProfID = g.ProfID ∧ p.PName = 'Schmitt'))) }
>
> Read the nesting as a **path through the join keys**: Student → attends (MatrNr) → gives (LectNr) → Professor (ProfID).

---

## 2. Transformation rules

> [!definition] The rules you must know by heart
> **Quantifiers:**
> - **∀t ∈ R (P(t)) ≡ ¬(∃t ∈ R (¬P(t)))** "everything satisfies P" = "nothing violates P"
> - **∃t ∈ R (P(t)) ≡ ¬(∀t ∈ R (¬P(t)))**
>
> **De Morgan:**
> - **¬(P ∨ Q) ≡ ¬P ∧ ¬Q**
> - **¬(P ∧ Q) ≡ ¬P ∨ ¬Q**
>
> **Implication:**
> - **P ⇒ Q ≡ ¬P ∨ Q**
>
> P and Q can be arbitrary formulas.

> [!example]- Eliminate ∀: "students who attend all lectures"
> 1. With ∀:
>    { s | s ∈ Student ∧ **∀l ∈ Lecture** (∃a ∈ attends (a.LectNr = l.LectNr ∧ a.MatrNr = s.MatrNr)) }
> 2. Apply ∀ = ¬∃¬:
>    { s | s ∈ Student ∧ **¬(∃l ∈ Lecture ¬(**∃a ∈ attends (a.LectNr = l.LectNr ∧ a.MatrNr = s.MatrNr)**))** }
> 3. Read it: "there is **no** lecture that the student does **not** attend". This becomes the **double `not exists`** in SQL.

> [!example]- Eliminate ∀ and ⇒: "students who attend all lectures with 4 credits"
> 1. With ∀ and ⇒ (only lectures with 4 credits must be attended):
>    { s | s ∈ Student ∧ ∀l ∈ Lecture (**l.Credits = 4 ⇒** ∃a ∈ attends (a.LectNr = l.LectNr ∧ a.MatrNr = s.MatrNr)) }
> 2. ∀ = ¬∃¬:
>    { s | s ∈ Student ∧ ¬(∃l ∈ Lecture ¬(l.Credits = 4 ⇒ ∃a ∈ attends (…))) }
> 3. P ⇒ Q = ¬P ∨ Q:
>    { s | s ∈ Student ∧ ¬(∃l ∈ Lecture ¬(¬(l.Credits = 4) ∨ ∃a ∈ attends (…))) }
> 4. De Morgan, ¬(¬P ∨ Q) = P ∧ ¬Q:
>    { s | s ∈ Student ∧ ¬(∃l ∈ Lecture (**l.Credits = 4 ∧ ¬(∃a ∈ attends (…))**)) }
> 5. Read it: "there is **no 4-credit lecture** that the student does **not** attend". The condition l.Credits = 4 moves **into the outer `not exists`**.
>
> **Why ⇒ and not ∧?** With ∧ ("for all lectures: Credits = 4 **and** attended") you would require **every** lecture to have 4 credits, so almost nobody qualifies. The implication says "**if** it has 4 credits, **then** attended", which is true for all other lectures automatically.

---

## 3. Safety and expressive power

> [!definition] Safety
> Some expressions have **infinite** results: **{ n | ¬(n ∈ Professor) }** = "everything that is not a professor": all numbers, all strings… → **not safe**.
> - The **domain of a formula** = **all constants in the formula** + **all attribute values of the relations used** in it.
> - **Safe:** the result is a **subset of the domain** of the formula.
> - **We allow only safe expressions.**
> - In practice: every result variable must be **bound to a relation** (t ∈ R) by a positive condition.

> [!definition] Expressive power
> These three languages are **equally powerful**:
> - relational algebra;
> - relational **tuple** calculus, restricted to **safe** expressions;
> - relational **domain** calculus, restricted to **safe** expressions (not part of this course).
>
> Every query in one can be translated into the others. (A language this powerful is called **relationally complete**; SQL is too.)

---

## 4. Worked sheets (my solutions)

Schema: Student(MatrNr, SName, Birthday, Semester) · Lecture(LectNr, Title, Credits) · Professor(ProfID, PName, RoomNr) · attends(MatrNr, LectNr) · gives(ProfID, LectNr) · Examination(ProfID, LectNr, MatrNr, Grade)

> [!example]- Sheet 4, ex. 2
> **a) Name of the student with MatrNr 4711:**
> { s.SName | s ∈ Student ∧ s.MatrNr = 4711 }
>
> **b) Names of students who took part in at least one exam:**
> { s.SName | s ∈ Student ∧ ∃e ∈ Examination (e.MatrNr = s.MatrNr) }
>
> **c) Names of students who attended a lecture with 6 credits:**
> { s.SName | s ∈ Student ∧ ∃a ∈ attends (a.MatrNr = s.MatrNr ∧ ∃l ∈ Lecture (l.LectNr = a.LectNr ∧ l.Credits = 6)) }

> [!example]- Sheet 5, ex. 1
> **a) Names of students who passed "databases" with 2.0 or better:**
> { s.SName | s ∈ Student ∧ ∃e ∈ Examination (e.MatrNr = s.MatrNr ∧ e.Grade ≤ 2.0
> ∧ ∃l ∈ Lecture (l.LectNr = e.LectNr ∧ l.Title = 'databases')) }
>
> **b) Names that belong to a professor and a student (one attribute):**
> { p.PName | p ∈ Professor ∧ ∃s ∈ Student (s.SName = p.PName) }
> (Returning p.PName is enough; it equals s.SName.)
>
> **c) Names of students who attend all lectures:**
> { s.SName | s ∈ Student ∧ ∀l ∈ Lecture (∃a ∈ attends (a.LectNr = l.LectNr ∧ a.MatrNr = s.MatrNr)) }
> Without ∀: { s.SName | s ∈ Student ∧ ¬∃l ∈ Lecture (¬∃a ∈ attends (a.LectNr = l.LectNr ∧ a.MatrNr = s.MatrNr)) }

> [!tip] Recipe for writing tuple calculus
> 1. **Result variable** bound to its relation: { s.SName | s ∈ Student ∧ … }.
> 2. For each further relation you need: **∃x ∈ R (join condition ∧ …)**, nested along the keys.
> 3. Constants go inside the ∃ of the relation they belong to.
> 4. "all X" → **∀x ∈ X (…)**; "all X with property p" → **∀x ∈ X (p ⇒ …)**.
> 5. "no / never" → **¬∃**.

---

## ✍️ Practice (answers hidden)

> [!question]- 1. What does { t | P(t) } mean, and what is a free variable?
> All tuples t satisfying formula P. A variable is **free** if no quantifier binds it; the result variable is the free one.

> [!question]- 2. Write the three transformation rules (quantifier, De Morgan, implication).
> ∀t∈R(P) ≡ ¬∃t∈R(¬P) · ¬(P∨Q) ≡ ¬P∧¬Q, ¬(P∧Q) ≡ ¬P∨¬Q · P⇒Q ≡ ¬P∨Q.

> [!question]- 3. Is { n | ¬(n ∈ Professor) } a valid query? Define safety.
> **No, unsafe**: infinite result. Safe = result ⊆ domain of the formula (constants + attribute values of the used relations).

> [!question]- 4. Titles of lectures given by Prof. Hahm.
> { l.Title | l ∈ Lecture ∧ ∃g ∈ gives (g.LectNr = l.LectNr ∧ ∃p ∈ Professor (p.ProfID = g.ProfID ∧ p.PName = 'Hahm')) }

> [!question]- 5. Names of students who attend **no** lecture.
> { s.SName | s ∈ Student ∧ ¬∃a ∈ attends (a.MatrNr = s.MatrNr) }

> [!question]- 6. Names of professors who give all lectures whose title begins with "data" (use ∀ and ⇒, then eliminate both).
> { p.PName | p ∈ Professor ∧ ∀l ∈ Lecture (l.Title begins with 'data' ⇒ ∃g ∈ gives (g.LectNr = l.LectNr ∧ g.ProfID = p.ProfID)) }
> → { p.PName | p ∈ Professor ∧ ¬∃l ∈ Lecture (l.Title begins with 'data' ∧ ¬∃g ∈ gives (g.LectNr = l.LectNr ∧ g.ProfID = p.ProfID)) }

> [!question]- 7. Why do we write "Credits = 4 ⇒ attended" and not "Credits = 4 ∧ attended" inside ∀?
> With ∧ every lecture would need 4 credits. ⇒ makes the condition **trivially true for other lectures**.

> [!question]- 8. Which languages have the same expressive power?
> **RA, safe tuple calculus, safe domain calculus.**

> [!question]- 9. Students who have an exam with **every** professor who gives a lecture they attend. (Hard: two ∀ levels.)
> { s | s ∈ Student ∧ ∀a ∈ attends (a.MatrNr = s.MatrNr ⇒ ∀g ∈ gives (g.LectNr = a.LectNr ⇒ ∃e ∈ Examination (e.MatrNr = s.MatrNr ∧ e.ProfID = g.ProfID))) }

## ✅ Can I…?
- [ ] write atoms and formulas correctly, with bound and free variables
- [ ] write "at least one" queries with nested ∃ along the keys
- [ ] write "all" queries with ∀, and "all … with property" with ∀ + ⇒
- [ ] eliminate ∀ and ⇒ step by step with the rules
- [ ] explain safety with the professor example, and the expressive power result

## 🔗 Sources
Slides: `WS2627/Databases/Lect/db2627_rel.pdf` (tuple calculus part) and `db2627_sql18.pdf` (quantifier slides) · Sheets 4, 5 · Previous: [[DB 02 Relational Model and Relational Algebra]] · Next: [[DB 04 SQL Basics]] · Patterns: [[DB Query Patterns]] · Plan: [[00 DB Plan]]
