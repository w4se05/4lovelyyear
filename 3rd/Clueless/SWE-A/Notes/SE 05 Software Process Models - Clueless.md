---
title: Software Process Models (explained from zero)
aliases:
  - SE 05 Clueless
course: SWE-A (Software Engineering – Analysis)
code: SE 05
type: clueless
companion-to: "[[SE 05 Software Process Models]]"
assumes: SE 01–04, original and Clueless versions
up: "[[00 SWE-A Plan]]"
prev: "[[SE 04 UML Behaviour Diagrams - Clueless]]"
next: "[[SE 06 Scrum - Clueless]]"
tags:
  - se
  - clueless
---

# SE 05 — Software Process Models, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[SE 05 Software Process Models]]
> **Assumes you know:** SE 01–04, especially the 7 phases ([[SE 01 Introduction and Motivation#3. Phases, analysis and design|SE 01 §3]]), verification vs. validation and iterations (SE 02 [[#0. New tools for this lecture|§0]]), and prototypes and user stories (SE 02).
>
> 1. Read **[[#0. New tools for this lecture|§0]]** first. It covers the vocabulary of processes, contracts and testing that the models are described in.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[SE 04 UML Behaviour Diagrams - Clueless]] · Next: [[SE 06 Scrum - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Process words

| Word | Meaning |
|---|---|
| **Software process** | the agreed way a team works, from idea to working software |
| **Process model** | a simplified, general picture of such a way of working, which a real project then adapts |
| **Tailoring** | adapting a general model to one particular project ("cutting it to fit", like a tailor) |
| **Plan-driven** | everything is planned up front; change is the exception |
| **Change-driven** | change is expected, so planning happens in short steps |
| **Artefact** | anything the work produces: code, documents, diagrams, test reports |
| **Deliverable** | an artefact that must be handed over at a certain point |
| **Overhead** | extra work that doesn't directly build the product (meetings, paperwork) |
| **Release** | a version of the software given to users |
| **Proof of concept (PoC)** | a quick test showing that an idea can work at all |
| **Refactoring** | tidying up code inside **without changing what it does** |
| **Spaghetti code** | code so tangled that nobody can follow it |

### 0.2 Contract words
- **Outsourcing:** paying another company to build the software.
- **Fixed-price / fixed-time contract:** the price and the deadline are agreed in advance and can't move, so the scope (what's built) must be fixed too.
- **Scope:** what's included in the product ([[SE 01 Introduction and Motivation#2. Why software engineering?|SE 01 §2]]).

### 0.3 The four test levels (needed for the V-model, §3.3)

| Test level | What is tested | Like… |
|---|---|---|
| **Unit (module) test** | each small part on its own | testing each brick |
| **Integration test** | whether the parts work **together** | testing that walls fit together |
| **System test** | the whole system, against its system design | testing the finished house against the plans |
| **Acceptance test** | whether the **customer** accepts it: does it meet their needs? | the buyer's walk-through before signing |

### 0.4 Tool words
- **IDE** (integrated development environment): the programmer's editor, with built-in tools for running and testing code.
- **CI** (continuous integration): automatically combining and testing everyone's changes ([[SE 01 Introduction and Motivation#5. Good software and software quality|SE 01 §5]]).
- **Jira**: a tool for tracking tasks and requirements ([[SE 02 Requirements Engineering#6. Requirement tools|SE 02 §6]]).
- **Figma, Adobe XD**: design tools for drawing screens and clickable prototypes.

---

## The two opening boxes, decoded
- **Big picture:**
  - A **software process** is how a team gets from idea to working software: who does what, in which order, with which documents and checks.
  - A **process model** is a simplified, generic picture of a process, which each project **adapts** (**tailoring**).
  - The models run along a line from **plan-driven** to **change-driven** ([[#0.1 Process words|§0.1]]):
    - **ad-hoc**: no process at all;
    - **waterfall**: strict phases;
    - **V-model**: a test level for every phase;
    - **V-Modell XT**: a V-model you can tailor;
    - **prototyping**: building something in order to learn the requirements;
    - **incremental** and **spiral**: repeated cycles that reduce risk;
    - **agile**: short fixed iterations, working software, close contact with the customer;
    - **Scrum**: the most popular agile method (SE 06).
  - **There is no best model.** You choose by the project's size and type, the team, the company's culture, the contract, and how spread out the team is.
  - Exam-style and report-style questions always want three things: the **idea**, **when to use it**, and its **criticism**.
- **Project and report focus:**
  - Your team **simulates Scrum** in the project. So in the report you justify:
    - **why an agile process** fits an innovative smart-glasses app: unclear and changing requirements, a new market, and feedback through prototypes;
    - why waterfall or the V-model wouldn't fit.
  - The **prototyping** section ([[#3.5 Prototyping|§3.5]]: wireframes, click dummies, landing pages) is the basis of your report's **UI prototype** chapter.
  - Learn every model as a 4-line card: **idea · who / when · advantages · criticism** (the table in [[#4. The comparison table, decoded|§4]]).

---

## 1. Why a software process?

### The challenges for software engineers, decoded (not only technical ones)
- **Communication:** in large teams, mixed teams, and teams spread over several places. Disagreements with (senior) management.
- **Ethical conflicts:**
  - your employer releases software with critical bugs;
  - your customer wants you to do something unethical;
  - you're asked to infringe **intellectual property**, i.e. to copy inventions protected by **patents**, or other people's software;
  - your competitors behave unethically.
- **Military systems:**
  - you might object **on principle** (e.g. as a **pacifist**, someone who rejects all war);
  - or on **specific grounds**, e.g. the system will be exported to countries under **export controls** (government limits on selling certain technology to certain countries).
- **Life-critical systems:** failures can kill people ([[SE 01 Introduction and Motivation#2. Why software engineering?|SE 01 §2]]).

### Why have a software process? Four reasons, decoded
1. It's a **framework for managing complex activities** that easily get out of control: large software, many stakeholders, communication (everyone using the same terms), collaboration, and clear roles.
2. It's **adapted** to the type of project, and to the team's and the company's structure and skills.
3. It **orchestrates** (coordinates) the creation of programs, documentation, plans and data, and it includes **all levels of testing** ([[#0.3 The four test levels (needed for the V-model, §3.3)|§0.3]]).
4. Its success shows in the **quality**, the **timeliness** (being on time) and the **long-term viability** (staying useful and maintainable) of the product.

### The layers of software engineering, decoded (from the bottom up)

| Layer | What it is |
|---|---|
| **Quality focus** (the foundation) | a shared vision in the organisation: a **commitment to quality**. Everything starts here |
| **Processes** | the basic frame through which **management controls** projects. The methods are applied inside it |
| **Methods** | the concrete **technical know-how** for building software: requirements analysis, modelling, testing techniques |
| **Tools** (the top) | **integrated tools** that support the process and the methods: UML tools, IDEs, CI, Jira ([[#0.4 Tool words\|§0.4]]) |

Read it from the top down: tools support methods, methods are applied within a process, and all of it rests on a commitment to quality.

The process runs through SE 01's **7 phases**: planning, analysis, design, developing, testing, deployment, maintenance. The models in [[#3. The process models|§3]] differ in **how often, and in which order**, they pass through these phases.

---

## 2. Assessing a process: SPICE

### SPICE, decoded
- **SPICE** = **S**oftware **P**rocess **I**mprovement and **C**apability d**E**termination. It's an international standard (ISO/IEC 15504, now the ISO/IEC 33000 series) for **assessing how mature** an organisation's processes are (how well-organised and reliable they are), and for improving them.
- It's widely used in the car industry as **Automotive SPICE**: carmakers require their software suppliers to reach a certain level.

**The 6 capability levels, decoded:**

| Level | Name | In plain words |
|:-:|---|---|
| 0 | **Incomplete** | the process isn't carried out, or doesn't achieve its purpose |
| 1 | **Performed** | it achieves its purpose, somehow |
| 2 | **Managed** | it's planned, monitored and adjusted, and its products are controlled |
| 3 | **Established** | one defined **standard process** is used across the whole organisation |
| 4 | **Predictable** | it's measured with numbers and kept within limits |
| 5 | **Innovating / Optimizing** | it's continuously improved |

The original notes that the level names come from the standard; the slide only shows a picture.

### A software process model, decoded
- It's a **simplified picture** of a software process. Before use it must be **adapted and refined** into a concrete process.
- Which model to choose depends on:
  - the **type of project** and application;
  - the **methods and tools** to be used;
  - the **controls and deliverables** required;
  - the **people** involved.

---

## 3. The process models

### 3.1 Ad-hoc development
- **The idea:** informal and unstructured. No rules, no process, no artefacts, no documentation: **just code**.
- **When:** emergencies, a proof of concept, prototyping, university programming exercises.
- **Advantages:** speed and flexibility, no wasted resources, no overhead, fast problem solving.
- **Criticism:**
  - no control, and a scope that keeps growing;
  - spaghetti code, and no knowledge sharing;
  - hard to maintain without documentation;
  - lots of rework;
  - a **high risk of failure for large projects**.
- **The example:** the **Denver International Airport baggage handling system** (1990s). It was a huge automated system for moving luggage, whose scope and requirements kept changing, built under time pressure.
  - The airport opened 16 months late.
  - The system cost far more than planned, and was finally abandoned.
  - It's a classic of what goes wrong without a controlled process.

### 3.2 Waterfall model
- **Who and when:** described by Winston Royce in 1970.
- **The idea:** **linear and sequential**. There are 6 phases, each producing a document:
  1. requirements (document 1);
  2. preliminary design, i.e. a first rough design (document 2);
  3. interface design: how the parts connect (document 3);
  4. final design (document 4);
  5. test plan (document 5);
  6. manual (document 6).
  - Many textbooks draw it instead as requirements → design → implementation → testing → deployment → maintenance.
- **How it works:**
  - each phase builds on the **deliverables of the previous** one;
  - you only move on once the previous phase has been **reviewed and verified**;
  - work flows in **one direction only**, downwards, like water over a waterfall.
- **Where:** in **highly controlled** industrial settings.
- **The reasoning:** spend time early, to find mistakes that would be costly later ([[SE 02 Requirements Engineering#5. Errors in requirements are costly|SE 02 §5]]).
- **Criticism:**
  - too slow and too strict;
  - the design must be complete before any coding starts, although in practice analysis and programming can't be cleanly separated;
  - changing requirements aren't foreseen at all.
  - It's **rarely used nowadays**: mentions of it in books peaked, then fell.
- **Fun fact:** Royce's own paper already warned that the pure one-way version is "risky and invites failure".

### 3.3 V-model
- **Who and when:** Barry Boehm, 1979. It's an **extension of the waterfall**: every development phase gets a **matching test phase**.
- **How to read the "V" picture:**
  - The **left arm** goes **down** through the development phases, each more detailed than the last: requirements analysis → system design → architecture design → module design.
  - At the **bottom** is coding.
  - The **right arm** goes back **up** through the test levels ([[#0.3 The four test levels (needed for the V-model, §3.3)|§0.3]]). Each one checks its partner on the same level on the left:
    - unit tests check the module design;
    - integration tests check the architecture design;
    - system tests check the system design;
    - acceptance tests check the requirements.
- **The two kinds of checking** (SE 02 [[#0. New tools for this lecture|§0]]):
  - **verification** = "are we building the product **right**?" Each phase is checked against its own specification: the left side against the tests on the same level;
  - **validation** = "are we building the **right** product?" The finished product is tested against the **user's requirements**: the acceptance test.
- **Where:** it's still **strictly sequential**, which suits **fixed-time / fixed-price outsourcing** contracts ([[#0.2 Contract words|§0.2]]).
- **The reasoning:** plan the tests early. The acceptance test is designed already during requirements analysis, so defects aren't discovered late.
- **Criticism:** unsuitable when requirements **change later**, and a high risk of failure when requirements are **unclear**.

### 3.4 V-Modell XT
- **XT** = **Extreme Tailoring**. Introduced in Germany in the early 2000s by the **Federal Ministry of the Interior**, it's the standard for German public-sector IT projects.
- **The idea:** a **flexible** V-model, built from **modules** that you tailor to your project.
- **What it supports:**
  - **iterative and incremental** development, so requirement changes are allowed;
  - collaboration and communication between stakeholders through **feedback channels**;
  - making sure the product meets expectations.
- **Criticism:** strict insistence on **documentation and formalities**; complex and time-consuming (its handbook is **about 825 pages** long). Its popularity outside the public sector is low, and falling.

### 3.5 Prototyping
- **The idea:** when the customer's requirements are **unclear**, quickly build a **prototype** (an early model of the product) to guide requirements engineering.
  - Users **try it out**, and it **validates** analysis and design decisions.
  - Real development only starts **once the prototype is approved**.
- **It's not a full development method.** It's an element you **build into other processes**, e.g. inside a sprint (SE 06), or in each cycle of the spiral ([[#3.7 Spiral model|§3.7]]).

**The three kinds of prototype, decoded:**

| Kind | **Fidelity** (closeness to the real thing) | What it shows | Example |
|---|---|---|---|
| **Wireframe** | low (rough) | navigation, structure and layout only: **no colours, fonts or images** | boxes and labels, on paper or in Figma |
| **Interactive prototype / click dummy** | high (looks and clicks like the real thing) | simulates the functions, the **click flow** and the behaviour of the final product, though nothing works behind it | a prototype in Adobe XD or Figma |
| **Landing page** | – | a single web page describing a product that isn't built or released yet. It **tests interest** and collects interested customers (sign-ups before launch) | PayPal's sign-up page in 1999 |

- A common follow-up question: a **throw-away** prototype is only for learning and is discarded afterwards; an **evolutionary** prototype gradually grows into the real product.

### 3.6 Incremental development
- **The idea:** **repeated development cycles**. The product grows **one small step per iteration**, and the system is **built and delivered in small, manageable pieces** called **increments**.
- **The reasoning:** a **lower risk** of total failure, thanks to the incremental releases, and early value for users.
- **Criticism:**
  - it needs careful planning and a lot of collaboration;
  - it's unsuitable for projects with a **fixed end** point;
  - **radical changes** to the product are hard;
  - the **system's structure can degrade** as functions are bolted on, so it needs refactoring ([[#0.1 Process words|§0.1]]).

### 3.7 Spiral model
- **Who and when:** Barry Boehm, 1986.
- **The idea:** a **risk-driven** model (it's organised around reducing risks) that mixes incremental development, the waterfall, and evolutionary prototyping.
- The project goes round and round a spiral. Each turn has **4 major activities**:
  1. **risk planning**: set the objectives, the alternatives and the constraints;
  2. **risk analysis**: identify the risks and resolve them;
  3. **prototype creation**: develop and test;
  4. **evaluation of the deliverables**: review the results and plan the next turn.
- The project **starts with a risk assessment** that decides how the team will work, and after each turn the team uses the results to improve the next one.
- **Criticism:**
  - the turns can stretch on until the work runs **past the agreed deadline** (and budget);
  - it needs expertise in assessing risks.

### 3.8 Agile development

#### The Agile Manifesto, decoded
- Agile was a **counter-revolution** against the traditional, process-heavy models, which focused on controllability, traceability and reproducibility.
- In 2001, a group of developers calling themselves the "Agile Alliance" wrote the **Manifesto for Agile Software Development**. Among them were Kent Beck, Ron Jeffries, Alistair Cockburn, Ward Cunningham and Martin Fowler.
- It values:
  - **individuals and interactions** over processes and tools: people talking beat procedures;
  - **working software** over comprehensive documentation: a running program shows progress better than paperwork;
  - **customer collaboration** over contract negotiation: work with the customer, not against them;
  - **responding to change** over following a plan: adapt when needs change.
- "While there is value in the items on the right, we value the items on the left more." The items on the right still matter, just less.

#### A family of methods
- Scrum, Extreme Programming (XP), Lean development, the Dynamic Systems Development Method, Feature-Driven Development, Adaptive Software Development, and **DevOps** (which merges development and operations, i.e. running the live system).
- They differ in the details, but share three things: **short iterative cycles**, **lots of communication and interaction**, and **teams that carry strong responsibility**.

#### The 4 agile principles (as taught), decoded
1. **Fixed-length iterations:** the product grows in increments, each with a **fixed amount of time**, and there's a **release at the end** of each one.
2. **Continuous integration:** code goes into one shared code base continuously, ideally after every functional change, several times a day. Everyone always works on the latest code.
3. **Emphasis on testing:**
   - automated tests run with every integration;
   - testing starts very early, sometimes **before** the code is written. That's **test-driven development (TDD)**: write a test that describes what the code should do, then write the code until the test passes.
4. **Refactoring:**
   - improve the code inside, **without changing its behaviour**;
   - it needs good test coverage, so the tests can catch accidental changes;
   - it keeps the code easy to change.

#### The generic agile roles, decoded
- **Product Owner (PO):**
  - maximises the **value of the product**;
  - **represents the customer**;
  - sets the **direction and the priorities**.
- **Team leader:**
  - coordinates the development team and its communication;
  - motivates the team and encourages coaching;
  - **removes obstacles** that block the team;
  - takes input from the PO, and makes technical decisions.
- **Team member:**
  - plans their own sub-tasks;
  - works across **all phases** of software engineering;
  - turns requirements into working software;
  - **reports obstacles**.
- In Scrum these roles become the **Product Owner**, the **Scrum Master** and the **Developers** (SE 06).

#### What is an iteration? Decoded
- Each iteration is **planning → the work → review**: a **small project** of its own.
- **The schedule is fixed.** If time runs short, **reduce the content** (drop lower-priority items), never move the date.
- **A release after each iteration:** stable, integrated, tested, and **potentially shippable** (it could be given to users).
- All the teams' code is continuously integrated into one shared code base.
- The customer or PO gets involved **after** iterations, and makes **no changes during** one.
- **Yes / no** decisions on whether a feature is complete. "80 % done" doesn't count.
- Iterations are short: **1–6 weeks**, depending on the project.
- **Time boxing** for every kind of meeting: a fixed maximum length that isn't exceeded.

#### When to use agile
- Agile is the de-facto industry standard. Whether it fits still depends on:
  - the **size** of the project and the **type** of software;
  - the team's **competences and experience**;
  - the company's **culture and policies**;
  - the **contract** with the customer;
  - how **spread out** the team is geographically.

#### The criticism of agile (all 6), decoded
1. **Little upfront design:** functions are added piece by piece, so more rebuilding (re-engineering) is needed later.
2. **Little predictability:** the effort can't (and shouldn't) be fixed in advance, which is hard to square with fixed-price contracts.
3. **Little documentation:** harder for new team members to get started.
4. **Higher demands on customers:** they must stay closely involved and give feedback on time.
5. **Higher demands on developers:** the team alone is responsible for success.
6. **Short response times:** everyone must react quickly (tests, evaluations), and a lot of time goes into face-to-face meetings.

---

## 4. The comparison table, decoded
The original's table is the summary to learn. Its terms:
- **PoC** = proof of concept ([[#0.1 Process words|§0.1]]);
- a **regulated environment** = an industry with strict official rules (aviation, medicine);
- **safety-critical** = failures can harm people (SE 01);
- **co-located** teams = everyone works in the same place.

One row per model, in plain words:

| Model | In plain words |
|---|---|
| Ad-hoc | just code; fine for emergencies and tiny projects; collapses at scale |
| Waterfall (Royce 1970) | strict phases with documents between them; needs stable, fully known requirements; slow, rigid, late feedback |
| V-model (Boehm 1979) | every phase has a matching test level; good for fixed-price, fixed-time or safety-critical work; bad with unclear or changing requirements |
| V-Modell XT (Germany, 2000s) | a tailorable V-model with iterations and feedback; German public sector; heavy documentation |
| Prototyping | build something in order to learn the requirements; for unclear requirements or a new UI; not a full method, and a prototype can be mistaken for the finished product |
| Incremental | deliver in small pieces; early value, lower risk; needs planning and collaboration; the structure can decay; no radical changes |
| Spiral (Boehm 1986) | cycles driven by risk; for large, risky, innovative projects; cycles can overrun time and budget |
| Agile (Manifesto 2001) | short fixed iterations with working software and customer collaboration; for changing requirements and small co-located teams; less upfront design, predictability and documentation |

**Plan-driven vs. agile in one sentence.** Every project juggles three things: **scope** (what's built), **time** and **cost**.
- **Plan-driven** models fix the **scope** and let time and cost vary.
- **Agile** fixes **time** (and the team, hence the cost) and lets the **scope** vary.

---

## ✍️ The practice questions, decoded
1. **The 4 layers**, from the bottom: quality focus (the commitment to quality), processes (management control and the frame), methods (technical know-how), tools (automated support). See [[#1. Why a software process?|§1]].
2. **Verification vs. validation, in the V-model:**
   - **verification** = built right: e.g. the integration test checks the architecture design (do the components work together as designed?);
   - **validation** = the right product: the acceptance test checks with the customer that the system meets the user requirements.
3. **A government tax system** with requirements fixed by law, a fixed price and a fixed deadline → the **V-model** (in Germany, **V-Modell XT** for the public sector). Why:
   - the requirements are stable and known;
   - the contract is fixed-price;
   - tests can be planned per phase;
   - documentation and traceability are required.
   - Agile would clash with the fixed-scope contract.
4. **A start-up building a smart-glasses app** for a market that doesn't exist yet → **agile (Scrum) with prototyping**. Why:
   - the requirements are unclear, and will change with user feedback;
   - short iterations deliver working increments;
   - the PO can re-prioritise at any point.
   - Start with a **landing page** (is anyone interested?) and **wireframes**, then a **click dummy** for usability tests. This is the argument for your report.
5. **The spiral's 4 activities:** risk planning, risk analysis, prototype creation, evaluation of the deliverables. Its main risk: cycles that run past the agreed deadline or budget.
6. **The 4 agile principles:** fixed-length iterations with a release at the end; continuous integration; an emphasis on early, automated testing (TDD); refactoring.
7. **A new feature request in the middle of an iteration:**
   - the iteration's content doesn't change;
   - the feature goes into the **backlog** (the prioritised to-do list of features; SE 06);
   - the PO decides which future iteration gets it;
   - the customer gives feedback at the review.
8. **Why "80 % done" isn't allowed:**
   - completeness is a **yes / no** decision: only finished, tested and integrated features count. The **Definition of Done** (SE 06) spells out what "finished" means;
   - percentages hide risk, and a feature that's 80 % done can't be shipped.
9. **Three criticisms of agile, and how to soften them:**
   - lack of documentation → record the decisions, and keep a short architecture document;
   - lack of predictability → forecast from the team's measured speed, its **velocity** (SE 06), and plan releases;
   - high demands on the customer → a dedicated PO who is actually available.
   - Any 3 of the 6 will do.
10. **Royce's 6 phases with their documents:** requirements (document 1), preliminary design (2), interface design (3), final design (4), test plan (5), manual (6).

## ✅ The "Can I…?" list, decoded

| Item | Section |
|---|---|
| reasons for a process; engineers' ethical challenges | [[#1. Why a software process?\|§1]] |
| the 4 layers | [[#1. Why a software process?\|§1]] |
| SPICE and its 6 levels | [[#2. Assessing a process SPICE\|§2]] |
| each model: idea, inventor / year, when, criticism | [[#3. The process models\|§3]], [[#4. The comparison table, decoded\|§4]] |
| the V-model; verification vs. validation | [[#3.3 V-model\|§3.3]] |
| wireframe vs. click dummy vs. landing page | [[#3.5 Prototyping\|§3.5]] |
| agile values, principles, roles, iterations, criticism | [[#3.8 Agile development\|§3.8]] |
| which process fits the smart-glasses project | practice question 4 |

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Acceptance test | the customer checking that the system meets their needs |
| Ad-hoc | no process: just code |
| Agile | short fixed iterations, working software, close customer contact |
| Agile Manifesto | the 2001 statement of agile's four values |
| Artefact, deliverable | anything the work produces; what must be handed over |
| Automotive SPICE | SPICE for the car industry |
| Backlog | the prioritised to-do list of features (SE 06) |
| Click dummy | a clickable prototype that looks real, with nothing working behind it |
| Continuous integration | combining and testing everyone's code continuously |
| Definition of Done | the agreed meaning of "finished" (SE 06) |
| DevOps | development and operations merged into one team |
| Fidelity | how close a prototype is to the real thing |
| Fixed-price / fixed-time contract | price and deadline fixed in advance |
| Increment | one small, working piece of the product |
| Integration test | do the parts work together? |
| Iteration | one fixed-length cycle: planning, work, review |
| Landing page | a page that tests interest in a product not built yet |
| Outsourcing | paying another company to build the software |
| Overhead | extra work that doesn't build the product |
| Plan-driven / change-driven | everything planned up front / change expected |
| Process model | a simplified, general picture of a way of working |
| Prototype (throw-away / evolutionary) | an early model (discarded afterwards / grows into the product) |
| Refactoring | tidying code inside without changing its behaviour |
| Release, potentially shippable | a version given to users; good enough to give |
| Spiral model | risk-driven cycles: plan, analyse risk, prototype, evaluate |
| SPICE | a standard for assessing process maturity (levels 0–5) |
| System test | the whole system, against its design |
| Tailoring | adapting a general model to one project |
| TDD | test-driven development: the test first, then the code |
| Time boxing | a fixed maximum length for a meeting or an iteration |
| Unit test | one small part, tested on its own |
| V-model | waterfall plus a matching test level for every phase |
| V-Modell XT | the German public sector's tailorable V-model |
| Velocity | how much work a team completes per iteration (SE 06) |
| Waterfall | strict phases in one direction, with documents between them |
| Wireframe | a rough layout sketch, with no colours or images |

---
➡️ Now open [[SE 05 Software Process Models]] and read it from the top. Next companion: [[SE 06 Scrum - Clueless]]
