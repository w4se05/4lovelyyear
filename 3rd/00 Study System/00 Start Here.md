---
title: Start Here
type: study-system
updated: 2026-11-27
tags:
  - study-system
---

# 🎯 WS26/27 Study System — Start Here

> [!abstract] The whole idea in one sentence
> Each course gets **one method that matches how it is graded**: past exams for OS, explaining out loud for CompNet, paper drills for DB, timed R for Statistics, and writing the report as you learn for SWE-A. Your long notes are a **reference library**: you search them, you don't re-read them.

## 🎯 One method per course
| Course | Graded by | Method | Plan |
|---|---|---|---|
| **SWE-A** | Team report, **Mon 25 Jan**: ≥ 10 pages + 4 UML diagrams per person | Write one report section per topic, the week you learn it | [[00 SWE-A Plan]] |
| **Operating Systems** | Written, 90 min, 90 pts · calculator + 1 handwritten A4, **one side** | Past exams and sheets closed-book · A4 sheet as your summary · OS cards daily | [[00 OpSys Plan]] |
| **Computer Networks** | Written, 90 min · aids not announced (WS25: 1-sided cheat sheet + calculator) | Exercise session every week · self-check questions out loud after each lecture · formula sheet · [[CN Mock Exam]] | [[00 CompNet Plan]] |
| **Databases** | Written, 120 min, on paper · aids not announced | Sheets on paper → HSQLDB → log why it was wrong · one-page pattern list | [[00 DB Plan]] |
| **Statistics** | Computer-based in R, 90 min · notes + Intro to R on the PC, 1 double-sided sheet, own keyboard | Blank Rmd against a timer, then the solution · interpretation sentence after every result · cheat sheet grows | [[00 Statistics Plan]] |

Exam weeks: **1–20 Feb 2027**. Week by week for everything: **[[Master Calendar]]**.

## ✅ Still open
- [ ] **Exam registration:** for OS, exchange students must register **in person at the Prüfungsamt** (Prof. Baun's FAQ). Ask there about the other three and the deadline.
- [ ] New rule since WS26/27: you can no longer withdraw from an exam without a reason. Missing it without a medical certificate = **5.0**.
- [ ] Ask Prof. Hahm (CompNet) and Prof. Klingemann (DB): allowed aids? exam date? sample questions?
- [ ] Ask in SWE-A: is there also a written exam?
- [ ] Turn your **Obsidian Git** backup back on. The last backup was on 8 July; none of your 3rd-year notes are backed up.

## 🔁 The rhythm
**Until 24 Jan (~8–9 h a week on top of lectures):** two SWE-A blocks, one practice session per exam course, OS cards in the evening. Weekends free. Details and the default week: [[Master Calendar#🧩 Default week until 24 Jan|Master Calendar]].
**From 25 Jan:** one 90–120 min exam block a day, rotating the four courses, with past exams and mocks.
**From E−14 of each exam:** exam mode for that course (see its plan).
**Sunday, 20 min:** tick the calendar, read the [[Error Log]] (anything that happened twice becomes a card or a line on your A4/cheat sheet), look at next week.
**Minimum day** (sick/tired): OS cards only. Never zero.

## 🃏 Flashcards: OS only
- Review the **`os` deck** every evening, 10–15 min. Answer ✍️ cards **out loud**; you don't need to write the answers into the files.
- Delete any card that never comes up in a sheet or past exam. Add new cards only from questions you got wrong (max 3 per sheet or exam).
- The `cn`, `db` and `stats` decks stay in the vault but are **paused**. DB keeps only the NULL/duplicate trap cards. Open the others in exam mode if you want them.
- ⚠️ Keep **Settings → Spaced Repetition → "Convert \*\*bolded text\*\* to clozes" OFF**, otherwise your notes turn into hundreds of junk cards.

## 🛑 Four rules
1. **Start every session with a problem**, not with reading.
2. **Never re-read a whole note.** Search it (Ctrl+F / Ctrl+Shift+F) for what you got wrong.
3. **Stuck for more than 20 min?** Mark it ❓, move on, ask in the exercise session.
4. **No new summary files.** Your summaries are the OS A4 sheet, the CN formula sheet (+ the CN mock exam), the DB pattern list, the Stats cheat sheet and the SWE-A report.

## 🗑️ What was dropped on 27 Nov (and why)
The first version of this system (25 Nov) ran the same loop on every course: pre-questions, a blank-page mind map, a lean note and a deck for every lecture, ✍️ answers written into the card files. That was ~385 cards and several hours of overhead a week, and it left SWE-A out. It is replaced by the methods above. Mind maps and lean notes are now optional, only for topics that really confuse you ([[AI Prompts v2#Prompt A — Recall layer for a new lecture|Prompt A]] still works for that). Old versions: `00 Study System/.backup 2026-11-27/` (and `.backup 2026-11-25/` for your notes before the first edit), visible in File Explorer.

## 🧭 Map
- 📊 [[Study Dashboard.base|Study dashboard]]: all lecture notes by course, with status, Clueless versions and cards. Views per course are embedded in each plan.
- [[Master Calendar]] · [[Error Log]] · [[AI Prompts v2]] · Project Instructions (one Claude Project instruction per course): [[CompNet Project Instructions|CN]] · [[Databases Project Instructions|DB]] · [[OpSys Project Instructions|OS]] · [[Statistics Project Instructions|ST]] · [[SWE-A Project Instructions|SE]]
- Plans: [[00 SWE-A Plan]] · [[00 OpSys Plan]] · [[00 CompNet Plan]] · [[00 DB Plan]] · [[00 Statistics Plan]]
- Notes (main study material, one per lecture, same format everywhere: [[Note Format]]):
  - OS [[OS 01 Fundamentals and Generations|01]] · [[OS 02 Classifications, Kernels and Booting|02]] · [[OS 03 Computer Architecture, IO and Storage|03]] · [[OS 04 HDD, SSD and RAID|04]] · [[OS 05 Memory Management|05]] · [[OS 06 File Systems|06]] · [[OS 07 Processes and Process Management|07]] · [[OS 08 Scheduling|08]] · [[OS 09 Synchronization, Deadlocks and IPC|09]] · [[OS 10 Virtualization|10]] · practice [[OS Calculations]] · [[OS Shell Reference]] · summary [[OS A4 Sheet Draft]]
  - CN [[CN 01 Basics|01]] · [[CN 02 Physical Layer|02]] · [[CN 03 Data Link Framing and Switching|03]] · [[CN 04 Data Link MAC and Error Control|04]] · [[CN 05 Network Layer IP|05]] · [[CN 06 Network Layer Routing|06]] · [[CN 07 Transport Layer|07]] · [[CN 08 Application Layer|08]] (06–08 from the WS25 edition) · practice [[CN Formula Sheet]] · [[CN Mock Exam]]
  - DB [[DB 01 Introduction|01]] · [[DB 02 Relational Model and Relational Algebra|02]] · [[DB 03 Relational Tuple Calculus|03]] · [[DB 04 SQL Basics|04]] · [[DB 05 SQL Subqueries, Aggregation and Grouping|05]] · [[DB 06 SQL Quantifiers, Recursion, Modification and Views|06]] · [[DB 07 ER Model and Conceptual Design|07]] · practice [[DB Query Patterns]] · [[DB Test Database]]
  - ST [[ST 01 Probability Models, Counting and Bayes|01]] · [[ST 02 Random Variables and Distributions|02]] · [[ST 03 Expectation, Limit Theorems and Monte Carlo|03]] · [[ST 04 Describing One Variable|04]] · [[ST 05 Two Variables, Contingency Tables and Data Workflow|05]] · practice [[ST R Cookbook]] · [[ST Timed Tasks]] · [[ST Exam Template.Rmd]] · summary [[ST Cheat Sheet Draft]]
  - SE [[SE 01 Introduction and Motivation|01]] · [[SE 02 Requirements Engineering|02]] · [[SE 03 UML Class Diagrams and Object-Oriented Analysis|03]] · [[SE 04 UML Behaviour Diagrams|04]] · [[SE 05 Software Process Models|05]] · [[SE 06 Scrum|06]] · practice [[SE UML Notation and Mistakes]] · summary [[SE Report Skeleton]]
  - Old notes (before the rewrite) are in `00 Study System/.backup 2026-11-27/old notes/`.

## 📊 All lecture notes
![[Study Dashboard.base#Lecture notes]]
