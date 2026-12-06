---
tags: [study-plan, software-engineering]
course: "Software Engineering Analysis (WS2627) — Prof. Lokaiczyk"
updated: 2026-11-27
---

# 🕶️ SWE-A — Report Plan (smart glasses app)

> [!abstract] What is graded (from `Templates/Project description.pdf`)
> - **Team final report**, due **Mon 25 Jan 2027**. Final once submitted, no changes afterwards.
> - **≥ 10 pages of content per person** (12 pt). Title page, references, declaration, table of contents and appendix don't count. Mark in the report **who wrote which section**.
> - **≥ 4 UML diagrams per person:** use case, class, activity, sequence. Valid UML notation, with attributes and methods, naming conventions, **visibility, data types, return types**, different relationship types and **multiplicities**.
> - Report outline: title page · table of contents · introduction · requirements specification · UML diagrams **with a text description each** · UI prototypes · summary · declaration of authorship and plagiarism.
> - No implementation needed. Status presentations and Scrum meetings happen in the exercise groups; take the tutors' comments into the report.
> - Templates in `WS2627/SWA-E/Templates/`: Final project report template.docx · Use Case Template.xlsx · Example Meeting protocol · Snowcard Template · Planning Poker · Final Presentation pptx. Tool used in the exercises: **MagicDraw**.
> - Back to [[00 Start Here]] · [[Master Calendar]]

## 🛠️ Method: write the report as you learn
- **Every topic becomes a report section the same week.** Don't make study notes for SWE-A: the report *is* your study output. Your notes [[Lect1_Requirements Engineering]], [[Lect2_UML-Designing Classes]] and [[Lect3_UMLModeling System Behaviour]] are for lookup.
- **Two blocks a week** (see [[Master Calendar]]): Tuesday 90 min writing, Thursday 90 min diagrams or team meeting.
- **Diagram first, then the text.** Draw it in MagicDraw, then write ½–1 page describing it (what it shows, the main decisions, why). That text is most of your 10 pages.
- **Check every diagram** against `UMLNotationSummary.pdf` and `UML_cheatsheet.pdf` with the checklist below before you call it done.
- **Do the exercise sheets on your own app where you can.** Sheets 3–6 practise use case, class, sequence and activity diagrams; redoing them for your app is direct report material.
- **Write it yourself.** The report is graded per person and the declaration of plagiarism is signed by you, so AI is fine for feedback ([[AI Prompts v2#Prompt E — Feynman check|Prompt E]] style), not for drafting.

## 📅 Week by week (your part)
| Week | Section | ~Pages | Done |
|---|---|---|---|
| **30 Nov – 6 Dec** | Agree with the team who writes which section · your part of the **introduction** + **requirements spec** (functional + non-functional, USPs, sensors used) | 2.5 | ☐ |
| **7–13 Dec** | **Use case diagram** + use case descriptions (Use Case Template.xlsx) | 2 | ☐ |
| **14–20 Dec** | **Class diagram** + description | 1.5 | ☐ |
| **21–27 Dec** 🎄 | **Activity diagram** + description | 1 | ☐ |
| **28 Dec – 3 Jan** 🎆 | **Sequence diagram** + description | 1 | ☐ |
| **4–10 Jan** | **UI prototypes** + description | 1.5 | ☐ |
| **11–17 Jan** | Merge with the team · cross-check: same class and method names in all diagrams · tutor feedback worked in | — | ☐ |
| **18–24 Jan** | Summary · declaration · table of contents · page count per person · final read-through · **submit by Mon 25 Jan** | 0.5 | ☐ |
Total ≈ 10 pages. If you are short, expand the diagram descriptions and the requirements, not the filler.

## ✅ Diagram checklist (from the project description)
**Every diagram:** valid UML notation · readable labels · a text description below it · your name on the section.
- **Use case:** system boundary · actors outside it · `«include»` / `«extend»` used correctly · each use case is a verb phrase · matches the requirements spec
- **Class:** class names in UpperCamelCase, attributes and operations in lowerCamelCase · **visibility** (+ − # ~) · **data types** and **return types** · association, aggregation, composition, generalization used where they fit · **multiplicities** on every association
- **Activity:** one start and end node · decisions merged again · fork/join for parallel work · swimlanes if more than one actor
- **Sequence:** lifelines named like your classes · messages are methods that exist in the class diagram · `alt` / `loop` fragments where needed · return messages

## ❓ To ask in the exercise group
- [ ] Is there also a written SWE-A exam, or is the report the whole grade?
- [ ] Does the presentation count, and when is it?
