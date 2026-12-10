---
title: 'Scrum: Theory, Pillars and Values, Scrum Team, Events, Artifacts and Commitments, Refinement, Planning Poker, Meeting Protocols'
aliases:
  - SE 06
course: SWE-A (Software Engineering – Analysis)
code: SE 06
type: note
lecture: 6
source: WS2627/SWA-E/SWEA_2026_6.pdf (guest lecture David Merkl, 20.11.2026), Templates/Example Meeting protocol.pdf, Templates/AgilePlanningPoker_FRA-UAS.pdf
sheet: none (Scrum is practised in the project meetings in class)
status:
up: "[[00 SWE-A Plan]]"
prev: "[[SE 05 Software Process Models]]"
next:
clueless: "[[SE 06 Scrum - Clueless]]"
tags:
  - se
  - note
---

# SE 06 — Scrum

> [!nav] ↑ [[00 SWE-A Plan|Plan]] · ← [[SE 05 Software Process Models|SE 05]] · 🐣 [[SE 06 Scrum - Clueless|Clueless version]]

> [!abstract] The big picture
> **Scrum is a lightweight framework that helps people, teams and organisations generate value through adaptive solutions for complex problems.** It is the most used agile method ([[SE 05 Software Process Models]]).
> Everything fits into one picture, the "**3-5-3**":
> - **3 accountabilities (roles)**: Product Owner, Scrum Master, Developers.
> - **5 events**: the **Sprint** (the container) with **Sprint Planning**, **Daily Scrum**, **Sprint Review**, **Sprint Retrospective**.
> - **3 artifacts**, each with a **commitment**: **Product Backlog → Product Goal**, **Sprint Backlog → Sprint Goal**, **Increment → Definition of Done**.
> It rests on **empiricism** and **lean thinking**, on the **3 pillars** transparency, inspection, adaptation, and on **5 values**: commitment, focus, openness, respect, courage.

> [!info] Project focus
> - Your team **simulates Scrum** in class: you hold Sprint Plannings (and reviews / retros) and write a **meeting protocol** for each. The protocols go into the **appendix of the final report**. Template in [[#6. Practising Scrum in the project|§6]].
> - Decide early who is **PO** and **Scrum Master**; everyone else is a **Developer** (in the protocol the roles are listed per person).
> - Use real Scrum vocabulary in the report: Sprint Goal, Sprint Backlog, Definition of Done, acceptance criteria.

---

## 1. What is Scrum? History and theory

- An **agile process model** for projects; the idea came from problems in a real software project.
- Started by **Jeff Sutherland and Ken Schwaber in 1993**; first book in **2002**; since **2010** the official **Scrum Guide** (latest 2020).
- Based on **"The New New Product Development Game"** by **Takeuchi and Nonaka (1986)**: the **rugby approach**, where "the product development process emerges from the constant interaction of a hand-picked, multidisciplinary team whose members work together from start to finish". The name comes from the rugby **scrum** (the whole team pushes together).
- Agile background: complex problems cannot be planned thoroughly in advance; **self-organisation** promotes autonomy and responsibility. "The best architectures, requirements and designs emerge from self-organizing teams" (Agile Manifesto principles, 2001).

> [!definition] The definition, unpacked
> 1. An **agile method**,
> 2. uses the **rugby approach** (one multidisciplinary team from start to finish),
> 3. creates solutions for **complex problems**,
> 4. **wraps around existing processes** or renders them obsolete (Scrum says *how to organise*, not *how to code*).

^def-the-definition-unpacked

> [!definition] Scrum theory
> - Founded on **empiricism** (knowledge comes from experience; decide based on what is observed) and **lean thinking** (cut out the unnecessary, focus on what matters most).
> - **Iterative and incremental**: optimises predictability and controls risk.
> - Teams are **cross-functional**: **vertical (feature) teams**.

^def-scrum-theory

> [!definition] Horizontal vs. vertical teams
> | Horizontal (architecture / component teams) | Vertical (feature teams) |
> |---|---|
> | one team per **layer**: UI team, logic team, backend team | one team per **feature** (E-Mail, Voice, TV), each covering **UI + logic + backend** |
> | every feature needs several teams → hand-overs, waiting | the team delivers a feature end to end |
> | | multidisciplinary, takes **full accountability**, long-term knowledge transfer inside the team, **short communication** |
>
> Scrum wants **vertical** teams (derived from the rugby approach).

^def-horizontal-vs-vertical-teams

---

## 2. Pillars and values

> [!definition] The 3 pillars (every important decision is based on them)
> | Pillar | Meaning | Rule |
> |---|---|---|
> | **Transparency** | the process and the work are **visible** to everyone involved | "An inspection without transparency is misleading and wasteful." |
> | **Inspection** | artifacts and progress are **inspected frequently** to detect undesirable variances or problems | "Inspection without adaptation is pointless." |
> | **Adaptation** | deviations are **adjusted immediately** to minimise further deviation | "Adaptation to change is essential in agile methods." |
>
> Each enables the next: transparency → inspection → adaptation. If the pillars are not lived, the value of the product decreases.

^def-the-3-pillars-every-important-decision-i

> [!definition] The 5 Scrum values
> **Commitment · Focus · Openness · Respect · Courage**
> Scrum Teams support and respect each other, see themselves as proficient and independent members, have the courage to do the right thing and tackle complex problems, and commit to one common goal. The values are learned through Scrum, **solidify the pillars** and **build trust**.
> Memory aid: **"C-FORC"** (Commitment, Focus, Openness, Respect, Courage).

^def-the-5-scrum-values

---

## 3. The Scrum Team

> [!definition] Scrum Team
> - Typically **fewer than 10 people**: small enough to stay nimble, large enough to complete significant work.
> - **No hierarchy and no sub-teams**; **cross-functional** and **self-managing**.
> - Accountable for all product-related activities: stakeholder collaboration, verification, maintenance, operation, experimentation, research and development (empowered by the organisation).
> - Accountable for creating a **valuable, useful Increment every Sprint**.
> - Three accountabilities: **Product Owner, Scrum Master, Developers**.

^def-scrum-team

| | **Developers** | **Product Owner (PO)** | **Scrum Master (SM)** |
|---|---|---|---|
| Core job | **create the Increment** | **maximise the value** of the product | **effectiveness** of the team; establish Scrum |
| Accountable for | the **Sprint Backlog** (plan for the sprint); quality via the **DoD**; adapting the plan toward the **Sprint Goal**; holding each other accountable as professionals | **Product Backlog management**: develop and communicate the **Product Goal**; create and communicate backlog items; **order** them; make the backlog transparent, visible and understood | teaching Scrum in the whole organisation; is a **servant leader** |
| Number | several | **one person** (not a committee) | one person |

> [!definition] The Scrum Master serves …
> - **the Developers**: coaching in self-management and cross-functionality; focus on high-value increments; **causing the removal of impediments**; making sure all events take place, are positive, productive and **within the timebox**.
> - **the Product Owner**: techniques for effective Product Goal definition and Product Backlog management; empirical product planning; facilitating stakeholder collaboration.
> - **the organisation**: planning and advising the Scrum implementation; leading, training and coaching the adoption; removing barriers between stakeholders and Scrum Teams.
> Roles of an SM: **servant leader, impediment remover, shield, coach, mediator, moderator, process authority**. The SM is **not** a project manager and does not assign tasks.

^def-the-scrum-master-serves

---

## 4. Scrum events

> [!definition] Events in general
> Formal opportunities to **inspect and adapt** the artifacts; designed to enable **transparency**. Called *events* because "meeting" has a negative connotation. They create **regularity** and minimise the need for other meetings. Every event is **time-boxed** (maximum length).

^def-events-in-general

> [!definition] Timeboxes (for a 4-week Sprint; shorter Sprints → usually shorter)
> | Event | Timebox | Who | Question / purpose |
> |---|---|---|---|
> | **Sprint** | **max. 4 weeks** (fixed length) | everyone | container for all other events |
> | **Sprint Planning** | **8 h** | whole Scrum Team (+ invited guests) | **why** valuable? **what** can be done? **how**? |
> | **Daily Scrum** | **15 min** | **Developers** (own it) | progress toward the Sprint Goal; adapt the Sprint Backlog |
> | **Sprint Review** | **4 h** | Scrum Team + **key stakeholders** | **what** was achieved? inspect the Increment, adapt the Product Backlog |
> | **Sprint Retrospective** | **3 h** | Scrum Team | **how** was it achieved? improve quality and effectiveness |
> | Product Backlog **Refinement** | ongoing, rule of thumb **≤ 10 % of the Sprint** | Scrum Team | not an event, an activity |

^def-timeboxes-for-a-4-week-sprint-shorter-sp

### 4.1 The Sprint
- The **container** for all events and the **heartbeat** of Scrum, where ideas turn into value. All events happen **inside** a Sprint. Maximum **4 weeks**; a new Sprint starts right after the previous one ends.
- During a Sprint: **no changes that endanger the Sprint Goal**; **quality does not decrease**; the Product Backlog is refined as needed; scope may be clarified and **renegotiated with the PO**. Each Sprint is a short project.
- A Sprint can be **cancelled only when the Sprint Goal becomes obsolete**, and **only the Product Owner** has the authority to cancel it.

### 4.2 Sprint Planning (max. 8 h)
Starts the Sprint. The plan is created **collaboratively by the whole Scrum Team**; the PO makes sure attendees are prepared; guests can be invited. Three topics:
1. **Why is this Sprint valuable?** The PO proposes how the product can increase its value; the whole team defines the **Sprint Goal**, which must exist **before the end** of Sprint Planning.
2. **What can be Done this Sprint?** The **Developers** select items from the Product Backlog (everyone may refine them). How much? **Empiricism**: performance of the last Sprint (velocity), upcoming **capacity**, the **Definition of Done**. It gets easier with experience.
3. **How will the chosen work get done?** The Developers decompose each item into work units of **one day or less**. This is the **Developers'** accountability.
Result: the **Sprint Backlog** = Sprint Goal + selected items + the plan.

### 4.3 Daily Scrum (max. 15 min)
- **Owned by the Developers**; daily inspection of progress toward the Sprint Goal; **same time and place** every day to reduce complexity.
- Adapts the Sprint Backlog if necessary. **Structure and method are the Developers' choice** (the classic 3 questions "What did I do yesterday? What will I do today? Any impediments?" are one option, no longer mandatory).
- Fosters focus and self-management; eliminates the need for other meetings. It is **not a status report** to the SM or PO.

### 4.4 Sprint Review (max. 4 h)
- "**What** was achieved?" Inspects the **Increment** and the progress toward the **Product Goal**.
- Attendees: Developers, PO, SM and **key stakeholders**.
- The outcome is inspected, adjustments for the next Sprint are made, the Product Backlog may be refined.
- It is an **informal working session, not a presentation**, and **not a release**.

### 4.5 Sprint Retrospective (max. 3 h)
- "**How** was it achieved?" The Scrum Team inspects how the last Sprint went regarding **individuals, interactions, processes, tools and the Definition of Done**, to increase quality and effectiveness.
- It **concludes** the Sprint (it is the last event).

> [!example]- Retrospective methods
> | Method | Columns |
> |---|---|
> | **KALM** | Keep · Add · Less · More |
> | **2×2 matrix** | Good · Bad · Ideas · Thanks |
> | **4L** | Liked · Learned · Lacked · Longed for |
> | **Starfish** | Start · Stop · Continue · More of · Less of |

---

## 5. Scrum artifacts and their commitments

> [!definition] 3 artifacts, each with a commitment
> | Artifact | What it is | Owner | **Commitment** |
> |---|---|---|---|
> | **Product Backlog** | an **ordered list** of everything needed to improve the product; **never complete**; the **single source of work** | PO | **Product Goal**: the future state of the product, the long-term goal of the team |
> | **Sprint Backlog** | Sprint Goal (**why**) + selected Product Backlog items (**what**) + actionable plan (**how**); a highly visible, **real-time** picture of the Developers' work, updated during the Sprint; often tracked with a **burndown chart** | Developers ("a plan **by and for** the Developers") | **Sprint Goal**: the single objective of the Sprint, set in Sprint Planning; gives coherence and focus |
> | **Increment** | a concrete stepping stone toward the Product Goal; **several can be created** in one Sprint; their sum is presented at the Review | Scrum Team | **Definition of Done (DoD)** |

^def-3-artifacts-each-with-a-commitment

> [!definition] Definition of Done (DoD)
> - A **formal description of the quality standard** an Increment must meet.
> - Creates **transparency**: everyone shares the same understanding of "done".
> - An item that does **not** meet the DoD **cannot be released** (and goes back to the Product Backlog). Only when an item meets the DoD is an **Increment** created.
> - If the organisation provides a DoD, the team **must** adhere to it; otherwise the team creates its own.
> - DoD (applies to **every** item: "reviewed, tested, documented, UML-2.5-conform") ≠ **acceptance criteria** (specific to **one** item / user story).

^def-definition-of-done-dod

> [!definition] Product Backlog Refinement
> Breaking items down and adding detail (description, order, size) so they become **ready** to be picked in Sprint Planning. Items that can be done within one Sprint are "predestined" for selection. Done **during the Sprint** (backlog refinement) and **at Sprint Planning** (item refinement). Rule of thumb: **about 10 % of the Sprint**.

^def-product-backlog-refinement

> [!definition] Stacey matrix (why Scrum fits complex work)
> Two axes: **What (requirements)**: clear / unambiguous → unclear / ambiguous; **How (procedure, technology)**: clear / known → unclear / new.
>
> | Zone | Requirements and technology | Approach |
> |---|---|---|
> | **Simple** | both clear | plan and follow best practice (waterfall works) |
> | **Complicated** | one somewhat unclear | experts analyse, then plan |
> | **Complex** | both fairly unclear | **empirical, iterative**: Scrum's home |
> | **Chaotic** | both completely unclear | act first, stabilise |
>
> **Refinement** moves items from the complex area toward the simple area (they become clearer). Your smart glasses app (new device, new market) is **complex**.

^def-stacey-matrix-why-scrum-fits-complex-wor

---

## 6. Practising Scrum in the project

### 6.1 Planning poker (estimation)
- Each Developer has a **deck of cards** (the FRA-UAS deck by Prof. Godehardt): values like **½, 1, 2, 3, 5, 8, 13, …** (a Fibonacci-like scale, because large items are more uncertain), plus special cards such as **?** (no idea) and **π / coffee** (I need a break). Check the printed deck for its exact cards.
- Procedure:
  1. The PO reads a backlog item; questions are answered.
  2. Everybody chooses a card **secretly**; all cards are **revealed at the same time** (so nobody anchors on others).
  3. The **highest and lowest** explain their reasoning.
  4. Repeat until the estimates **converge**.
- The numbers are **story points**: **relative effort** (size, complexity, risk) compared with a reference item, **not hours**.
- Sum of story points finished per Sprint = **velocity**, used for "what can be done" in the next Sprint Planning.

### 6.2 Meeting protocol (template from the course)
> [!example]- Structure of the example protocol
> **Meeting Protocol #N** · date · **type of event** (e.g. Sprint Planning Meeting)
> **Attendants / Roles**: Name (Product Owner), Name (Scrum Master), Name (Developer), …
> **Discussion points and decisions**
> 1. **Sprint Goal**: one sentence. Example from the template: "We want to finish the UML use case diagram for our smart glasses app '…' during this Sprint."
> 2. **Sprint Backlog**: the requirements / user stories included, **each assigned to a team member**.
> 3. **Acceptance criteria**: when the work counts as done. Example: "a UML-2.5-compliant diagram that has also been reviewed by the tutor."

> [!warning] Tips for your protocols
> - One protocol **per event**, numbered, with the **date**. Write it during or right after the meeting.
> - A Sprint Goal is **one objective** (a "why"), not a list of tasks.
> - Name **who** owns each backlog item (the report must show who was responsible for which part).
> - Add a short **Review** / **Retrospective** protocol at the end of a Sprint (what was finished against the acceptance criteria; one KALM or 4L board with 2–3 actions).
> - Keep the same Product Backlog IDs as in your requirements chapter (traceability, see [[SE 02 Requirements Engineering]]).

---

## ✍️ Practice (answers hidden)

> [!question]- 1. Give the Scrum definition and its 4 parts.
> A lightweight framework that helps people, teams and organisations generate value through adaptive solutions for complex problems: agile method, rugby approach, solutions for complex problems, wraps around existing processes or renders them obsolete.

> [!question]- 2. Name the 3 pillars and say why each needs the previous one.
> Transparency, inspection, adaptation. Inspection without transparency is misleading and wasteful; adaptation needs inspection to know what to change, and inspection without adaptation is pointless.

> [!question]- 3. Name the 5 values.
> Commitment, focus, openness, respect, courage.

> [!question]- 4. Fill in the timeboxes for a 4-week Sprint: Planning, Daily, Review, Retro.
> 8 h, 15 min, 4 h, 3 h. Sprint max. 4 weeks; refinement about 10 %.

> [!question]- 5. Who … (a) orders the Product Backlog (b) owns the Sprint Backlog (c) may cancel a Sprint (d) owns the Daily Scrum (e) removes impediments?
> (a) PO, (b) Developers, (c) only the PO, and only when the Sprint Goal is obsolete, (d) Developers, (e) the Scrum Master causes their removal.

> [!question]- 6. Match the artifacts to their commitments.
> Product Backlog → Product Goal; Sprint Backlog → Sprint Goal; Increment → Definition of Done.

> [!question]- 7. Halfway through the Sprint a stakeholder wants a new feature. What happens?
> It is not added if it endangers the Sprint Goal. The PO puts it into the Product Backlog and orders it; it can be planned in the next Sprint Planning. Scope can be clarified / renegotiated with the PO only within the Sprint Goal.

> [!question]- 8. Difference between Sprint Review and Retrospective?
> Review: **what** was built; inspect the Increment with stakeholders and adapt the Product Backlog. Retrospective: **how** we worked; the Scrum Team inspects people, interactions, process, tools and DoD and plans improvements. Review comes first, the Retro closes the Sprint.

> [!question]- 9. DoD vs. acceptance criteria, with a project example.
> DoD = quality standard for **every** item, e.g. "diagram is UML-2.5-conform, drawn in the tool in light mode, reviewed by another team member, has a textual description in the report". Acceptance criteria = conditions for **one** item, e.g. for "As a cyclist I want turn-by-turn arrows in my field of view": "the arrow appears 50 m before the turn".

> [!question]- 10. Why does Scrum prefer vertical (feature) teams?
> A feature team delivers a feature end to end (UI, logic, backend), so there are no hand-overs between layer teams, communication stays short, the team takes full accountability, and knowledge stays in the team.

> [!question]- 11. In planning poker two developers show 2 and 13. What now, and why reveal at the same time?
> The two explain their reasoning (one may know a risk or a shortcut the other doesn't), then everyone estimates again until it converges. Simultaneous reveal avoids **anchoring** on the first or most senior person's estimate.

> [!question]- 12. Where does the smart glasses project sit in the Stacey matrix, and what follows?
> In the **complex** zone (requirements unclear: new market; technology new: AR, sensors), so an empirical, iterative approach (Scrum) with refinement and prototypes fits better than a plan-driven model.

> [!question]- 13. Write a Sprint Goal for your next project Sprint (check: one objective, not a task list).
> E.g. "At the end of this Sprint, every team member's class diagram is consistent with our use cases and reviewed by the tutor." (Your own goal.)

## ✅ Can I…?
- [ ] give the definition, history (Sutherland & Schwaber 1993, Takeuchi & Nonaka 1986) and theory (empiricism, lean)
- [ ] explain the 3 pillars and 5 values
- [ ] describe PO, SM and Developers and what each is accountable for
- [ ] list the 5 events with timeboxes, participants and purpose
- [ ] match the 3 artifacts to their commitments; explain DoD vs. acceptance criteria
- [ ] explain refinement and the Stacey matrix
- [ ] run planning poker and write a meeting protocol for the project

## 🔗 Sources
Slides: [SWEA_2026_6.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/SWEA_2026_6.pdf) (guest lecture David Merkl) · [Example Meeting protocol.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/Templates/Example%20Meeting%20protocol.pdf) · [AgilePlanningPoker_FRA-UAS.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/Templates/AgilePlanningPoker_FRA-UAS.pdf) · Previous: [[SE 05 Software Process Models]] · Report: [[SE Report Skeleton]] · Plan: [[00 SWE-A Plan]]
