---
title: Relational Tuple Calculus (explained from zero)
aliases:
  - DB 03 Clueless
course: Databases
code: DB 03
type: clueless
companion-to: "[[DB 03 Relational Tuple Calculus]]"
assumes: DB 01–02, original and Clueless versions
up: "[[00 DB Plan]]"
prev: "[[DB 02 Relational Model and Relational Algebra - Clueless]]"
next: "[[DB 04 SQL Basics - Clueless]]"
tags:
  - db
  - clueless
---

# DB 03 — Relational Tuple Calculus, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[DB 03 Relational Tuple Calculus]] · **Assumes you know:** DB 01–02 (tables as relations, tuples, the university schema, sets, $\land$ $\lor$ $\lnot$, vacuous truth).
> 1. Read **[[#0. New tools for this lecture|§0]]** first: this lecture is written in **logic**. The few logic tools it uses are explained there with everyday sentences.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown symbol? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[DB 02 Relational Model and Relational Algebra - Clueless]] · Next: [[DB 04 SQL Basics - Clueless]]

---

## 0. New tools for this lecture

### 0.1 "The set of all … such that …"
- Mathematicians describe a set by a **rule** instead of listing it: $\{ x \mid x \text{ is an even number below } 10 \}$ = "the set of all $x$ **such that** $x$ is an even number below 10" = $\{0, 2, 4, 6, 8\}$.
- The vertical bar $\mid$ reads "**such that**" (or "for which"). Left of it: what goes into the result. Right of it: the condition.
- Tuple calculus writes every query this way: $\{ t \mid P(t) \}$ = "all rows $t$ for which the condition $P$ holds".

### 0.2 Truth tables: when is a combined sentence true?
"T" = true, "F" = false. $P$ and $Q$ are any two statements.

| $P$ | $Q$ | $\lnot P$ (not) | $P \land Q$ (and) | $P \lor Q$ (or) | $P \Rightarrow Q$ (if … then) |
|---|---|---|---|---|---|
| T | T | F | T | T | T |
| T | F | F | F | T | **F** |
| F | T | T | F | T | T |
| F | F | T | F | F | T |

- **$\lor$ is the inclusive "or"**: true if at least one side is true (both is fine).
- **$P \Rightarrow Q$ ("if $P$, then $Q$")** is only **false** when $P$ is true and $Q$ is false. Picture a promise: "**If** it rains, **then** I'll bring an umbrella." You only broke the promise if it rained and you had no umbrella. If it didn't rain, the promise holds whatever you did. That's why the last two rows are true; it's the vacuous truth of DB 02 [[#0.4 Bound and free variables|§0.4]] again.

### 0.3 Quantifiers: "there is" and "for all"
- $\exists$ ("**there exists**", a mirrored E): $\exists x \in R\,(P(x))$ = "**there is at least one** row $x$ in $R$ for which $P$ holds". Example: "there is a student in this room who speaks Spanish".
- $\forall$ ("**for all**", an upside-down A): $\forall x \in R\,(P(x))$ = "**every** row $x$ in $R$ satisfies $P$". Example: "every student in this room has a phone".
- Over an **empty** $R$: $\exists$ is **false** (there's nobody to be the example), $\forall$ is **true** (vacuous truth).

### 0.4 Bound and free variables
- A **variable** is a placeholder name for "some row", like $s$ for "some student".
- When a quantifier introduces it ($\exists a \in \text{attends}\,(\dots)$), the variable is **bound**: it only lives inside those brackets, like a local helper.
- A variable that no quantifier introduces is **free**. In a query $\{ t \mid P(t) \}$ the result variable $t$ is the **only** free one: it's the thing the query is "about".

### 0.5 Two more symbols
- $\equiv$ = "**is equivalent to**": both sides are always true or false together, so you can swap one for the other.
- $\varphi$ ("phi") in the original's atom table stands for **any comparison**: $=, \neq, <, \leq, >, \geq$.
- Formulas spread over several lines (the `aligned` blocks) are just long formulas broken up for readability.

---

## The two opening boxes, decoded
- **Big picture:** **relational calculus** is the **declarative** way of asking ([[DB 01 Introduction#4. Declarative vs. imperative queries|DB 01 §4]]): you describe **what the result rows look like** with a logical condition, not which operators to run. It's written in **first-order predicate logic** (the standard logic of mathematics: statements with "and/or/not", "there is", "for all"). It's the **theory behind SQL**.
  There are two versions: **tuple calculus**, where variables stand for **whole rows** (this note), and **domain calculus**, where variables stand for **single values** (not in this course).
  The core skills: express "at least one" with **$\exists$** (that's how joins look here), express "all" with **$\forall$** (that's division, DB 02 §3.8), and rewrite **$\forall$ as $\lnot\exists\lnot$**, because SQL has no "for all", only "exists" (DB 06).
- **Exam focus:** writing queries for the university tables; the rewrite rules; **safety**; and which languages are equally powerful.

---

## 1. Syntax ("syntax" = the rules for what may be written)

### 1.1 Queries
- $\{ t \mid P(t) \}$: $t$ is a **tuple variable** (it stands for one row at a time), $P$ is a **formula** (a condition). The answer is every row that makes $P$ true.
- Write $t.A$ to return only column $A$ of those rows: $\{ s.\text{SName} \mid \dots \}$ = "just the names".
- Several variables can appear in the result: $\{ s.\text{SName}, l.\text{Title} \mid \dots \}$ = pairs of a student name and a lecture title.

### 1.2 Atoms: the smallest conditions

| Atom | Plain meaning |
|---|---|
| $s \in R$ | "$s$ is a row of table $R$" |
| $s.A \;\varphi\; t.B$ | compare column $A$ of row $s$ with column $B$ of row $t$, e.g. $s.\text{MatrNr} = a.\text{MatrNr}$ |
| $s.A \;\varphi\; c$ | compare a column with a fixed value (a **constant**), e.g. $p.\text{RoomNr} = 201$ |

### 1.3 Formulas: building bigger conditions
Like building sentences from words:
- Every atom is a formula.
- Put "not" in front ($\lnot P$) or brackets around ($(P)$): still a formula.
- Join two formulas with and ($\land$), or ($\lor$), if-then ($\Rightarrow$): still a formula.
- Put a quantifier in front ($\exists t \in R\,(P)$ or $\forall t \in R\,(P)$): still a formula.

**Quantifiers bind variables** ([[#0.4 Bound and free variables|§0.4]]). In a finished query, only the result variable stays free.

**The two slide examples, decoded:**
- $\{ p \mid p \in \text{Professor} \land p.\text{RoomNr} = 201 \}$ = "all rows $p$ that are professors **and** whose room is 201".
- **Students attending at least one lecture of Prof. Schmitt:** read it from the outside in:
  - $s \in \text{Student}$: "$s$ is a student,
  - $\land\ \exists a \in \text{attends}\,(s.\text{MatrNr} = a.\text{MatrNr}$ …: and there is an attends row $a$ with $s$'s student number,
  - $\land\ \exists g \in \text{gives}\,(a.\text{LectNr} = g.\text{LectNr}$ …: and there is a gives row $g$ for that lecture,
  - $\land\ \exists p \in \text{Professor}\,(p.\text{ProfID} = g.\text{ProfID} \land p.\text{PName} = \text{'Schmitt'})$: and there is a professor $p$ who is that lecture's professor and is called Schmitt."
  - Each "there is" steps to the next table along a **shared ID column**, like stepping stones: Student → attends (MatrNr) → gives (LectNr) → Professor (ProfID). That chain is exactly what joins did in DB 02.

---

## 2. Transformation rules
Rules for rewriting a condition into another one that **means the same** ($\equiv$). Each has an everyday version:

| Rule | Everyday version |
|---|---|
| $\forall t \in R\,(P(t)) \equiv \lnot(\exists t \in R\,(\lnot P(t)))$ | "**Everyone** passed" = "there is **nobody** who did **not** pass" |
| $\exists t \in R\,(P(t)) \equiv \lnot(\forall t \in R\,(\lnot P(t)))$ | "**Someone** speaks Spanish" = "it's **not** true that **everyone** does **not** speak Spanish" |
| $\lnot(P \lor Q) \equiv \lnot P \land \lnot Q$ (De Morgan) | "It's **not** (raining **or** snowing)" = "it's **not** raining **and** it's **not** snowing" |
| $\lnot(P \land Q) \equiv \lnot P \lor \lnot Q$ (De Morgan) | "**Not** (rich **and** famous)" = "**not** rich, **or** **not** famous (or both)" |
| $P \Rightarrow Q \equiv \lnot P \lor Q$ | "**If** it rains, **then** umbrella" = "it does**n't** rain, **or** there's an umbrella". Check with [[#0.2 Truth tables when is a combined sentence true?\|§0.2]]: both are false only when it rains without an umbrella |

**De Morgan** is the name of the mathematician the two "not" rules are named after. $P$ and $Q$ can be any formulas, however long.

**Worked rewrite 1: "students who attend all lectures".**
1. With $\forall$: "$s$ is a student, and **for every** lecture $l$ there is an attends row linking $s$ and $l$."
2. Apply the first rule: "$s$ is a student, and there is **no** lecture $l$ for which there is **no** such attends row."
3. That "no … no …" sentence is exactly the **double `not exists`** you'll write in SQL in DB 06.

**Worked rewrite 2: "students who attend all lectures with 4 credits".** Step by step:
1. "For every lecture $l$: **if** $l$ has 4 credits, **then** $s$ attends it." ($\forall$ with $\Rightarrow$)
2. $\forall \to \lnot\exists\lnot$: "There is no lecture $l$ for which **not** (if 4 credits then attended)."
3. Implication rule: "if 4 credits then attended" becomes "**not** 4 credits, **or** attended".
4. De Morgan on "**not** (not 4 credits **or** attended)" gives "4 credits **and not** attended".
5. Result: "**There is no** lecture with 4 credits that $s$ does **not** attend." The condition "Credits = 4" has moved into the outer "there is no".

**Why $\Rightarrow$ and not $\land$?** "For every lecture: it has 4 credits **and** $s$ attends it" demands that **every lecture in the whole table** has 4 credits, which is false as soon as one 5-credit lecture exists, so nobody qualifies. "For every lecture: **if** it has 4 credits **then** $s$ attends it" is automatically true for all the other lectures (false "if" → true promise, [[#0.2 Truth tables when is a combined sentence true?|§0.2]]), so it only really checks the 4-credit ones.

---

## 3. Safety and expressive power

**Safety.**
- Some queries have **infinitely many** answers. $\{ n \mid \lnot(n \in \text{Professor}) \}$ = "everything that is **not** a professor row": every number, every word, every possible row in the universe. No computer can list that, so it's **unsafe**.
- **The domain of a formula** = all **constants** written in it + all **values that appear in the tables it uses**. That's the finite "material" the query can work with.
- **Safe** = the result only contains values from that domain (it's a **subset** of the domain). **Only safe queries are allowed.**
- Practical rule: tie every result variable to a table with a positive "$t \in R$". "Not a professor" is fine as an *extra* condition ("students who are not professors"), never as the only one.

**Expressive power** = which questions a language can ask at all.
- Three languages can ask **exactly the same** questions: relational algebra (DB 02), **safe** tuple calculus (this note), and **safe** domain calculus (not in this course). Any query in one can be translated into the others.
- A language that can ask at least all of these is called **relationally complete**. SQL is.

---

## 4. The worked sheets, decoded
The schema is the university schema from [[DB 02 Relational Model and Relational Algebra#1.2 Keys|DB 02 §1.2]].

**Sheet 4, ex. 2:**
- **a) Name of student 4711:** "the names of rows $s$ that are students and have MatrNr 4711". A single table, no quantifier needed.
- **b) Students with at least one exam:** "students $s$ for which **there is** an Examination row with $s$'s MatrNr". "At least one" → $\exists$.
- **c) Students attending a 6-credit lecture:** two stepping stones: there is an attends row for $s$, **and inside it** there is a lecture with that LectNr and 6 credits.

**Sheet 5, ex. 1:**
- **a) Passed "databases" with 2.0 or better:** there is an exam of $s$ with grade ≤ 2.0, and inside it, that exam's lecture has the title 'databases'. (German grades: lower = better.)
- **b) Names that are both a professor's and a student's:** "professor names $p$.PName for which **there is** a student with the same name". Returning $p$.PName is enough, since it's equal to the student's name anyway.
- **c) Students attending all lectures:** first with $\forall$, then rewritten with $\lnot\exists\lnot$ exactly like worked rewrite 1 in [[#2. Transformation rules|§2]].

**The recipe box, explained:**
1. Start with the result variable tied to its table: $\{ s.\text{SName} \mid s \in \text{Student} \land \dots \}$.
2. For every other table you need, add "**there is** a row $x$ in that table such that (its ID matches the previous one **and** …)", nested one inside the other along the shared columns.
3. Fixed values (like 'databases' or 6) go **inside** the $\exists$ of the table they belong to.
4. "**all** X" → $\forall x \in X\,(\dots)$; "all X **with property p**" → $\forall x \in X\,(p \Rightarrow \dots)$ (because of the $\Rightarrow$-vs-$\land$ lesson in [[#2. Transformation rules|§2]]).
5. "**no** / **never**" → $\lnot\exists$ ("there is no …").

---

## ✍️ The practice questions, decoded
1. **$\{ t \mid P(t) \}$ and free variables** → [[#0.1 "The set of all … such that …"|§0.1]], [[#0.4 Bound and free variables|§0.4]].
2. **The three kinds of rules** → the table in [[#2. Transformation rules|§2]].
3. **"Everything that's not a professor"** → unsafe, infinite ([[#3. Safety and expressive power|§3]]).
4. **Titles of Prof. Hahm's lectures** → result variable $l$ in Lecture; there is a gives row for $l$; inside it, there is a professor with that ProfID and name Hahm. Same stepping-stone shape as Schmitt's example in [[#1.3 Formulas building bigger conditions|§1.3]].
5. **Students attending no lecture** → "students for which there is **no** attends row with their number" ($\lnot\exists$).
6. **Professors giving all lectures whose title begins with "data"** → "for every lecture: **if** its title begins with 'data', **then** there's a gives row linking it to $p$"; rewritten like worked rewrite 2: "there's **no** 'data…' lecture that $p$ does **not** give".
7. **$\Rightarrow$ vs. $\land$ inside $\forall$** → the end of [[#2. Transformation rules|§2]].
8. **Equally powerful languages** → [[#3. Safety and expressive power|§3]].
9. **The hard one, two "for all" levels:** "for every attends row **of this student** (if it's $s$'s), and for every professor giving **that** lecture (if it's that lecture), there is an exam of $s$ with that professor". Each "of this …" restriction becomes an "if … then" ($\Rightarrow$), exactly like the 4-credit filter in [[#2. Transformation rules|§2]].

## ✅ The "Can I…?" list, decoded
Atoms, formulas, free/bound → [[#0.4 Bound and free variables|§0.4]], [[#1. Syntax ("syntax" = the rules for what may be written)|§1]] · "at least one" with nested $\exists$ → [[#1.3 Formulas building bigger conditions|§1.3]], [[#4. The worked sheets, decoded|§4]] · "all" with $\forall$ and $\Rightarrow$ → [[#2. Transformation rules|§2]] · rewriting → [[#2. Transformation rules|§2]] · safety and expressive power → [[#3. Safety and expressive power|§3]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| $\{ t \mid P(t) \}$ | all rows $t$ such that condition $P$ holds |
| $\mid$ | "such that" |
| $\exists$ | there exists (at least one) |
| $\forall$ | for all |
| $\Rightarrow$ | if … then (false only when "if" is true and "then" is false) |
| $\equiv$ | is equivalent to (means the same) |
| $\varphi$ | placeholder for any comparison ($=, \neq, <, \leq, >, \geq$) |
| $t.A$ | column $A$ of row $t$ |
| Atom | smallest condition: membership or one comparison |
| Bound / free variable | introduced by a quantifier / not; the result variable is free |
| Constant | a fixed value written in the query (201, 'Schmitt') |
| De Morgan rules | "not (A or B)" = "not A and not B", and the mirror rule |
| Domain calculus | calculus with variables for single values (not in this course) |
| Domain of a formula | all constants in it + all values in the tables it uses |
| Expressive power | which questions a language can ask |
| First-order predicate logic | the standard logic with and/or/not, "there is", "for all" |
| Formula | a condition built from atoms, connectives and quantifiers |
| Quantifier | $\exists$ or $\forall$ |
| Relationally complete | at least as powerful as relational algebra |
| Safe / unsafe query | finite result from the formula's domain / possibly infinite |
| Syntax | the rules for what may be written |
| Truth table | list of when a combined statement is true |
| Tuple calculus | calculus with variables for whole rows |
| Tuple variable | a placeholder standing for one row at a time |

---
➡️ Now open [[DB 03 Relational Tuple Calculus]] and read it from the top. Next companion: [[DB 04 SQL Basics - Clueless]]
