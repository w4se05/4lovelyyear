---
title: 'Database Design 1–2: Design Phases, ER Model (entity, attribute, key, relationship, cardinalities, (min, max), roles, weak entities, generalization, aggregation), Design Decisions'
aliases:
  - DB 07
course: Databases
code: DB 07
type: note
lecture: 15–16
source: WS2627/Databases/Lect/db2627_design12.pdf (Database Design, parts 1–2)
sheet: none yet (sheet 8 is still SQL → see DB 06 §7)
status:
up: "[[00 DB Plan]]"
prev: "[[DB 06 SQL Quantifiers, Recursion, Modification and Views]]"
next:
clueless: "[[DB 07 ER Model and Conceptual Design - Clueless]]"
cards:
  - "[[DB-3 ER Model]]"
tags:
  - db
  - note
---

# DB 07 — ER Model and Conceptual Design

> [!nav] ↑ [[00 DB Plan|Plan]] · ← [[DB 06 SQL Quantifiers, Recursion, Modification and Views|DB 06]] · 🐣 [[DB 07 ER Model and Conceptual Design - Clueless|Clueless version]] · 🃏 [[DB-3 ER Model|Cards DB-3]]

> [!abstract] The big picture
> - So far the tables were **given**. Now the question is: **how do we get a good schema in the first place?** Database design runs in **phases**: requirements → **conceptual** design → **logical** design → **physical** design.
> - The tool for the conceptual phase is the **Entity-Relationship model (ER model)**: you draw the **things** of the domain (entities), their **properties** (attributes, keys) and how they are **connected** (relationships, with **cardinalities**).
> - An ER schema is **graphical**, so you can discuss it with users, and it can be **translated almost mechanically** into relations (that mapping comes next lecture).
> - Special constructs: **roles** (recursive relationships), **weak entities** (no own key), **generalization** (is_a, sub/supertypes), **aggregation** (part-of).
> - Modelling is not unique: the lecture ends with **design decisions** (entity vs. attribute, entity vs. relationship, binary vs. ternary, connection trap).

> [!info] Exam focus
> - ==Draw an ER diagram from a text== (like the restaurant example): find entities, attributes, keys, relationships, and put the right ==cardinalities== on every line.
> - ==Read cardinalities== both ways: simple ==1:1 / 1:N / N:M== (Chen) and ==(min, max)==. Know that the two notations put the numbers on ==opposite sides== (biggest trap of the chapter, [[#5.3 The big trap the numbers sit on opposite sides|§5.3]]).
> - ==Ternary relationships== with functional cardinalities (supervise): which ==functions== follow and which occurrences are ==illegal==.
> - Recognize and draw ==weak entities== (double rectangle, double diamond, dashed partial key) and say what the key is.
> - ==Generalization vs. aggregation== (is_a vs. part-of).
> - ==Design decisions==: argue entity vs. attribute, entity vs. relationship, binary vs. ternary with the slide examples.
> - Not yet taught: ==mapping ER → relations==, normalization. They will get their own note.

---

## 1. Phases of database design

```mermaid
flowchart TD
  R[Requirements analysis] --> SP[/Specification/]
  SP --> CD[Conceptual design]
  CD --> CS[/Conceptual schema · ER diagram/]
  CS --> LD[Logical design]
  LD --> LS[/Logical schema · relations/]
  LS --> PD[Physical design]
```

| Phase | Question | Result |
|---|---|---|
| **Requirements analysis** | What data does the application need, what will users do with it? | **Specification** (text) |
| **Conceptual design** | Which things and connections exist in the domain? **Independent of any DBMS.** | **Conceptual schema** = **ER diagram** |
| **Logical design** | How does it look in the data model of the DBMS (here: relational)? | **Logical schema** = relations, keys, foreign keys |
| **Physical design** | How is it stored efficiently? (indexes, storage structures) | Physical schema |

> [!tip] Why a conceptual step at all?
> The ER schema **contains all concepts** that should end up in the DB, it can be used to **communicate with users** (non-experts understand boxes and lines), and it can be **translated quite straightforwardly** into a logical schema. Errors found in the ER diagram are cheap; errors found in a running DB are expensive.

---

## 2. Basic building blocks

The ER model has five building blocks: **entity type, attribute, key, relationship, role**.

### 2.1 Entity and entity type

> [!definition] Entity / entity type
> - **Entity:** an object of the real world, e.g. a "thing", a person, a concept (the student *Smith*, the lecture *Databases*).
> - **Entity set / entity type:** the collection of **similar** entities (all students → `Student`).
> - Drawn as a **rectangle**.

^def-entity-entity-type

### 2.2 Attribute and key

> [!definition] Attribute, domain, key
> - An entity is described by **attributes**. Each attribute has a **domain** (integer, string, date …) that defines its possible values.
> - **Key:** an attribute (set) that **uniquely identifies** an entity. If no single attribute is enough, the key is **composite** (several attributes).
> - Attribute = **oval**, connected by a line to its entity type. **Key attributes are underlined.**

^def-attribute-domain-key

```mermaid
flowchart TB
  S[Student]
  M([<u>MatrNr</u>]) --- S
  N([SName]) --- S
  B([Birthday]) --- S
  Se([Semester]) --- S
```

### 2.3 Relationship

> [!definition] Relationship
> Connects **two or more** entity types. Drawn as a **diamond** with lines to every involved entity type. A relationship can have **its own attributes** (e.g. `Grade` on an exam relationship).

^def-relationship

Formally a relationship $R$ between $E_1, \dots, E_n$ is a **subset of the cross product**:
$$R \subseteq E_1 \times E_2 \times \dots \times E_n$$
One element of $R$ is one concrete connection, e.g. $(\text{Smith}, \text{Databases}) \in \text{attends}$.

```mermaid
flowchart LR
  S[Student] ---|N| A{attends} ---|M| L[Lecture]
  M([<u>MatrNr</u>]) --- S
  SN([SName]) --- S
  LN([<u>LectNr</u>]) --- L
  T([Title]) --- L
  C([Credits]) --- L
```

---

## 3. Cardinality constraints: simple form (1:1, 1:N, N:M)

> [!definition] Simple cardinality constraint
> Says whether an entity can be in the relationship with **at most one** or with **more than one** entity of the other side.

^def-simple-cardinality-constraint

| Type | Meaning (binary $R$ between $E_1$ and $E_2$) | Example |
|---|---|---|
| **1:1** | each $e_1$ with **at most one** $e_2$, and each $e_2$ with **at most one** $e_1$ | Professor — heads — Department |
| **1:N** | each $e_1$ with **many** $e_2$, each $e_2$ with **at most one** $e_1$ | Building — in — Room |
| **N:1** | the mirror image of 1:N | Room — in — Building |
| **N:M** | no restriction: many on both sides | Student — attends — Lecture |

> [!tip] How to read the letters
> Read the letter **on the far side**: "one student attends **M** lectures", "one lecture is attended by **N** students". A **1** next to $E_2$ means: for a fixed partner on the other side there is **at most one** $E_2$.

> [!warning] The simple form says nothing about the minimum
> 1:N does not say whether every room **must** be in a building, or whether a building may have **zero** rooms. That is exactly what the (min, max) notation adds ([[#5. Cardinalities in (min, max) notation|§5]]).

---

## 4. Multiway (ternary) relationships: `supervise`

```mermaid
flowchart LR
  S[Student] ---|N| SU{supervise}
  SU ---|1| P[Professor]
  SU ---|1| T[Seminar topic]
  G([Grade]) --- SU
```

For relationships with **more than two** entity types, a **1** at an entity type means: **once all the other partners are fixed, this one is determined**. So the 1s give **functions**:

$$\text{supervise}: \text{Professor} \times \text{Student} \to \text{Seminar topic}$$
$$\text{supervise}: \text{Seminar topic} \times \text{Student} \to \text{Professor}$$

(No function into Student, because Student has N.)

> [!definition] Resulting constraints (from the slides)
> - A student can take **just one seminar topic from one professor** (Professor × Student → Topic).
> - A student can work on **one seminar topic just once**: not the same topic again with another professor (Topic × Student → Professor).
>
> **But possible:**
> - a professor gives the **same topic to different students**;
> - the **same topic** is used by **different professors** if they supervise **different students**.

^def-resulting-constraints-from-the-slides

> [!example]- Which occurrences are illegal? (the $b_1 \dots b_6$ slide)
> Write each occurrence as a triple (student, professor, topic). Check the two functions:
> - Two triples with the **same student and same professor** but **different topics** → **illegal** (violates Professor × Student → Topic).
> - Two triples with the **same student and same topic** but **different professors** → **illegal** (violates Topic × Student → Professor).
> - Same professor + same topic, different students → **legal**.
> - Same topic, different professors, different students → **legal**.
> - Same student, different professors, different topics → **legal** (a student may do several seminars).
>
> On the slide, the dashed lines mark the occurrences that break one of the two rules.

> [!warning] A ternary relationship is not the same as three binary ones
> With three binary relationships (Student–Professor, Student–Topic, Professor–Topic) you lose **which** combination belongs together, and you cannot express "student + professor determine the topic". See §8.3 for when a "ternary" relationship *should* be binary.

---

## 5. Cardinalities in (min, max) notation

### 5.1 Definition

For $R \subseteq E_1 \times \dots \times E_i \times \dots \times E_n$, the label $(\min_i, \max_i)$ on the line between $R$ and $E_i$ means:

> [!definition] (min, max)
> For **each** entity $e_i \in E_i$ there exist
> - **at least $\min_i$** tuples of the form $(\dots, e_i, \dots)$ in $R$, and
> - **at most $\max_i$** tuples of the form $(\dots, e_i, \dots)$ in $R$.
>
> In words: **how often does each single $E_i$-entity take part in $R$?** $*$ means "arbitrarily many". $\min = 0$ → participation is **optional**; $\min \geq 1$ → **mandatory**.

^def-min-max

### 5.2 Example: polyhedron

Polyhedron —surface— Face —bounded— Edge —StartEnd— Point (with X, Y, Z coordinates).

| Relationship | Chen (simple) | (min, max) at the left entity | (min, max) at the right entity | Read as |
|---|---|---|---|---|
| **surface** (Polyhedron, Face) | 1 : N | Polyhedron **(4, \*)** | Face **(1, 1)** | a polyhedron has **at least 4 faces**; every face belongs to **exactly one** polyhedron |
| **bounded** (Face, Edge) | N : M | Face **(3, \*)** | Edge **(2, 2)** | a face is bounded by **at least 3 edges**; every edge borders **exactly 2 faces** |
| **StartEnd** (Edge, Point) | N : M | Edge **(2, 2)** | Point **(3, \*)** | an edge has **exactly 2 end points**; every point is the end of **at least 3 edges** |

(The numbers come from geometry: the smallest polyhedron, the tetrahedron, has 4 faces, every face is at least a triangle, every corner of a solid meets at least 3 edges.)

### 5.3 The big trap: the numbers sit on opposite sides

> [!warning] Chen 1:N vs. (min, max)
> In **surface**, the Chen notation writes **1 next to Polyhedron** and **N next to Face**. The (min, max) notation writes **(4, \*) next to Polyhedron** and **(1, 1) next to Face**.
> - Chen: "1 next to Polyhedron" = **a face has (at most) one polyhedron** → the number describes the **partner**.
> - (min, max): "(1, 1) next to Face" = **each face takes part exactly once** → the number describes the **entity it stands next to**.
>
> So a 1:N relationship in Chen shows up as **$(\_, *)$ on the "1" side** and **$(\_, 1)$ on the "N" side** in (min, max). If you mix them up, every cardinality in your diagram is inverted.

> [!tip] Quick conversion (binary relationships)
> | Chen | (min, max) at $E_1$ | (min, max) at $E_2$ |
> |---|---|---|
> | $E_1$ **1** — R — **N** $E_2$ | $(\_, *)$ | $(\_, 1)$ |
> | $E_1$ **N** — R — **M** $E_2$ | $(\_, *)$ | $(\_, *)$ |
> | $E_1$ **1** — R — **1** $E_2$ | $(\_, 1)$ | $(\_, 1)$ |
>
> The minimums ($\_$) are **extra information** that Chen does not have: choose 0 or 1 (or more) from the text.

> [!example]- Drill: convert Building 1 — in — N Room
> Every room is in exactly one building, a building has at least one room (assume):
> Building **(1, \*)**, Room **(1, 1)**.

---

## 6. Roles and recursive relationships

> [!definition] Role
> Describes **in which way** an entity takes part in a relationship. Needed above all for **recursive relationships**, where the **same** entity type appears **twice**.

^def-role

```mermaid
flowchart TB
  L[Lecture] ---|"predecessor · N"| P{prerequisite}
  L ---|"successor · M"| P
  LN([<u>LectNr</u>]) --- L
  T([Title]) --- L
```

prerequisite $\subseteq$ Lecture $\times$ Lecture: a pair (predecessor, successor). Without role names you couldn't tell which lecture must come **first**. (This is the table `prerequisite(predecessor, successor)` you queried recursively in [[DB 06 SQL Quantifiers, Recursion, Modification and Views#2. Self-joins and recursion|DB 06 §2]].)

---

## 7. Special constructs

### 7.1 Weak entities

> [!definition] Weak entity
> - **Cannot exist on its own**: it needs a **strong (owner) entity** to be **uniquely identified**.
> - The weak entity and its owner usually have a **1:N** (sometimes 1:1) relationship.
> - Drawing: weak entity = **double rectangle**, identifying relationship = **double diamond**, the weak entity's own (partial) key = **dashed underline**. The line from the weak entity to the double diamond is drawn double (total participation).

^def-weak-entity

```mermaid
flowchart LR
  B[Building] ---|1| IN{{"in (identifying)"}} ===|N| R[["Room (weak)"]]
  BN([<u>BNr</u>]) --- B
  RN(["RoomNr (partial key, dashed)"]) --- R
```

- `RoomNr` is only unique **within one building** (room 101 exists in every building).
- **Key of Room = BNr + RoomNr** (owner's key + partial key).
- Delete the building → its rooms have no meaning anymore (existence dependency).

> [!warning] Weak ≠ "has few attributes"
> An entity is weak only because it **cannot be identified without** its owner. A `Room` with a campus-wide unique room code would be a **normal** entity.

### 7.2 Generalization (is_a)

> [!definition] Generalization
> Like in object-oriented programming: **subtypes** and **supertypes**. The subtypes **inherit** all attributes (and the key) of the supertype and add their own. Drawn with an **is_a** hexagon/triangle and arrows **to the supertype**.

^def-generalization

```mermaid
flowchart BT
  A[Assistant] --> ISA{{is_a}}
  P[Professor] --> ISA
  ISA --> E[Employee]
  Nr([<u>Nr</u>]) --- E
  Na([Name]) --- E
  Ar([Area]) --- A
  Bo([Boss]) --- A
  Ro([RoomNr]) --- P
```

- Every Assistant **is an** Employee (has Nr, Name) plus Area and Boss. Every Professor is an Employee plus RoomNr.
- **Key** of the subtypes = key of the supertype (**Nr**).
- In SQL you already met two ways to store this with **views** ([[DB 06 SQL Quantifiers, Recursion, Modification and Views#4. Views|DB 06 §4]] and sheet 8 ex. 4): supertype as table + subtypes as views, or subtypes as tables + supertype as union view.

### 7.3 Aggregation (part-of)

> [!definition] Aggregation
> Models **part-of** relationships: an object is **composed of** other objects. Example: a **Car** consists of **Engine**, **Chassis**, **Wheel**, each connected by a `part-of` relationship.

^def-aggregation

```mermaid
flowchart TB
  C[Car] --- P1{part-of} --- En[Engine]
  C --- P2{part-of} --- Ch[Chassis]
  C --- P3{part-of} --- W[Wheel]
```

| | **Generalization (is_a)** | **Aggregation (part-of)** |
|---|---|---|
| Question | "Is X a **kind of** Y?" | "Is X a **part of** Y?" |
| Example | an Assistant **is an** Employee | an Engine **is part of** a Car |
| Inheritance | subtype **inherits** attributes and key | **no** inheritance; parts are separate objects |
| Instances | one object, seen at two levels | several objects combined into one |

---

## 8. Worked example: restaurants

> [!example]- The specification (from the slides)
> - Each restaurant has a **name** and is located in a **city**. For a city, the **name acts as key**.
> - **Only in different cities** can restaurants have the **same name**.
> - Each restaurant is in a **street** and has a **price category** (very expensive = 5, cheap = 1).
> - For each restaurant we store the **type of dishes** (Italian, fish …). A restaurant can serve **several** types.
> - **Persons:** each person has a **name that acts as key** and **lives in a city**. Each person **likes one or more** types of dishes.

**Step by step:**

| Step | Decision | Why |
|---|---|---|
| Entities | **City**, **Restaurant**, **Person**, **Dish** (type of dish) | they have own identity and appear in several relationships |
| Keys | City: **CName**; Person: **PName**; Dish: **Type** | given as keys in the text |
| Restaurant | **weak entity** owned by City, partial key **RName** (dashed) | names are unique only **within** a city → key = (CName, RName) |
| Restaurant attributes | Street, PCategory | single-valued properties |
| Dish as entity (not attribute) | a restaurant serves **several** types, persons **like** types → shared by two relationships | an attribute can only hold **one** value ([[#9.1 Entity vs. attribute\|§9.1]]) |
| Relationships | **in** (Restaurant–City, identifying), **livesIn** (Person–City), **offers** (Restaurant–Dish), **likes** (Person–Dish) | |

**Cardinalities as on the slide ((min, max), next to the entity they describe):**

| Relationship | Entity | (min, max) | Meaning |
|---|---|---|---|
| in | Restaurant | **(1, 1)** | every restaurant is in exactly one city |
| in | City | **(0, \*)** | a city can have any number of restaurants, also none |
| livesIn | Person | **(1, 1)** | every person lives in exactly one city |
| livesIn | City | **(1, \*)** | the slide gives (1, \*): each stored city has at least one inhabitant |
| offers | Restaurant | **(1, \*)** | every restaurant serves at least one type |
| offers | Dish | **(0, \*)** | a type may be served nowhere |
| likes | Person | **(1, \*)** | "likes **one or more**" |
| likes | Dish | **(0, \*)** | a type may be liked by nobody |

```mermaid
flowchart LR
  R[["Restaurant (weak)"]] ===|"(1,1)"| IN{{in}} ---|"(0,*)"| C[City]
  P[Person] ---|"(1,1)"| LI{livesIn} ---|"(1,*)"| C
  R ---|"(1,*)"| OF{offers} ---|"(0,*)"| D[Dish]
  P ---|"(1,*)"| LK{likes} ---|"(0,*)"| D
  RN(["RName (partial key)"]) --- R
  ST([Street]) --- R
  PC([PCategory]) --- R
  CN([<u>CName</u>]) --- C
  PN([<u>PName</u>]) --- P
  TY([<u>Type</u>]) --- D
```

> [!warning] Typical mistakes on this task
> - Making `RName` a normal key → two "Pizza Roma" in different cities become impossible. It's a **partial** key; Restaurant is **weak**.
> - Modelling the dish type as an attribute of Restaurant → can store only **one** type per restaurant and Person can't refer to it.
> - Writing `(1, *)` next to City for **in** → would mean every city has at least one restaurant; the text doesn't say so.
> - Forgetting that "likes **one or more**" gives **min = 1** on the Person side.

---

## 9. Design decisions

The same domain can be modelled in several ways. The slides name four decisions.

### 9.1 Entity vs. attribute

> [!definition] Rule
> An **entity type is more flexible**, an **attribute is simpler**. Make it an **entity** if
> - it can have **more than one value** (an attribute holds only a **single** value), or
> - it is **composed of parts** that matter (street, ZIP code, city …), or
> - it has its own relationships (like Dish in [[#8. Worked example restaurants|§8]]).

^def-rule

Example: **customer address**. One plain address → attribute. Several addresses per customer, or you need street / ZIP / city separately → **entity type Address**, whose parts are attributes (or further entity types).

### 9.2 Entity vs. relationship

> [!definition] Rule
> An **entity type is more flexible**, a **relationship is simpler**. **Relationships have no identity**: among a fixed set of entities a relationship instance can exist **at most once** (it's a set of tuples).

^def-rule-v2

Example: if a student may take **more than one exam** for the **same lecture** with the **same professor** (retake!), a relationship `exam(Student, Lecture, Professor)` can't store it: the triple would appear twice. Solution: **entity type Examination** with its own key **ExamNr** and attribute **Grade**:

```mermaid
flowchart LR
  S[Student] ---|1| TP{takes_part_in} ---|N| E[Examination]
  E ---|N| TO{topic} ---|1| L[Lecture]
  E ---|N| GR{grades} ---|1| P[Professor]
  EN([<u>ExamNr</u>]) --- E
  G([Grade]) --- E
```

### 9.3 Binary vs. ternary relationship

> [!definition] Rule
> A **truly ternary** relationship needs **all three** entities to characterize one instance (like `supervise`, §4). Some relationships that are drawn as ternary are **better modelled with binary relationships**.

^def-rule-v3

Slide example: **Thesis** connects Student (N) with Professor in two roles, **first advisor** (1) and **second advisor** (1). Each student has one first and one second advisor, so both advisors are determined by the **student alone**. Then the "ternary" relationship carries no more information than **two binary N:1 relationships**: Student —firstAdvisor→ Professor and Student —secondAdvisor→ Professor. Binary is simpler and avoids redundancy.

> [!tip] Test for "truly ternary" (my rule of thumb)
> Ask: can I split it into binary relationships **without losing which combination belongs together**? If one entity alone determines the others (as the student does here), split it. If only the **combination** of two determines the third (student + professor → topic in `supervise`), keep it ternary.

### 9.4 Connection trap

The slides list this decision but do not explain it yet (it will probably come with the next design slides). **My reading** (standard textbook meaning): a **connection trap** is when you **read a connection out of a path of relationships that the model does not actually store**.

> [!example]- Connection trap example (mine, not from the slides)
> Professor —gives— Lecture —attends— Student. Question: "Which students are **supervised** / **taught personally** by Prof. X?" Following the path gives all students in all of X's lectures. But if a lecture is given by **several** professors (team teaching, or exercise groups), the path cannot tell **which professor** a student actually had. If that information matters, it needs its **own relationship** (e.g. a ternary one, or an entity like Examination with a `grades` link).

---

## 10. ER notation summary

| Symbol | Meaning |
|---|---|
| rectangle | entity type |
| double rectangle | **weak** entity type |
| oval | attribute |
| oval with **underline** | key attribute |
| oval with **dashed** underline | partial key of a weak entity |
| diamond | relationship |
| double diamond | **identifying** relationship of a weak entity |
| 1, N, M on lines | simple (Chen) cardinalities, describe the **partner** |
| (min, max) on lines | how often **this** entity participates |
| role name on a line | role (needed for recursive relationships) |
| is_a hexagon / triangle | generalization |
| part-of diamond | aggregation |

---

## ✍️ Practice (no official sheet yet, my drills, answers hidden)

> [!question]- 1. Name the phases of database design and the result of each.
> Requirements analysis → **specification**; conceptual design → **conceptual schema (ER)**; logical design → **logical schema (relations)**; physical design → **physical schema** (storage, indexes).

> [!question]- 2. Why do we design with the ER model first instead of writing tables directly?
> DBMS-independent, **graphical** → good for **communication with users**, contains all concepts, and translates **straightforwardly** into a logical schema. Mistakes are cheaper to fix on paper.

> [!question]- 3. Define entity, entity type, attribute, key, relationship, role.
> Entity: real-world object. Entity type: collection of similar entities. Attribute: property with a domain. Key: attribute(s) that uniquely identify an entity (can be composite). Relationship: connection between two or more entity types, $R \subseteq E_1 \times \dots \times E_n$. Role: how an entity takes part, needed for recursive relationships.

> [!question]- 4. Give one example each for 1:1, 1:N and N:M.
> 1:1 Professor heads Department · 1:N Building has Rooms · N:M Students attend Lectures.

> [!question]- 5. supervise(Student N, Professor 1, Seminar topic 1). Which functions? Is it allowed that (a) Prof. P gives topic T to students S1 and S2, (b) student S does topic T with P1 and then again with P2, (c) student S does two different topics with Prof. P?
> Functions: **Professor × Student → Topic**, **Topic × Student → Professor**. (a) **allowed**. (b) **not allowed** (topic + student determine the professor). (c) **not allowed** (professor + student determine the topic).

> [!question]- 6. What does (0, \*) next to City on the relationship "in" mean? And (1, 1) next to Restaurant?
> Each city takes part **0 to arbitrarily many** times → a city may have no restaurant or many. Each restaurant takes part **exactly once** → in exactly one city.

> [!question]- 7. Convert: Department 1 — employs — N Employee, every employee works in exactly one department, departments may be empty.
> Department **(0, \*)**, Employee **(1, 1)**. (The 1 in Chen stands next to Department, but (1, 1) stands next to **Employee**.)

> [!question]- 8. Polyhedron: what do Face (3, \*) at bounded and Point (3, \*) at StartEnd mean?
> Every face is bounded by **at least 3 edges**; every point is the end point of **at least 3 edges**.

> [!question]- 9. What is a weak entity? Give the example and its key.
> Can't be identified on its own, needs an owner (usually 1:N). **Room** in **Building**: RoomNr unique only within a building → key **(BNr, RoomNr)**.

> [!question]- 10. Generalization vs. aggregation?
> **is_a**: subtype is a kind of supertype, **inherits** attributes and key (Assistant is_a Employee). **part-of**: object is composed of parts, no inheritance (Engine part-of Car).

> [!question]- 11. When do you model something as an entity instead of an attribute? Use the address example.
> If it can have **several values** or has **relevant parts** (or own relationships). Several addresses per customer, or street/ZIP/city needed separately → **entity Address**.

> [!question]- 12. Why can a relationship exam(Student, Lecture, Professor) not store a retake? What's the fix?
> Relationships have **no identity**: a triple exists **at most once**. Fix: entity **Examination** with key **ExamNr** and attribute Grade, linked to Student, Lecture, Professor.

> [!question]- 13. When is a "ternary" relationship better split into binary ones? Use the Thesis example.
> When one entity alone determines the others: each student has **one** first and **one** second advisor → two binary N:1 relationships (firstAdvisor, secondAdvisor) say the same, simpler. Keep ternary only if the **combination** is needed (supervise).

> [!question]- 14. Model: a library has books (ISBN, title) and copies of a book (copy number 1, 2, 3 … per book). Members (MemberNr, name) borrow copies; a member can borrow many copies, a copy at most one member at a time. Draw it and give the keys.
> **Book** (<u>ISBN</u>, Title) — 1:N identifying **has** — **Copy** (weak, partial key CopyNr) → key (ISBN, CopyNr). **Member** (<u>MemberNr</u>, Name) — **borrows** — Copy: Member 1 : N Copy; (min, max): Member **(0, \*)**, Copy **(0, 1)**. Optional attribute on borrows: due date.

> [!question]- 15. Model the restaurant specification ([[#8. Worked example restaurants|§8]]) from memory, then compare: entities, keys, weak entity, all 8 (min, max) labels.
> See [[#8. Worked example restaurants|§8]]. Checklist: Restaurant **weak** in City, partial key RName; Dish is an **entity** with key Type; in R(1,1)/C(0,\*); livesIn P(1,1)/C(1,\*); offers R(1,\*)/D(0,\*); likes P(1,\*)/D(0,\*).

## ✅ Can I…?
- [ ] list the four design phases and their results
- [ ] draw entities, attributes (key underlined) and relationships correctly
- [ ] put **1:1 / 1:N / N:M** on a diagram and read it in both directions
- [ ] explain a **ternary** relationship with 1s as **functions** and spot illegal occurrences
- [ ] write **(min, max)** labels and **convert from Chen** without inverting the sides
- [ ] use **roles** for a recursive relationship (prerequisite)
- [ ] draw a **weak entity** and give its key
- [ ] tell **generalization** from **aggregation**
- [ ] model the **restaurant** text from scratch with all cardinalities
- [ ] argue entity vs. attribute, entity vs. relationship, binary vs. ternary

## 🔗 Sources
Slides: [db2627_design12.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Lect/db2627_design12.pdf) (Database Design 1–2) · no exercise sheet for this part yet · Generalization in SQL: [[DB 06 SQL Quantifiers, Recursion, Modification and Views]] §4 and §7 (sheet 8 ex. 4) · Previous: [[DB 06 SQL Quantifiers, Recursion, Modification and Views]] · Cards: [[DB-3 ER Model]] · Plan: [[00 DB Plan]]
