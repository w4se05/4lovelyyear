---
title: 'Requirements Engineering: Elicitation, Snowcards, Functional and Non-Functional Requirements, Use Cases and Use Case Diagrams, User Stories, Specification Documents, Quality of Requirements'
aliases:
  - SE 02
course: SWE-A (Software Engineering – Analysis)
code: SE 02
type: note
lecture: 2
source: WS2627/SWA-E/SWEA_2026_2.pdf
sheet: Exercise 2, Exercise 3
status:
up: "[[00 SWE-A Plan]]"
prev: "[[SE 01 Introduction and Motivation]]"
next: "[[SE 03 UML Class Diagrams and Object-Oriented Analysis]]"
clueless: "[[SE 02 Requirements Engineering - Clueless]]"
tags:
  - se
  - note
---

# SE 02 — Requirements Engineering

> [!nav] ↑ [[00 SWE-A Plan|Plan]] · ← [[SE 01 Introduction and Motivation|SE 01]] · → [[SE 03 UML Class Diagrams and Object-Oriented Analysis|SE 03]] · 🐣 [[SE 02 Requirements Engineering - Clueless|Clueless version]]

> [!abstract] The big picture
> A **requirement** says what the system must do (functional) or how well / under which constraints (non-functional). **Requirements engineering (RE)** finds, writes down, checks and manages them, so that customer and developers agree **before** building.
> The flow of this lecture is the flow of your project:
> 1. **Elicit** requirements (interviews, surveys, workshops, observation, …).
> 2. **Specify** them: atomic requirements (**Volere Snowcards**) or flows (**use cases**, **user stories**).
> 3. **Model** functional requirements as a **UML use case diagram**.
> 4. **Check** quality (well-defined?) and completeness (CRUD check, traceability), and **manage changes**.
> Mistakes in requirements are the most expensive mistakes of all: found after release they cost 10–100 times more to fix.

> [!info] Project and exercise focus
> - Report chapter **"Requirements specification"**: functional + non-functional requirements, written to the quality criteria in [[#7. When is a requirement well-defined?|§7]], with IDs.
> - Exercise 2: Snowcards and user story mapping; Exercise 3: **textual use case descriptions** (template with 9 fields) and **use case diagrams**.
> - `«include»` vs. `«extend»` (arrow direction!) and the system boundary are the classic use-case-diagram mistakes.

---

## 1. Requirements and requirements engineering

> [!definition] Requirements engineering (ISO/IEC/IEEE 29148:2018)
> An interdisciplinary function that **mediates between acquirer (customer) and supplier** to establish and maintain the requirements of the system. It covers **discovering, eliciting, developing, analysing, determining verification methods, validating, communicating, documenting and managing** requirements. The result is a hierarchy of requirements that
> - gives an **agreed understanding** between stakeholders (acquirers, users, customers, operators, suppliers),
> - is **validated** against real-world needs and can be implemented,
> - is the **basis for verifying** designs and accepting solutions.

^def-requirements-engineering-iso-iec-ieee-29

**Challenges**
- Customers struggle to understand and express their needs → unclear or wrong requirements.
- So: clarify requirements **before implementation, also within each iteration**; adapt RE to the project through close communication; **establish a shared vocabulary early (domain dictionary)**.

> [!example]- Why a domain dictionary: "Show all available cars"
> Developers read "available" as *not currently rented*. The customer meant *not rented, not reserved, not under maintenance and ready to drive*. Without clarification the app offers a car that is in the repair shop.
> Dictionary entry: **Available car** = a car that is ready to drive and neither rented, reserved nor scheduled for maintenance during the requested rental period.

---

## 2. Elicitation: how to gather requirements

| Method | What it is | Good for |
|---|---|---|
| **Interview** | one-on-one with stakeholders, users or experts; structured, semi-structured or unstructured | detailed needs, expectations |
| **Survey / questionnaire** | predefined written questions to many people; closed or open questions | quantitative data, priorities (e.g. car rental survey of 500 customers: filters, importance of free cancellation 1–5, biggest frustration) |
| **Workshop** | collaborative brainstorming with stakeholders, users, developers | generating, discussing, agreeing (consensus) |
| **Focus group** | moderated discussion with selected end users who follow the project through all phases | continuous feedback |
| **Observation** | watch users doing their daily work | **understanding real workflows** (what people actually do, not what they say) |
| **Document analysis** | manuals, contracts, regulations | legal and domain requirements |
| **Reverse engineering** | analyse existing systems / code | when no documentation exists |

---

## 3. Two types of requirements

> [!definition] Functional vs. non-functional
> - **Functional requirement**: describes a **function** of the system, what it does. "The user can register a personalised account on the website."
> - **Non-functional requirement (NFR)**: **constrains the solution**; describes quality and performance. "The website handles 100 users in parallel."

^def-functional-vs-non-functional

**Taxonomy of NFRs (Sommerville)**
- **Product requirements**: efficiency (**performance**, **space**), **usability**, **dependability**, **security**.
- **Organisational requirements**: environmental, operational, development.
- **External requirements**: regulatory, ethical, legislative (accounting, safety / security).

> [!example]- NFR examples from the slides (measurable!)
> | Type | Example |
> |---|---|
> | Performance | response time < 0.2 s for 95 % of user requests |
> | Scalability | handle a 200 % load increase within 1 year without changes to software and architecture |
> | Security | all data transmissions encrypted; 2FA |
> | Usability | registration in < 3 minutes without a help request |
> | Maintainability | a bug fix can be deployed in < 1 hour |
> | Portability | runs on Windows 10+, macOS and Linux |
> | Availability | 24/7 with at most 3 hours downtime per year |
> | Interoperability | import / export in XML or JSON |
> | Compliance | GDPR; delete user data on request completely within 30 days |
>
> For smart glasses think of: battery use, latency of the AR overlay, readability in sunlight (ambient light), privacy of bystanders (camera), offline use, hands-free operation.

---

## 4. Specifying requirements

### 4.1 Two approaches
1. **Atomic requirements** (e.g. **Volere Snowcards**): each requirement on its own, **measurable, testable, traceable** and detailed enough that no further breakdown is needed. The specification = many atomic requirements, grouped (business use cases, product scope, features).
2. **Flow / process-oriented requirements** (e.g. **use cases**): a list of steps of the interaction between actors and the system. The specification = a collection of use cases. **Fits agile processes better.**

### 4.2 Volere Snowcard (one card per requirement)
| Field | Meaning |
|---|---|
| Requirement # | unique ID |
| Requirement type | type from the Volere template (functional, look-and-feel, usability, performance, …) |
| Event / BUC / PUC # | events / (business or product) use cases that need this requirement |
| **Description** | one-sentence statement of the intention |
| **Rationale** | justification: why is it needed? |
| Originator | who raised it |
| **Fit criterion** | a **measurement** that makes it possible to test whether the solution matches the requirement |
| **Customer satisfaction** | 1 (uninterested) … 5 (extremely pleased) if it is implemented |
| **Customer dissatisfaction** | 1 (hardly matters) … 5 (extremely displeased) if it is **not** in the product |
| Priority | implementation order |
| **Dependencies** | other requirements affected by this one |
| **Conflicts** | requirements that cannot be implemented if this one is |
| Supporting materials | pointers to documents that illustrate it |
| History | creation, changes, deletion |

### 4.3 Use cases (textual)
> [!definition] Use case
> A **textual or graphical (UML) description of the interaction between a user and the software system** to reach a goal.

^def-use-case

Template (the course's Excel template asks for these fields, Exercise 3):

| Field | Content |
|---|---|
| Name | clear description of what the use case is about (verb + object: "Navigate to destination") |
| ID | e.g. UC-03 |
| Description | when does it start and end, what happens in between (brief) |
| Trigger | external or temporal event that starts it |
| Actors | users, roles, external systems involved |
| Preconditions | what must be true before it can start |
| Postconditions | state after completion (data stored, output) |
| **Basic flow** | the typical sequence: who does what, when. Balance user actions and system reactions. **No internal details of how the system works.** |
| **Alternative / exception flows** | other paths and how the system reacts to events (lost connection, invalid input, …) |

> [!example]- Example: use case for a smart glasses navigation app (structure to copy, content is mine)
> **Name:** Show walking directions · **ID:** UC-02 · **Actors:** Pedestrian (primary), Map service (secondary)
> **Trigger:** the user says "navigate to …" · **Pre:** glasses paired, GPS available · **Post:** user has arrived or cancelled; route stored in history
> **Basic flow:** 1. User speaks the destination. 2. System confirms the destination by voice. 3. System requests a route from the map service. 4. System overlays the next turn arrow in the field of view. 5. User walks; system updates the arrow at each turn. 6. System announces arrival.
> **Alternative flows:** 2a. Destination ambiguous → system shows up to 3 options, user selects by gaze. 3a. No connection → system uses the cached offline map. 5a. User leaves the route → system recalculates (back to 3).

### 4.4 UML use case diagrams
> [!definition] Building a use case diagram (4 steps)
> 1. **System**: draw the **system boundary** (rectangle with the system name). What is inside belongs to the system.
> 2. **Actors**: users, other systems, devices that interact with the system, **always outside** the boundary. **Primary** actors initiate (left), **secondary** actors support / react (right).
> 3. **Use cases**: ovals **inside** the boundary, named with an action (verb phrase).
> 4. **Relationships**: associations (solid lines) between actors and use cases. Start with the primary actor.
> ⚠️ **Lines show relations only, never a sequence of actions.** Order belongs in the textual use case or an activity diagram.

^def-building-a-use-case-diagram-4-steps

| Relationship | Meaning | Notation |
|---|---|---|
| **«include»** | the base use case **always** needs the included one to do its job (reuse of common steps) | dashed arrow **from the base to the included** use case, label `«include»` |
| **«extend»** | the extending use case **optionally / conditionally** adds behaviour to the base | dashed arrow **from the extension to the base** use case, label `«extend»`; condition at an **extension point** in the base |
| **Generalisation** | a specialised use case (or actor) inherits from a general one and adds behaviour | solid line with **hollow triangle** pointing to the **general** one |

> [!example]- include vs. extend in one example
> "Withdraw cash" **«include»** "Authenticate" (every withdrawal needs authentication; arrow Withdraw → Authenticate).
> "Print receipt" **«extend»** "Withdraw cash" at extension point *receipt requested* (only if the user wants one; arrow Print receipt → Withdraw cash).
> Actor generalisation: "Premium user" → "User" (a premium user can do everything a user can, plus more).

### 4.5 User stories and story mapping
> [!definition] User story
> Higher-level than a use case, from Scrum and XP, focused on the **value for the user**:
> **"As a [user], I want to [goal / action] so that [benefit / reason]."**
> e.g. "As a bank customer, I want to transfer money between my accounts in the app so that I can manage my finances more easily."

^def-user-story

**User story mapping:** arrange the user's journey as **columns of process steps** (from starting an action to completing the task), put the concrete actions / stories as cards **under** each step, **order each column by priority**; a horizontal line across the top cards marks the **Minimum Viable Product (MVP)** or first release. (Exercise 2 uses Trello: one list per step, cards per action, a colour or custom field for "first prototype".)

### 4.6 Specification documents
- **Lastenheft** (requirements documentation): **all requirements, the "what"**, from the customer; part of a **Request for Proposal (RFP)**.
- **Pflichtenheft** (technical specification): **how** the product will be built, from the supplier; basis of the development contract; part of a **Request for Quotation (RFQ)**.
- International projects merge both into one **Software Requirements Specification (IEEE SRS)**: 1 Introduction (purpose, audience, scope, definitions) · 2 Overall description (product perspective, user classes, assumptions and dependencies) · 3 System features (per feature: description and priority, stimulus / response sequences, functional requirements) · 4 External interfaces (UI, hardware, software, communication) · 5 Non-functional requirements (performance, safety, security, quality attributes, portability).
- Customers always want more than the budget allows: resolve by **negotiation**; documented requirements are the basis of the contract.

---

## 5. Errors in requirements are costly

Average relative cost to fix a defect, by when it was **introduced** and when it is **detected**:

| Introduced \ detected | Requirements | Architecture | Construction | System test | Post-release |
|---|---|---|---|---|---|
| **Requirements** | 1 | 3 | 5–10 | 10 | **10–100** |
| Architecture | — | 1 | 10 | 15 | 25–100 |
| Construction | — | — | 1 | 10 | 10–25 |

Costs grow **exponentially** with each phase, because everything built on the wrong requirement (design, code, tests, documentation, deployed data) must be redone.

---

## 6. Requirement tools
Atlassian Confluence + Jira, Azure DevOps, Balsamiq Wireframes, Jama Connect, monday.com, Trello (cards with colours, labels, custom fields), Redmine.

---

## 7. When is a requirement well-defined?

> [!definition] The requirements for requirements (Dick, Hull, Jackson)
> | Criterion | Meaning |
> |---|---|
> | **Cohesive** | addresses one and only one thing |
> | **Complete** | fully stated in one place, nothing missing |
> | **Consistent** | contradicts no other requirement or authoritative document |
> | **Correct** | meets (part of) a business need stated by stakeholders |
> | **Current** | not obsolete |
> | **Externally observable** | describes what the user can observe or experience; internal design decisions are **constraints** |
> | **Unambiguous** | concise, no jargon, objective, only one interpretation; avoid vague words, negative and compound statements |
> | **Verifiable** | can be checked by inspection, analysis, demonstration or test |
> | **Feasible** | can be implemented within the project's constraints |

^def-the-requirements-for-requirements-dick-h

> [!example]- The bad requirements from the slides, and fixes
> | Bad | Problem | Better |
> |---|---|---|
> | "The product shall be attractive to new users." | vague, not verifiable | "A first-time user can set up an account within 2 minutes, with less than 5 s hesitation for any item of data the user is expected to know." |
> | "The system should respond quickly." | ambiguous, not measurable | "95 % of requests are answered within 0.2 s." |
> | "Dark mode interface" and "white background for all screens" | **inconsistent** (contradict each other) | "The user can switch between a light and a dark theme; the default is light." |
> | "The system should never crash." | negative, not verifiable, not feasible | "Availability ≥ 99.9 % per month; after a crash the app restarts within 5 s without data loss." |
> | "The system must process transactions." | incomplete, too coarse | split: "The user can transfer an amount between own accounts", with limits, confirmation and error cases. |

---

## 8. Changes and completeness

**Requirements change** (feedback from programming, testing, production): evolving stakeholder needs, market or regulatory changes, usability problems, security concerns. The specification is a living document: manage versions and changes.

**How do I know the requirements are complete?**
- Peer review and inspection.
- Checklists for NFRs and common problem areas (interfaces, error handling, user privileges, …).
- Use case diagrams and user story mapping (gaps become visible).
- **CRUD check**: if an object can be **C**reated (user profile), it usually must also be **R**ead / shown, **U**pdated and **D**eleted.
- **Requirements traceability matrix (RTM)**: a table requirement × design element / test case, showing that every requirement is covered by the design and by tests.

---

## ✍️ Practice: Exercises 2 and 3 (answers hidden)

> [!question]- Ex 2.1 Which statement describes the challenge of requirements gathering?
> "**Customers often face difficulties in articulating their needs, and the problem may not be fully understood, leading to potential misunderstandings or incorrect requirements.**"

> [!question]- Ex 2.2 Give 5 badly defined requirements and explain why.
> e.g. "The app should be fast" (not measurable) · "The UI should be user-friendly" (subjective) · "The glasses show relevant information" (ambiguous: which, when?) · "The app must not drain the battery" (negative, not verifiable) · "The user can log in and edit the profile and export data" (compound, not cohesive). Fix each with a fit criterion.

> [!question]- Ex 2.3 Which is a non-functional requirement: process payments, 99 % uptime, user registration, generate reports?
> **99 % uptime** (availability); the others are functions.

> [!question]- Ex 2.4 Name one method to specify requirements and explain it.
> Volere Snowcard (atomic: description, rationale, fit criterion, priority, dependencies, conflicts …) or a use case (name, actors, trigger, pre / postconditions, basic and alternative flows) or a user story ("As a … I want … so that …").

> [!question]- Ex 2.5 Why are mistakes in requirements costly in later phases?
> Everything built on them (architecture, code, tests, documentation, user data) must be changed; found after release a requirement error costs 10–100 times more than in the requirements phase.

> [!question]- Ex 3.1 Which elicitation method is most effective for understanding real-world workflows?
> **Observation**.

> [!question]- Ex 3.2 / 3.3 Purpose of «include» and «extend», with examples.
> «include»: the base use case always uses the included one (dashed arrow base → included), e.g. "Pay order" «include» "Authenticate". «extend»: optional behaviour added under a condition at an extension point (dashed arrow extension → base), e.g. "Apply voucher" «extend» "Pay order". Use extend for optional, exceptional or conditional additions.

> [!question]- Ex 3.4 True or false: use case diagrams can represent functional and non-functional requirements.
> **False**: they show functional requirements (what actors can do). NFRs go into the specification (or as notes / constraints).

> [!question]- Ex 3.5 A system boundary separates the ____ from the system.
> The **actors** (the system's environment) are outside; the boundary separates them from the system.

> [!question]- Own check: find the mistakes. A use case diagram has the actor inside the system box, use cases "Login → Search → Pay" connected by arrows, and «include» pointing from "Authenticate" to "Pay".
> Actor must be outside; use cases are not connected in sequence (no flow arrows between them); «include» must point from the base ("Pay") to the included ("Authenticate").

## ✅ Can I…?
- [ ] define RE (ISO 29148) and explain why a domain dictionary helps
- [ ] choose an elicitation method for a situation (workflows → observation, many users → survey, …)
- [ ] tell functional from non-functional requirements and write measurable NFRs
- [ ] fill a Volere Snowcard including a fit criterion and satisfaction / dissatisfaction
- [ ] write a full textual use case with basic and alternative flows
- [ ] draw a use case diagram with boundary, actors, include, extend and generalisation correctly
- [ ] write user stories and build a story map with an MVP line
- [ ] explain Lastenheft / Pflichtenheft / SRS
- [ ] check requirements against the 9 quality criteria and for completeness (CRUD, RTM)

## 🔗 Sources
Slides: [SWEA_2026_2.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/SWEA_2026_2.pdf) · Exercises 2 and 3 · Templates: `Snowcard Template 2026.pptx`, `Use Case Template.xlsx` · Previous: [[SE 01 Introduction and Motivation]] · Next: [[SE 03 UML Class Diagrams and Object-Oriented Analysis]] · Notation: [[SE UML Notation and Mistakes]] · Report: [[SE Report Skeleton]] · Plan: [[00 SWE-A Plan]]
