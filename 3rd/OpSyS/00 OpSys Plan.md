---
title: Operating Systems study plan
course: Operating Systems
type: plan
lecturer: Prof. Baun
semester: WS2627
updated: 2026-11-27
update-note: notes rewritten
up: "[[00 Start Here]]"
tags:
  - study-plan
  - operating-systems
---

# 🖥️ Operating Systems — Study Plan (target 1.0)

> [!abstract] Exam facts (from the course page, the FAQ and the WS24/25 exam)
> - **Written, 90 min, 90 points.** WS24/25 scale: **1.0 = 85.5–90** · 1.3 = 81–85 · 1.7 = 76.5–80.5 · 2.0 = 72–76 · pass = 45. → For 1.0 you may lose at most **4.5 points**.
> - **Aids:** calculator + **one self-handwritten DIN-A4 sheet, one side only**, original (no copies, no print, no tablet).
> - **Scope:** slide sets **1–9** and exercise sheets **1–9**. The FAQ says the exam includes tasks from *each* exercise sheet covered. Slide set 10 (virtualization) is **not** in the exam (there is a note for it anyway, [[OS 10 Virtualization]]). The shell practicals of the sheets **are** relevant.
> - **Date:** February 2027, TBA (WS24/25 exam was on 17 Feb 2025). **Exchange students register at the Prüfungsamt in person**, not online.
> - Prof. Baun's own advice (FAQ): prepare your A4 sheet carefully, then solve the exercise sheets and some old exams with it at the end of the lecture period — if that works, you are well prepared.
> - Links: [course page](https://www.christianbaun.de/BTS2627/index_en.html) (slides + **screencast for every slide set**) · [FAQ](https://www.christianbaun.de/BTS2627/opsys_faq_en.html) · back to [[00 Start Here]] · [[Master Calendar]]

> [!info] What the exam really looks like (WS24/25, 11 tasks)
> Basics 6 · kernel architectures 6 · firmware/boot 10 · boot, processes, scheduling 10 · architecture and I/O 16 · storage 7 · file systems 9 · extents 6 · **deadlock detection with matrices** 5 · **semaphores** 7 · `ps` output 8.
> → About **75 % is "name / describe / explain"** = pure recall → your flashcards are the main weapon. The rest is procedures (matrices, semaphores, calculations) → practised on paper.

## 📊 Dashboard
Every note, practice page and card deck of this course. Set `status` in a note's properties (to-learn, learning, review, solid) and it shows here.

![[Study Dashboard.base#OpSys]]

## 🗺️ Course mind map
```mermaid
mindmap
  root((Operating Systems))
    SS1 Fundamentals
      structure and core functions
      generations 1 to 6
    SS2 Classifications
      tasking users real-time
      kernel architectures
      layers
      boot process
    SS3 Hardware
      Von Neumann and buses
      I/O busy waiting interrupts DMA
      storage and memory hierarchy
      write-through write-back
    SS4 Storage
      HDD geometry CHS LBA
      SSD flash NOR NAND
      RAID levels
    SS5 Memory
      partitioning and buddy
      real and protected mode
      paging and MMU
      replacement strategies
    SS6 File systems
      inodes clusters FAT
      journaling extents
    SS7 Processes
      context and states
      fork exec system calls
    SS8 Scheduling
      dispatcher
      FCFS RR priority EDF CFS
    SS9 IPC
      shared memory pipes sockets
      semaphores
      deadlocks
    Shell
      commands permissions scripts ps
```

## 📍 Topic tracker
Fill in **Confidence** (1 = lost … 5 = could teach it) every Sunday. Every slide set now has a full note in `Notes/` (same format for all), with the sheet's questions as hidden-answer practice at the end.

| SS | Topic | Lecture | Note | Deck | Sheet | Weight | Conf. | Status |
|---|---|---|---|---|---|---|---|---|
| 1 | Fundamentals, generations | 15 Oct | [[OS 01 Fundamentals and Generations]] | [[OS-01 Fundamentals]] | [sheet 1](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Ex/bts_WS2627_exercise_sheet_01.pdf) | ★★ | | ☐ |
| 2 | Classifications, kernels, boot | 22+29 Oct | [[OS 02 Classifications, Kernels and Booting]] | [[OS-02 Classifications and Boot]] | [sheet 2](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Ex/bts_WS2627_exercise_sheet_02.pdf) | ★★★ | | ☐ |
| 3 | Architecture, I/O, storage | 29 Oct + 5 Nov | [[OS 03 Computer Architecture, IO and Storage]] | [[OS-03 Architecture and Storage]] | [sheet 3](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Ex/bts_WS2627_exercise_sheet_03.pdf) | ★★★ | | ☐ |
| 4 | HDD, SSD, RAID | 5+12 Nov | [[OS 04 HDD, SSD and RAID]] | [[OS-04 HDD SSD RAID]] | [sheet 4](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Ex/bts_WS2627_exercise_sheet_04.pdf) | ★★★ | | ☐ |
| 5 | Memory management | 12+19 Nov | [[OS 05 Memory Management]] | [[OS-05 Memory Management]] | [sheet 5](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Ex/bts_WS2627_exercise_sheet_05.pdf) | ★★★ | | ☐ |
| 6 | File systems | 26 Nov → | [[OS 06 File Systems]] | cards from errors only | [sheet 6](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Ex/bts_WS2627_exercise_sheet_06.pdf) | ★★★ | | ☐ |
| 7 | Processes, system calls | ~Dec | [[OS 07 Processes and Process Management]] | cards from errors only | [sheet 7](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Ex/bts_WS2627_exercise_sheet_07.pdf) | ★★★ | | ☐ |
| 8 | Scheduling | ~Dec | [[OS 08 Scheduling]] | cards from errors only | [sheet 8](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Ex/bts_WS2627_exercise_sheet_08.pdf) | ★★ | | ☐ |
| 9 | IPC, synchronization, deadlocks | ~Dec/Jan | [[OS 09 Synchronization, Deadlocks and IPC]] | cards from errors only | [sheet 9](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Ex/bts_WS2627_exercise_sheet_09.pdf) | ★★★ | | ☐ |
| 10 | Virtualization | Jan | [[OS 10 Virtualization]] | — | [sheet 10](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/OpSys/Ex/bts_WS2627_exercise_sheet_10.pdf) | ✗ | | — |

**Practice and summary:**
- [[OS Calculations]]: every calculation type with method and fresh drills.
- [[OS Shell Reference]]: all commands and scripts from sheets 1–10.
- [[OS A4 Sheet Draft]]: what to copy onto your handwritten sheet.

Solutions: `WS2627/OpSys/Ex/Solution/`. Slides: `WS2627/OpSys/Slides/`.

## 🛠️ Method: past exams drive everything
- **Past exams and sheets are the core.** Baun's exams are mostly "name / describe / explain" plus a few procedures, and his own advice is to solve the sheets and old exams with your A4 sheet. That's the whole method.
- **Fridays (60–90 min):** one sheet or past exam closed-book → check with the solution → every lost point into the [[Error Log]].
- **After each Thursday lecture (15 min):** read that slide set's note in `Notes/`, then add anything you'd struggle to recall to the [[OS A4 Sheet Draft]]. If a part was unclear, watch that part of Baun's screencast.
- **Cards, every evening 10–15 min (OS only).** Answer ✍️ cards **out loud**, no need to write them into the file. When you see that a card never comes up in any sheet or past exam, delete it. New cards only from questions you got wrong (max 3 per sheet or exam).
- **Notes are the main material**: read a note once properly, then work its ✍️ Practice block closed-book and tick the ✅ Can I…? list. Use [[OS Calculations]] for procedure drills and [[OS Shell Reference]] for the shell part.

## 📅 Week by week (matches the [[Master Calendar]])
**Phase A, one OS session a week (30 Nov – 24 Jan)**
- [ ] **30 Nov – 6 Dec:** past exam **WS24/25 untimed** (look things up when stuck, but mark what you had to look up) → mark with the solution → write your 5 weakest topics here: …
- [ ] **7–13 Dec:** sheet 5 (memory) closed-book
- [ ] **14–20 Dec:** sheet 6 (file systems)
- [ ] **21–27 Dec:** write **A4 v1** (see the list at the bottom)
- [ ] **28 Dec – 3 Jan:** past exam **WS23/24**, timed 90 min, with A4 v1
- [ ] **4–10 Jan:** sheet 7 (processes, `ps`, shell)
- [ ] **11–17 Jan:** sheet 8 (scheduling)
- [ ] **18–24 Jan:** past exam **WS22/23**, timed

**Phase B, build-up (25 Jan until E−14)**
- [ ] Sheet 9 (semaphores, deadlock matrices)
- [ ] Past exams **WS21/22**, **WS20/21**, **WS19/20**, timed, one every few days
- [ ] Speed-run sheets 1–4 (answers only, 15 min each)
- [ ] **A4 v2**, rewritten from scratch

**Phase C, exam mode (E = exam day)**
- [ ] **E−14 … E−8:** past exams **SS19**, **WS16/17**, **SS16** every second day, timed, with the A4 · fix errors the same day
- [ ] **E−7 … E−3:** **WS14/15** + redo your worst exam · write the **final A4 original** · cards: due only
- [ ] **E−2 … E−1:** Error Log + weakest cards + read the A4 · sleep 8 h · nothing new
- [ ] **E−0:** calculator, A4 original (one side!), ID, pens (not red), phone off

## 📝 Past exams (English, with sample solutions)
| Exam | Solution | Planned | Score /90 |
|---|---|---|---|
| [WS24/25](https://www.christianbaun.de/BTS2425/Skript/BTS_Exam_en_WS2425.pdf) | [solution](https://www.christianbaun.de/BTS2425/Skript/BTS_Exam_en_solution_WS2425.pdf) | 30 Nov – 6 Dec (diagnostic, untimed) | |
| [WS23/24](https://www.christianbaun.de/BTS2324/Skript/BTS_Exam_en_WS2324.pdf) | [solution](https://www.christianbaun.de/BTS2324/Skript/BTS_Exam_en_solution_WS2324.pdf) | 28 Dec – 3 Jan | |
| [WS22/23](https://www.christianbaun.de/BTS2223/Skript/BTS_Exam_en_WS2223.pdf) | [solution](https://www.christianbaun.de/BTS2223/Skript/BTS_Exam_en_solution_WS2223.pdf) | 18–24 Jan | |
| [WS21/22](https://www.christianbaun.de/BTS2122/Skript/BTS_Exam_en_WS2122.pdf) | [solution](https://www.christianbaun.de/BTS2122/Skript/BTS_Exam_en_solution_WS2122.pdf) | Phase B | |
| [WS20/21](https://www.christianbaun.de/BTS2021/Skript/BTS_Exam_en_WS2021.pdf) | [solution](https://www.christianbaun.de/BTS2021/Skript/BTS_Exam_en_solution_WS2021.pdf) | Phase B | |
| [WS19/20](https://www.christianbaun.de/BTS1920/Skript/BTS_Exam_en_WS1920.pdf) | [solution](https://www.christianbaun.de/BTS1920/Skript/BTS_Exam_en_solution_WS1920.pdf) | Phase B | |
| [SS19](https://www.christianbaun.de/BTS19/Skript/BTS_Exam_en_SS2019.pdf) | [solution](https://www.christianbaun.de/BTS19/Skript/BTS_Exam_en_solution_SS2019.pdf) | E−14 | |
| [WS16/17](https://www.christianbaun.de/BTS16/Skript/BTS_Exam_en_WS1617.pdf) | [solution](https://www.christianbaun.de/BTS16/Skript/BTS_Exam_en_solution_WS1617.pdf) | E−12 | |
| [SS16](https://www.christianbaun.de/BTS16/Skript/BTS_Exam_en_SS2016.pdf) | [solution](https://www.christianbaun.de/BTS16/Skript/BTS_Exam_en_solution_SS2016.pdf) | E−10 | |
| [WS14/15](https://www.christianbaun.de/BTS14/Skript/BTS_Exam_en_WS1415.pdf) | [solution](https://www.christianbaun.de/BTS14/Skript/BTS_Exam_en_solution_WS1415.pdf) | E−7 | |

Target trend: ≥ 75 by the end of January → ≥ 86 in the last three exams. Older exams may contain topics no longer in the course — skip those tasks, don't panic.

## ⭐ Gold examples — master these closed-book
Each has a worked example in the note and a fresh drill in [[OS Calculations]].
1. **Buddy allocation trace** → [[OS 05 Memory Management#1.3 Buddy memory allocation (Donald Knuth)|OS 05 §1.3]] · sheet 5 ex. 2–3
2. **Page replacement table** FIFO / LRU / LFU / OPT + Belady → [[OS 05 Memory Management#5. Hit, miss and page replacement|OS 05 §5]] · sheet 5 ex. 6
3. **Paging translation, page-table size, 10/10/12 split** → [[OS 05 Memory Management#4. Paging|OS 05 §4]]
4. **Real mode** segment × 16 + offset → [[OS 05 Memory Management#2. Accessing memory real mode|OS 05 §2]]
5. **RAID** net capacity, failures, XOR recovery → [[OS 04 HDD, SSD and RAID#4. RAID (Redundant Array of Independent Disks)|OS 04 §4]]
6. **CHS capacity** and **access time** = seek + 30 000/RPM → [[OS 04 HDD, SSD and RAID#1. Hard disk drives (HDD)|OS 04 §1]]
7. **Bus widths** → [[OS 03 Computer Architecture, IO and Storage#3. Bus systems|OS 03 §3]]
8. **Write-back vs. write-through** with dirty bits → [[OS 03 Computer Architecture, IO and Storage]]
9. **chmod** octal ↔ symbolic → [[OS 02 Classifications, Kernels and Booting]] · [[OS Shell Reference]]
10. **Boot sequence** + initramfs/getty → [[OS 02 Classifications, Kernels and Booting]]
11. **Directory record (little-endian), FAT limits, journaling variants, extents** → [[OS 06 File Systems]]
12. **fork table, state models, process memory layout, `ps -eFw` columns, read() steps** → [[OS 07 Processes and Process Management]]
13. **Scheduling Gantt charts with runtime / waiting time** → [[OS 08 Scheduling#4. Gantt-chart method (do it the same way every time)|OS 08 §4]]
14. **Deadlock detection with matrices** → [[OS 09 Synchronization, Deadlocks and IPC#3.2 Deadlock detection with matrices|OS 09 §3.2]]
15. **Semaphores: producer/consumer, warehouse** → [[OS 09 Synchronization, Deadlocks and IPC#5. Cooperation semaphores and mutexes|OS 09 §5]]

## ✍️ Your A4 sheet (one side) — what earns its place
The full draft is in [[OS A4 Sheet Draft]]. The rule in short:
Only things that are **slow or risky to reconstruct** under time pressure — *not* definitions (those come from your cards):
- CHS formula and 7.844 GB · 30,000/RPM · RAID table (min drives, net capacity, failures, read/write)
- 2ⁿ table (2¹⁰…2⁴⁰) · real mode formula · page-table size formula · 10/10/12 split
- buddy steps · fit strategies · replacement one-liners · Belady
- scheduling formulas (waiting/turnaround) · deadlock-detection steps · producer/consumer semaphore template
- chmod table · `ps` columns · file-system terms you mix up
Version it: v1 (21–27 Dec) → v2 (Phase B) → final original (E−5). Writing it is half the learning.
