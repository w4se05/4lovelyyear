---
title: Note Format
type: study-system
up: "[[00 Start Here]]"
updated: 2026-11-27
tags:
  - study-system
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
1. **Front matter**: see *Properties* below.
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

## 🏷️ Properties (front matter) on every file
Every file starts with the same kind of properties, so search, the graph and the [[Study Dashboard.base|Study dashboard]] can use them. Properties that hold links (`up`, `prev`, `next`, `clueless`, `cards`) are clickable in the properties panel.

| Property | On | Meaning |
|---|---|---|
| `title` | all | Full topic list of the lecture |
| `aliases` | notes, Clueless, cards | Short name such as `OS 08`, offered when you type `[[` |
| `course` · `code` | course files | Course name · lecture code (`OS 08`) |
| `type` | all | `note` · `clueless` · `cards` · `practice` · `summary` · `plan` · `study-system` · `project-instructions` · `graph-report` · `map` |
| `lecture` · `part` · `source` · `sheet` | notes | Where the content comes from |
| `status` | notes | Yours to set: `to-learn` · `learning` · `review` · `solid`. Empty = not set yet |
| `up` · `prev` · `next` | notes, Clueless, cards | Course plan, previous and next lecture |
| `clueless` · `cards` | notes | The Clueless companion and the card decks for this lecture |
| `companion-to` · `assumes` | Clueless | The main note it explains, and what you should know first |
| `tags` | all | Course tag (`os`, `cn`, `db`, `st`, `se`) + kind (`note`, `clueless`, `cards`, `practice`…) |

Under each lecture note's title there is a `[!nav]` strip: ↑ plan · ← previous · → next · 🐣 Clueless version · 🃏 cards.

## 🔗 Links, highlights and block IDs
- **Section references are links.** `§4.5` or `CN 05 §4.5` jumps straight to that heading (hover with Ctrl for a preview). Write new ones as `[[CN 05 Network Layer IP#4.5 Subnets and routing the AND test|CN 05 §4.5]]`, or type `[[CN 05` then `#` to pick the heading.
- **==Highlights==** in the `[!info] Exam focus` box mark what gets asked.
- **Every `[!definition]` has a block ID** (`^def-…`, invisible in reading view). Embed a definition anywhere, e.g. on your A4 sheet: `![[OS 08 Scheduling#^def-system-idle-process]]`.
- Slide and sheet files in `🔗 Sources` are clickable and open the PDF from your WS2627 folder.

## 🎨 Custom callouts
`[!definition]` and `[!nav]` are not built into Obsidian. Their colours and icons come from the CSS snippet `00 Study System/Obsidian setup/study-callouts.css`: copy it into your vault's `.obsidian/snippets/` folder and switch it on under Settings → Appearance → CSS snippets. Without it they still work, they just look like a plain note callout.

## 🧭 How to study with a note
1. Read the big picture and exam focus (2 min).
2. Work through the sections once, properly. Close each `[!example]-` and try it yourself first.
3. Do the **Practice** section closed-book. Wrong or unsure → mark it, put it in the [[Error Log]].
4. Tick **Can I…?** only when it's true without looking.
5. Revising later: start with Practice and Can I…?, and go back into the sections only for what you got wrong.
