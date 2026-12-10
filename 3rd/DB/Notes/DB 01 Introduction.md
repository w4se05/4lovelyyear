---
title: 'Introduction: Data, DB and DBMS, Reasons for a DBMS, Data Independence, Users, Data Models'
aliases:
  - DB 01
course: Databases
code: DB 01
type: note
lecture: 1–2
source: WS2627/Databases/Lect/db2627_intro.pdf
sheet: 1
status:
up: "[[00 DB Plan]]"
prev:
next: "[[DB 02 Relational Model and Relational Algebra]]"
clueless: "[[DB 01 Introduction - Clueless]]"
tags:
  - db
  - note
---

# DB 01 — Introduction

> [!nav] ↑ [[00 DB Plan|Plan]] · → [[DB 02 Relational Model and Relational Algebra|DB 02]] · 🐣 [[DB 01 Introduction - Clueless|Clueless version]]

> [!abstract] The big picture
> A **database (DB)** is a structured, **persistent** collection of data about the part of the world we model. A **DBMS** is the generic software that manages it.
> Why not just files? Because a DBMS gives six things for free: **data independence, declarative queries, error handling (crash recovery), synchronization of concurrent users, data integrity, efficiency and scalability**.
> The course is about **using** a DBMS: the relational model, SQL, database design (ER, normal forms) and an overview of physical aspects.

> [!info] Exam focus
> - The ==three-level architecture== (external, logical, internal views) and ==logical vs. physical data independence==: be able to name which one is violated in a story (sheet 1, ex. 1).
> - Turn an ==imperative== procedure into a ==declarative== query (sheet 1, ex. 2).
> - The ==money transfer== (crash) and ==lost update== examples: what goes wrong, and which DBMS feature prevents it.
> - ==User roles==: end user, application programmer, DBA. Assign tasks to them (sheet 1, ex. 3).
> - ==Data model vs. schema==; conceptual vs. logical models.

---

## 1. Basic terms

> [!definition] Data, database, DBMS
> - **Data:** a representation of facts, concepts or instructions in a formalized way, suitable for communication, interpretation or processing by humans or machines. Characters to which meaning is or might be assigned.
> - **Database (DB):** a **structured collection of persistently stored data** about the entities of the modelled environment.
> - **Database management system (DBMS):** the **generalized tool** for managing and accessing the database.
> - **Persistent** = durable, the data **survives the lifetime of a process**. Non-persistent data is **transient (volatile)**.

^def-data-database-dbms

**When do we use databases?** When the **amount of data is large** and/or the **data is valuable**.
- Traditional: business data, accounting, administration.
- Today also: web search, data mining, scientific and medical databases, integrating information. We use DBs indirectly through Google, Amazon, eBay, website back-ends.

**Systems:**
- Commercial: **Oracle, IBM DB2, Microsoft SQL Server / Access**.
- Free: **PostgreSQL, MySQL, HSQLDB** (our exercise tool).
- NoSQL: **MongoDB, Redis, Cassandra**.

---

## 2. Six reasons for using a DBMS

| Reason | What it means |
|---|---|
| **Data independence** | applications don't depend on how data is structured or stored ([[#3. Data independence and the three-level architecture\|§3]]) |
| **Declarative queries** | say **what** you want, not **how** to get it ([[#4. Declarative vs. imperative queries\|§4]]) |
| **Error handling** | after a **crash**, the DBMS restores a **consistent state** ([[#5. Error handling and synchronization\|§5]]) |
| **Synchronization of concurrent users** | many users at once, each sees the DB as if it were their own ([[#5. Error handling and synchronization\|§5]]) |
| **Data integrity** | the DBMS checks **rules (integrity constraints)** given by the designer ([[#6. Data integrity\|§6]]) |
| **Efficiency and scalability** | large data, bigger than main memory; disk access is slow → **optimization** |

---

## 3. Data independence and the three-level architecture

> [!definition] Three views (levels)
> | Level | Describes | Who sees it |
> |---|---|---|
> | **External view** (external schema) | **how the user perceives the data**; one per user group (Peter, Alice, Bob…) | users, applications |
> | **Conceptual / logical view** (logical schema) | **how the data is structured from the application's point of view** (e.g. the tables) | designers |
> | **Internal / physical view** (internal schema) | **how the data is stored** (files, indexes, storage structures) | DBA, DBMS |
>
> **Data independence** = the details of lower levels are **invisible (transparent)** to higher levels.

^def-three-views-levels

> [!definition] Two kinds of data independence
> - **Physical data independence:** changes in the **internal** view do **not** affect the **logical** view. **Realized in all modern DBMS.**
>   Example: the DBA adds an index or changes the storage structure → queries and applications keep working unchanged.
> - **Logical data independence:** changes in the **logical** view do **not** affect the **external** views. **Depends on the database design** (e.g. **views** that hide the change; see [[DB 06 SQL Quantifiers, Recursion, Modification and Views]]).
>   Example: a table is split into two → a view with the old name and shape keeps old applications working.

^def-two-kinds-of-data-independence

> [!example]- Sheet 1, ex. 1: which principle is violated?
> The DBA changes the **storage structure** to speed up queries, and then **all applications must be adapted**.
> → **Physical data independence** is violated: a change at the **internal** level should be invisible to the logical level and the applications.

---

## 4. Declarative vs. imperative queries
- **Declarative:** the user tells the DBMS **what** data should be fetched. *"Find the names of all computer scientists."*
- **Imperative:** you describe **how**: open the employee file, look at each record, check the qualification, if yes add the name to the output list.
- **Advantages of declarative queries:** we **don't need to know the internal organization** of the data, and queries are **simpler**. The DBMS chooses the best way to execute them.

> [!example]- Sheet 1, ex. 2: rewrite as a declarative query
> The procedure reads every ADDRESS record, copies those of people living in Bonn into RESULT, and shows RESULT.
> Declarative: **"Show all addresses (all records of ADDRESS) of persons who live in Bonn."**
> In SQL (later): `select * from Address where City = 'Bonn'`.

---

## 5. Error handling and synchronization

### 5.1 Crash recovery: the money transfer
Transaction T1 transfers 10 from acc1 to acc2 (both start at 100):

| Time | T1 | acc1 | acc2 |
|---|---|---|---|
| 1 | read(acc1) | 100 | 100 |
| 2 | acc1 := acc1 − 10 | 100 | 100 |
| 3 | write(acc1) | **90** | 100 |
| 4 | read(acc2) | 90 | 100 |
| 5 | acc2 := acc2 + 10 | 90 | 100 |
| 6 | write(acc2) | 90 | **110** |

- **System crash after step 3:** acc1 = 90, acc2 = 100. **10 units have disappeared** → inconsistent.
- The DBMS keeps **log files** of all modifications. After a crash it **reconstructs a consistent state that existed before the crash** (here: undo step 3 → 100/100).

### 5.2 Concurrent users: the lost update
T1 adds 10 to acc1, T2 adds 20 to acc1 (start 100):

| Time | T1 | T2 | acc1 |
|---|---|---|---|
| 1 | read(acc1) → 100 | | 100 |
| 2 | acc1 := 100 + 10 | | 100 |
| 3 | | read(acc1) → 100 | 100 |
| 4 | | acc1 := 100 + 20 | 100 |
| 5 | | write(acc1) | **120** |
| 6 | write(acc1) | | **110** |

- Correct result would be **130**. T2's update is **lost** because T1 overwrites it with a value computed from an old read.
- A DBMS **synchronizes** concurrent access, so each user sees the DB like **their own personal data store**.

---

## 6. Data integrity
- Data values follow **rules**. If the schema designer declares them, the DBMS **checks** them and so prevents errors by **users** and by **application programs**.
- Examples of **integrity constraints:**
  - the salary must be an **integer**;
  - the salary must be **between 10 000 and 100 000**;
  - **each member of a department must be an employee** (referential integrity).

---

## 7. Database users

| Role | Tasks |
|---|---|
| **End user** | **naïve / casual** users work through **forms or application front-ends**; **sophisticated** users write **ad hoc queries** |
| **Application programmer** | **designs and implements applications** that access the DB (some used by end users) |
| **Database administrator (DBA)** | defines and manages the **schema**; defines **application and user views**; **monitors and tunes performance** (defines/modifies the **internal schema**); **loads and reformats** the DB; responsible for **security and reliability** |

> [!example]- Sheet 1, ex. 3: who does what? (inventory system)
> | Task | Role |
> |---|---|
> | Develop a reporting tool that computes the daily value of all items on stock | **application programmer** |
> | Update the number of available items of a product | **end user** (naïve, through a form) |
> | Delete the account of a user who left the company | **DBA** (security, user management) |
> | Modify the storage structure | **DBA** (internal schema, tuning) |
> | Answer phone requests about the stock of a product | **end user** (casual or naïve, via a front-end or ad hoc query) |

---

## 8. Data modelling
A DBMS provides **generic** functionality and must be **tailored** to the application: what kind of data, which extra requirements.

> [!definition] Data model vs. schema
> - **Data model:** **how** data is described in general (the language), e.g. the relational model.
> - **Schema:** a **concrete description of one particular collection of data**, written in a data model, e.g. `Student(MatrNr, Name, Birthday)`.

^def-data-model-vs-schema

**Modelling = abstraction**, in three steps:
1. Which parts of reality are **relevant** for my application?
2. Represent them in a **conceptual model**.
3. **Transform** it into a **logical model**.

| Conceptual models | Logical models |
|---|---|
| **Entity-Relationship model (ER)** | hierarchical, network, **relational**, object-oriented, object-relational, semi-structured |
| **UML** | |

**Course focus:** relational model · SQL · database design · normal forms · overview of physical aspects.

---

## ✍️ Practice (sheet 1 + review, answers hidden)

> [!question]- 1. Define database, DBMS and persistence.
> DB: structured collection of **persistently stored** data about the modelled entities. DBMS: the generalized **tool to manage and access** it. Persistent: **survives the process** that created it (else transient/volatile).

> [!question]- 2. Name the six reasons for using a DBMS.
> **Data independence, declarative queries, error handling, synchronization of concurrent users, data integrity, efficiency and scalability.**

> [!question]- 3. Name the three levels and the two kinds of data independence. Which is realized in all modern DBMS?
> External, logical (conceptual), internal (physical). **Physical** independence (internal changes don't affect the logical level) is realized everywhere; **logical** independence (logical changes don't affect external views) depends on the design.

> [!question]- 4. A DBA changes the storage structure and all applications must be adapted. Which principle is violated?
> **Physical data independence.**

> [!question]- 5. Write the ADDRESS/RESULT procedure as a declarative query.
> "**List all address records of persons who live in Bonn.**"

> [!question]- 6. In the money-transfer example, what happens on a crash after step 3, and how does the DBMS fix it?
> acc1 = 90, acc2 = 100 → **10 units lost**, inconsistent. The DBMS uses its **log** to restore the **last consistent state** before the crash.

> [!question]- 7. T1 adds 10, T2 adds 20 to acc1 = 100 with the interleaving of the slides. Final value and name of the problem?
> **110** instead of 130: **lost update**. Prevented by **synchronization** of concurrent users.

> [!question]- 8. Assign roles: reporting tool · update stock count · delete a leaver's account · change storage structure · answer phone requests.
> Application programmer · end user · DBA · DBA · end user.

> [!question]- 9. Data model vs. schema? Name two conceptual and three logical models.
> Data model = **how** data is described; schema = **concrete description** of one data collection. Conceptual: **ER, UML**. Logical: **relational, hierarchical, network** (also OO, object-relational, semi-structured).

> [!question]- 10. Give three integrity constraints and say whose errors they catch.
> Salary integer; salary between 10 000 and 100 000; every department member is an employee. Catches errors of **users and application programs**.

## ✅ Can I…?
- [ ] define data, DB, DBMS, persistence
- [ ] list the 6 reasons for a DBMS with one sentence each
- [ ] draw the 3-level architecture and explain **physical vs. logical** data independence with examples
- [ ] contrast declarative and imperative queries and rewrite a procedure declaratively
- [ ] explain the **crash** and **lost update** examples with the tables
- [ ] give examples of integrity constraints
- [ ] assign tasks to **end user / application programmer / DBA**
- [ ] distinguish data model and schema; conceptual and logical models

## 🔗 Sources
Slides: `WS2627/Databases/Lect/db2627_intro.pdf` · Sheet 1 · Next: [[DB 02 Relational Model and Relational Algebra]] · Patterns: [[DB Query Patterns]] · Plan: [[00 DB Plan]]
