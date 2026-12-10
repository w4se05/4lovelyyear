---
title: 'Skeleton of the final team report: required chapters, guiding questions, checklists and the submission rules (no drafted content)'
course: SWE-A (Software Engineering – Analysis)
type: summary
up: "[[00 SWE-A Plan]]"
tags:
  - se
  - summary
  - report
---

# SE Report Skeleton

> [!abstract] What this is
> The **final team report is the whole SWE-A grade** (Pass / Fail, together with active participation in the exercises and the final presentation in class). This page turns the requirements of [Project description.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/Templates/Project%20description.pdf) into a **skeleton**: each required chapter with what it must contain, **guiding questions** to write from, the lecture note it is based on, and a **done checklist**.
> It deliberately contains **no drafted text**: the report must be the team's own work (you sign a declaration of authorship, and copied diagrams or text mean a fail). Write each section yourself; use the notes to know *what* belongs in it.

> [!info] The hard rules (check them twice)
> - **Deadline**: PDF submitted by **25.01.2027**. Submission is **final**, no changes afterwards.
> - **File name**: `Group<GroupNumber>_Team<TeamNumber>_Final_Report.pdf`, e.g. `Group1_Team2_Final_Report.pdf`.
> - **Length**: at least **10 pages of content per person**, **12 pt** font. Title page, references, declaration of authorship, table of contents and appendix **do not count**.
> - **One document per team**, and every section says **which student is responsible** for it.
> - **At least 4 UML diagrams per person**: **use case, class, activity, sequence**, valid UML (2.0+) notation, with attributes, methods, visibility, data types, return types, different relationship types and multiplicities.
> - **Style**: like a bachelor / master thesis. Templates: `Templates/Final project report template.docx` or the LaTeX / Word template at github.com/valentin-schwind/frauas-thesis-template.
> - **Declaration of authorship** with the official text, tick **one** AI box, names, matriculation numbers, **signatures and date**. Missing declaration or signatures = **fail**.
> - Registration in HIS was required to be allowed to submit.

> [!info] How it is assessed
> Regular and active participation in the exercise groups · creativity and innovation of the app idea · submission and completeness of the report · completeness of the system's functionality · completeness and feasibility of requirements and diagrams · **UML 2.0+ conformity** · practicality and thoroughness of the interaction between components and classes · quality and understandability of the documentation · the final group presentation in class.

---

## Chapter map

| # | Chapter | Counts for pages | Based on | Who |
|---|---|:-:|---|---|
| – | Title page | no | – | |
| – | Table of contents | no | – | |
| 1 | Introduction to the project | yes | [[SE 01 Introduction and Motivation]] | |
| 2 | Requirements specification | yes | [[SE 02 Requirements Engineering]] | |
| 3 | UML diagrams and their textual description | yes | [[SE 02 Requirements Engineering]], [[SE 03 UML Class Diagrams and Object-Oriented Analysis]], [[SE 04 UML Behaviour Diagrams]] | |
| 4 | UI prototypes | yes | [[SE 05 Software Process Models#3.5 Prototyping\|SE 05 §3.5]] | |
| 5 | Summary | yes | – | |
| – | Declaration of authorship and plagiarism | no | Project description | all |
| – | Appendix: meeting protocols | no | [[SE 06 Scrum#6. Practising Scrum in the project\|SE 06 §6]] | |

Fill the **Who** column in the first team meeting and copy it into the report (responsibility per section is required).

---

## 1. Introduction to the project

> [!example] Guiding questions
> - What is the **problem** in the physical world your app solves, and for whom (target users, sector)?
> - What is the **app idea** in two sentences, and what are its **USPs** compared with existing smartphone apps (why does it need glasses)?
> - Which **sensors and features** does it use (cameras, eye tracking, hand gestures, lidar, gyroscope / accelerometer, ambient light, microphone, internet), and for what?
> - **Ethics check**: who is affected who did not agree (bystanders filmed by the camera, personal data)? How does the app protect privacy and consent? (Lecture 1's unethical face-recognition example is the test.)
> - Which **process** did the team use and why (Scrum; complex zone of the Stacey matrix), and how is the report structured?

- [ ] no gaming, gambling or adult content; not a copy of a smartphone app; interacts with the physical world
- [ ] sensors named with their purpose
- [ ] ethics paragraph
- [ ] responsible person named

## 2. Requirements specification

> [!example] Guiding questions
> - How did you **elicit** the requirements (interviews, survey, observation, brainstorming, competitor analysis)? With whom?
> - Who are the **stakeholders and actors**?
> - **Functional requirements**: what must the system do? (IDs, priorities, source, fit criterion: Volere Snowcard fields)
> - **Non-functional requirements**: go through the **ISO 25010** characteristics (performance, usability, reliability, security, compatibility, maintainability, portability, functional suitability) and write one **measurable** NFR for each relevant one.
> - Optional: **user stories** ("As a … I want … so that …") with acceptance criteria and a **story map**.
> - Are all requirements **well-defined** (the 9 quality criteria: e.g. unambiguous, verifiable, atomic, consistent, feasible)?

- [ ] every requirement has an **ID** (FR-01, NFR-01) used again in the diagrams and protocols
- [ ] FR and NFR separated; NFRs measurable (number + unit)
- [ ] completeness checked (CRUD check for each data object; traceability to use cases)
- [ ] USPs visible in the requirements

## 3. UML diagrams and their textual description (per person: 4 diagrams)

For each diagram: the **diagram** (exported from the tool, light mode, readable), a **caption** ("Figure 3.2: Class diagram of …, by …"), and **½–1 page of description** written to the guiding questions in [[SE UML Notation and Mistakes#6. The text under every diagram|SE UML Notation and Mistakes §6]].

| Diagram | Must contain | Checklist |
|---|---|---|
| **Use case** | system boundary, actors, use cases, include / extend; plus **textual use case descriptions** (template with 9 fields, `Use Case Template.xlsx`) | [[SE UML Notation and Mistakes#1. Use case diagram]] |
| **Class** | classes with attributes (visibility, types) and operations (parameters, return types), different relationship types, multiplicities | [[SE UML Notation and Mistakes#2. Class diagram]] |
| **Activity** | the flow of one use case or process, decisions + merges, fork / join, swim lanes | [[SE UML Notation and Mistakes#3. Activity diagram]] |
| **Sequence** | one scenario over your classes, actor on the left, operations from the class diagram, fragments with guards | [[SE UML Notation and Mistakes#4. Sequence diagram]] |
| (optional) **State machine** | lifecycle of one important object | [[SE UML Notation and Mistakes#5. State machine and object diagram (extras)]] |

> [!warning] Consistency across the team
> - One **shared glossary** of class names (agree early, e.g. in Sprint Planning), so that all members' diagrams use the same names.
> - Each person's 4 diagrams are **individual** (own use cases / own part of the system), not 4 copies of one team diagram.
> - Sequence diagram messages = operations in the class diagram; activity diagram = flow of a use case in the use case diagram.

## 4. UI prototypes

> [!example] Guiding questions
> - Which **key use cases** does the prototype cover (link them by ID)?
> - What does the user **see in the glasses** (AR overlay, field of view) and how do they **interact** (gesture, eye tracking, voice)?
> - Which fidelity: **wireframes** (layout, navigation) and / or a **click dummy** (flow)? Which tool (Figma, Adobe XD, paper)?
> - What did you **learn** or change after showing it to users / the tutor?

- [ ] each screen / view has a caption and a short explanation
- [ ] covers the main flow of at least one use case end to end

## 5. Summary

> [!example] Guiding questions
> - What was achieved (idea, requirements, models, prototype)?
> - What were the main **design decisions** and **lessons learned** (process, Scrum, teamwork)?
> - What would be the **next steps** (design phase, implementation, user tests)?

## Declaration of authorship and plagiarism

- [ ] the official text from the project description, unchanged
- [ ] exactly **one** AI box ticked; if AI tools were used: product name, URL, functions used listed, and AI-generated parts marked
- [ ] names, matriculation numbers, **signatures, date** of all members

## Appendix: meeting protocols

- [ ] one protocol per Scrum event (Sprint Planning, and Review / Retro if held), numbered and dated
- [ ] attendants with roles (PO, SM, Developers), Sprint Goal, Sprint Backlog with owners, acceptance criteria (template: [Example Meeting protocol.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/Templates/Example%20Meeting%20protocol.pdf))

---

## Final check before submitting

- [ ] every member has **≥ 10 content pages** (count them; front matter and appendix excluded) and **≥ 4 diagrams**
- [ ] responsibility per section marked
- [ ] all diagrams UML 2.0+ conform and checked against [[SE UML Notation and Mistakes]]; tutor feedback worked in
- [ ] figure and table captions, table of contents, references (any source used is cited)
- [ ] 12 pt, thesis style, consistent terms (same names in text and diagrams)
- [ ] declaration signed by everyone
- [ ] PDF named `Group<N>_Team<N>_Final_Report.pdf`, submitted **before 25.01.2027**

## 🔗 Links
[[00 SWE-A Plan]] · [[SE UML Notation and Mistakes]] · Notes: [[SE 01 Introduction and Motivation]] · [[SE 02 Requirements Engineering]] · [[SE 03 UML Class Diagrams and Object-Oriented Analysis]] · [[SE 04 UML Behaviour Diagrams]] · [[SE 05 Software Process Models]] · [[SE 06 Scrum]]
