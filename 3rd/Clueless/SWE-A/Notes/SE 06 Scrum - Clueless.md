---
title: Scrum (explained from zero)
aliases:
  - SE 06 Clueless
course: SWE-A (Software Engineering – Analysis)
code: SE 06
type: clueless
companion-to: "[[SE 06 Scrum]]"
assumes: SE 01–05, original and Clueless versions
up: "[[00 SWE-A Plan]]"
prev: "[[SE 05 Software Process Models - Clueless]]"
next:
tags:
  - se
  - clueless
---

# SE 06 — Scrum, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[SE 06 Scrum]]
> **Assumes you know:** SE 01–05, especially [[SE 05 Software Process Models#3.8 Agile development|SE 05 §3.8]] (agile values, iterations, the generic agile roles, increments, time boxing).
>
> 1. Read **[[#0. New tools for this lecture|§0]]** first: Scrum's own vocabulary (backlog, impediment, timebox, story points, …) and one picture of the whole Scrum cycle.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[SE 05 Software Process Models - Clueless]] · This is the last SWE-A companion.

---

## 0. New tools for this lecture

### 0.1 Scrum's vocabulary

| Word | Meaning |
|---|---|
| **Framework** | a structure of rules and roles that you fill with your own work. Scrum says how to **organise**, not how to program |
| **Accountability** | being answerable for an outcome. Scrum uses it instead of "role" |
| **Event** | one of Scrum's fixed meetings ([[#4. Scrum events\|§4]]) |
| **Timebox** | a fixed **maximum** length for an event ([[SE 05 Software Process Models#3.8 Agile development\|SE 05 §3.8]]) |
| **Backlog** | an **ordered to-do list**; each entry is an **item** (often a user story, [[SE 02 Requirements Engineering#4.5 User stories and story mapping\|SE 02 §4.5]]) |
| **Artifact** | in Scrum: one of the three official lists or results ([[#5. Scrum artifacts and their commitments\|§5]]) |
| **Commitment** | the goal that each artifact is measured against ([[#5. Scrum artifacts and their commitments\|§5]]) |
| **Increment** | a finished, usable piece of the product (SE 05) |
| **Impediment** | an obstacle that blocks the team |
| **Stakeholder** | anyone affected by the product (SE 01) |
| **Cross-functional** | the team has all the skills it needs, without outside help |
| **Self-managing** | the team itself decides who does what, and how |
| **Servant leader** | a leader who leads by serving and supporting the team, not by giving orders |
| **Capacity** | how much working time the team has in the coming Sprint (holidays, other duties) |
| **Story points** | a team's estimate of an item's **relative** size ([[#6.1 Planning poker, decoded\|§6.1]]) |
| **Velocity** | the story points a team finishes per Sprint, measured in past Sprints ([[#6.1 Planning poker, decoded\|§6.1]]) |
| **Burndown chart** | a chart of the work still left in the Sprint, falling towards zero as the days pass |
| **Anchoring** | a thinking trap: the first number you hear pulls your own estimate towards it |

### 0.2 The software "layers" (needed for §1's team types)
- **UI** (user interface): what the user sees and touches.
- **Logic**: the rules and calculations.
- **Backend**: the server side, where the data is stored and processed.
- A **feature** (e.g. e-mail, voice calls) usually needs all three layers.

### 0.3 The whole of Scrum in one picture
```mermaid
flowchart LR
    PB[("Product Backlog<br/>commitment: Product Goal")] --> SP["Sprint Planning<br/>max. 8 h"]
    SP --> SB["Sprint Backlog<br/>commitment: Sprint Goal"]
    SB --> S(["Sprint: max. 4 weeks<br/>Daily Scrum every day, 15 min"])
    S --> I["Increment<br/>commitment: Definition of Done"]
    I --> R["Sprint Review<br/>max. 4 h"]
    R --> RE["Sprint Retrospective<br/>max. 3 h"]
    RE --> SP
    R -. "feedback" .-> PB
```
Read it from the left: the Product Backlog feeds the Sprint Planning, which produces the Sprint Backlog. During the Sprint, the Developers build the Increment. The Review looks at **what** was built (and feeds back into the Product Backlog); the Retrospective looks at **how** the team worked. Then the next Sprint Planning starts.

---

## The two opening boxes, decoded
- **Big picture:**
  - Scrum's official definition: **a lightweight framework** (few rules; [[#0.1 Scrum's vocabulary|§0.1]]) **that helps people, teams and organisations generate value through adaptive solutions for complex problems**. It's the most used agile method (SE 05).
  - Everything fits into the "**3-5-3**" (picture in [[#0.3 The whole of Scrum in one picture|§0.3]]):
    - **3 accountabilities (roles):** Product Owner, Scrum Master, Developers ([[#3. The Scrum Team|§3]]);
    - **5 events:** the **Sprint**, which contains the other four: Sprint Planning, Daily Scrum, Sprint Review, Sprint Retrospective ([[#4. Scrum events|§4]]);
    - **3 artifacts**, each with a **commitment:** Product Backlog → Product Goal, Sprint Backlog → Sprint Goal, Increment → Definition of Done ([[#5. Scrum artifacts and their commitments|§5]]).
  - It rests on **empiricism** and **lean thinking** ([[#1. What is Scrum? History and theory|§1]]), on the **3 pillars** of transparency, inspection and adaptation, and on **5 values**: commitment, focus, openness, respect, courage ([[#2. Pillars and values|§2]]).
- **Project focus:**
  - Your team **simulates Scrum** in class: you hold Sprint Plannings (and reviews and retrospectives), and write a **meeting protocol** (written minutes) for each one. The protocols go into the **appendix** of the final report. The template is in [[#6. Practising Scrum in the project|§6]].
  - Decide early who is the **PO** (Product Owner) and who is the **Scrum Master**. Everyone else is a **Developer**, and each protocol lists the roles per person.
  - Use real Scrum vocabulary in the report: Sprint Goal, Sprint Backlog, Definition of Done, acceptance criteria.

---

## 1. What is Scrum? History and theory

### The history, decoded
- Scrum is an **agile process model** for projects. The idea grew out of problems in a real software project.
- **Jeff Sutherland and Ken Schwaber** started it in **1993**; the first book followed in **2002**. Since **2010** there's an official rulebook, the **Scrum Guide** (latest edition 2020).
- It's based on an article by **Takeuchi and Nonaka (1986)**, "The New New Product Development Game", which describes the **rugby approach**:
  - the product emerges from the constant interaction of a hand-picked, **multidisciplinary** team (members with different skills) working together from start to finish;
  - in rugby, a **scrum** is the formation where the whole team pushes forward together. Hence the name.
- **The agile background:**
  - complex problems can't be planned thoroughly in advance;
  - **self-organisation** gives people autonomy and responsibility;
  - "The best architectures, requirements and designs emerge from self-organizing teams" (from the Agile Manifesto's principles, 2001).

### The definition, unpacked
1. Scrum is an **agile method**.
2. It uses the **rugby approach**: one multidisciplinary team from start to finish.
3. It creates solutions for **complex problems**.
4. It **wraps around your existing processes**, or replaces them. It says **how to organise** the work, not how to program.

### Scrum theory, decoded
- **Empiricism**: knowledge comes from **experience**, so decisions are based on what is actually observed, not on predictions.
- **Lean thinking**: cut out everything unnecessary, and focus on what matters most.
- **Iterative and incremental** (SE 05): this makes the work more predictable and keeps risk under control.
- Teams are **cross-functional**: **vertical (feature) teams** (below).

### Horizontal vs. vertical teams, decoded

| | **Horizontal** (architecture / component teams) | **Vertical** (feature teams) |
|---|---|---|
| How teams are cut | one team per **layer** ([[#0.2 The software "layers" (needed for §1's team types)\|§0.2]]): a UI team, a logic team, a backend team | one team per **feature** (e.g. E-mail, Voice, TV), each covering UI + logic + backend |
| Consequence | every feature needs several teams, so work is handed over and teams wait for each other | one team delivers a feature from end to end |
| Benefits | | multidisciplinary; **full accountability**; knowledge stays in the team for the long term; **short communication** paths |

Scrum wants **vertical** teams: that follows directly from the rugby approach.

---

## 2. Pillars and values

### The 3 pillars, decoded
Every important decision rests on them:

| Pillar | In plain words | The rule that links it to the next |
|---|---|---|
| **Transparency** | the process and the work are **visible** to everyone involved | "An inspection without transparency is misleading and wasteful": you can't check what you can't see |
| **Inspection** | the artifacts and the progress are **checked often**, to spot unwanted deviations or problems | "Inspection without adaptation is pointless": checking only helps if you act on it |
| **Adaptation** | deviations are **corrected immediately**, before they grow | "Adaptation to change is essential in agile methods." |

Each pillar enables the next: transparency → inspection → adaptation. If the pillars aren't lived, the product's value drops.

### The 5 Scrum values, decoded
**Commitment · Focus · Openness · Respect · Courage**
- In practice:
  - team members support and respect each other, and see themselves as capable, independent professionals;
  - they have the courage to do the right thing and to tackle hard problems;
  - they commit to one shared goal.
- The values are learned **by doing** Scrum. They make the pillars solid and **build trust**.
- Memory aid: "**C-FORC**" (Commitment, Focus, Openness, Respect, Courage).

---

## 3. The Scrum Team

### The team, decoded
- Usually **fewer than 10 people**: small enough to stay quick, big enough to finish significant work.
- **No hierarchy** (nobody is anybody's boss) and **no sub-teams**. The team is **cross-functional** and **self-managing** ([[#0.1 Scrum's vocabulary|§0.1]]).
- It's accountable for **everything** to do with the product: working with stakeholders, verification, maintenance, operation, experiments, research and development. The organisation gives it the authority to do this.
- It's accountable for delivering a **valuable, useful Increment every Sprint**.
- There are three accountabilities: **Product Owner, Scrum Master, Developers**.

### The three accountabilities, decoded

| | **Developers** | **Product Owner (PO)** | **Scrum Master (SM)** |
|---|---|---|---|
| Core job | **build the Increment** | **maximise the value** of the product | make the team **effective**, and establish Scrum |
| Accountable for | the **Sprint Backlog** (the plan for the Sprint); quality, through the **DoD** ([[#5. Scrum artifacts and their commitments\|§5]]); adapting the plan to reach the **Sprint Goal**; holding each other accountable as professionals | **managing the Product Backlog**: developing and communicating the **Product Goal**; writing backlog items; putting them in **order**; making the backlog visible and understood | teaching Scrum to the whole organisation, as a **servant leader** ([[#0.1 Scrum's vocabulary\|§0.1]]) |
| How many | several | **one person**, never a committee | one person |

### Whom the Scrum Master serves, decoded
- **The Developers:**
  - coaching them in self-management and in being cross-functional;
  - keeping the focus on high-value increments;
  - **getting impediments removed** (the SM makes sure obstacles disappear, though not necessarily by removing them personally);
  - making sure all events take place, are positive and productive, and **stay within their timebox**.
- **The Product Owner:**
  - techniques for defining the Product Goal and managing the Product Backlog well;
  - planning the product **empirically** (from experience);
  - helping stakeholders collaborate.
- **The organisation:**
  - planning and advising on introducing Scrum;
  - leading, training and coaching its adoption;
  - removing barriers between the stakeholders and the Scrum Teams.

**The SM's many hats:** servant leader; impediment remover; **shield** (protects the team from outside interruptions); coach; **mediator** (settles conflicts); **moderator** (runs the meetings); **process authority** (the expert on how Scrum works).
⚠️ The SM is **not** a project manager, and does **not** hand out tasks.

---

## 4. Scrum events

### Events in general, decoded
- Events are the formal moments to **inspect and adapt** the artifacts, designed to create **transparency**.
- They're called "events" rather than "meetings" because "meeting" sounds negative.
- They create a **regular rhythm**, which removes the need for most other meetings.
- Every event is **time-boxed**: it has a maximum length.

### The timeboxes, decoded (for a 4-week Sprint; shorter Sprints usually get shorter events)

| Event | Timebox | Who takes part | Its question |
|---|---|---|---|
| **Sprint** | **at most 4 weeks**, always the same length | everyone | the container for all the other events |
| **Sprint Planning** | **8 h** | the whole Scrum Team (+ invited guests) | **why** is this Sprint valuable? **what** can be done? **how**? |
| **Daily Scrum** | **15 min** | the **Developers** (it's theirs) | how is progress towards the Sprint Goal? adapt the Sprint Backlog |
| **Sprint Review** | **4 h** | the Scrum Team + **key stakeholders** | **what** was achieved? inspect the Increment; adapt the Product Backlog |
| **Sprint Retrospective** | **3 h** | the Scrum Team | **how** was it achieved? improve quality and effectiveness |
| Product Backlog **Refinement** | ongoing; rule of thumb **≤ 10 % of the Sprint** | the Scrum Team | not an event but an ongoing **activity** ([[#5. Scrum artifacts and their commitments\|§5]]) |

### 4.1 The Sprint, decoded
- The Sprint is the **container** for all the other events and the **heartbeat** of Scrum: the place where ideas turn into value.
  - It lasts **at most 4 weeks**.
  - The next Sprint starts **immediately** after the previous one ends.
- **During a Sprint:**
  - **no changes** that would endanger the Sprint Goal;
  - quality **doesn't drop**;
  - the Product Backlog is refined as needed;
  - the scope may be clarified, and **renegotiated with the PO**.
  - Each Sprint is a short project of its own.
- **Cancelling:** a Sprint can be cancelled **only if its Sprint Goal has become obsolete** (pointless), and **only the PO** may cancel it.

### 4.2 Sprint Planning (max. 8 h), decoded
It starts the Sprint. The **whole Scrum Team** creates the plan together; the PO makes sure everyone comes prepared, and guests can be invited. It answers three questions:
1. **Why is this Sprint valuable?**
   - The PO proposes how the product could gain value.
   - The whole team then sets the **Sprint Goal**, which must exist **before** the planning ends.
2. **What can be Done this Sprint?**
   - The **Developers** pick items from the Product Backlog (anyone may help refine them).
   - How much fits? That's decided **empirically**: from the last Sprint's performance (velocity), the coming **capacity**, and the **Definition of Done**.
   - It gets easier with experience.
3. **How will the work get done?**
   - The Developers break each item into work units of **one day or less**. This is the Developers' accountability alone.

The result is the **Sprint Backlog** = the Sprint Goal + the selected items + the plan.

### 4.3 Daily Scrum (max. 15 min), decoded
- **The Developers own it.** It's a daily check of progress towards the Sprint Goal, at the **same time and place** every day, to keep things simple.
- It adapts the Sprint Backlog if necessary.
- **How it's structured is the Developers' choice.** The classic three questions ("What did I do yesterday? What will I do today? Any impediments?") are one option, but no longer mandatory.
- It builds focus and self-management, and replaces other meetings.
- It's **not** a status report to the SM or the PO.

### 4.4 Sprint Review (max. 4 h), decoded
- The question: "**What** was achieved?" The team inspects the **Increment** and the progress towards the **Product Goal**.
- **Who attends:** the Developers, the PO, the SM and **key stakeholders**.
- The results are inspected, adjustments for the next Sprint are agreed, and the Product Backlog may be refined.
- It's an **informal working session, not a presentation**, and **not a release**: nothing has to go live at a review.

### 4.5 Sprint Retrospective (max. 3 h), decoded
- The question: "**How** was it achieved?" The Scrum Team looks back at the last Sprint: the individuals, their interactions, the processes, the tools and the Definition of Done. The aim is to raise quality and effectiveness.
- It **ends** the Sprint: it's the last event.

**Retrospective methods, decoded.** Each method is a board with columns, where everyone adds sticky notes:

| Method | Columns |
|---|---|
| **KALM** | Keep (what to keep doing) · Add (what to start) · Less (what to do less of) · More (what to do more of) |
| **2×2 matrix** | Good · Bad · Ideas · Thanks |
| **4L** | Liked · Learned · Lacked · Longed for |
| **Starfish** | Start · Stop · Continue · More of · Less of |

---

## 5. Scrum artifacts and their commitments

### The 3 artifacts, decoded
- **Product Backlog** (owned by the **PO**):
  - an **ordered list** of everything needed to improve the product;
  - it's **never complete**, and it's the **single source of all work**: nothing is worked on unless it's in it;
  - its commitment is the **Product Goal**: the future state the product should reach, the team's long-term goal.
- **Sprint Backlog** (owned by the **Developers**; "a plan **by and for** the Developers"):
  - it holds the Sprint Goal (**why**), the selected backlog items (**what**) and an actionable plan (**how**);
  - it's a highly visible, **real-time** picture of the Developers' work, updated throughout the Sprint, often tracked with a **burndown chart** ([[#0.1 Scrum's vocabulary|§0.1]]);
  - its commitment is the **Sprint Goal**: the single objective of the Sprint, set in Sprint Planning, which keeps the work coherent and focused.
- **Increment** (owned by the **Scrum Team**):
  - a concrete stepping stone towards the Product Goal. **Several** Increments can be created in one Sprint, and together they're presented at the Review;
  - its commitment is the **Definition of Done** (below).

### The Definition of Done (DoD), decoded
- It's a **formal description of the quality standard** every Increment must meet.
- It creates **transparency**: everyone shares the same understanding of "done".
- An item that **doesn't** meet the DoD **can't be released**; it goes back into the Product Backlog. Only an item that meets the DoD becomes an Increment.
- If the organisation already has a DoD, the team **must** follow it; otherwise the team writes its own.
- ⚠️ **DoD ≠ acceptance criteria:**
  - the **DoD** applies to **every** item: e.g. "reviewed, tested, documented, conforms to UML 2.5";
  - **acceptance criteria** are specific to **one** item or user story: what exactly that one item must do to count as finished.

### Product Backlog Refinement, decoded
- Refinement means breaking items down and adding detail (a description, the order, a size estimate) until they're **ready** to be picked in Sprint Planning.
- Items small enough to finish within one Sprint are the natural candidates.
- It happens **during the Sprint** (refining the backlog) and **at Sprint Planning** (refining the chosen items).
- Rule of thumb: it takes **about 10 % of the Sprint**.

### The Stacey matrix, decoded (why Scrum suits complex work)
It sorts problems along two questions:
- **What** is wanted (the requirements): clear and unambiguous → unclear and ambiguous.
- **How** to build it (the procedure, the technology): clear and known → unclear and new.

| Zone | Requirements and technology | The right approach |
|---|---|---|
| **Simple** | both clear | plan, and follow best practice (the waterfall works here) |
| **Complicated** | one is somewhat unclear | experts analyse first, then plan |
| **Complex** | both fairly unclear | **empirical and iterative**: learn by doing in short cycles. **Scrum's home** |
| **Chaotic** | both completely unclear | act first, then stabilise |

- **Refinement** moves items from the complex zone towards the simple zone, as they become clearer.
- Your smart-glasses app (a new device, a new market) is in the **complex** zone.

---

## 6. Practising Scrum in the project

### 6.1 Planning poker, decoded
- A game for **estimating** backlog items as a team.
- **The cards:**
  - each Developer has a **deck** (the course uses the Frankfurt UAS deck by Prof. Godehardt) with values like **½, 1, 2, 3, 5, 8, 13, …**;
  - that's a **Fibonacci-like** scale, where each number is roughly the sum of the two before it. The gaps grow, because large items are more uncertain, so fine distinctions between them would be fake precision;
  - there are also special cards: **?** ("no idea") and **π / coffee** ("I need a break"). Check your printed deck for its exact cards.
- **The procedure:**
  1. The PO reads out a backlog item, and questions are answered.
  2. Everyone picks a card **in secret**; all cards are **turned over at the same moment**, so nobody is influenced by the others (**anchoring**, [[#0.1 Scrum's vocabulary|§0.1]]).
  3. The people with the **highest and lowest** cards explain their reasoning.
  4. Repeat until the estimates **converge** (come close together).
- **What the numbers mean:**
  - they're **story points**: **relative effort** (size, complexity, risk) compared with a reference item, **not hours**. A "5" is about two and a half times a "2";
  - the story points finished per Sprint add up to the team's **velocity**, which then guides "what can be done" in the next Sprint Planning ([[#4.2 Sprint Planning (max. 8 h), decoded|§4.2]]).

### 6.2 The meeting protocol (the course's template), decoded
- **Header:** "Meeting Protocol #N", the date, and the **type of event** (e.g. Sprint Planning Meeting).
- **Attendants / Roles:** each name with its role: Product Owner, Scrum Master, Developer, …
- **Discussion points and decisions:**
  1. **Sprint Goal:** one sentence. The template's example: "We want to finish the UML use case diagram for our smart glasses app '…' during this Sprint."
  2. **Sprint Backlog:** the requirements or user stories included, **each assigned to a team member**.
  3. **Acceptance criteria:** when the work counts as done. The template's example: "a UML-2.5-compliant diagram that has also been reviewed by the tutor."

**The tips for your protocols, decoded:**
- one protocol **per event**, numbered and **dated**, written during or straight after the meeting;
- a Sprint Goal is **one objective** (a "why"), not a list of tasks;
- name **who** owns each backlog item, since the report must show who was responsible for which part;
- at the end of each Sprint, add a short **Review** and **Retrospective** protocol: what was finished against the acceptance criteria, plus one KALM or 4L board ([[#4.5 Sprint Retrospective (max. 3 h), decoded|§4.5]]) with 2–3 actions;
- keep the **same backlog IDs** as in your requirements chapter, so everything stays **traceable** ([[SE 02 Requirements Engineering#8. Changes and completeness|SE 02 §8]]).

---

## ✍️ The practice questions, decoded
1. **The definition** (a lightweight framework that generates value through adaptive solutions for complex problems), and its 4 parts: an agile method; the rugby approach; solutions for complex problems; wraps around existing processes. See [[#1. What is Scrum? History and theory|§1]].
2. **The 3 pillars:** transparency, inspection, adaptation.
   - Inspection without transparency is misleading;
   - adaptation needs inspection, to know what to change;
   - and inspection without adaptation is pointless ([[#2. Pillars and values|§2]]).
3. **The 5 values:** commitment, focus, openness, respect, courage ("C-FORC").
4. **The timeboxes for a 4-week Sprint:** Planning 8 h, Daily 15 min, Review 4 h, Retrospective 3 h. The Sprint itself lasts at most 4 weeks, and refinement takes about 10 % ([[#4. Scrum events|§4]]).
5. **Who…?**
   - (a) orders the Product Backlog: the PO;
   - (b) owns the Sprint Backlog: the Developers;
   - (c) may cancel a Sprint: only the PO, and only when the Sprint Goal is obsolete;
   - (d) owns the Daily Scrum: the Developers;
   - (e) gets impediments removed: the Scrum Master.
6. **Artifacts → commitments:** Product Backlog → Product Goal; Sprint Backlog → Sprint Goal; Increment → Definition of Done ([[#5. Scrum artifacts and their commitments|§5]]).
7. **A stakeholder wants a new feature mid-Sprint:**
   - it isn't added if it would endanger the Sprint Goal;
   - the PO puts it into the Product Backlog, in order, and it can be planned in the next Sprint Planning;
   - within the Sprint, the scope can only be clarified or renegotiated with the PO, inside the Sprint Goal ([[#4.1 The Sprint, decoded|§4.1]]).
8. **Review vs. Retrospective:**
   - the Review asks **what** was built: the Increment is inspected with the stakeholders, and the Product Backlog is adapted;
   - the Retrospective asks **how** the team worked: people, interactions, process, tools and DoD, and plans improvements;
   - the Review comes first, and the Retrospective closes the Sprint.
9. **DoD vs. acceptance criteria, in the project:**
   - DoD (for **every** item): "the diagram conforms to UML 2.5, is drawn in the tool in light mode, has been reviewed by another team member, and has a written description in the report";
   - acceptance criteria (for **one** item, e.g. the story "As a cyclist I want turn-by-turn arrows in my field of view"): "the arrow appears 50 m before the turn".
10. **Why vertical teams:** a feature team delivers a feature end to end (UI, logic, backend). So there are no hand-overs between layer teams, communication stays short, the team takes full accountability, and the knowledge stays in the team ([[#1. What is Scrum? History and theory|§1]]).
11. **Planning poker shows a 2 and a 13:**
    - the two explain their reasoning (one may know a risk, or a shortcut, that the other doesn't), then everyone estimates again until the numbers converge;
    - the cards are revealed at the same moment to avoid **anchoring** on the first, or most senior, person's number.
12. **The smart-glasses project in the Stacey matrix:** the **complex** zone. The requirements are unclear (a new market) and the technology is new (AR, sensors). So an empirical, iterative approach (Scrum, with refinement and prototypes) fits better than a plan-driven one.
13. **Write a Sprint Goal** (check: it must be one objective, not a task list). For example: "At the end of this Sprint, every team member's class diagram is consistent with our use cases and reviewed by the tutor." Then write your own.

## ✅ The "Can I…?" list, decoded

| Item | Section |
|---|---|
| definition, history (Sutherland & Schwaber 1993; Takeuchi & Nonaka 1986), theory (empiricism, lean) | [[#1. What is Scrum? History and theory\|§1]] |
| the 3 pillars and 5 values | [[#2. Pillars and values\|§2]] |
| PO, SM and Developers, and their accountabilities | [[#3. The Scrum Team\|§3]] |
| the 5 events: timeboxes, participants, purpose | [[#4. Scrum events\|§4]] |
| the 3 artifacts and their commitments; DoD vs. acceptance criteria | [[#5. Scrum artifacts and their commitments\|§5]] |
| refinement and the Stacey matrix | [[#5. Scrum artifacts and their commitments\|§5]] |
| planning poker; writing a meeting protocol | [[#6. Practising Scrum in the project\|§6]] |

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| 3-5-3 | 3 accountabilities, 5 events, 3 artifacts |
| Acceptance criteria | what one specific item must do to count as finished |
| Accountability | being answerable for an outcome (Scrum's word for a role) |
| Adaptation | correcting deviations immediately |
| Anchoring | being pulled towards the first number you hear |
| Burndown chart | the remaining work over the days of a Sprint, falling to zero |
| Capacity | the working time available in the next Sprint |
| Cross-functional | having all the needed skills inside the team |
| Daily Scrum | the Developers' 15-minute daily check |
| Definition of Done (DoD) | the quality standard every Increment must meet |
| Developers | the people who build the Increment |
| Empiricism | deciding from experience and observation |
| Feature (vertical) team / layer (horizontal) team | one team per feature, end to end / one team per technical layer |
| Framework | rules and roles to fill with your own work |
| Impediment | an obstacle blocking the team |
| Increment | a finished, usable piece of the product |
| Inspection | checking the work and progress often |
| KALM, 4L, Starfish, 2×2 | retrospective board formats |
| Lean thinking | cut the unnecessary; focus on what matters |
| Meeting protocol | written minutes of a Scrum event |
| Planning poker | estimating together with cards, revealed at the same time |
| Product Backlog / Product Goal | the ordered list of all the work / the long-term target |
| Product Owner (PO) | maximises value; owns and orders the Product Backlog |
| Refinement | adding detail to backlog items until they're ready |
| Rugby approach | one multidisciplinary team from start to finish |
| Scrum Guide | Scrum's official rulebook (2010; latest 2020) |
| Scrum Master (SM) | the servant leader who makes Scrum work; not a project manager |
| Self-managing | the team decides who does what, and how |
| Servant leader | leads by serving the team |
| Sprint | a fixed cycle of at most 4 weeks |
| Sprint Backlog / Sprint Goal | the Sprint's plan / its single objective |
| Sprint Planning | the event that starts a Sprint (why, what, how) |
| Sprint Retrospective | the closing event: how did we work? |
| Sprint Review | inspecting what was built, with stakeholders |
| Stacey matrix | sorts problems by how clear the what and the how are |
| Story points | relative size estimates, not hours |
| Timebox | a fixed maximum length |
| Transparency | the work is visible to everyone |
| Velocity | the story points finished per Sprint |

---
➡️ Now open [[SE 06 Scrum]] and read it from the top. This was the last SWE-A companion.
