---
title: ER Model and Conceptual Design (explained from zero)
aliases:
  - DB 07 Clueless
course: Databases
code: DB 07
type: clueless
companion-to: "[[DB 07 ER Model and Conceptual Design]]"
assumes: DB 01–06, original and Clueless versions
up: "[[00 DB Plan]]"
prev: "[[DB 06 SQL Quantifiers, Recursion, Modification and Views - Clueless]]"
next:
tags:
  - db
  - clueless
---

# DB 07 — ER Model and Conceptual Design, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[DB 07 ER Model and Conceptual Design]] · **Assumes you know:** DB 01–06 (tables, keys, foreign keys, Cartesian product, the university schema, the prerequisite table, supertypes/subtypes from DB 06 §0.4).
> 1. Read **[[#0. New tools for this lecture|§0]]** first: how to read the diagrams in the original, and what a "function" is.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[DB 06 SQL Quantifiers, Recursion, Modification and Views - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Reading the diagrams in the original
The original draws its diagrams with **mermaid** (a text-based drawing tool Obsidian renders). Mermaid can't draw exact ER symbols, so it uses look-alikes:

| In the rendered diagram | Means in ER |
|---|---|
| plain rectangle | an **entity type** (a kind of thing: Student, Lecture) |
| rounded "pill" shape | an **attribute** (a property: Name, Birthday) |
| **underlined** text in a pill | a **key** attribute |
| diamond | a **relationship** (a connection: attends) |
| rectangle with double side bars (from `[[…]]`) | a **weak** entity ([[#7.1 Weak entities\|§7.1]]) |
| hexagon (from `{{…}}`) | an **identifying** relationship ([[#7.1 Weak entities\|§7.1]]) or the **is_a** symbol ([[#7.2 Generalization (is_a)\|§7.2]]) |
| thick line (from `===`) | the "double line" of a weak entity ([[#7.1 Weak entities\|§7.1]]) |
| text on a line (1, N, M, (1,*), "predecessor") | a **cardinality** ([[#3. Cardinalities, simple form (1 1, 1 N, N M)\|§3]], [[#5. Cardinalities in (min, max) notation\|§5]]) or a **role** ([[#6. Roles and recursive relationships\|§6]]) |
| flowchart with slanted boxes ([[#1. Phases of database design\|§1]]) | slanted boxes = **results/documents**, plain boxes = **activities** |

### 0.2 Functions: "this input determines that output"
- A **function** assigns to each input **exactly one** output. "Each person → their date of birth" is a function: one person, one birthday.
- $f: A \times B \to C$ means: give me one $A$ **and** one $B$, and I can tell you **the one** $C$ that belongs to them. Example: (country, city) → mayor.
- In §4, the 1s in a three-way relationship turn into such functions.

### 0.3 Optional vs. mandatory
- **Optional** participation: a thing **may** take part in a connection, but doesn't have to (a city may have no restaurant).
- **Mandatory** participation: it **must** take part at least once (every restaurant must be in some city).

---

## The two opening boxes, decoded
- **Big picture:** until now the tables were handed to you. This lecture asks **how to come up with good tables** in the first place. Design happens in **phases** ([[#1. Phases of database design|§1]]). For the planning phase you use the **Entity-Relationship (ER) model**: you draw the **things** of the domain (**entities**), their **properties** (**attributes**, **keys**), and how they're **connected** (**relationships**, labelled with **cardinalities** = "how many?"). Because it's a picture, you can discuss it with non-experts, and it can be turned into tables almost mechanically (next lecture). Special pieces: **roles**, **weak entities**, **generalization** (is_a), **aggregation** (part-of). Modelling has no single right answer, so the lecture ends with **design decisions** ([[#9. Design decisions|§9]]).
- **Exam focus:** drawing an ER diagram from a text (like the restaurant example, [[#8. The restaurant example, decoded|§8]]); reading cardinalities in both notations without mixing up their sides ([[#5.3 The big trap the numbers sit on opposite sides|§5.3]]); three-way relationships (§4); weak entities ([[#7.1 Weak entities|§7.1]]); is_a vs. part-of ([[#7. Special constructs|§7]]); design decisions ([[#9. Design decisions|§9]]). Turning ER into tables and "normalization" come later.

---

## 1. Phases of database design
**Picture building a house:** first you ask the family what they need (requirements), then an architect draws a plan everyone understands (conceptual), then an engineer turns it into construction drawings for the specific building materials (logical), and finally the builders decide the technical details (physical).

| Phase | Question | Result |
|---|---|---|
| **Requirements analysis** | what data is needed, and what will people do with it? | a **specification**: a text describing the requirements |
| **Conceptual design** | which things and connections exist? Independent of any software | the **conceptual schema**: an **ER diagram** |
| **Logical design** | how does that look in the DBMS's model (here: tables)? | the **logical schema**: tables, keys, foreign keys (DB 06 [[#0.2 Functions "this input determines that output"\|§0.2]]) |
| **Physical design** | how is it stored efficiently? | the physical schema: indexes, storage structures ([[DB 01 Introduction#3. Data independence and the three-level architecture\|DB 01 §3]]) |

**Why a conceptual step at all?** The ER diagram holds **all the ideas** the database must contain; **non-experts** understand boxes and lines, so you can check it with the future users; it **translates easily** into tables. And a mistake found on paper costs minutes, while a mistake found in a running database costs weeks.

---

## 2. Basic building blocks
Five pieces: **entity type, attribute, key, relationship, role**.

### 2.1 Entity and entity type
- An **entity** = one real-world object: a person, a thing, even an idea. The student *Smith*, the lecture *Databases*.
- An **entity type** (or **entity set**) = the collection of all **similar** entities: all students → `Student`. In a diagram: a **rectangle**. (Later each entity type usually becomes a table, and each entity a row.)

### 2.2 Attribute and key
- **Attributes** describe an entity: name, birthday… Each has a **domain** (its type: integer, text, date; [[DB 02 Relational Model and Relational Algebra#1.1 Terms|DB 02 §1.1]]). Drawn as an **oval** connected to its rectangle.
- A **key** identifies each entity uniquely ([[DB 02 Relational Model and Relational Algebra#1.2 Keys|DB 02 §1.2]]). If no single attribute suffices, the key is **composite** (several attributes together). Key attributes are **underlined**.
- The Student diagram: a rectangle Student with four ovals; MatrNr is underlined (the key).

### 2.3 Relationship
- A **relationship** connects **two or more** entity types: "students **attend** lectures". Drawn as a **diamond** with lines to each entity type.
- A relationship can have **its own attributes**: a **Grade** belongs neither to the student alone nor to the lecture alone, but to the **exam connecting them**.
- **Formally:** $R \subseteq E_1 \times E_2 \times \dots \times E_n$: the relationship is a subset of all possible combinations (the Cartesian product, DB 02 [[#0.3 Optional vs. mandatory|§0.3]]) of its entity types. Each element is **one concrete connection**: (Smith, Databases) ∈ attends = "Smith attends Databases".
- In the attends diagram, the N and M on the lines are cardinalities ([[#3. Cardinalities, simple form (1 1, 1 N, N M)|§3]]).

---

## 3. Cardinalities, simple form (1:1, 1:N, N:M)
A **cardinality** says **how many** partners an entity can have in a relationship. The simple ("**Chen**", after its inventor) form only distinguishes **one** vs. **many**:

| Type | Meaning | Example, explained |
|---|---|---|
| **1:1** | each on the left has **at most one** partner on the right, and vice versa | a professor **heads** at most one department; a department has at most one head |
| **1:N** | each on the left can have **many** on the right; each on the right has **at most one** on the left | a building has many rooms; each room is in one building |
| **N:1** | the mirror image of 1:N | room → building |
| **N:M** | many on both sides | a student attends many lectures; a lecture has many students |

**How to read the letters:** read the letter on the **far side**. In "Student —N— attends —M— Lecture": "one student attends **M** (many) lectures" (the M stands at Lecture); "one lecture is attended by **N** (many) students" (the N stands at Student). A **1** next to an entity type means "for one fixed partner on the other side, there is **at most one** of these".

**The warning:** this simple form says nothing about the **minimum**. "1:N" doesn't tell you whether every room **must** belong to a building, or whether a building may have **zero** rooms. The (min, max) notation of [[#5. Cardinalities in (min, max) notation|§5]] adds that.

---

## 4. Three-way (ternary) relationships: `supervise`
**The situation:** students write a seminar paper on a **topic**, **supervised** by a professor. One connection involves three things: (student, professor, topic). The diagram has N at Student, **1** at Professor, **1** at Topic, plus a Grade.

**What a 1 means here:** "once **all the other** partners are fixed, **this one is determined**". So each 1 gives a function ([[#0.2 Functions "this input determines that output"|§0.2]]):
- 1 at Topic → **Professor × Student → Topic**: a given student with a given professor has **one** topic.
- 1 at Professor → **Topic × Student → Professor**: a given student with a given topic has **one** professor.
- Student has N, so there's no function giving a student.

**What that allows and forbids**, in plain words:
- A student can do **only one topic with the same professor**.
- A student can do **the same topic only once** (not again with another professor).
- **Allowed:** a professor gives the **same topic to several students**; the **same topic** is used by **different professors** with **different students**; a student does **several seminars** with **different professors on different topics**.

**Spotting illegal occurrences (the $b_1 … b_6$ slide):** write each occurrence as (student, professor, topic) and look for clashes:
- same student + same professor, but **different topics** → illegal (breaks the first function);
- same student + same topic, but **different professors** → illegal (breaks the second).

**A ternary relationship ≠ three two-way ones.** If you replaced it with Student–Professor, Student–Topic and Professor–Topic, you'd know who knows whom, but no longer **which three belong together**, and you couldn't express "student + professor determine the topic". ([[#9.3 Binary vs. ternary relationship|§9.3]] shows when splitting *is* fine.)

---

## 5. Cardinalities in (min, max) notation

### 5.1 Definition
On the line between a relationship $R$ and an entity type $E_i$ you write $(\min_i, \max_i)$. It means: **each single entity of $E_i$ takes part in $R$ at least $\min_i$ and at most $\max_i$ times.**
- $*$ = "any number" (no upper limit).
- $\min = 0$ → participation is **optional**; $\min \geq 1$ → **mandatory** ([[#0.3 Optional vs. mandatory|§0.3]]).

### 5.2 The polyhedron example
- A **polyhedron** is a solid with flat **faces**, like a dice or a pyramid. Faces are bounded by **edges**; edges end in corner **points**. The smallest polyhedron, the **tetrahedron** (a triangular pyramid), has 4 faces.
- **surface** (Polyhedron–Face): Polyhedron **(4, \*)** = every polyhedron has at least 4 faces; Face **(1, 1)** = every face belongs to exactly one polyhedron.
- **bounded** (Face–Edge): Face **(3, \*)** = every face has at least 3 edges (a triangle is the smallest); Edge **(2, 2)** = every edge borders exactly 2 faces (it's the fold between two).
- **StartEnd** (Edge–Point): Edge **(2, 2)** = every edge has exactly 2 end points; Point **(3, \*)** = at least 3 edges meet at every corner of a solid.

### 5.3 The big trap: the numbers sit on opposite sides
Take **surface** (one polyhedron, many faces):
- **Chen** writes **1 next to Polyhedron** and **N next to Face**. The 1 at Polyhedron describes the **partner**: "a face has **one** polyhedron".
- **(min, max)** writes **(1, 1) next to Face**. It describes the entity **it stands next to**: "each face takes part **once**".
- So the "one" appears on **opposite sides** in the two notations. A Chen 1:N becomes (\_, \*) on the Chen-"1" side and (\_, 1) on the Chen-"N" side.

**The conversion table, in words:**
- Chen 1 — N → (min, max): (\_, \*) at the "1" side, (\_, 1) at the "N" side.
- Chen N — M → (\_, \*) on both sides.
- Chen 1 — 1 → (\_, 1) on both sides.
- The minimums (\_) are **extra** information Chen doesn't have: read them from the text (0 if optional, 1 if mandatory, or a bigger number like the polyhedron's 4).

**The drill:** Building 1 — in — N Room; every room in exactly one building; every building has at least one room → Building **(1, \*)** (takes part at least once, maybe many times), Room **(1, 1)** (exactly once).

---

## 6. Roles and recursive relationships
- A **role** names **how** an entity takes part in a relationship.
- Roles are essential in **recursive** relationships, where the **same** entity type appears **twice**. **prerequisite** connects Lecture with Lecture: a pair (predecessor, successor). Without the role names "predecessor" and "successor" on the two lines, you couldn't tell which lecture comes **first**.
- This is exactly the `prerequisite(predecessor, successor)` table you queried recursively in [[DB 06 SQL Quantifiers, Recursion, Modification and Views#2. Self-joins and recursion|DB 06 §2]].

---

## 7. Special constructs

### 7.1 Weak entities
- A **weak entity** **can't be identified on its own**: it needs a "strong" **owner** entity. Usually one owner has many weak entities (1:N).
- **Example:** rooms. Room number 101 exists in **every** building, so "room 101" alone identifies nothing. Only "building 7, room 101" does.
  - Room's own **partial key** RoomNr (drawn with a **dashed** underline) is unique only **inside one building**.
  - **Room's full key = the owner's key + the partial key = (BNr, RoomNr).**
  - **Existence dependency:** if the building is demolished, its rooms stop meaning anything.
- **Drawing:** weak entity = **double rectangle**; the relationship connecting it to its owner (the **identifying relationship**) = **double diamond**; the line from the weak entity to the double diamond is **doubled** (= **total participation**: every room *must* take part).
- **The warning:** "weak" has nothing to do with having few attributes. A room with a campus-wide unique room code would be a **normal** entity.

### 7.2 Generalization (is_a)
- Like in **object-oriented programming** (a way of programming where "kinds of things" can be built on more general kinds): **subtypes** and **supertypes** (DB 06 §0.4).
- Subtypes **inherit** (automatically get) all attributes and the key of the supertype, and add their own. Drawn with an **is_a** symbol and arrows pointing **to the supertype**.
- **Example:** Employee (Nr, Name). Assistant is_a Employee, adding Area and Boss. Professor is_a Employee, adding RoomNr. So every assistant has Nr, Name, Area, Boss. The subtypes' key is the supertype's key, **Nr**.
- You've already stored this in SQL in two ways with views ([[DB 06 SQL Quantifiers, Recursion, Modification and Views#4. Views|DB 06 §4]], sheet 8 ex. 4).

### 7.3 Aggregation (part-of)
- Models **"consists of"**: a **Car** is made of an **Engine**, a **Chassis** and **Wheels**, each linked by a **part-of** relationship.

**is_a vs. part-of:**

| | is_a | part-of |
|---|---|---|
| Question | "is X a **kind of** Y?" | "is X a **piece of** Y?" |
| Example | an assistant **is an** employee | an engine **is part of** a car |
| Inheritance | yes: the subtype gets the attributes and key | **no**: parts are separate objects |
| Objects | **one** object, seen at two levels of detail | **several** objects combined into one |

---

## 8. The restaurant example, decoded
**The text** (specification): restaurants have a name and are in a city; a city's name is its key; **restaurant names only repeat across different cities**; each restaurant has a street and a price category (1 = cheap … 5 = very expensive); a restaurant serves **several** dish types (Italian, fish…); persons have a name (key), live in a city, and **like one or more** dish types.

**The steps, explained:**
- **Entities:** City, Restaurant, Person, Dish (dish type). They're things with their own identity that take part in several connections.
- **Keys:** City → CName; Person → PName; Dish → Type (the text says so).
- **Restaurant is weak** ([[#7.1 Weak entities|§7.1]]), owned by City: its name is only unique **within** a city, like room numbers in a building. Partial key RName (dashed); full key (CName, RName).
- **Restaurant's other attributes:** Street, PCategory (one value each).
- **Dish is an entity, not an attribute:** a restaurant serves **several** types (an attribute holds only one value, [[#9.1 Entity vs. attribute|§9.1]]), and persons **like** types too: Dish takes part in two relationships.
- **Relationships:** **in** (Restaurant–City; the identifying one), **livesIn** (Person–City), **offers** (Restaurant–Dish), **likes** (Person–Dish).

**The eight (min, max) labels, explained** (each describes the entity it stands next to):
- in: Restaurant **(1, 1)**: every restaurant is in exactly one city · City **(0, \*)**: a city may have none or many restaurants.
- livesIn: Person **(1, 1)**: everyone lives in exactly one city · City **(1, \*)**: the slide gives each stored city at least one inhabitant.
- offers: Restaurant **(1, \*)**: serves at least one type · Dish **(0, \*)**: a type may be served nowhere.
- likes: Person **(1, \*)**: "likes **one or more**" → minimum 1 · Dish **(0, \*)**: a type may be liked by nobody.

**The typical mistakes, explained:**
- Making RName a normal key would forbid two "Pizza Roma" in different cities, which the text allows.
- Making the dish type an attribute of Restaurant stores only **one** type per restaurant, and persons couldn't refer to it.
- Writing (1, \*) next to City on **in** would claim every city has at least one restaurant; the text doesn't say that.
- "Likes **one or more**" means minimum **1** on the Person side; forgetting it gives (0, \*).

---

## 9. Design decisions

### 9.1 Entity vs. attribute
- An **attribute** is simpler; an **entity** is more flexible.
- Make it an **entity** if it can have **several values**, if it's made of **parts that matter**, or if it has its **own relationships**.
- **Address example:** one plain address per customer → attribute. Several addresses per customer, or you need street, ZIP code (postcode) and city separately → an entity type **Address**.

### 9.2 Entity vs. relationship
- A **relationship** is simpler; an **entity** is more flexible.
- **Relationships have no identity of their own:** a relationship is a **set** of combinations ([[#2.3 Relationship|§2.3]]), so the same combination can exist **only once**.
- **Retake example:** if a student can take the exam for the same lecture with the same professor **twice**, the relationship exam(Student, Lecture, Professor) would need the same triple twice: impossible. **Fix:** make Examination an **entity** with its own key **ExamNr** (so each attempt is a separate thing) and attribute Grade, connected to Student, Lecture and Professor by three simple relationships.

### 9.3 Binary vs. ternary relationship
- A **truly ternary** relationship needs **all three** partners to describe one connection, like supervise (§4).
- **Thesis example:** a student has a **first advisor** and a **second advisor** (two roles of Professor). Each student has exactly **one** of each, so **the student alone** determines both advisors. Then two simple relationships, Student → firstAdvisor → Professor and Student → secondAdvisor → Professor, say the same thing more simply.
- **The rule of thumb:** can you split it into two-way relationships **without losing which combination belongs together**? If **one** entity alone determines the others → split. If only the **combination** of two determines the third (student + professor → topic) → keep it ternary.

### 9.4 Connection trap
- The slides only name it; the original gives the standard meaning: you **read a connection out of a path** of relationships that the model **doesn't actually store**.
- **Example:** Professor —gives— Lecture —attends— Student. "Which students did Prof. X teach personally?" Following the path gives every student in any of X's lectures. But if a lecture is taught by **several** professors, the path can't tell which professor a student actually had. If that matters, it needs its **own** relationship.

---

## 10. The notation summary
The original's table lists every symbol once; [[#0.1 Reading the diagrams in the original|§0.1]] explains how each looks in the rendered diagrams. The two "trap" rows: **1, N, M** describe the **partner**; **(min, max)** describes the entity it stands **next to** ([[#5.3 The big trap the numbers sit on opposite sides|§5.3]]).

---

## ✍️ The practice questions, decoded
1. **Phases and results** → [[#1. Phases of database design|§1]].
2. **Why ER first** → end of [[#1. Phases of database design|§1]].
3. **Definitions** → [[#2. Basic building blocks|§2]], [[#6. Roles and recursive relationships|§6]].
4. **1:1, 1:N, N:M examples** → [[#3. Cardinalities, simple form (1 1, 1 N, N M)|§3]].
5. **supervise:** functions → §4. (a) same professor, same topic, different students → allowed. (b) same student, same topic, two professors → **forbidden** (topic + student determine the professor). (c) same student, same professor, two topics → **forbidden** (professor + student determine the topic).
6. **(0, \*) at City, (1, 1) at Restaurant** → [[#8. The restaurant example, decoded|§8]].
7. **Department 1 — N Employee, departments may be empty** → Department (0, \*), Employee (1, 1). The Chen 1 stands next to Department, but (1, 1) stands next to **Employee** ([[#5.3 The big trap the numbers sit on opposite sides|§5.3]]).
8. **Face (3, \*), Point (3, \*)** → [[#5.2 The polyhedron example|§5.2]].
9. **Weak entity** → [[#7.1 Weak entities|§7.1]].
10. **is_a vs. part-of** → [[#7.3 Aggregation (part-of)|§7.3]] table.
11. **Entity vs. attribute (address)** → [[#9.1 Entity vs. attribute|§9.1]].
12. **Retake exams** → [[#9.2 Entity vs. relationship|§9.2]].
13. **Thesis advisors** → [[#9.3 Binary vs. ternary relationship|§9.3]].
14. **The library model:** a **copy** of a book is like a room in a building: "copy 2" only means something together with its book → **Copy** is **weak**, owned by **Book**, with partial key CopyNr; full key (ISBN, CopyNr). **Member** borrows copies: a member can have none or many → Member (0, \*); a copy is lent to at most one member at a time → Copy (0, 1). A due date fits as an attribute of the borrows relationship (it belongs to the loan, not to the member or the copy alone).
15. **Restaurant from memory** → [[#8. The restaurant example, decoded|§8]].

## ✅ The "Can I…?" list, decoded
Phases → [[#1. Phases of database design|§1]] · drawing the basic pieces → [[#2. Basic building blocks|§2]] · Chen cardinalities → [[#3. Cardinalities, simple form (1 1, 1 N, N M)|§3]] · ternary relationships → §4 · (min, max) and conversion → [[#5. Cardinalities in (min, max) notation|§5]] · roles → [[#6. Roles and recursive relationships|§6]] · weak entities → [[#7.1 Weak entities|§7.1]] · is_a vs. part-of → [[#7.2 Generalization (is_a)|§7.2–7.3]] · restaurant → [[#8. The restaurant example, decoded|§8]] · design decisions → [[#9. Design decisions|§9]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| (min, max) | how often each entity of this type takes part (at least / at most) |
| `*` | any number |
| 1:1, 1:N, N:M (Chen) | one-to-one, one-to-many, many-to-many; the letter describes the partner |
| Aggregation (part-of) | "consists of" |
| Attribute | a property (drawn as an oval) |
| Composite key | a key made of several attributes |
| Conceptual / logical / physical design | the plan / the tables / the storage |
| Connection trap | reading a connection from a path that isn't really stored |
| Domain | an attribute's type |
| Entity / entity type (set) | one object / all similar objects (rectangle) |
| ER model | Entity-Relationship model: things, properties, connections |
| Existence dependency | the weak entity only exists with its owner |
| Function $A \times B \to C$ | each (A, B) pair determines exactly one C |
| Generalization (is_a), inherit | supertype/subtype; subtypes get the supertype's attributes and key |
| Identifying relationship | links a weak entity to its owner (double diamond) |
| Mandatory / optional participation | min ≥ 1 / min = 0 |
| Mermaid | text-based diagram tool used in the original |
| Partial key | a weak entity's own key part, unique only per owner (dashed) |
| Polyhedron, face, edge, point, tetrahedron | a flat-faced solid and its parts; the smallest one has 4 faces |
| Recursive relationship | the same entity type takes part twice |
| Relationship | a connection between entity types (diamond) |
| Role | how an entity takes part (predecessor / successor) |
| Specification | the text describing the requirements |
| Ternary relationship | a connection of three entity types |
| Total participation | every entity must take part (double line) |
| Weak entity | can't be identified without its owner (double rectangle) |

---
➡️ Now open [[DB 07 ER Model and Conceptual Design]] and read it from the top. This is the last DB companion so far.
