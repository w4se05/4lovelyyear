---
title: 'Software Process Models: Why a Process, Layers, SPICE, Ad-hoc, Waterfall, V-Model, V-Modell XT, Prototyping, Incremental, Spiral, Agile'
aliases:
  - SE 05
course: SWE-A (Software Engineering – Analysis)
code: SE 05
type: note
lecture: 5
source: WS2627/SWA-E/SWEA_2026_5.pdf
sheet: none yet (no exercise sheet for lecture 5 so far)
status:
up: "[[00 SWE-A Plan]]"
prev: "[[SE 04 UML Behaviour Diagrams]]"
next: "[[SE 06 Scrum]]"
clueless: "[[SE 05 Software Process Models - Clueless]]"
tags:
  - se
  - note
---

# SE 05 — Software Process Models

> [!nav] ↑ [[00 SWE-A Plan|Plan]] · ← [[SE 04 UML Behaviour Diagrams|SE 04]] · → [[SE 06 Scrum|SE 06]] · 🐣 [[SE 05 Software Process Models - Clueless|Clueless version]]

> [!abstract] The big picture
> A **software process** is the agreed way a team gets from idea to working software: who does what, in which order, with which documents and checks. A **process model** is a simplified, generic picture of such a process, which each project **adapts** (tailoring).
> The models form a line from **plan-driven** to **change-driven**:
> **ad-hoc** (no process) · **waterfall** (strict phases) → **V-model** (a test level for every phase) → **V-Modell XT** (tailorable) · **prototyping** (build to learn the requirements) · **incremental** and **spiral** (repeat cycles, reduce risk) → **agile** (short fixed iterations, working software, close customer contact) → **Scrum** ([[SE 06 Scrum]]).
> There is **no best model**: you choose by project size, type, team, culture, contract and distribution. Exam-style and report-style questions always want **idea + when to use + criticism**.

> [!info] Project and report focus
> - Your team **simulates Scrum** in the project, so in the report you justify **why an agile process** fits an innovative smart glasses app (unclear, changing requirements; a new market; feedback through prototypes) and why waterfall / V-model would not.
> - The **prototyping** section (wireframes, click dummies, landing pages) is what your **UI prototype** chapter is based on.
> - Learn every model as a 4-line card: **idea · who / when · advantages · criticism** (table in [[#4. Comparison table (learn this)|§4]]).

---

## 1. Why a software process?

**Challenges for software engineers** (not only technical)
- Communication in large, diverse and distributed teams; disagreement with (senior) management.
- Ethical conflicts: your employer releases software with critical bugs, your customer wants you to act unethically, you are asked to infringe intellectual property (patents, software), your competition acts unethically.
- Participation in **military systems** (objection on principle, e.g. as a pacifist, or on specific grounds, e.g. export to controlled countries) and in **life-critical systems**.

> [!definition] Why have a software process?
> 1. It gives a **framework for managing complex activities** that easily get out of control: large software, many stakeholders, communication (same terminology), collaboration, roles.
> 2. It must be **adapted** to the type of project and to the team / corporate structure and skills.
> 3. It **orchestrates** the creation of programs, documentation, plans and data, and includes **all levels of testing**.
> 4. Its success shows in the **quality, timeliness and long-term viability** of the product.

^def-why-have-a-software-process

> [!definition] The layers of software engineering (bottom to top)
> | Layer | What it is |
> |---|---|
> | **Quality focus** (foundation) | a common vision in the organisation, a **commitment to quality**; everything starts here |
> | **Processes** | the basic form for **management control** of projects; frame in which methods are applied |
> | **Methods** | the concrete **technical know-how** for building software (requirements analysis, modelling, testing techniques) |
> | **Tools** (top) | **integrated tools** that support the process and methods (UML tools, IDEs, CI, Jira) |
>
> Read it as: tools support methods, methods are applied within a process, and all of it rests on a commitment to quality.

^def-the-layers-of-software-engineering-botto

The process runs through the **7 phases** from [[SE 01 Introduction and Motivation]]: planning, analysis, design, developing, testing, deployment, maintenance. The models below differ in **how often and in which order** these phases are passed through.

---

## 2. Assessing a process: SPICE

> [!definition] SPICE (ISO/IEC 15504, now ISO/IEC 33000 series)
> **S**oftware **P**rocess **I**mprovement and **C**apability d**E**termination: a standard to **assess how mature** an organisation's processes are, and to improve them. Widely used in the automotive industry as **Automotive SPICE**.
>
> | Level | Name | Meaning |
> |:-:|---|---|
> | 0 | **Incomplete** | the process is not performed or does not reach its purpose |
> | 1 | **Performed** | the process reaches its purpose (somehow) |
> | 2 | **Managed** | planned, monitored and adjusted; work products controlled |
> | 3 | **Established** | a defined **standard process** is used across the organisation |
> | 4 | **Predictable** | measured and controlled quantitatively, within limits |
> | 5 | **Innovating / Optimizing** | continuously improved |
>
> (Level names from the standard; the slide only shows the picture.)

^def-spice-iso-iec-15504-now-iso-iec-33000-se

> [!definition] Software process model
> A **simplified representation of a software process**. It must be **adapted and refined** into a concrete process. The choice depends on:
> - the **type of project and application**,
> - the **methods and tools** to be used,
> - the **controls and deliverables** required,
> - the **people** involved.

^def-software-process-model

---

## 3. The process models

### 3.1 Ad-hoc development
- **Informal, unstructured**: no rules, no processes, no artefacts, no documentation, **just code**.
- **When**: emergency response, proof of concept, prototyping, (university programming exercises).
- **Advantages**: speed and flexibility, resource optimisation, no overhead, fast problem solving.
- **Criticism**: lack of control, expanding scope, spaghetti code, no knowledge sharing, hard maintenance without documentation, much rework, **high risk of failure for large projects**.
- **Example**: the **Denver International Airport baggage handling system** (1990s): a huge automated system whose scope and requirements kept changing, built under time pressure; the airport opened 16 months late, the system cost far more than planned and was finally abandoned. A classic of what goes wrong without a controlled process.

### 3.2 Waterfall model
> [!definition] Waterfall (Winston Royce, 1970)
> A **linear sequential** model with 6 phases, each producing a document: **requirements** (Doc 1) → **preliminary design** (Doc 2) → **interface design** (Doc 3) → **final design** (Doc 4) → **test plan** (Doc 5) → **manual** (Doc 6). (Many textbooks show it as requirements → design → implementation → testing → deployment → maintenance.)
> - Each phase depends on the **deliverables of the previous** one; you move on only when the previous phase is **reviewed and verified**.
> - Flows in **one direction** only, downwards like a waterfall.
> - Used in **highly controlled** industrial environments.
> - **Idea**: spend time early to find mistakes that are costly later.
> - **Criticism**: too slow, too strict, the design must be finished before coding, analysis and programming cannot really be separated; requirements changes are not foreseen. **Rarely used nowadays** (mentions in books peaked and fell).
> Fun fact: Royce's own paper already warned that the pure one-way version is "risky and invites failure".

^def-waterfall-winston-royce-1970

### 3.3 V-model
> [!definition] V-model (Barry Boehm, 1979)
> An **extension of the waterfall**: every development phase on the left arm of the "V" gets a **corresponding test phase** on the right arm.
> ```
> Requirements analysis  ─────────────────────▶  Acceptance test
>    System design  ──────────────────────▶  System test
>       Architecture design  ──────────▶  Integration test
>          Module design  ──────────▶  Unit (module) test
>                     ╲            ╱
>                        Coding
> ```
> - **Verification**: "are we building the product **right**?" Each phase is checked against its specification (left side ↔ tests on the same level).
> - **Validation**: "are we building the **right** product?" The final product is tested against the **user's requirements** (acceptance test).
> - Still **strictly sequential**. Well suited for **fixed-time / fixed-price outsourcing** contracts.
> - **Idea**: plan the tests early (the acceptance test is designed during requirements analysis), so defects are not discovered late.
> - **Criticism**: unsuitable when requirements **change later**; high risk of failure when requirements are **unclear**.

^def-v-model-barry-boehm-1979

### 3.4 V-Modell XT
- **XT = Extreme Tailoring**. Introduced in Germany in the early 2000s by the **Federal Ministry of the Interior**; standard for German public-sector IT projects.
- A **flexible** V-model with **modularisation and adaptability**: you tailor the model to the project.
- **Idea**: support **iterative and incremental** development (changes in requirements allowed), collaboration and communication between stakeholders via **feedback channels**, ensure the product meets expectations.
- **Criticism**: strict adherence to **documentation and formalities**, complex and time-consuming (**about 825 pages** of model handbook). Popularity is low and falling outside the public sector.

### 3.5 Prototyping
> [!definition] Prototyping
> When customer requirements are **unclear**, quickly build a **prototype** to guide requirements engineering. Users **experiment** with it; it **validates analysis and design decisions**. Real development starts only **after the prototype is approved**.
> Prototyping is **not a full development methodology**: it is an element you **embed in other processes** (e.g. in a sprint, or in each spiral cycle).

^def-prototyping

| Kind | Fidelity | What it shows | Example |
|---|---|---|---|
| **Wireframe** | low | navigation, structure, layout; **no colours, fonts or images** | boxes and labels on paper / in Figma |
| **Interactive prototype / click dummy** | high | simulates functionality, **click flow** and behaviour of the final product | Adobe XD / Figma prototype |
| **Landing page** | – | the product is neither built nor released; a page **tests interest** and collects interested customers (pre-launch registration) | PayPal's sign-up page in 1999 |

Throw-away prototype (only for learning, then discarded) vs. evolutionary prototype (grows into the product): a common follow-up question.

### 3.6 Incremental development
- **Repeated development cycles**; the product progresses **one small step per iteration**; the system is **built and delivered in smaller, manageable pieces (increments)**.
- **Idea**: **lower risk** of total project failure thanks to incremental releases; early value for users.
- **Criticism**: needs careful planning and a lot of collaboration; unsuitable for projects with a **fixed end**; **radical changes** in the product are hard; the **system structure may degrade** as functions are added (needs refactoring).

### 3.7 Spiral model
> [!definition] Spiral model (Barry Boehm, 1986)
> A **risk-driven** model that combines elements of incremental development, waterfall and evolutionary prototyping. The project goes round a spiral; each turn has **4 major activities**:
> 1. **Risk planning** (determine objectives, alternatives, constraints),
> 2. **Risk analysis** (identify and resolve risks),
> 3. **Prototype creation** (develop and test),
> 4. **Evaluation of deliverables** (review, plan the next cycle).
> - The project **starts with a risk assessment** that defines how the team will work; after each cycle the team analyses the result to improve the next one.
> - **Criticism**: the cycles can extend so much that the work goes **beyond the agreed timeline** (and budget); needs risk-assessment expertise.

^def-spiral-model-barry-boehm-1986

### 3.8 Agile development
> [!definition] Agile
> A **counter-revolution** to the traditional process-heavy models (which focused on controllability, traceability, reproducibility). The **Manifesto for Agile Software Development** (2001: Kent Beck, Ron Jeffries, Alistair Cockburn, Ward Cunningham, Martin Fowler and others, the "Agile Alliance") values:
> - **Individuals and interactions** over processes and tools
> - **Working software** over comprehensive documentation
> - **Customer collaboration** over contract negotiation
> - **Responding to change** over following a plan
> "While there is value in the items on the right, we value the items on the left more."

^def-agile

**A family of methods**: Scrum, Extreme Programming (XP), Lean development, Dynamic Systems Development Method, Feature-Driven Development, Adaptive Software Development, DevOps … They differ in details but share: **short iterative cycles, strong communication and interaction, strong responsibility of the teams**.

> [!definition] The 4 agile principles (as taught)
> 1. **Fixed length of iterations**: incremental development with a **fixed time per increment**, and **a release at the end** of each.
> 2. **Continuous integration**: code is integrated into a shared code base continuously (ideally after every functional change, several times a day); everybody works on the latest code.
> 3. **Emphasis on testing**: automated tests run with CI; testing starts very early, sometimes **before** the code (**Test-Driven Development**).
> 4. **Refactoring**: improve the code internally **without changing its behaviour**; needs strong test coverage; keeps the code changeable.

^def-the-4-agile-principles-as-taught

> [!definition] Roles in agile processes (generic, before Scrum)
> | Product Owner (PO) | Team leader | Team member |
> |---|---|---|
> | maximises the **value of the product** | coordinates the dev team and its communication | plans the individual sub-task |
> | **represents the customer** | motivates the team, promotes coaching | works on **all phases** of SE |
> | sets **direction and priorities** | **removes obstacles** | turns requirements into working software |
> | | receives input from the PO, makes technical decisions | **reports obstacles** |
>
> In Scrum these become **Product Owner, Scrum Master, Developers** (see [[SE 06 Scrum]]).

^def-roles-in-agile-processes-generic-before

> [!definition] What is an iteration?
> **Planning → iteration → review**, and each iteration is a **small project**:
> - **Fixed schedule**: if time runs short, **adjust the content** (drop lower-priority items), never the date.
> - A **release after each iteration**: stable, integrated, tested, **potentially shippable**.
> - All teams' software is continuously integrated into a shared code base.
> - Customer / PO involvement **after** iterations, **no changes during** an iteration.
> - **Yes / no decision** on feature completeness (no "80 % done").
> - Short iterations, **1–6 weeks** depending on the project. **Time boxing** for every kind of meeting.

^def-what-is-an-iteration

**When to apply agile?** It is the de-facto industry standard, but the choice depends on: **project size, type of software, competences and experience of the team, corporate culture and policies, the contract with the customer, geographic distribution** of the team.

> [!warning] Criticism of agile (know all 6)
> 1. **Lack of upfront design**: more re-engineering when functionality grows incrementally.
> 2. **Lack of predictability**: effort cannot (and should not) be quantified in advance; hard for fixed-price contracts.
> 3. **Lack of documentation**: harder for new members to join.
> 4. **Higher demands on customers**: close interaction and timely feedback needed.
> 5. **Higher demands on developers**: the team alone is responsible for success.
> 6. **Short response times**: everyone must react quickly (tests, evaluations); much time in face-to-face meetings.

---

## 4. Comparison table (learn this)

| Model | Idea in one line | Use when | Main criticism |
|---|---|---|---|
| **Ad-hoc** | just code | emergencies, PoC, tiny projects | no control, unmaintainable, fails at scale |
| **Waterfall** (Royce 1970) | phases in strict order, documents between them | stable, fully known requirements, regulated environment | slow, rigid, late feedback, no change |
| **V-model** (Boehm 1979) | each phase has a matching test level; verification + validation | fixed price / fixed time contracts, safety-critical | sequential, bad with unclear / changing requirements |
| **V-Modell XT** (DE, 2000s) | tailorable V-model with iterations and feedback | German public-sector projects | heavy documentation, ~825-page handbook |
| **Prototyping** | build something to learn the requirements | unclear requirements, new UI / product | not a full method; prototype may be mistaken for the product |
| **Incremental** | deliver the system in small pieces | early value, lower risk | needs planning and collaboration; structure degrades; no radical change |
| **Spiral** (Boehm 1986) | risk-driven cycles: plan, analyse risk, prototype, evaluate | large, risky, innovative projects | cycles can overrun time and budget |
| **Agile** (Manifesto 2001) | short fixed iterations, working software, customer collaboration | changing requirements, small co-located teams | less upfront design, predictability and documentation; demands on customer and team |

**Plan-driven vs. agile in one sentence**: plan-driven models fix the **scope** and let time and cost vary; agile fixes **time (and team)** and lets the **scope** vary.

---

## ✍️ Practice (answers hidden)

> [!question]- 1. Name the 4 layers of software engineering from the bottom and say what each contributes.
> Quality focus (commitment to quality), processes (management control, frame), methods (technical know-how), tools (automated support).

> [!question]- 2. Explain verification vs. validation with an example from the V-model.
> Verification: "built right": the integration test checks the architecture design (does each component work with the others as designed?). Validation: "right product": the acceptance test checks with the customer that the system meets the user requirements.

> [!question]- 3. A government agency orders a tax system with fixed requirements set by law, a fixed price and a fixed deadline. Which model and why?
> V-model (in Germany V-Modell XT for the public sector): requirements are stable and known, the contract is fixed price, tests can be planned per phase, and documentation / traceability are required. Agile would clash with the fixed scope contract.

> [!question]- 4. A start-up builds a smart glasses app for a market that does not exist yet. Which model and why? Which prototype first?
> Agile (Scrum) with prototyping: requirements are unclear and will change with user feedback, short iterations give working increments, the PO can re-prioritise. First a **landing page** (is there interest?) and **wireframes**, then a **click dummy** for usability tests. This is the argument for your report.

> [!question]- 5. What are the 4 activities in every spiral cycle, and the main risk of the model?
> Risk planning, risk analysis, prototype creation, evaluation of deliverables. Risk: cycles keep extending beyond the agreed timeline / budget.

> [!question]- 6. Name the 4 agile principles from the lecture.
> Fixed-length iterations with a release at the end; continuous integration; emphasis on (automated, early) testing / TDD; refactoring.

> [!question]- 7. During an iteration, the customer asks for a new feature. What happens in an agile process?
> No change during the iteration: the feature goes into the backlog, and the PO prioritises it for a future iteration. The iteration's content is fixed; at the review the customer gives feedback.

> [!question]- 8. Why is "the feature is 80 % done" not allowed at the end of an iteration?
> Agile uses a **yes / no** decision on completeness: only finished, tested, integrated features count (Definition of Done). Percentages hide risk and cannot be shipped.

> [!question]- 9. Give 3 criticisms of agile and how a team can reduce each.
> Lack of documentation → document decisions and keep a lean architecture doc; lack of predictability → velocity-based forecasting, release planning; high demand on customers → a dedicated, available PO. (Any 3 of the 6.)

> [!question]- 10. Classify the waterfall model's 6 phases with their documents (Royce).
> Requirements (Doc 1), preliminary design (Doc 2), interface design (Doc 3), final design (Doc 4), test plan (Doc 5), manual (Doc 6).

## ✅ Can I…?
- [ ] give 4 reasons for having a software process and the ethical challenges of engineers
- [ ] draw the 4 layers of SE
- [ ] explain SPICE and its 6 capability levels
- [ ] for each model: idea, inventor / year, when to use, criticism (table [[#4. Comparison table (learn this)|§4]])
- [ ] draw the V-model and explain verification vs. validation
- [ ] tell wireframe, click dummy and landing page apart
- [ ] state the agile values, the 4 principles, the roles, what an iteration is, and the 6 criticisms
- [ ] argue which process fits the smart glasses project

## 🔗 Sources
Slides: [SWEA_2026_5.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/SWEA_2026_5.pdf) · Previous: [[SE 04 UML Behaviour Diagrams]] · Next: [[SE 06 Scrum]] · Report: [[SE Report Skeleton]] · Plan: [[00 SWE-A Plan]]
