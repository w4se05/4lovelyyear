---
tags: [study-system]
updated: 2026-11-27
---

# 📐 Note Format: how every course folder is built

Every course uses the **same layout and the same note structure**, so you always know where to look. Back to [[00 Start Here]].

## 🗂️ Folder layout (same in every course)
| File / folder | What it is |
|---|---|
| `00 <Course> Plan.md` | Exam facts, the method for this course, week-by-week checklist |
| `Notes/<CODE> NN Title.md` | **One full note per lecture / slide set / script.** Your main study material |
| `Practice/…` | Extra practice that spans several lectures (calculations, shell, SQL drill, R tasks, mocks) |
| `Summary/…` | The one summary you're allowed or need: OS A4 sheet, CN formula sheet, DB pattern book, Stats cheat sheet, SWE-A report skeleton |
| `Cards/` | Flashcards (Spaced Repetition plugin), only where they help |
Course codes: **OS** Operating Systems · **CN** Computer Networks · **DB** Databases · **ST** Statistics · **SE** SWE-A.

## 📄 Structure of every lecture note
1. **Front matter**: course, lecture number, source file, matching exercise sheet.
2. **`[!abstract] The big picture`**: what the lecture is about and why it exists, in 3–6 lines.
3. **`[!info] Exam focus`**: what gets asked from this lecture and in which form, and what you can skip.
4. **Numbered sections** following the order of the slides. Inside them:
   - plain explanations first (what, why, how), then the details;
   - `[!definition]` for every term you must be able to define, in exam-ready wording;
   - tables for comparisons (advantages/drawbacks, A vs. B);
   - `[!example]-` for worked examples (click to open);
   - `[!warning]` for traps and typical mistakes;
   - `[!question] How it's asked` with real question wording from sheets / past exams.
5. **`✍️ Practice`**: the exercise-sheet questions for this lecture, each as `[!question]-` with the official answer hidden inside. Answer first, then click.
6. **`✅ Can I…?`**: a checklist of what you should be able to do without notes.
7. **`🔗 Sources`**: slide file, sheet, solution, related notes.

## 🧭 How to study with a note
1. Read the big picture and exam focus (2 min).
2. Work through the sections once, properly. Close each `[!example]-` and try it yourself first.
3. Do the **Practice** section closed-book. Wrong or unsure → mark it, put it in the [[Error Log]].
4. Tick **Can I…?** only when it's true without looking.
5. Revising later: start with Practice and Can I…?, and go back into the sections only for what you got wrong.
