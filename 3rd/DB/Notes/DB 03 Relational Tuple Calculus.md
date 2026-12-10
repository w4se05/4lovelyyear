---
title: 'Relational Tuple Calculus: Atoms, Formulas, Quantifiers, Transformation Rules, Safety, Expressive Power'
aliases:
  - DB 03
course: Databases
code: DB 03
type: note
lecture: 5–6
source: WS2627/Databases/Lect/db2627_rel.pdf (last part)
sheet: 4 (ex. 2), 5 (ex. 1)
status:
up: "[[00 DB Plan]]"
prev: "[[DB 02 Relational Model and Relational Algebra]]"
next: "[[DB 04 SQL Basics]]"
clueless: "[[DB 03 Relational Tuple Calculus - Clueless]]"
tags:
  - db
  - note
---

# DB 03 — Relational Tuple Calculus

> [!nav] ↑ [[00 DB Plan|Plan]] · ← [[DB 02 Relational Model and Relational Algebra|DB 02]] · → [[DB 04 SQL Basics|DB 04]] · 🐣 [[DB 03 Relational Tuple Calculus - Clueless|Clueless version]]

> [!abstract] The big picture
> **Relational calculus** is **declarative**: you describe the **result tuples** by a condition in **first-order predicate logic**, not the operators to compute them. It is the **basis of SQL**.
> Two variants: **tuple calculus** (variables range over tuples; **our topic**) and **domain calculus** (variables range over values; not in this course).
> A query has the form **{ t | P(t) }**: "all tuples t for which formula P holds".
> The key skills: write queries with **$\exists$** (joins) and **$\forall$** (division), and **transform $\forall$ into $\lnot\exists\lnot$**, because SQL only has `exists` ([[DB 06 SQL Quantifiers, Recursion, Modification and Views]]).

> [!info] Exam focus
> - Write tuple-calculus queries for the exercise schema (sheets 4 and 5): **nested $\exists$== for "at least one", ==$\forall$** for "all".
> - The ==transformation rules==: $\forall \leftrightarrow \lnot\exists\lnot$, De Morgan, $P \Rightarrow Q = \lnot P \lor Q$. Use them to turn a $\forall$-query into SQL.
> - ==Safety==: why $\{n \mid \lnot (n \in \text{Professor})\}$ is not allowed.
> - ==Expressive power==: RA = safe tuple calculus = safe domain calculus.

---

## 1. Syntax

### 1.1 Queries
**{ t | P(t) }**: t is a **tuple variable**, P a **formula**.
- Instead of t you may write **$t.A$** (an attribute or a list of attributes) to return only those columns: $\{ s.\text{SName} \mid \dots \}$.
- Several tuple variables may appear, alone or with attributes: $\{ s.\text{SName}, l.\text{Title} \mid \dots \}$.

### 1.2 Atoms
| Atom | Meaning |
|---|---|
| **$s \in R$** | $s$ is a tuple of relation $R$ |
| **$s.A \;\varphi\; t.B$** | compare attributes of two tuple variables; $\varphi \in \{=, \neq, <, \leq, >, \geq\}$ |
| **$s.A \;\varphi\; c$** | compare an attribute with a **constant** |

### 1.3 Formulas
- Every **atom** is a formula.
- If $P$ is a formula, then **$\lnot P$** and **$(P)$** are formulas.
- If $P_1, P_2$ are formulas, then **$P_1 \land P_2$, $P_1 \lor P_2$, $P_1 \Rightarrow P_2$** are formulas.
- If $P(t)$ is a formula with free variable $t$, then **$\exists t \in R\,(P(t))$** and **$\forall t \in R\,(P(t))$** are formulas.

**Quantifiers:** $\exists$ "there exists", $\forall$ "for all". Quantifiers **bind** variables; a variable not bound by a quantifier is **free**. In $\{ t \mid P(t) \}$ the result variable $t$ is the **only free** variable.

> [!example]- Two slide examples
> - **All professors in room 201:** $\{ p \mid p \in \text{Professor} \land p.\text{RoomNr} = 201 \}$
> - **Students who attend at least one lecture of Prof. Schmitt:**
> $$\begin{aligned}
> &\{ s \mid s \in \text{Student} \\
> &\quad \land \exists a \in \text{attends} (s.\text{MatrNr} = a.\text{MatrNr} \\
> &\quad\quad \land \exists g \in \text{gives} (a.\text{LectNr} = g.\text{LectNr} \\
> &\quad\quad\quad \land \exists p \in \text{Professor} (p.\text{ProfID} = g.\text{ProfID} \land p.\text{PName} = \text{'Schmitt'}))) \}
> \end{aligned}$$
>
> Read the nesting as a **path through the join keys**: Student → attends (MatrNr) → gives (LectNr) → Professor (ProfID).

---

## 2. Transformation rules

> [!definition] The rules you must know by heart
> **Quantifiers:**
> - $\forall t \in R (P(t)) \equiv \lnot (\exists t \in R (\lnot P(t)))$ "everything satisfies $P$" = "nothing violates $P$"
> - $\exists t \in R (P(t)) \equiv \lnot (\forall t \in R (\lnot P(t)))$
>
> **De Morgan:**
> - $\lnot (P \lor Q) \equiv \lnot P \land \lnot Q$
> - $\lnot (P \land Q) \equiv \lnot P \lor \lnot Q$
>
> **Implication:**
> - $P \Rightarrow Q \equiv \lnot P \lor Q$
>
> $P$ and $Q$ can be arbitrary formulas.

^def-the-rules-you-must-know-by-heart

> [!example]- Eliminate $\forall$: "students who attend all lectures"
> 1. With $\forall$:
>    $\{ s \mid s \in \text{Student} \land \boldsymbol{\forall l \in \text{Lecture}}\, (\exists a \in \text{attends} (a.\text{LectNr} = l.\text{LectNr} \land a.\text{MatrNr} = s.\text{MatrNr})) \}$
> 2. Apply $\forall = \lnot\exists\lnot$:
>    $\{ s \mid s \in \text{Student} \land \boldsymbol{\lnot(\exists l \in \text{Lecture}\; \lnot(}\exists a \in \text{attends} (a.\text{LectNr} = l.\text{LectNr} \land a.\text{MatrNr} = s.\text{MatrNr})\boldsymbol{))} \}$
> 3. Read it: "there is **no** lecture that the student does **not** attend". This becomes the **double `not exists`** in SQL.

> [!example]- Eliminate $\forall$ and $\Rightarrow$: "students who attend all lectures with 4 credits"
> 1. With $\forall$ and $\Rightarrow$ (only lectures with 4 credits must be attended):
>    $\{ s \mid s \in \text{Student} \land \forall l \in \text{Lecture}\, (\boldsymbol{l.\textbf{Credits} = 4 \Rightarrow}\, \exists a \in \text{attends} (a.\text{LectNr} = l.\text{LectNr} \land a.\text{MatrNr} = s.\text{MatrNr})) \}$
> 2. $\forall = \lnot\exists\lnot$:
>    $\{ s \mid s \in \text{Student} \land \lnot (\exists l \in \text{Lecture} \lnot (l.\text{Credits} = 4 \Rightarrow \exists a \in \text{attends} (\dots))) \}$
> 3. $P \Rightarrow Q = \lnot P \lor Q$:
>    $\{ s \mid s \in \text{Student} \land \lnot (\exists l \in \text{Lecture} \lnot (\lnot (l.\text{Credits} = 4) \lor \exists a \in \text{attends} (\dots))) \}$
> 4. De Morgan, $\lnot(\lnot P \lor Q) = P \land \lnot Q$:
>    $\{ s \mid s \in \text{Student} \land \lnot(\exists l \in \text{Lecture}\, (\boldsymbol{l.\textbf{Credits} = 4 \land \lnot(\exists a \in \textbf{attends}\, (\dots))})) \}$
> 5. Read it: "there is **no 4-credit lecture** that the student does **not** attend". The condition $l.\text{Credits} = 4$ moves **into the outer `not exists`**.
>
> **Why $\Rightarrow$ and not $\land$?** With $\land$ ("for all lectures: Credits = 4 **and** attended") you would require **every** lecture to have 4 credits, so almost nobody qualifies. The implication says "**if** it has 4 credits, **then** attended", which is true for all other lectures automatically.

---

## 3. Safety and expressive power

> [!definition] Safety
> Some expressions have **infinite** results: **$\{ n \mid \lnot (n \in \text{Professor}) \}$** = "everything that is not a professor": all numbers, all strings… → **not safe**.
> - The **domain of a formula** = **all constants in the formula** + **all attribute values of the relations used** in it.
> - **Safe:** the result is a **subset of the domain** of the formula.
> - **We allow only safe expressions.**
> - In practice: every result variable must be **bound to a relation** ($t \in R$) by a positive condition.

^def-safety

> [!definition] Expressive power
> These three languages are **equally powerful**:
> - relational algebra;
> - relational **tuple** calculus, restricted to **safe** expressions;
> - relational **domain** calculus, restricted to **safe** expressions (not part of this course).
>
> Every query in one can be translated into the others. (A language this powerful is called **relationally complete**; SQL is too.)

^def-expressive-power

---

## 4. Worked sheets (my solutions)

Schema: Student(MatrNr, SName, Birthday, Semester) · Lecture(LectNr, Title, Credits) · Professor(ProfID, PName, RoomNr) · attends(MatrNr, LectNr) · gives(ProfID, LectNr) · Examination(ProfID, LectNr, MatrNr, Grade)

> [!example]- Sheet 4, ex. 2
> **a) Name of the student with MatrNr 4711:**
> $$\{ s.\text{SName} \mid s \in \text{Student} \land s.\text{MatrNr} = 4711 \}$$
>
> **b) Names of students who took part in at least one exam:**
> $$\{ s.\text{SName} \mid s \in \text{Student} \land \exists e \in \text{Examination} (e.\text{MatrNr} = s.\text{MatrNr}) \}$$
>
> **c) Names of students who attended a lecture with 6 credits:**
> $$\{ s.\text{SName} \mid s \in \text{Student} \land \exists a \in \text{attends} (a.\text{MatrNr} = s.\text{MatrNr} \land \exists l \in \text{Lecture} (l.\text{LectNr} = a.\text{LectNr} \land l.\text{Credits} = 6)) \}$$

> [!example]- Sheet 5, ex. 1
> **a) Names of students who passed "databases" with 2.0 or better:**
> $$\begin{aligned}&\{ s.\text{SName} \mid s \in \text{Student} \land \exists e \in \text{Examination} (e.\text{MatrNr} = s.\text{MatrNr} \land e.\text{Grade} \leq 2.0 \\
> &\quad \land \exists l \in \text{Lecture} (l.\text{LectNr} = e.\text{LectNr} \land l.\text{Title} = \text{'databases'})) \}\end{aligned}$$
>
> **b) Names that belong to a professor and a student (one attribute):**
> $$\{ p.\text{PName} \mid p \in \text{Professor} \land \exists s \in \text{Student} (s.\text{SName} = p.\text{PName}) \}$$
> (Returning $p.\text{PName}$ is enough; it equals $s.\text{SName}$.)
>
> **c) Names of students who attend all lectures:**
> $$\{ s.\text{SName} \mid s \in \text{Student} \land \forall l \in \text{Lecture} (\exists a \in \text{attends} (a.\text{LectNr} = l.\text{LectNr} \land a.\text{MatrNr} = s.\text{MatrNr})) \}$$
> Without $\forall$:
> $$\{ s.\text{SName} \mid s \in \text{Student} \land \lnot \exists l \in \text{Lecture} (\lnot \exists a \in \text{attends} (a.\text{LectNr} = l.\text{LectNr} \land a.\text{MatrNr} = s.\text{MatrNr})) \}$$

> [!tip] Recipe for writing tuple calculus
> 1. **Result variable** bound to its relation: $\{ s.\text{SName} \mid s \in \text{Student} \land \dots \}$.
> 2. For each further relation you need: **$\exists x \in R\,(\text{join condition} \land \dots)$**, nested along the keys.
> 3. Constants go inside the $\exists$ of the relation they belong to.
> 4. "all X" → **$\forall x \in X\,(\dots)$**; "all X with property p" → **$\forall x \in X\,(p \Rightarrow \dots)$**.
> 5. "no / never" → **$\lnot\exists$**.

---

## ✍️ Practice (answers hidden)

> [!question]- 1. What does { t | P(t) } mean, and what is a free variable?
> All tuples t satisfying formula P. A variable is **free** if no quantifier binds it; the result variable is the free one.

> [!question]- 2. Write the three transformation rules (quantifier, De Morgan, implication).
> $\forall t \in R(P) \equiv \lnot\exists t \in R(\lnot P)$ · $\lnot(P \lor Q) \equiv \lnot P \land \lnot Q$, $\lnot(P \land Q) \equiv \lnot P \lor \lnot Q$ · $P \Rightarrow Q \equiv \lnot P \lor Q$.

> [!question]- 3. Is $\{ n \mid \lnot (n \in \text{Professor}) \}$ a valid query? Define safety.
> **No, unsafe**: infinite result. Safe = $\text{result} \subseteq \text{domain of the formula}$ (constants + attribute values of the used relations).

> [!question]- 4. Titles of lectures given by Prof. Hahm.
> $$\{ l.\text{Title} \mid l \in \text{Lecture} \land \exists g \in \text{gives} (g.\text{LectNr} = l.\text{LectNr} \land \exists p \in \text{Professor} (p.\text{ProfID} = g.\text{ProfID} \land p.\text{PName} = \text{'Hahm'})) \}$$

> [!question]- 5. Names of students who attend **no** lecture.
> $$\{ s.\text{SName} \mid s \in \text{Student} \land \lnot \exists a \in \text{attends} (a.\text{MatrNr} = s.\text{MatrNr}) \}$$

> [!question]- 6. Names of professors who give all lectures whose title begins with "data" (use $\forall$ and $\Rightarrow$, then eliminate both).
> $$\{ p.\text{PName} \mid p \in \text{Professor} \land \forall l \in \text{Lecture} (l.\text{Title} \text{ begins with }\text{'data'} \Rightarrow \exists g \in \text{gives} (g.\text{LectNr} = l.\text{LectNr} \land g.\text{ProfID} = p.\text{ProfID})) \}$$
> →
> $$\{ p.\text{PName} \mid p \in \text{Professor} \land \lnot \exists l \in \text{Lecture} (l.\text{Title} \text{ begins with }\text{'data'} \land \lnot \exists g \in \text{gives} (g.\text{LectNr} = l.\text{LectNr} \land g.\text{ProfID} = p.\text{ProfID})) \}$$

> [!question]- 7. Why do we write "$\text{Credits} = 4 \Rightarrow \text{attended}$" and not "$\text{Credits} = 4 \land \text{attended}$" inside $\forall$?
> With $\land$ every lecture would need 4 credits. $\Rightarrow$ makes the condition **trivially true for other lectures**.

> [!question]- 8. Which languages have the same expressive power?
> **RA, safe tuple calculus, safe domain calculus.**

> [!question]- 9. Students who have an exam with **every** professor who gives a lecture they attend. (Hard: two $\forall$ levels.)
> $$\{ s \mid s \in \text{Student} \land \forall a \in \text{attends} (a.\text{MatrNr} = s.\text{MatrNr} \Rightarrow \forall g \in \text{gives} (g.\text{LectNr} = a.\text{LectNr} \Rightarrow \exists e \in \text{Examination} (e.\text{MatrNr} = s.\text{MatrNr} \land e.\text{ProfID} = g.\text{ProfID}))) \}$$

## ✅ Can I…?
- [ ] write atoms and formulas correctly, with bound and free variables
- [ ] write "at least one" queries with nested $\exists$ along the keys
- [ ] write "all" queries with $\forall$, and "all … with property" with $\forall$ + $\Rightarrow$
- [ ] eliminate $\forall$ and $\Rightarrow$ step by step with the rules
- [ ] explain safety with the professor example, and the expressive power result

## 🔗 Sources
Slides: [db2627_rel.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Lect/db2627_rel.pdf) (tuple calculus part) and [db2627_sql.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Lect/db2627_sql.pdf) (quantifier slides) · Sheets 4, 5 · Previous: [[DB 02 Relational Model and Relational Algebra]] · Next: [[DB 04 SQL Basics]] · Patterns: [[DB Query Patterns]] · Plan: [[00 DB Plan]]
