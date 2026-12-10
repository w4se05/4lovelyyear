---
title: Databases study plan
course: Databases
type: plan
lecturer: Prof. Klingemann
semester: WS2627
updated: 2026-11-27
up: "[[00 Start Here]]"
tags:
  - study-plan
  - databases
---

# 🗄️ Databases — Study Plan (target 1.0)

> [!abstract] Exam facts
> - **Written exam, 120 min** (module handbook B.Sc. Informatik). Allowed aids, exam date and old exams: **not announced** → ask Prof. Klingemann after a lecture (also: *"Are there sample exam questions?"*).
> - Two lectures per week (Mondays 11:45, room 4-8, + second slot). The slides are **cumulative**: always study from the newest file ("Relational Model", "SQL 1 - N").
> - Taught so far: introduction · relational model · relational algebra · tuple calculus · SQL 1–8 (now one file, [db2627_sql.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Lect/db2627_sql.pdf)) · **Database Design 1–2: ER model** (4 Dec). **Still to come** (module handbook): mapping ER → relations · normalization · SQL programming (functions, procedures, triggers) · transactions · user administration.
> - Practice tool: **HSQLDB** (`WS2627/Databases/runHSQLDB.sh`, [hsqldb.org](https://hsqldb.org)). The exam is on **paper** → always write first, run second.
> - Back to [[00 Start Here]] · [[Master Calendar]]

## 📊 Dashboard
Every note, practice page and card deck of this course. Set `status` in a note's properties (to-learn, learning, review, solid) and it shows here.

![[Study Dashboard.base#DB]]

## 🗺️ Course mind map
```mermaid
mindmap
  root((Databases))
    Introduction
      three views and data independence
      declarative queries
      crash recovery and lost update
      integrity constraints
      user roles and data models
    Relational model
      schema instance keys
      relational algebra
      division for all queries
      tuple calculus and safety
    SQL
      select from where
      null and three valued logic
      subqueries exists in any all
      group by having
      for all patterns
      recursion
      modification DDL views
    Database design
      phases
      ER model and cardinalities
      weak entities, is_a, part-of
      design decisions
    Coming next
      mapping ER to relations
      normalization
      SQL programming and triggers
      transactions
```

## 📍 Topic tracker
| Lectures | Topic | Note | Deck | Sheets | Conf. | Status |
|---|---|---|---|---|---|---|
| 1–2 | Introduction | [[DB 01 Introduction]] | [[DB-1 Relational Model]] §Introduction | [sheet 1](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Ex/db2627_sheet01.pdf) | | ☐ |
| 2–5 | Relational model, relational algebra | [[DB 02 Relational Model and Relational Algebra]] | [[DB-1 Relational Model]] | [sheet 2](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Ex/db2627_sheet02.pdf) · [sheet 3](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Ex/db2627_sheet03.pdf) · [sheet 4](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Ex/db2627_sheet04.pdf) ex. 1 | | ☐ |
| 5–6 | Tuple calculus | [[DB 03 Relational Tuple Calculus]] | [[DB-1 Relational Model]] | sheet 4 ex. 2 · [sheet 5](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Ex/db2627_sheet05.pdf) ex. 1 | | ☐ |
| 7–9 | SQL basics, NULL, joins, set operations, DDL | [[DB 04 SQL Basics]] | [[DB-2 SQL]] | sheet 3 ex. 3 · sheet 4 ex. 3–4 | | ☐ |
| 9–12 | Subqueries, aggregation, group by / having | [[DB 05 SQL Subqueries, Aggregation and Grouping]] | [[DB-2 SQL]] | sheet 5 ex. 2 · [sheet 6](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Ex/db2627_sheet06.pdf) | | ☐ |
| 12–14 | For all, recursion, modification, views | [[DB 06 SQL Quantifiers, Recursion, Modification and Views]] | [[DB-2 SQL]] | [sheet 7](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Databases/Ex/db2627_sheet07.pdf) | | ☐ |
| 15–16 | Database design 1–2: ER model, (min, max), weak entities, generalization, design decisions | [[DB 07 ER Model and Conceptual Design]] | [[DB-3 ER Model]] | sheet 8 is SQL → [[DB 06 SQL Quantifiers, Recursion, Modification and Views\|DB 06]] §7; no ER sheet yet | | ☐ |
| 17+ | ER → relations, normalization, transactions … | DB 08+ (added when taught) | — | coming | | ☐ |

**Your study material:** the notes `Notes/DB 01–07` (each ends with ✍️ Practice: every sheet task with my worked solution hidden, plus extra drills, and ✅ Can I…?) · [[DB Query Patterns]] (the pattern list: every query type in RA, tuple calculus and SQL, plus the 16 traps) · [[DB Test Database]] (paste into HSQLDB; expected results for all sheet tasks). New topics get a note **DB 07, 08…** when they are taught.

## 🛠️ Method: write queries on paper until the patterns are automatic
- **One session a week (60–90 min, after Monday's lecture):** one sheet **on paper** → predict the result on a tiny instance → run it in HSQLDB (include an empty table, a NULL and a tie) → log *why* it was wrong in the [[Error Log]]. Details in "How to practise SQL" below.
- **Pattern list:** [[DB Query Patterns]] already holds the patterns and traps. Drill it with the RA/TC/SQL columns covered; every new trap you hit goes into its Traps section.
- **Cards:** keep only the NULL / duplicate / trap cards in [[DB-2 SQL]]. Everything else is practised by writing queries, not by flashcards.
- **New topics** (ER, normalization, transactions): a new note per topic in the same format, plus their sheets.

## 📅 Week by week (matches the [[Master Calendar]])
**Phase A, one DB session a week (30 Nov – 24 Jan)**
- [ ] **30 Nov – 6 Dec:** sheets 1–2 on paper (RA evaluation on the small relations)
- [ ] **7–13 Dec:** sheets 3–4 (RA, tuple calculus, first SQL), paper first, then HSQLDB
- [ ] **14–20 Dec:** sheet 5
- [ ] **21–27 Dec:** [[DB Query Patterns]] mini-marathon on paper + add your own traps
- [ ] **4–10 Jan:** sheet 6
- [ ] **11–17 Jan:** sheet 7 (`all`, recursion, query equivalence)
- [ ] **18–24 Jan:** sheet 8 (best per group, views, generalization) + draw the restaurant ER diagram from memory ([[DB 07 ER Model and Conceptual Design#8. Worked example restaurants|DB 07 §8]])
- [ ] Ask Prof. Klingemann: allowed aids? exam date? old exam or sample questions?

**Phase B, build-up (25 Jan until E−14)**
- [ ] 🧪 **SQL marathon:** 15 queries from sheets 4–7 on paper in 60 min → run all in HSQLDB
- [ ] **Three-languages drill:** 5 queries each in RA, tuple calculus and SQL
- [ ] ER → tables and normalization sheets
- [ ] 🧪 **Mock 1** (120 min, recipe below)

**Phase C, exam mode**
- [ ] **E−14 … E−8:** daily: 10 SQL queries on paper in 25 min + 1 RA / tuple-calculus task + 1 new-topic task
- [ ] **E−7 and E−4:** 🧪 **mocks 2 and 3** (120 min) · re-read the pattern list and the traps
- [ ] **E−2 … E−1:** Error Log · sleep · nothing new

**Mock recipe (120 min, paper):** evaluate 2 RA expressions on given relations (15') · 3 RA queries (20') · 2 tuple-calculus queries (15') · 6 SQL queries incl. one "for all", one GROUP BY/HAVING, one `all`/`exists`, one recursion (45') · 1 equivalence/NULL reasoning question (10') · new topics: ER → tables, normalization, transactions (15').

## ⭐ Gold examples — master these closed-book
1. **Evaluate RA expressions** on the small relations R, S, T of sheets 2–3 (projection removes duplicates!) → [[DB 02 Relational Model and Relational Algebra#4. Worked sheets|DB 02 §4]]
2. **Division** — "students who attend all lectures": RA formula → tuple calculus with ∀ → SQL double `not exists` → SQL counting · [[DB 02 Relational Model and Relational Algebra]] §3.8 · [[DB 06 SQL Quantifiers, Recursion, Modification and Views#1. "For all" queries|DB 06 §1]]
3. **GROUP BY / HAVING ranking** (professors by average grade, passed exams only) → [[DB 05 SQL Subqueries, Aggregation and Grouping]] §4 (sheet 5, 2d–e)
4. **Query equivalence with `all`, `max` and empty relations** → [[DB 06 SQL Quantifiers, Recursion, Modification and Views]] §6 (method: test empty, one tuple, ties)
5. **Median via correlated counting** → [[DB 05 SQL Subqueries, Aggregation and Grouping]] §4 (sheet 6, 1g)
6. **Recursion** ("lecture-connected") → [[DB 06 SQL Quantifiers, Recursion, Modification and Views]] §6 (sheet 7, 1c)
7. **Tuple calculus with nested ∃** (students of Prof. Schmitt) → [[DB 03 Relational Tuple Calculus#1.3 Formulas|DB 03 §1.3]]

## 🧠 How to practise SQL so it sticks
1. Read the task, write the query **on paper** (as in the exam).
2. Predict the result on a tiny instance (3–4 tuples per table).
3. Run it in HSQLDB with your own test data — include an **empty table**, a **NULL** and a **tie**.
4. Wrong? Log *why* in the [[Error Log]] (wrong pattern / NULL / grouping / duplicates), not just the fixed query.
