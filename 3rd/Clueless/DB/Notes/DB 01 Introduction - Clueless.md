---
title: Introduction (explained from zero)
aliases:
  - DB 01 Clueless
course: Databases
code: DB 01
type: clueless
companion-to: "[[DB 01 Introduction]]"
assumes: nothing (first note of the course)
up: "[[00 DB Plan]]"
prev:
next: "[[DB 02 Relational Model and Relational Algebra - Clueless]]"
tags:
  - db
  - clueless
---

# DB 01 — Introduction, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[DB 01 Introduction]] · **Assumes:** nothing at all. This is where the Databases course starts.
> 1. Read **[[#0. Before you start computer basics this course takes for granted|§0]]** first: a few everyday computer ideas the whole course builds on.
> 2. Then go section by section; the section numbers match the original.
> 3. Unknown word in the original? See the **📖 Mini-dictionary** at the bottom.
>
> Next: [[DB 02 Relational Model and Relational Algebra - Clueless]]

---

## 0. Before you start: computer basics this course takes for granted

### 0.1 Programs, processes and memory
- A **program** is a list of instructions a computer follows (a web browser, a game, a banking app).
- A program that is **running right now** is called a **process**. When you close it, the process ends.
- A computer has two kinds of storage:
  - **Main memory** (RAM): very fast, but it **forgets everything** when the process ends or the power goes off. Like a whiteboard.
  - **Disk** (hard disk, SSD): much slower, but it **keeps** data after the power is off. Like a notebook.
- That difference is behind the word **persistent** in [[#1. Basic terms|§1]].

### 0.2 Files and records
- A **file** is a named chunk of data stored on disk (a photo, a document).
- Business data is often a list of similar items: one line per customer, per order, per product. Each such item is a **record** (e.g. one customer's name, address and phone number).
- Before databases, programs stored records directly in their own files. This course explains why that's a bad idea for important data.

### 0.3 Tables
Most databases in this course store records as **tables**, like a spreadsheet:

| MatrNr | Name | Birthday |
|---|---|---|
| 1001 | Anna | 2004-03-12 |
| 1002 | Ben | 2003-11-30 |

- Each **row** is one record (one student), each **column** one property (name, birthday). (**MatrNr** = *Matrikelnummer*, the German word for a student ID number.)

### 0.4 How to read the original's boxes and symbols

| You see | Read it as |
|---|---|
| `[!definition]` box | a definition to learn in exactly those words |
| `[!example]-` box | a worked example, folded: click to open |
| `[!warning]` box | a common trap |
| `[!question]-` box | a practice question; click to see the answer |
| the lines between `---` at the very top | file info: **course**, **lecture** number, **source** = the professor's slide file, **sheet** = the exercise sheet (homework) for this lecture |
| `:=` (in the tables of [[#5. Error handling and synchronization\|§5]]) | "**becomes**": `acc1 := acc1 − 10` = "the new value of acc1 is the old value minus 10" |
| text in `code font` | something typed into a computer exactly like that |

"WS26/27" = winter semester 2026/27.

---

## The two opening boxes, decoded
- **Big picture:** a **database (DB)** is an organised, long-lasting collection of data about some part of the world (the students of a university, the products of a shop). A **DBMS** (*database management system*) is the general-purpose software that looks after it. Why not just files? Because a DBMS gives you six things "for free" ([[#2. Six reasons for using a DBMS|§2]]). The course is about **using** a DBMS: how data is organised in tables (the **relational model**, DB 02), the query language **SQL** (DB 04–06), how to **design** a database (**ER**, DB 07; **normal forms** = rules for good table design, later) and a glimpse of how it's stored physically.
- **Exam focus:** the three levels and the two kinds of independence ([[#3. Data independence and the three-level architecture|§3]]); turning a step-by-step procedure into a "what I want" question ([[#4. Declarative vs. imperative queries|§4]]); the two bank-account stories ([[#5. Error handling and synchronization|§5]]); the user roles ([[#7. Database users|§7]]); data model vs. schema ([[#8. Data modelling|§8]]).

---

## 1. Basic terms
- **Data**: facts written down in a fixed, agreed form, so people or machines can pass them on, read and process them. "Characters to which meaning is or might be assigned": the characters `100` are data; that they mean "100 euros in account 1" is their meaning.
- **Database (DB)**: a **structured** (organised by fixed rules) collection of **persistently stored** data about the things ("**entities**") of the part of the world you're modelling: students, courses, accounts…
- **DBMS**: the **general tool** (software) for managing and accessing a database. One DBMS can run many different databases.
- **Persistent** = long-lasting: the data **survives the end of the process** that created it ([[#0.1 Programs, processes and memory|§0.1]]). Data that disappears when the program ends is **transient** or **volatile**.

**When do we use databases?** When there's **a lot of data** and/or the data is **valuable** (losing it would hurt).
- Traditional uses: business data, accounting, administration.
- Today also: web search, **data mining** (searching big data for patterns), science and medicine, combining information from many sources. You use databases indirectly every time you use Google, Amazon, eBay or almost any website: the website's **back-end** (the hidden part running on the company's computers) stores everything in a database.

**The systems named in the original:**
- Commercial (you pay): **Oracle**, **IBM DB2**, **Microsoft SQL Server** and **Access**.
- Free: **PostgreSQL**, **MySQL**, **HSQLDB** (the one used in the exercises).
- **NoSQL**: databases that don't use tables and SQL but other ways of storing data (documents, key-value pairs…): **MongoDB**, **Redis**, **Cassandra**.

---

## 2. Six reasons for using a DBMS
Imagine every program kept its own files. The six reasons are the six headaches a DBMS takes away:

| Reason | Plain meaning | Explained in |
|---|---|---|
| **Data independence** | programs keep working even when the way data is organised or stored changes | [[#3. Data independence and the three-level architecture\|§3]] |
| **Declarative queries** | you say **what** you want, not **how** to find it | [[#4. Declarative vs. imperative queries\|§4]] |
| **Error handling** | after a **crash** (the computer fails in the middle of work), the DBMS repairs the data to a **consistent** state (one that makes sense, with nothing half-done) | [[#5.1 Crash recovery the money transfer\|§5.1]] |
| **Synchronization of concurrent users** | many people can use the data **at the same time** ("concurrently") without messing up each other's work | [[#5.2 Concurrent users the lost update\|§5.2]] |
| **Data integrity** | the DBMS checks **rules** that the data must follow | [[#6. Data integrity\|§6]] |
| **Efficiency and scalability** | it stays fast even with huge amounts of data, much more than fits in main memory. Disks are slow ([[#0.1 Programs, processes and memory\|§0.1]]), so the DBMS **optimizes** (finds clever, fast ways to do the work). *Scalability* = still works well when the data grows a lot | — |

---

## 3. Data independence and the three-level architecture

### The three levels, with a restaurant picture
- **External view** = the **menu**. Each guest sees what they need, in the form they like. In a database: **how a user (or user group) sees the data**. Different groups can get different views (Peter sees his grades, the exam office sees everyone's).
- **Conceptual / logical view** = the **recipes**. What dishes exist and what goes into them. In a database: **how the data is organised from the application's point of view**, e.g. which tables exist and which columns they have. Database **designers** work here.
- **Internal / physical view** = the **kitchen storeroom**: which shelf, which fridge. In a database: **how the data is actually stored on disk**: files, **indexes** (look-up aids, like the index at the back of a book that tells you on which page a word appears), storage structures. The **DBA** ([[#7. Database users|§7]]) and the DBMS itself deal with this.

A **schema** is the description of one level (external schema, logical schema, internal schema).

**Data independence** = what happens on a lower level is **invisible ("transparent")** to the levels above. The guest doesn't care which shelf the tomatoes sit on.

### The two kinds
- **Physical data independence:** changes at the **internal** level (the storeroom) don't affect the **logical** level (the recipes), and so not the programs either.
  - Example: the DBA adds an index or reorganises the files to make things faster → every query and every program keeps working **unchanged**.
  - **Every modern DBMS provides this.**
- **Logical data independence:** changes at the **logical** level (the recipes) don't affect the **external** views (the menus).
  - Example: one table is split into two. If the designer also creates a **view** (a saved query that looks like a table, DB 06) with the old table's name and shape, old programs keep working.
  - This one **depends on good design**; the DBMS can't guarantee it on its own.

**Sheet 1, ex. 1, explained:** the DBA changes the **storage structure** (internal level) to speed up queries, and afterwards **all programs need changing**. The change at the bottom level was visible further up, so **physical** data independence was violated.

---

## 4. Declarative vs. imperative queries
- **Imperative** = you give **step-by-step instructions** on **how** to get the result. Like guiding a taxi: "drive straight, turn left at the bakery, second right…".
  - Database example: "open the employee file; look at every record one by one; check its qualification; if it says computer scientist, add the name to the output list".
- **Declarative** = you only say **what** you want. Like telling the taxi driver "to the station, please" and letting them pick the route.
  - "Find the names of all computer scientists."
- **Why declarative is better:** you **don't need to know how the data is stored** (which file, which order), the question is **much simpler** to write, and the DBMS picks the **fastest way** to answer it (it knows the indexes and storage, you don't).
- A **query** is simply a question to the database.

**Sheet 1, ex. 2, explained:** a procedure reads every record of a file ADDRESS, copies the ones of people living in Bonn into a file RESULT, and shows RESULT. As a "what I want" sentence: **"Show all addresses of people who live in Bonn."** The original also shows it in **SQL**, the query language you'll learn in DB 04: `select * from Address where City = 'Bonn'` = "select **all columns** (`*`) **from** the table Address, keeping only rows **where** the column City equals Bonn".

---

## 5. Error handling and synchronization

### 5.1 Crash recovery: the money transfer
- A **transaction** = a group of steps that belong together and must happen **completely or not at all** (e.g. "move 10 euros from account 1 to account 2").
- **read(acc1)** = fetch the value of acc1 from the database; **write(acc1)** = store the new value back into the database. The calculation in between happens only in the program's memory.

**The table, line by line** (both accounts start at 100):
1. read acc1 → 100.
2. compute 100 − 10 = 90 (only in memory; the database still says 100).
3. write → the database now says acc1 = **90**.
4. read acc2 → 100.
5. compute 100 + 10 = 110 (in memory).
6. write → the database now says acc2 = **110**.

**The crash:** if the computer fails right **after step 3**, the database says acc1 = 90 and acc2 = 100. **10 euros have vanished.** The data is **inconsistent** (it contradicts reality: no money should disappear).

**The fix:** the DBMS writes every change into a **log file** (a diary of "I'm about to change X from 100 to 90"). After a crash it reads the diary and puts the database back into the **last consistent state before the crash**: here it **undoes** step 3, back to 100 / 100. The transfer can then be redone properly.

### 5.2 Concurrent users: the lost update
Two transactions run **at the same time** on the same account (start 100): T1 wants to add 10, T2 wants to add 20. The right end result is 130.

**The table, line by line:**
1. T1 reads acc1 → 100.
2. T1 computes 100 + 10 = 110 (in its memory).
3. T2 reads acc1 → still **100** (T1 hasn't written yet).
4. T2 computes 100 + 20 = 120.
5. T2 writes → database: **120**.
6. T1 writes its 110 → database: **110**.

T2's addition is **overwritten**: T1 based its calculation on the old value 100. This is the **lost update**. Like two people editing the same shopping list on separate copies; whoever saves last wipes out the other's changes.

**The fix:** the DBMS **synchronises** access (it controls who may read and write when, e.g. by making T2 wait until T1 is done). Each user then experiences the database **as if it were their own private store**.

---

## 6. Data integrity
- Real data follows **rules**. If the database designer writes these rules down (**integrity constraints**), the DBMS **checks** every change against them and refuses changes that break them. That catches mistakes by **users** (typos) and by **programs** (bugs).
- The original's examples:
  - the salary must be a whole number (an **integer**);
  - the salary must be **between 10 000 and 100 000**;
  - **every member of a department must be an employee**. Rules like this one, where an entry in one place must match an existing entry somewhere else, are called **referential integrity** (you'll meet them again in DB 02).

---

## 7. Database users

| Role | Who they are, in plain words |
|---|---|
| **End user** | people who use the data. **Naïve / casual** users click through **forms** and **front-ends** (the screens of an app, e.g. a shop cashier's program). **Sophisticated** users write their own **ad hoc queries** ("ad hoc" = made up on the spot for one question) |
| **Application programmer** | **builds the programs** (apps, reports) that work with the database; end users then use those programs |
| **Database administrator (DBA)** | the database's caretaker: defines and manages the **schema** ([[#3. Data independence and the three-level architecture\|§3]]); defines **views** for programs and users; **monitors and tunes performance** (makes it faster, which means changing the **internal schema**: indexes, storage); **loads** data and **reformats** the database; responsible for **security** (who may see what) and **reliability** (backups, recovery) |

**Sheet 1, ex. 3, explained** (a stock-keeping system for a warehouse):
- *Build a report tool computing the daily value of all items in stock* → building a program → **application programmer**.
- *Update how many of a product are available* → everyday use through a form → **end user**.
- *Delete the account of someone who left the company* → user management = security → **DBA**.
- *Change the storage structure* → internal level, performance → **DBA**.
- *Answer phone calls about stock levels* → looking things up through an app or a quick query → **end user**.

---

## 8. Data modelling
A DBMS is **generic**: it can store anything. To use it for one particular job, you must **tailor** it: describe what kind of data you have and what rules apply.

**Data model vs. schema**, with a language picture:
- **Data model** = the **language** you describe data in, in general. Example: the **relational model** says "everything is described as tables".
- **Schema** = a **concrete description written in that language**, for one particular collection of data. Example: `Student(MatrNr, Name, Birthday)` = "there's a table Student with the columns MatrNr, Name and Birthday" ([[#0.3 Tables|§0.3]]).
- Like "English" (the language) vs. one particular letter written in English.

**Modelling = abstraction** (leaving out what doesn't matter), in three steps:
1. Decide which parts of reality **matter** for your application (a university needs students' names, not their shoe size).
2. Describe them in a **conceptual model**: a drawing or plan that's independent of any database software.
3. **Translate** that plan into a **logical model** that a DBMS understands (usually tables).

| Conceptual models (for planning) | Logical models (what a DBMS uses) |
|---|---|
| **ER** (*Entity-Relationship*): boxes for things and lines for how they relate (DB 07) | **hierarchical** (data as a tree, like folders) · **network** (records linked by pointers in any shape) · **relational** (tables; the main topic of this course) · **object-oriented** (data as "objects" like in programming) · **object-relational** (tables plus object features) · **semi-structured** (flexible formats like XML or JSON, where records don't all have the same fields) |
| **UML** (*Unified Modeling Language*): a standard set of diagrams used in software design | |

**Course focus:** the relational model · SQL · database design · normal forms · an overview of physical storage.

---

## ✍️ The practice questions, decoded
1. **Define DB, DBMS, persistence** → [[#1. Basic terms|§1]].
2. **Six reasons** → [[#2. Six reasons for using a DBMS|§2]].
3. **Three levels, two independences** → [[#3. Data independence and the three-level architecture|§3]]. Physical independence exists in all modern systems; logical depends on the design.
4. **Storage change breaks programs** → physical data independence violated ([[#3. Data independence and the three-level architecture|§3]]).
5. **Bonn query** → [[#4. Declarative vs. imperative queries|§4]].
6. **Crash after step 3** → [[#5.1 Crash recovery the money transfer|§5.1]]: 10 units lost; the log lets the DBMS restore the last consistent state.
7. **T1 + 10, T2 + 20** → [[#5.2 Concurrent users the lost update|§5.2]]: ends at 110 instead of 130 = lost update; prevented by synchronisation.
8. **Assign roles** → [[#7. Database users|§7]].
9. **Data model vs. schema, models** → [[#8. Data modelling|§8]].
10. **Integrity constraints** → [[#6. Data integrity|§6]]: they catch errors of users and programs.

## ✅ The "Can I…?" list, decoded
Terms → [[#1. Basic terms|§1]] · six reasons → [[#2. Six reasons for using a DBMS|§2]] · three levels and independence → [[#3. Data independence and the three-level architecture|§3]] · declarative vs. imperative → [[#4. Declarative vs. imperative queries|§4]] · crash and lost update → [[#5. Error handling and synchronization|§5]] · integrity → [[#6. Data integrity|§6]] · roles → [[#7. Database users|§7]] · data model vs. schema → [[#8. Data modelling|§8]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Ad hoc query | a question made up on the spot |
| Application / application programmer | a program using the DB / the person who builds it |
| Back-end | the hidden part of a website running on the company's computers |
| Concurrent | at the same time |
| Conceptual model | a plan of the data independent of software (ER, UML) |
| Consistent / inconsistent | makes sense, nothing half-done / contradicts reality |
| Crash | the computer failing in the middle of work |
| Data | facts written in a fixed form; characters with (possible) meaning |
| Data independence (physical / logical) | lower-level changes stay invisible to higher levels |
| Data integrity / integrity constraint | data following rules / one such rule the DBMS checks |
| Data mining | searching large data for patterns |
| Data model | the general "language" for describing data (e.g. relational) |
| Database (DB) | organised, persistent collection of data |
| DBA | database administrator |
| DBMS | database management system: the software managing a DB |
| Declarative / imperative | say what you want / say how to do it step by step |
| Disk / main memory | slow but permanent storage / fast but forgetful storage |
| End user (naïve, casual, sophisticated) | person using the data via forms or own queries |
| Entity | a thing of the modelled world (a student, an account) |
| External / logical / internal view | what users see / how data is organised / how it's stored |
| Front-end, form | the screens of an app that users click through |
| HSQLDB | the free DBMS used in the exercises |
| Index | look-up aid that speeds up finding data |
| Integer | whole number |
| Log file | the DBMS's diary of all changes, used for recovery |
| Logical model | a model a DBMS uses (relational, hierarchical, network, OO, …) |
| Lost update | one user's change overwritten by another's |
| MatrNr | Matrikelnummer: student ID number |
| NoSQL | databases not based on tables and SQL |
| Optimization | finding the fastest way to do something |
| Persistent / transient (volatile) | survives the process / disappears with it |
| Process | a running program |
| Query | a question to the database |
| read / write | fetch a value from the DB / store a value into it |
| Record | one item of data (one row) |
| Referential integrity | an entry must match an existing entry elsewhere |
| Relational model | describing all data as tables |
| Scalability | still working well as data grows |
| Schema | concrete description of one data collection |
| SQL | the standard query language for relational databases |
| Transaction | a group of steps that must happen completely or not at all |
| Transparent | invisible to the level above |
| UML | Unified Modeling Language: standard design diagrams |
| View | a saved query that looks like a table |

---
➡️ Now open [[DB 01 Introduction]] and read it from the top. Next companion: [[DB 02 Relational Model and Relational Algebra - Clueless]]
