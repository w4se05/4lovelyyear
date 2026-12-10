---
title: Relational Model and Relational Algebra (explained from zero)
aliases:
  - DB 02 Clueless
course: Databases
code: DB 02
type: clueless
companion-to: "[[DB 02 Relational Model and Relational Algebra]]"
assumes: "[[DB 01 Introduction - Clueless]] and [[DB 01 Introduction]]"
up: "[[00 DB Plan]]"
prev: "[[DB 01 Introduction - Clueless]]"
next: "[[DB 03 Relational Tuple Calculus - Clueless]]"
tags:
  - db
  - clueless
---

# DB 02 — Relational Model and Relational Algebra, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[DB 02 Relational Model and Relational Algebra]] · **Assumes you know:** DB 01 (database, DBMS, tables, schema, declarative vs. imperative).
> 1. Read **[[#0. New tools for this lecture|§0]]** first: this lecture is written in the language of **sets** and uses Greek letters as operator names. Both are explained there.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word or symbol? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[DB 01 Introduction - Clueless]] · Next: [[DB 03 Relational Tuple Calculus - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Sets
- A **set** is a collection of different things, written in curly brackets: $\{1, 2, 3\}$.
- **No order:** $\{1, 2, 3\}$ and $\{3, 1, 2\}$ are the same set.
- **No duplicates:** an element is either in or out. Writing $\{1, 1, 2\}$ just means $\{1, 2\}$.
- A **bag** (also **multiset**) is like a set, but duplicates **are** allowed and counted: the bag $\{1, 1, 2\}$ has three elements. (Important later: SQL works with bags, §3.1.)

### 0.2 Set symbols you'll see

| Symbol | Read it as | Example |
|---|---|---|
| $x \in A$ | $x$ **is an element of** $A$ | $2 \in \{1, 2, 3\}$ |
| $A \subseteq B$ | $A$ is a **subset** of $B$: everything in $A$ is also in $B$ | $\{1, 2\} \subseteq \{1, 2, 3\}$ |
| $A \cup B$ | **union**: everything in $A$ **or** $B$ (or both) | $\{1, 2\} \cup \{2, 3\} = \{1, 2, 3\}$ |
| $A \cap B$ | **intersection**: everything in **both** | $\{1, 2\} \cap \{2, 3\} = \{2\}$ |
| $A \setminus B$ | **difference**: in $A$ but **not** in $B$ | $\{1, 2\} \setminus \{2, 3\} = \{1\}$ |
| $\emptyset$ | the **empty set** (nothing in it) | $\{1\} \cap \{2\} = \emptyset$ |
| $\lvert A \rvert$ | the **number of elements** of $A$ | $\lvert\{a, b, c\}\rvert = 3$ |

### 0.3 Tuples and the Cartesian product
- A **tuple** is an **ordered** list of values in round brackets: $(1, \text{Becker}, \text{1990-10-12})$. Unlike a set, the order matters: position 1 is the number, position 2 the name…
- The **Cartesian product** $A \times B$ = **all possible pairs** taking one element from $A$ and one from $B$:
$$\{1, 2\} \times \{x, y\} = \{(1, x), (1, y), (2, x), (2, y)\}$$
  It has $\lvert A \rvert \cdot \lvert B \rvert$ elements (here $2 \cdot 2 = 4$). With three sets you get triples, and so on.

### 0.4 Logic symbols
- $\land$ = **and** · $\lor$ = **or** · $\lnot$ = **not**.
- Comparisons: $=$ equal · $\neq$ not equal · $<$ less than · $\leq$ less or equal · $>$ · $\geq$.
- "**iff**" = "if and only if": both directions hold.
- **Vacuous truth:** a sentence "**all** X have property P" is automatically **true** when there are **no** X at all. "All elephants in this room are pink" is true if there are no elephants in the room. You'll need this for division (§3.8).

### 0.5 Greek letters and small subscripts
Relational algebra names its operators with Greek letters. The small text written **below and to the right** of the letter (the **subscript**) gives the operator's details: which columns, which condition.

| Symbol | Letter | Operator |
|---|---|---|
| $\pi$ | pi | projection (choose columns) |
| $\sigma$ | sigma | selection (choose rows) |
| $\rho$ | rho | rename |
| $\theta$ | theta | stands for "some comparison" (in θ-join) |
| $\bowtie$ | "bowtie" | join |
| $\div$ | division sign | division |

So $\pi_{\text{Name}}(\text{Student})$ reads: "projection on the column Name, applied to the table Student".

### 0.6 Data types
Each column holds one kind of value, its **data type**: **integer** (whole numbers), **string** (text), **date**, and in SQL **varchar(80)** = text of up to 80 characters ("variable-length characters").

---

## The two opening boxes, decoded
- **Big picture:** the **relational model** was invented by **E. F. Codd** in the 1970s (he got the **Turing Award** for it, the "Nobel prize of computing"). It stores **everything as tables**, which it calls **relations**. A relation is a **set** of rows, so ([[#0.1 Sets|§0.1]]) rows have **no order** and there are **no duplicate rows**.
  **Relational algebra (RA)** is a query language made of a few **operators** (like + and × in arithmetic, but for tables). Each operator takes tables in and gives a table out; that property is called **closed**, and it means you can **nest** operators (feed one's result into the next), like $(2 + 3) \times 4$. RA is **imperative** ([[DB 01 Introduction#4. Declarative vs. imperative queries|DB 01 §4]]): it describes *how*, step by step. DBMSs use it internally for **query plans** (their step-by-step plan for answering a question).
- **Exam focus:** computing RA expressions by hand on small tables (with three traps: projection deletes duplicates; a natural join without shared column names becomes a cross product; outer joins fill gaps with NULL), writing RA queries for the university tables, and division ("for all") including the empty-divisor case.

---

## 1. The relational model

### 1.1 Terms
Look at the student table in the original. In relational words:
- The **relation** is the whole table, named Student.
- **Schema** = the table's **structure**: its name plus each column's name and type. Written **sch(R)** or with a curly letter $\mathcal{R}$ ("the attribute set of R"). In "pseudo-code" (a readable, not-quite-real programming notation): `Student(MatrNr: integer, Name: string, Birthday: date)`.
- **Instance** = the table's **current content**: the rows in it right now. The schema stays the same for years; the instance changes every time a student enrols.
- **Tuple** = one **row**. **Attribute** = one **column**.
- **Domain** of an attribute = its type = the set of allowed values: dom(MatrNr) = all integers.
- **Cardinality** = the number of rows (tuples) in the relation.

**The formal definition**, explained: $R \subseteq D_1 \times D_2 \times \dots \times D_n$.
- $D_1 \times \dots \times D_n$ is the Cartesian product ([[#0.3 Tuples and the Cartesian product|§0.3]]) of the column types: **every possible row** you could ever write (every integer with every string with every date).
- The relation is a **subset** ([[#0.2 Set symbols you'll see|§0.2]]) of that: the rows that **actually exist**.
- So: Student ⊆ integer × string × date = "the student table is some selection of (number, text, date) triples".

### 1.2 Keys
- A **key** is a set of columns whose values **identify a row uniquely**: no two rows can share the same values there. MatrNr is a key of Student: every student has a different number.
- It must also be **minimal**: if you remove any column from it, it stops identifying rows. {MatrNr, Name} also identifies rows, but you could drop Name and still identify them, so it's **not minimal** → not a key, just a **superkey** (a set that *contains* a key).
- A table can have several keys (e.g. MatrNr, and maybe an email column) = the **candidate keys**. The designer picks **one** as the **primary key** and **underlines** it in the schema: Student(<u>MatrNr</u>, Name, Birthday).

**The exercise schema, explained** (you'll use these six tables in every DB note):
- **Student**(<u>MatrNr</u>, SName, Birthday, Semester): one row per student. SName = student's name; Semester = how many semesters they've studied.
- **Lecture**(<u>LectNr</u>, Title, Credits): one row per lecture. **Credits** = how much the course counts towards the degree (ECTS points).
- **Professor**(<u>ProfID</u>, PName, RoomNr): one row per professor.
- **attends**(<u>MatrNr, LectNr</u>): "student X attends lecture Y". **Both together** are the key: a student attends many lectures and a lecture has many students, but each *pair* is listed only once.
- **gives**(ProfID, <u>LectNr</u>): "professor X gives lecture Y". Only LectNr is the key, because **each lecture has exactly one professor**: a LectNr can't appear twice.
- **Examination**(ProfID, <u>LectNr, MatrNr</u>, Grade): "professor X examined student Z in lecture Y with this grade". Key LectNr + MatrNr: **one exam per student per lecture**. (German grades: 1.0 is best, 4.0 just passed.)

### 1.3 Defining and filling tables in SQL (DDL and DML)
- **DDL** (*Data Definition Language*) = the part of SQL that **defines structure** (schemas, rules). **DML** (*Data Manipulation Language*) = the part that **changes content** (add, change, delete rows).
- The original's code, line by line:
  - `create table Professor (` … `);` = "create a new table named Professor with these columns:"
  - `PersID integer,` = a column PersID holding whole numbers; `Name varchar(80),` = a column for text up to 80 characters; `RoomNr integer` = room number as a whole number.
  - `insert into Professor values (123456, 'Schmidt', 012);` = "add one row to Professor with these values, in column order". Text goes in **single quotes**. (As an integer, `012` is simply stored as 12.)
- Full SQL comes in DB 04.

---

## 2. Query languages
- **Relational algebra:** **imperative**: you chain operators in a definite order ("first select these rows, then join, then pick columns"). DBMSs use it **inside** as their execution plan. "Set-oriented and closed": operators work on whole tables at once, and every result is again a table.
- **Relational calculus:** **declarative**: you describe the **conditions** the result must satisfy, not the steps. It's the **theory behind SQL**. Its "tuple" version is DB 03.

---

## 3. Relational algebra operators
Every example below works on small tables; picture them on paper.

### 3.1 Projection $\pi$: choose columns
- $\pi_{A_1, \dots, A_n}(R)$ = keep only the listed columns $A_1 … A_n$ of $R$ and throw the other columns away. Like covering columns of a spreadsheet with paper.
- **The warning box:** because a relation is a **set**, the result may not contain the same row twice. If two students share the birthday 1992-07-30, $\pi_{\text{Birthday}}(\text{Student})$ lists that date **once**. **SQL behaves differently**: it uses **bags** ([[#0.1 Sets|§0.1]]) and keeps both copies, unless you write `distinct` (DB 04).

### 3.2 Selection $\sigma$: choose rows
- $\sigma_p(R)$ = keep only the rows for which the condition $p$ (the **predicate**) is true. Like a filter.
- Conditions use the comparisons and $\land$, $\lor$, $\lnot$ from [[#0.4 Logic symbols|§0.4]].
- **The example:** $\sigma_{\text{MatrNr} \leq 3 \,\land\, \text{Birthday} > \text{1991-01-01}}(\text{Student})$ = "rows where MatrNr is at most 3 **and** the birthday is after 1 January 1991". Becker (born 1990) fails the date; Graf (1992) and Schulze (1991-03-24) pass.

### 3.3 Cross product $\times$
- $R_1 \times R_2$ = glue **every** row of $R_1$ to **every** row of $R_2$ (the Cartesian product of [[#0.3 Tuples and the Cartesian product|§0.3]], applied to rows). The result has $\lvert R_1 \rvert \cdot \lvert R_2 \rvert$ rows and all columns of both.
- Most of these combinations are **nonsense** (a lecture next to a professor who doesn't teach it). So a product is usually followed by a selection that keeps the matching pairs. That combination is so common it has its own operator: the join.

### 3.4 Joins $\bowtie$
- **A join = a cross product followed by a selection**:
$$R_1 \bowtie_{R_1.A_i = R_2.A_j} R_2 = \sigma_{R_1.A_i = R_2.A_j}(R_1 \times R_2)$$
  Read: "combine every row of $R_1$ with every row of $R_2$, but keep only the pairs where column $A_i$ of $R_1$ equals column $A_j$ of $R_2$". The dot notation `R1.Ai` means "column Ai of table R1".
- Why a separate operator? Because it's used constantly, and a DBMS can compute it **far faster** than really building the whole product first.

**Three kinds of joins:**
- **Theta join** ($\theta$-join): the condition can use **any** comparison ($=, \neq, <, \leq, >, \geq$).
- **Equi-join**: the condition uses **only equality** ($=$).
- **Natural join** $R \bowtie S$ (no subscript): automatically matches on **all columns that have the same name** in both tables, and keeps that column only **once** (the duplicate copy is projected away). The condition is **implicit** (not written).

**The original's examples:**
- $\text{Lecture} \bowtie_{\text{ProfPersID} = \text{PersID}} \text{Professor}$: pair every lecture with the professor whose PersID equals the lecture's ProfPersID → each lecture with its professor.
- For a natural join the names must match, so first **rename** (§3.5) ProfPersID to PersID: $\rho_{\text{PersID} \leftarrow \text{ProfPersID}}(\text{Lecture}) \bowtie \text{Professor}$. (The arrow reads "PersID becomes the new name of ProfPersID".)
- Joins are **commutative** (the order of the two tables doesn't matter, like $2 + 3 = 3 + 2$) and **associative** (with three tables, it doesn't matter which pair you join first, like $(2 + 3) + 4 = 2 + (3 + 4)$). So $\text{Student} \bowtie \text{attends} \bowtie \text{Lecture}$ is clear without brackets: every student with each lecture they attend.

**The natural-join traps:**
- **No shared column names** → nothing to match on → **every** row pairs with every row → it's just a **cross product**.
- **All columns shared** → a row only pairs with an identical row → the result is the rows in both = an **intersection**.
- **Accidentally shared names** (e.g. both Assistant and Professor have a column "Name") → the join wrongly demands equal names → rename first.

### 3.5 Rename $\rho$
- $\rho_{\text{new} \leftarrow \text{old}}(R)$ = the same table with a column renamed. Used to avoid name clashes or to make names match.
- The original's long formula: Assistant(PersID, Name, Area, Boss) and Professor(PersID, Name, RoomNr) share two column names. Rename Assistant's to APersID and AName, Professor's to PPersID and PName, and then join with the condition Boss = PPersID → each assistant next to their boss professor, with no clashing names.

### 3.6 Outer joins
- A normal (**inner**) join **drops** rows that find no partner. Those partnerless rows are called **"dangling" tuples**.
- An **outer join keeps them** and fills the missing columns with **NULL** (shown as –). **NULL** = "**no value here**": not zero, not empty text, just *nothing*.
- **Left** outer join ⟕ keeps the dangling rows of the **left** table; **right** ⟖ those of the **right** table; **full** ⟗ those of **both**.

**The L and R example, explained:** L's row (a1, b1, c1) and R's row (c1, d1, e1) share C = c1 → they join. L's (a2, b2, c2) finds no c2 in R → dangling. R's (c3, d2, e2) finds no c3 in L → dangling.
- Inner: only the matched row.
- Left: + (a2, b2, c2, –, –). Right: + (–, –, c3, d2, e2). Full: both.

### 3.7 Set operations $\cup$ $\cap$ $\setminus$
- They work like in [[#0.2 Set symbols you'll see|§0.2]], with rows as the elements.
- **Prerequisite: compatible schemas.** Both tables need the **same number of columns** and matching **types** column by column. You can't sensibly unite a table of names with a table of dates. (If only the column names differ, rename.)
- **The Prof1/Prof2 example:** union = all three professors (Schmitt only once); intersection = (1, Schmitt), the row in both; difference Prof1 \ Prof2 = (2, Maier), in the first but not the second.

### 3.8 Division $\div$: the "for all" operator
**The question it answers:** "which students attend **all** lectures?", "which suppliers deliver **every** part?"

**The definition box, in plain words:**
- **Prerequisite:** the divisor's columns must be **among** the dividend's columns ($\mathcal{R}_2 \subseteq \mathcal{R}_1$). E.g. attends(MatrNr, LectNr) ÷ a list of LectNr.
- **The result** has the **remaining** columns ($\mathcal{R}_1 \setminus \mathcal{R}_2$; here MatrNr). A value $t$ is in the result **iff** ([[#0.4 Logic symbols|§0.4]]): for **each** row $v$ of the divisor, the dividend contains the combination ($t$ together with $v$).
- In words: keep the students who appear in attends **together with every** lecture in the divisor list.

**The formula, in five steps** (the original's "read it as" list, with a picture: a teacher checks who handed in all homework):
$$R_1 \div R_2 = \pi_{\mathcal{R}_1 \setminus \mathcal{R}_2}(R_1) \setminus \pi_{\mathcal{R}_1 \setminus \mathcal{R}_2}\big( (\pi_{\mathcal{R}_1 \setminus \mathcal{R}_2}(R_1) \times R_2) \setminus R_1 \big)$$
1. $\pi_{\mathcal{R}_1 \setminus \mathcal{R}_2}(R_1)$: list all **candidates** (every student in the class).
2. $\times\, R_2$: write down what a **perfect record** would look like (every student paired with every homework).
3. $\setminus\, R_1$: cross out what was **really handed in**. What remains = the **missing** submissions.
4. Project that onto the candidate column: the students with **at least one missing** piece.
5. All candidates **minus** those = the students who handed in **everything**.

**The slides' example, explained:** attends = (1,1) (1,2) (2,1) (2,3) (3,1) (3,2) (3,3), i.e. student 1 attends lectures 1 and 2; student 2 attends 1 and 3; student 3 attends 1, 2 and 3.
- Divisor {1, 2}: student 1 ✓, student 2 lacks 2 ✗, student 3 ✓ → {1, 3}.
- Divisor {1, 3}: student 1 lacks 3 ✗ → {2, 3}.
- Divisor {1, 2, 3}: only student 3 → {3}.
- **Empty divisor** $\emptyset$: "attends all lectures of an empty list" is **vacuously true** ([[#0.4 Logic symbols|§0.4]]) for **everyone** → {1, 2, 3}. That's the trap the exam likes.
- The formula for divisor {1, 2}: candidates {1, 2, 3}; perfect record = (1,1) (1,2) (2,1) (2,2) (3,1) (3,2); minus attends → only (2,2) is missing; its student {2}; {1, 2, 3} \ {2} = {1, 3}. ✓

**The second example**, $R(A, B, C) \div S(B, C)$: the result keeps column A. An A qualifies if R contains **both** (A, 2, 2) and (A, 2, 3). A = 1 has both ✓, A = 2 has (2,2,2) but not (2,2,3) ✗, A = 3 has both ✓ → {1, 3}. Dividing by T(C) = {2, 3} keeps columns A, B: an (A, B) pair qualifies if R has (A, B, 2) **and** (A, B, 3) → only (1, 2) and (3, 2).

---

## 4. The worked sheets, decoded

**Sheet 2, ex. 1:** small tables R(A,B), S(B,C), T1(C), S1(A,B) with letters as values; "$a < b < c …$" means letters are compared alphabetically.
- **a–c (projection):** pick columns; in **b**, the value b appears in two rows of R but is listed **once** (sets!). **c**: projecting on all columns gives R back unchanged.
- **d, e (selection):** keep rows with A = d; then rows with B = b, and of those only column A.
- **f:** 3 rows × 3 rows = **9** combinations. The result has both R.B and S.B, written with the table name in front to tell them apart.
- **g:** from those 9, keep the ones where R's A equals S's C.
- **h (natural join on B):** R's rows with B = b match S's two rows with B = b; R's (d, e) finds no B = e in S and disappears.
- **j, k:** no shared column names → cross products (trap 1 of §3.4).
- **l:** R and S1 have exactly the same columns → intersection: the only common row is (d, e) (trap 2).
- **m (θ-join with R.B < C):** keep pairs where R's B comes alphabetically before S's C: b < c and b < d work; e is after every C value, so (d, e) finds no partner.

**Sheet 3, ex. 1:**
- **a (full outer join):** the matched rows of h, plus R's dangling (d, e, –) and S's dangling (–, f, a).
- **b (union):** all rows of R and S1, with (d, e) only once → 5 rows. **c (difference):** R's rows that aren't in S1.
- **d (S ÷ T1):** which B appears with **both** C = b and C = c? B = b has c and d, but not b; B = f has only a → nobody → empty result.
- **e (S ÷ T2):** which B appears with both d and c? B = b ✓ → {b}.

**The RA queries on the university schema, decoded:**
- **2.2a** "Name and semester of student 4711": select the row ($\sigma_{\text{MatrNr}=4711}$), then keep two columns ($\pi_{\text{SName, Semester}}$).
- **3.2a** "Credits of 'databases'": select by title, project on Credits.
- **3.2b** "Students with at least one exam": natural join Student with Examination (they share MatrNr), so only students who appear in Examination survive; then take their names.
- **3.2c** "Students attending a 6-credit lecture": filter Lecture to 6 credits **first**, then join Student–attends–Lecture along the shared columns, then names.
- **4.1a** "All professor and student names in one column": union needs compatible schemas, so project each table to its name column and **rename** both to "Name" before $\cup$.
- **4.1b** "Passed 'databases' with 2.0 or better": filter Examination (Grade ≤ 2.0) and Lecture (title), join with Student, project names. (Remember: in German grades, *lower* is better.)
- **4.1c** "Names that are both a professor's and a student's name": the same renaming trick as 4.1a, but with $\cap$.
- **4.1d** "Students attending all lectures": $\text{attends} \div \pi_{\text{LectNr}}(\text{Lecture})$. The Lecture table must be **projected to LectNr first**, because the divisor's columns must all appear in attends, and attends has no Title or Credits.
- **4.1e** "Their names": join that result with Student and project the names.

**The method tip, explained:**
1. Find the tables that hold the data; connect them **along their keys** (the shared ID columns).
2. Filter ($\sigma$) **as early as possible**, directly on the table the condition concerns: smaller tables make every later step cheaper.
3. Choose the output columns ($\pi$) **at the very end**.
4. Translate the question's key word: "**all**" → $\div$; "both … and …" across different tables → $\cap$; "either … or …" → $\cup$; "**not / never**" → $\setminus$ (everyone minus those who do).

---

## ✍️ The practice questions, decoded
1. **The terms** → [[#1.1 Terms|§1.1–1.2]].
2. **Why π returns fewer rows than SQL** → §3.1: sets vs. bags.
3. **Inner, left, full outer join** → [[#3.6 Outer joins|§3.6]]. R's (2, y) finds no y in S → dangling; S's (z, 6) finds no z in R → dangling.
4. **Natural join becoming × or ∩** → §3.4 traps.
5. **Division with {2, 3} and with ∅** → §3.8: only student 3 has both 2 and 3; the empty divisor lets everyone through.
6. **The division formula** → §3.8, five steps.
7. **Titles of Prof. Hahm's lectures** → filter Professor by name, join through gives to Lecture, project Title.
8. **Students who attend no lecture** → all students' numbers **minus** the numbers appearing in attends ("never" → $\setminus$).
9. **Professors who examined every student of lecture 5** → "every" → division: the dividend lists (professor, student) exam pairs; the divisor lists the students of lecture 5.
10. **Union compatibility** → §3.7 and query 4.1a.

## ✅ The "Can I…?" list, decoded
Terms and keys → [[#1. The relational model|§1]] · `create table`, `insert` → [[#1.3 Defining and filling tables in SQL (DDL and DML)|§1.3]] · all operators → [[#3. Relational algebra operators|§3]] · natural-join traps → §3.4 · division → §3.8 · writing queries → [[#4. The worked sheets, decoded|§4]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| $\pi$ projection | keep only some columns |
| $\sigma$ selection | keep only rows matching a condition |
| $\times$ cross product | every row of one table with every row of the other |
| $\bowtie$ join | cross product + matching condition |
| $\rho$ rename | give a column a new name |
| $\cup$, $\cap$, $\setminus$ | union, intersection, difference |
| $\div$ division | the "for all" operator |
| ⟕ ⟖ ⟗ | left, right, full outer join |
| $\land$, $\lor$, $\lnot$ | and, or, not |
| $\in$, $\subseteq$, $\emptyset$ | element of, subset of, empty set |
| Associative / commutative | grouping / order doesn't change the result |
| Attribute | a column |
| Bag (multiset) | like a set, but duplicates allowed |
| Candidate key / primary key | any key / the chosen one (underlined) |
| Cardinality | number of rows |
| Cartesian product | all combinations |
| Closed (operators) | tables in, table out, so they can be nested |
| Codd, Turing Award | inventor of the relational model; top prize in computing |
| Compatible schemas | same number of columns, same types |
| Credits | how much a lecture counts toward the degree |
| Dangling tuple | a row without a join partner |
| DDL / DML | SQL for defining structure / for changing content |
| Domain | the set of allowed values of a column (its type) |
| Equi-join / theta join / natural join | equality only / any comparison / automatic on same-named columns |
| iff | if and only if |
| Inner / outer join | drops / keeps partnerless rows |
| Instance | the current content of a table |
| Key | minimal set of columns identifying each row |
| NULL | "no value here" |
| Predicate | the condition in a selection |
| Query plan | the DBMS's internal step-by-step plan |
| Relation | a table (a set of rows) |
| Relational algebra / calculus | step-by-step / condition-based query language |
| Schema, sch(R), $\mathcal{R}$ | the structure of a table / its set of columns |
| Set | collection without order or duplicates |
| Subscript | small text below an operator giving its details |
| Superkey | a column set that contains a key (not necessarily minimal) |
| Tuple | a row (an ordered list of values) |
| Vacuous truth | "all X are P" is true when there are no X |
| varchar(80), integer, string, date | text up to 80 chars, whole number, text, date |

---
➡️ Now open [[DB 02 Relational Model and Relational Algebra]] and read it from the top. Next companion: [[DB 03 Relational Tuple Calculus - Clueless]]
