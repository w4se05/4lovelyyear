---
title: Master Calendar
type: study-system
up: "[[00 Start Here]]"
updated: 2026-11-27
tags:
  - study-system
  - calendar
---

# 🗓️ Master Calendar v2: 30 Nov 2026 to the exams (1–20 Feb 2027)

> [!abstract] What changed on 27 Nov
> The old calendar ran the same loop (mind map, lean note, deck, ✍️ cards) on all four exam courses at once. This version is **lighter**: one method per course, matched to how it is graded.
> - **Until 24 Jan:** the **SWE-A report** gets the deep blocks. Each exam course gets **one practice session a week** (plus lectures and exercise sessions). The rest of your time is yours.
> - **25 Jan to E−14:** exam courses build up with past exams and mocks.
> - **E−14 to the exam:** exam mode.
> The course plans ([[00 SWE-A Plan|SWE-A]] · [[00 OpSys Plan|OS]] · [[00 CompNet Plan|CN]] · [[00 DB Plan|DB]] · [[00 Statistics Plan|ST]]) stay as **reference** (gold examples, past-exam links, cheat-sheet lists). When their weekly checkboxes disagree with this page, follow this page. Old version: `00 Study System/.backup 2026-11-27/`. Back to [[00 Start Here]].

## 🎯 One method per course
| Course | How it's graded | Method | Cards? |
|---|---|---|---|
| **SWE-A** | Team report, **Mon 25 Jan**: ≥ 10 pages + 4 UML diagrams (use case, class, activity, sequence) per person | **Write as you learn:** one report section per topic, checked against [UMLNotationSummary.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/UMLNotationSummary.pdf) | no |
| **OS** | 90 min, ~75 % "name/explain", 1 A4 sheet (one side) | **Past exams drive it.** Notes are for lookup only. The A4 sheet is your summary | **yes, 10–15 min a day.** Keep only cards that match a past-exam or sheet question |
| **CompNet** | 90 min, explain / choose / analyze, no past exams | **Exercise session every week** + answer the script's self-check questions **out loud** after each lecture. Small formula sheet | optional |
| **DB** | 120 min on paper, query writing | **Paper drills:** sheet on paper → run in HSQLDB → fix. One-page **pattern list** | only NULL/duplicate traps |
| **Statistics** | 90 min in R, open notes, 2-sided cheat sheet | **Blank Rmd against a timer** → compare with the solution file. Cheat sheet grows as you go | no |

## 🧩 Default week until 24 Jan
About **8–9 h** of study on top of lectures and exercise sessions. Move blocks around your timetable; just keep the count.

| | Block (45–90 min) | Evening |
|---|---|---|
| Mon | DB paper drill (after the lecture) | OS cards |
| Tue | **SWE-A** report section (90 min) · CN self-check questions out loud after the lecture (20 min) | OS cards |
| Wed | Stats: blank Rmd, 45 min timer | OS cards |
| Thu | OS lecture → add what's new to the A4 sheet · **SWE-A** team meeting / diagrams (90 min) | OS cards |
| Fri | OS sheet or past-exam part, closed-book (60–90 min) | — |
| Sat/Sun | Free · Sunday 20 min: tick this page, check the [[Error Log]], look at next week | — |

**Minimum day** (sick/tired): OS cards only. **Rule:** a missed SWE-A block is made up on the weekend; a missed exam block is just skipped that week.

## 🟦 Phase A: SWE-A first, exams kept alive (30 Nov – 24 Jan)
| Week | SWE-A report | OS | CN | DB | ST |
|---|---|---|---|---|---|
| **30 Nov – 6 Dec** | Your part of **introduction + requirements spec** (Lect 1). Agree who writes which section | past exam **WS24/25 untimed** (diagnostic) | sheet 2 | sheets 1–2 | Ex02 |
| **7–13 Dec** | **Use case diagram** + descriptions (Use Case Template.xlsx) | sheet 5 | sheet 3 | sheets 3–4 | Ex03 |
| **14–20 Dec** | **Class diagram** (attributes, types, visibility, multiplicities) | sheet 6 | self-check, scripts 02–05 | sheet 5 | Ex04 |
| **21–27 Dec** 🎄 24–26 off | **Activity diagram** | **A4 v1** | — | pattern list v1 | cheat sheet v1 |
| **28 Dec – 3 Jan** 🎆 31 Dec/1 Jan off | **Sequence diagram** | **WS23/24 timed** | formula sheet | — | DWD lab (Ex05) |
| **4–10 Jan** | **UI prototypes** | sheet 7 | sheet of the week | sheet 6 | Part 3 Rmd |
| **11–17 Jan** | **Merge with team**, check every diagram against the notation summary | sheet 8 | sheet of the week | sheet 7 | Part 3 Rmd |
| **18–24 Jan** | Summary, declaration, final read-through. **Submit by Mon 25 Jan** | **WS22/23 timed** | — | — | — |

## 🟨 Phase B: build-up (25 Jan until E−14 of the first exam)
SWE-A is done, so the freed time goes to the exams: **one 90–120 min block a day**, rotating the four courses, plus OS cards.
- **OS:** sheet 9 · one past exam a week, timed, with the A4 (WS21/22 → WS20/21 → WS19/20) · **A4 v2**
- **CN:** **mock 1** (4 explain + 3 calculations + 1 "analyze" + 1 "choose", 90 min) · Glossary pass
- **DB:** **SQL marathon** (15 queries from sheets 4–7, 60 min on paper) · RA/tuple-calculus/SQL drill · ask Prof. Klingemann for old exam questions
- **ST:** **full mock 1** (90 min, own keyboard) · "which test when" table · cheat sheet v2

## 🟥 Phase C: exam mode (E−14 for each exam)
| Course | What a day looks like |
|---|---|
| **OS** | A past exam **every second day**, 90 min, with your A4 (SS19 → WS16/17 → SS16 → WS14/15). Mark strictly, fix errors the same day. **Final A4 original** at E−5 |
| **CN** | One chapter a day explained out loud ([[AI Prompts v2#Prompt B — Examiner quiz\|Prompt B]]) + a calculation drill. **Mock 2** at E−7 |
| **DB** | 10 queries on paper in 25 min + 1 RA/tuple-calculus task. 120-min **mocks** at E−7 and E−4 |
| **Statistics** | One test type a day (H0 → R → interpretation sentence). **Full mocks** at E−7 and E−4. Final cheat sheet |

Two exams close together: the **earlier** one gets the deep blocks, the later one keeps one practice set a day. Last two days before any exam: Error Log + weakest points, sleep, nothing new.

## 📌 Fixed dates
| What | When |
|---|---|
| OS lecture | Thu 10:00–11:30, Audimax (3/10/17 Dec, 7/14/21/28 Jan) |
| CN lecture | Tue 14:15–15:45, 4-Audimax |
| DB lectures | Mon 11:45 (room 4-8) + second weekly slot |
| OS exercises (VGU) | Tue 11:45–13:15 (1-131) or Thu 11:45–13:15 (BCN-303) |
| CN exercises (VGU) | Mon 10:00–11:30 or Tue 16:00–17:30 (1-237) |
| ST exercises (VGU) | Mon 09:00–11:30 (1-248) or Fri 14:15–16:45 (1-250) |
| **SWE-A report** | **Mon 25 Jan 2027** |
| Exam weeks | 1–20 Feb 2027 (fill in below) |

| Exam | Date | Room | E−14 starts |
|---|---|---|---|
| Operating Systems | | | |
| Computer Networks | | | |
| Databases | | | |
| Statistics | | | |

## ✂️ Dropped on purpose
- Mind maps and lean notes for every lecture. Make one only if a topic really confuses you.
- Writing ✍️ answers into the card files. Answer them **out loud** while reviewing instead.
- Daily reviews of the CN, DB and Stats decks. They stay in the vault; open them in Phase C if you want.
- Pre-questions before every lecture (nice to have, not required).
