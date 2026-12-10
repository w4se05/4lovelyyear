---
title: Requirements Engineering (explained from zero)
aliases:
  - SE 02 Clueless
course: SWE-A (Software Engineering – Analysis)
code: SE 02
type: clueless
companion-to: "[[SE 02 Requirements Engineering]]"
assumes: "[[SE 01 Introduction and Motivation - Clueless]] and [[SE 01 Introduction and Motivation]]"
up: "[[00 SWE-A Plan]]"
prev: "[[SE 01 Introduction and Motivation - Clueless]]"
next: "[[SE 03 UML Class Diagrams and Object-Oriented Analysis - Clueless]]"
tags:
  - se
  - clueless
---

# SE 02 — Requirements Engineering, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[SE 02 Requirements Engineering]]
> **Assumes you know:** SE 01 (software, stakeholders, analysis vs. design, functional vs. non-functional requirements, ISO 25010, UML as "the standard diagrams").
>
> 1. Read **[[#0. New tools for this lecture|§0]]** first. It covers the key words of this lecture (requirement, verification vs. validation, actor, iteration) and the symbols of a use case diagram.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[SE 01 Introduction and Motivation - Clueless]] · Next: [[SE 03 UML Class Diagrams and Object-Oriented Analysis - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Key words

| Word | Meaning |
|---|---|
| **Requirement** | one statement of something the system must do, or a condition it must meet |
| **Requirements engineering (RE)** | the work of finding, writing down, checking and managing requirements |
| **Elicit** | draw out: get requirements out of people's heads (they rarely hand them over ready-made) |
| **Specify** | write down precisely |
| **Acquirer / supplier** | the side that buys the system (the customer) / the side that builds it |
| **Verification** | "did we build it **right**?": checking a product against its written requirements |
| **Validation** | "did we build the **right thing**?": checking the requirements (or the product) against the real needs |
| **Acceptance** | the customer formally accepting the delivered system as fulfilling the contract |
| **Actor** | anyone or anything outside the system that interacts with it: a person in a role ("pedestrian"), another system ("map service"), a device |
| **Iteration** | one round of a repeated build-and-check cycle. **Agile** methods work in many short iterations (SE 05–06) |
| **Prototype / wireframe** | an early mock-up to try out ideas / a simple sketch of a screen's layout |
| **ID** | an identifier: a unique short code such as UC-03, so that a requirement can be referred to |

### 0.2 The symbols of a UML use case diagram (§4.4)

| Symbol | Meaning |
|---|---|
| a **rectangle** with the system's name | the **system boundary**: whatever is inside is part of the system |
| a **stick figure** | an **actor** (always outside the rectangle) |
| an **oval** with a verb phrase | a **use case**: one thing an actor can do with the system |
| a **solid line** | an **association**: this actor takes part in this use case |
| a **dashed arrow** labelled «include» or «extend» | a relationship between two use cases ([[#4.4 UML use case diagrams\|§4.4]]). The « » marks (**guillemets**) enclose a UML keyword |
| a solid line with a **hollow triangle** | **generalisation**: "is a special kind of" |

### 0.3 The standards and names in this lecture
- **ISO/IEC/IEEE 29148:2018**: the international standard on requirements engineering (2018 edition).
- **Sommerville**: Ian Sommerville, author of a standard software engineering textbook. His list of NFR types is in [[#3. Two types of requirements|§3]].
- **Volere**: a requirements template by James and Suzanne Robertson. A **Snowcard** is its one-card-per-requirement form ([[#4.2 The Volere Snowcard, decoded (one card per requirement)|§4.2]]).
- **Dick, Hull, Jackson**: authors of a requirements engineering book. Their quality criteria are in [[#7. When is a requirement well-defined?|§7]].
- **Scrum, XP** (Extreme Programming): agile working methods (SE 05–06). User stories ([[#4.5 User stories and story mapping|§4.5]]) come from them.

---

## The two opening boxes, decoded
- **Big picture:**
  - A **requirement** says **what** the system must do (functional), or **how well / under which limits** it must do it (non-functional; [[SE 01 Introduction and Motivation#5. Good software and software quality|SE 01 §5]]).
  - **Requirements engineering** finds, writes down, checks and manages requirements, so that the customer and the developers **agree before building**.
  - The lecture follows your project's order:
    1. **elicit** the requirements: interviews, surveys, workshops, observation, … ([[#2. Elicitation how to gather requirements|§2]]);
    2. **specify** them, either as single, self-contained statements (**Volere Snowcards**) or as flows of interaction (**use cases**, **user stories**) ([[#4. Specifying requirements|§4]]);
    3. **model** the functional ones as a **UML use case diagram** ([[#4.4 UML use case diagrams|§4.4]]);
    4. **check** their quality ([[#7. When is a requirement well-defined?|§7]]) and completeness (the **CRUD** check, **traceability**), and **manage changes** ([[#8. Changes and completeness|§8]]).
  - Requirement mistakes are the most expensive mistakes of all: found after release, they cost 10–100 times as much to fix ([[#5. Errors in requirements are costly|§5]]).
- **Project and exercise focus:**
  - your report chapter "**Requirements specification**": functional and non-functional requirements, each with an **ID**, written to [[#7. When is a requirement well-defined?|§7]]'s quality criteria;
  - Exercise 2 covers Snowcards and user story mapping. Exercise 3 covers written use cases (a template with 9 fields) and use case diagrams;
  - the classic diagram mistakes: mixing up «include» and «extend» (and their **arrow direction**), and misplacing the system boundary.

---

## 1. Requirements and requirements engineering

### The ISO definition, decoded
- RE is an **interdisciplinary** function: it needs several kinds of expertise (business, technical, legal). It **mediates between the acquirer and the supplier** ([[#0.1 Key words|§0.1]]) to establish the requirements and keep them up to date.
- It covers the whole life of a requirement:
  - **discovering** and **eliciting** it;
  - **developing** and **analysing** it (refining and examining it);
  - **determining verification methods** (deciding how you'll later check that it was met);
  - **validating** it (is it really what's needed?);
  - **communicating**, **documenting** and **managing** it.
- The result is a **hierarchy** of requirements (broad goals broken down into detailed requirements) that:
  - gives all **stakeholders** an **agreed understanding**. Stakeholders here are acquirers, users, customers, **operators** (the people who run the system) and suppliers;
  - has been **validated** against real-world needs, and can actually be built;
  - is the **basis for verifying** designs and for **accepting** the finished solution.

### The challenges, decoded
- Customers struggle to understand and express their own needs, so requirements come out unclear or wrong.
- Therefore:
  - clarify requirements **before** building, and again **within each iteration**;
  - adapt RE to the project through close communication;
  - **establish a shared vocabulary early**: a **domain dictionary**, i.e. a glossary that defines the problem domain's words precisely.

**The "available car" example, decoded:** a car-rental app should "show all available cars".
- The developers read "available" as *not currently rented*.
- The customer meant *not rented, not reserved, not in for maintenance, and ready to drive*.
- Without a dictionary, the result is an app that offers a car that's in the repair shop.
- The dictionary entry fixes the meaning once, for everyone: "**Available car** = a car that is ready to drive and neither rented, reserved nor scheduled for maintenance during the requested rental period."

---

## 2. Elicitation: how to gather requirements

| Method | What it is, in plain words | Good for |
|---|---|---|
| **Interview** | a one-on-one conversation with a stakeholder, user or expert. **Structured** = fixed questions; **semi-structured** = prepared questions, but free to follow up; **unstructured** = an open conversation | detailed needs and expectations |
| **Survey / questionnaire** | the same written questions, sent to many people. **Closed** questions = pick from given answers; **open** questions = free text | **quantitative** data (numbers you can count) and priorities. The slide's example: a car-rental survey of 500 customers about search filters, how important free cancellation is (rated 1–5), and their biggest frustration |
| **Workshop** | a group session where stakeholders, users and developers brainstorm together | generating ideas, discussing them, reaching **consensus** (agreement) |
| **Focus group** | a moderated discussion with selected end users, who follow the project through all its phases | continuous feedback |
| **Observation** | watching users do their daily work | **understanding real workflows**: what people actually **do**, not what they **say** they do |
| **Document analysis** | reading manuals, contracts, regulations | legal and domain requirements |
| **Reverse engineering** | taking an existing system (or its code) apart to see how it works | when no documentation exists |

---

## 3. Two types of requirements
- **Functional requirement**: a **function** of the system, i.e. something it does. "The user can register a personalised account on the website."
- **Non-functional requirement (NFR)**: a **constraint** on the solution, about its quality and performance. "The website handles 100 users in parallel."

**Sommerville's types of NFR, decoded:**
- **Product requirements** (about the product's behaviour):
  - **efficiency**: **performance** (speed) and **space** (memory use);
  - **usability**;
  - **dependability** (reliability, availability, safety);
  - **security**.
- **Organisational requirements** (from the customer's or the developer's organisation):
  - **environmental**: the environment the system will run in;
  - **operational**: how it will be used and run;
  - **development**: the programming language, tools and process standards to use.
- **External requirements** (from outside both organisations):
  - **regulatory**: what a regulator (such as a banking authority) demands;
  - **ethical**: what makes the system acceptable to users and the public;
  - **legislative**: what the law demands (accounting rules, safety and security laws).

**The NFR examples, decoded.** Note that each one is **measurable**: you could test it.

| Type | Example | In plain words |
|---|---|---|
| Performance | response time < 0.2 s for 95 % of user requests | 19 of every 20 clicks get an answer within a fifth of a second |
| Scalability | handle a 200 % load increase within 1 year without changes to software and architecture | **load** = how much work arrives (users, requests). Triple it without rebuilding anything |
| Security | all data transmissions encrypted; 2FA | **encrypted** = scrambled so outsiders can't read it. **2FA** (two-factor authentication) = a password **plus** a second proof, such as a code on your phone |
| Usability | registration in < 3 minutes without a help request | a new user signs up within 3 minutes, without asking for help |
| Maintainability | a bug fix can be deployed in < 1 hour | a **bug** is a fault in the software; **deploy** = put live (SE 01) |
| Portability | runs on Windows 10+, macOS and Linux | three operating systems |
| Availability | 24/7, with at most 3 hours of downtime per year | **downtime** = time out of service |
| Interoperability | import / export in XML or JSON | two standard text formats for exchanging data between programs |
| Compliance | GDPR: delete a user's data completely within 30 days of a request | **compliance** = obeying laws and rules |

For **smart glasses**, think of:
- battery use;
- **latency** (delay) of the AR overlay;
- readability in sunlight (the ambient light sensor);
- privacy of **bystanders** (the people the camera sees);
- working **offline** (without internet);
- **hands-free** operation.

---

## 4. Specifying requirements

### 4.1 Two approaches
1. **Atomic requirements** (e.g. Volere Snowcards). Each requirement stands **on its own** ("atomic" = can't be split further) and is:
   - **measurable** and **testable**: you can check whether it's met;
   - **traceable**: you can follow it from where it came from, through the design, to the tests that check it.
   - The specification is then many atomic requirements, grouped (by business use cases, product scope, or features).
2. **Flow / process-oriented requirements** (e.g. use cases): a list of the **steps** of the interaction between actors and the system.
   - The specification is a collection of use cases.
   - This **fits agile** processes better (short iterations, SE 05).

### 4.2 The Volere Snowcard, decoded (one card per requirement)

| Field | In plain words |
|---|---|
| Requirement # | its unique ID |
| Requirement type | which kind it is, from Volere's list (functional, look-and-feel, usability, performance, …) |
| Event / BUC / PUC # | which events or use cases need it. A **BUC** (business use case) is a piece of work the business does in response to an event; a **PUC** (product use case) is the part of that work the product does |
| **Description** | one sentence: what is intended |
| **Rationale** | **why** it's needed |
| Originator | who asked for it |
| **Fit criterion** | a **measurement** that lets you test whether the finished product meets it ("95 % of requests within 0.2 s") |
| **Customer satisfaction** | 1 (uninterested) … 5 (extremely pleased) if it **is** implemented |
| **Customer dissatisfaction** | 1 (hardly matters) … 5 (extremely displeased) if it is **not** |
| Priority | the order of implementation |
| **Dependencies** | the other requirements it affects |
| **Conflicts** | the requirements that **can't** be implemented if this one is |
| Supporting materials | pointers to documents that illustrate it |
| History | when it was created, changed or deleted |

The two satisfaction scores separate a **nice extra** (high satisfaction, low dissatisfaction) from a **must-have** (high dissatisfaction if it's missing).

### 4.3 Use cases (written)
A **use case** is a description, in text or as a UML picture, of **how a user interacts with the system to reach a goal**.

**The 9 fields of the course template** (an Excel file, Exercise 3):

| Field | What goes in |
|---|---|
| Name | what it's about, as **verb + object**: "Navigate to destination" |
| ID | e.g. UC-03 |
| Description | briefly: when it starts, when it ends, and what happens in between |
| Trigger | the event that starts it: something from outside (the user speaks) or a time (every morning at 7) |
| Actors | the users, roles and external systems involved |
| Preconditions | what must already be true before it can start |
| Postconditions | the state afterwards (data stored, output produced) |
| **Basic flow** | the normal sequence: who does what, and when. Alternate user actions and system reactions. **No internal details of how the system works** (that's design) |
| **Alternative / exception flows** | the other paths, and how the system reacts to events like a lost connection or invalid input |

**The smart-glasses navigation example, decoded:**
- **Actors:** the **pedestrian** is the **primary** actor (they start it); the **map service** (an online service that computes routes) is a **secondary** actor (it helps).
- **Trigger:** the user says "navigate to …".
- **Preconditions:** the glasses are **paired** (connected to the phone), and **GPS** (satellite positioning) is available.
- **Postcondition:** the user has arrived or cancelled, and the route is saved in the history.
- **Basic flow:**
  1. the user speaks the destination;
  2. the system confirms it by voice;
  3. the system requests a route from the map service;
  4. the next turn arrow appears in the field of view;
  5. the arrow is updated at each turn;
  6. arrival is announced.
- **Alternative flows**, numbered after the basic step they branch from:
  - **2a** ambiguous destination (several places match) → up to 3 options are shown, and the user picks one **by gaze** (by looking at it; eye tracking);
  - **3a** no connection → the system uses the **cached offline map** (a map stored on the device in advance);
  - **5a** the user leaves the route → the system recalculates (back to step 3).
- The original says the structure is the lecture's and the content is its own: copy the structure, and invent your own content.

### 4.4 UML use case diagrams
**The 4 steps to draw one:**
1. **System:** draw the **system boundary**, a rectangle with the system's name. Everything inside belongs to the system.
2. **Actors:** stick figures, **always outside** the boundary. **Primary** actors (who start things) go on the left; **secondary** actors (who support or react) go on the right.
3. **Use cases:** ovals **inside** the boundary, each named with an action (a verb phrase).
4. **Relationships:** solid lines (**associations**) between actors and their use cases. Start with the primary actor.

⚠️ **Lines show who is involved, never an order of steps.** The order belongs in the written use case, or in an activity diagram (SE 04).

**The three relationships between use cases, decoded:**

| Relationship | Meaning | How it's drawn |
|---|---|---|
| **«include»** | the base use case **always** needs the included one to do its job (common steps, reused) | a dashed arrow **from the base to the included** use case |
| **«extend»** | the extending use case **sometimes** adds behaviour to the base, under a condition | a dashed arrow **from the extension to the base**. The condition sits at an **extension point** (a named spot) in the base |
| **Generalisation** | a special use case (or actor) **is a kind of** a general one: it can do everything the general one does, plus more | a solid line with a **hollow triangle** pointing **to the general** one |

**The example, decoded** (an **ATM**, i.e. a cash machine):
- "Withdraw cash" **«include»** "Authenticate": **every** withdrawal needs the card and PIN checked. The arrow goes Withdraw → Authenticate.
- "Print receipt" **«extend»** "Withdraw cash", at the extension point *receipt requested*: only if the customer wants a receipt. The arrow goes Print receipt → Withdraw cash.
- Actor generalisation: "Premium user" → "User". A premium user can do everything a user can, plus more.
- **Memory aid:** the arrow starts at the use case that "knows about" the other one. The base knows it always includes "Authenticate"; the optional extra knows which base it extends.

The same example as a sketch. It's drawn with a flowchart tool, so the shapes only approximate real UML:
```mermaid
flowchart LR
    C["🧍 Customer (primary actor)"]
    B["🏦 Bank system (secondary actor)"]
    subgraph ATM["ATM: the system boundary"]
        W(["Withdraw cash"])
        A(["Authenticate"])
        R(["Print receipt"])
    end
    C --- W
    W --- B
    W -.->|«include»| A
    R -.->|«extend»| W
```

### 4.5 User stories and story mapping
- A **user story** is higher-level than a use case, and comes from Scrum and XP ([[#0.3 The standards and names in this lecture|§0.3]]). It focuses on the **value for the user**, in one fixed sentence: **"As a [user], I want to [goal / action] so that [benefit / reason]."**
  - Example: "As a bank customer, I want to transfer money between my accounts in the app so that I can manage my finances more easily."
- **User story mapping**, step by step:
  1. lay out the user's journey as **columns**, one per step of the process, from starting the task to completing it;
  2. put the concrete actions (stories) as **cards under** each step;
  3. **sort each column by priority**, most important at the top;
  4. draw a **horizontal line** across, under the top cards. Everything above it is the **MVP** (**minimum viable product**: the smallest version that's still useful enough to release), or the first release.
- Exercise 2 does this in **Trello** (an online board app): one list per step, one card per action, and a colour or custom field to mark "first prototype".

### 4.6 Specification documents
- **Lastenheft** (German, roughly "the customer's requirements booklet"):
  - **all** the requirements, i.e. the **what**, written by the **customer**;
  - it's part of a **Request for Proposal (RFP)**: an invitation to suppliers to propose how they'd solve the problem.
- **Pflichtenheft** (roughly "the supplier's duty booklet"):
  - **how** the product will be built, written by the **supplier**;
  - it's the basis of the development contract, and part of a **Request for Quotation (RFQ)**: an invitation to name a price.
- International projects merge both into one **Software Requirements Specification** (the **IEEE SRS**). Its chapters, decoded:
  1. **Introduction**: the purpose, the intended readers, the **scope** (what's in and what's out), and definitions of terms;
  2. **Overall description**: how the product fits into its surroundings (the **product perspective**), the kinds of users (**user classes**), and the assumptions and **dependencies** (what it relies on);
  3. **System features**: for each feature, a description and priority, its **stimulus / response sequences** (user action → system reaction), and its functional requirements;
  4. **External interfaces**: the user interface, hardware, other software, communication;
  5. **Non-functional requirements**: performance, safety, security, other quality attributes, portability.
- Customers always want more than the budget allows. That's settled by **negotiation**, and the documented requirements become the basis of the contract.

---

## 5. Errors in requirements are costly
**How to read the table:**
- each **row** is the phase where a mistake was **made**;
- each **column** is the phase where it was **found**;
- each number is the cost of fixing it, compared with fixing it at once (= 1).

**What it says:**
- A requirements mistake found during requirements work costs 1. Found during architecture work, it costs 3; during **construction** (coding), 5–10; in **system test**, 10; after release, **10–100**.
- Architecture and construction mistakes grow in the same way.
- **Why so steep?** Everything built on the wrong requirement has to be redone: the design, the code, the tests, the documentation, even data already entered by users. The cost multiplies with every phase: **exponential** growth.

---

## 6. Requirement tools, decoded
- **Atlassian Confluence** (a shared wiki for documents) + **Jira** (tracking tasks and requirements as "issues");
- **Azure DevOps** (Microsoft's project platform);
- **Balsamiq Wireframes** (for sketching screen mock-ups);
- **Jama Connect** (dedicated requirements management, with traceability);
- **monday.com** and **Trello** (boards of cards, with colours, labels and custom fields);
- **Redmine** (free project-management software).

---

## 7. When is a requirement well-defined?
**The quality criteria (Dick, Hull, Jackson), decoded:**

| Criterion | Plain meaning | It fails if… |
|---|---|---|
| **Cohesive** | it's about one thing only | it says "log in **and** edit the profile **and** export data" |
| **Complete** | it's fully stated, in one place | conditions or cases are missing |
| **Consistent** | it contradicts no other requirement or official document | two requirements can't both be true |
| **Correct** | it meets (part of) a real business need stated by the stakeholders | nobody actually needs it |
| **Current** | it's still valid | it's outdated |
| **Externally observable** | it describes what a user can **see or experience** | it prescribes internal design, like "use a MySQL database" (a particular database product). Such internal decisions count as **constraints** instead |
| **Unambiguous** | short, no jargon, objective, with **one** interpretation only | it uses vague words ("fast", "user-friendly"), negatives ("never") or compound statements |
| **Verifiable** | it can be checked by **inspection** (looking), **analysis**, **demonstration** (showing it) or **test** | nobody could decide whether it's met |
| **Feasible** | it can be built within the project's limits | it's impossible or unaffordable |

**The bad requirements and their fixes, decoded:**
- "The product shall be attractive to new users" → vague and untestable.
  - Fixed: a first-time user can set up an account within 2 minutes, without hesitating more than 5 s over any item they should know.
- "The system should respond quickly" → "quickly" means different things to different people.
  - Fixed: 95 % of requests are answered within 0.2 s.
- "Dark mode interface" next to "white background for all screens" → **inconsistent**: they contradict each other.
  - Fixed: the user can switch between light and dark themes; light is the default.
- "The system should never crash" → negative, untestable (you can't test "never"), and not feasible.
  - Fixed: available at least 99.9 % of each month; after a crash, the app restarts within 5 s without losing data.
- "The system must process transactions" → incomplete and too coarse.
  - Fixed: split it into specific requirements ("the user can transfer an amount between their own accounts"), each with its limits, confirmation and error cases.

---

## 8. Changes and completeness
- **Requirements change.** The triggers include:
  - feedback from programming, testing and live use;
  - evolving stakeholder needs;
  - market or legal changes;
  - usability problems or security concerns.
  - So the specification is a **living document**: keep **versions**, and track every change.
- **How do you know the requirements are complete?**
  - **peer review and inspection**: colleagues go through them systematically;
  - **checklists**, both for NFRs (SE 01's ISO 25010 list) and for common problem areas (interfaces, error handling, **user privileges** = who is allowed to do what);
  - use case diagrams and story maps, where **gaps** become visible;
  - the **CRUD check**: if something can be **C**reated (e.g. a user profile), it usually must also be **R**ead (shown), **U**pdated (edited) and **D**eleted. A missing letter suggests a missing requirement;
  - a **requirements traceability matrix (RTM)**: a table with one row per requirement and one column per design element or test case, with a mark wherever they connect. An empty row means a requirement that nothing covers.

---

## ✍️ The practice questions (Exercises 2 and 3), decoded
- **Ex 2.1** → the statement saying customers struggle to express their needs and the problem may not be fully understood, which leads to misunderstood or wrong requirements ([[#1. Requirements and requirements engineering|§1]]).
- **Ex 2.2** → five bad requirements, each failing a [[#7. When is a requirement well-defined?|§7]] criterion:
  - "fast": not measurable;
  - "user-friendly": subjective (it depends on who judges);
  - "relevant information": ambiguous (which information, and when?);
  - "must not drain the battery": negative and untestable;
  - "log in and edit and export": compound, so not cohesive.
  - Fix each one with a **fit criterion** ([[#4.2 The Volere Snowcard, decoded (one card per requirement)|§4.2]]).
- **Ex 2.3** → **99 % uptime** (the share of time the system is running) is the NFR: it's a quality. Payments, registration and reports are functions.
- **Ex 2.4** → explain one method: a Snowcard ([[#4.2 The Volere Snowcard, decoded (one card per requirement)|§4.2]]), a written use case ([[#4.3 Use cases (written)|§4.3]]) or a user story ([[#4.5 User stories and story mapping|§4.5]]).
- **Ex 2.5** → everything built on a wrong requirement must be redone; after release, that costs 10–100 times more ([[#5. Errors in requirements are costly|§5]]).
- **Ex 3.1** → **observation** shows real workflows ([[#2. Elicitation how to gather requirements|§2]]).
- **Ex 3.2 / 3.3** → ([[#4.4 UML use case diagrams|§4.4]])
  - «include» = always used; the arrow goes base → included ("Pay order" includes "Authenticate");
  - «extend» = an optional, conditional extra; the arrow goes extension → base ("Apply voucher" extends "Pay order");
  - use «extend» for optional, exceptional or conditional additions.
- **Ex 3.4** → **false**. Use case diagrams show **functional** requirements (what actors can do). NFRs go into the specification, or into notes on the diagram.
- **Ex 3.5** → the boundary separates the **actors** (the system's surroundings) from the system.
- **Own check** → three mistakes:
  1. the actor is drawn **inside** the box (it must be outside);
  2. the use cases are chained by arrows, "Login → Search → Pay" (diagrams show no sequence);
  3. «include» points from "Authenticate" to "Pay" (it must point from the base "Pay" to the included "Authenticate").

## ✅ The "Can I…?" list, decoded

| Item | Section |
|---|---|
| define RE; why a domain dictionary helps | [[#1. Requirements and requirements engineering\|§1]] |
| choose an elicitation method | [[#2. Elicitation how to gather requirements\|§2]] |
| functional vs. non-functional; measurable NFRs | [[#3. Two types of requirements\|§3]] |
| fill in a Snowcard (fit criterion, satisfaction / dissatisfaction) | [[#4.2 The Volere Snowcard, decoded (one card per requirement)\|§4.2]] |
| write a full use case with basic and alternative flows | [[#4.3 Use cases (written)\|§4.3]] |
| draw a use case diagram correctly | [[#4.4 UML use case diagrams\|§4.4]] |
| user stories, a story map, the MVP line | [[#4.5 User stories and story mapping\|§4.5]] |
| Lastenheft / Pflichtenheft / SRS | [[#4.6 Specification documents\|§4.6]] |
| the 9 quality criteria; completeness (CRUD, RTM) | [[#7. When is a requirement well-defined?\|§7–8]] |

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| «include» / «extend» | always uses / optionally adds to (dashed arrows, [[#4.4 UML use case diagrams\|§4.4]]) |
| 2FA | a password plus a second proof |
| Acceptance | the customer formally accepting the delivered system |
| Acquirer / supplier | the buyer / the builder |
| Actor (primary / secondary) | someone or something outside the system that interacts with it (starts things / helps) |
| Alternative / exception flow | the other paths of a use case |
| Association | a solid line: this actor takes part in this use case |
| Atomic requirement | a single, self-contained, testable requirement |
| Basic flow | the normal sequence of a use case |
| BUC / PUC | business use case / product use case |
| Bug | a fault in the software |
| Compliance | obeying laws and rules |
| Consensus | agreement in a group |
| CRUD | Create, Read, Update, Delete |
| Domain dictionary | a glossary that fixes the meaning of the domain's words |
| Downtime | time out of service |
| Elicitation | drawing requirements out of people |
| Encrypted | scrambled so outsiders can't read it |
| Extension point | the named spot where an «extend» can join |
| Fit criterion | the measurement that tests a requirement |
| Generalisation | "is a special kind of" (hollow triangle) |
| Guillemets « » | the marks around UML keywords |
| Iteration | one round of a repeated cycle |
| Lastenheft / Pflichtenheft | the customer's "what" document / the supplier's "how" document |
| Latency | delay |
| MVP | minimum viable product: the smallest releasable version |
| Observation | watching people work |
| Precondition / postcondition | must be true before / is true after |
| Rationale | the reason behind a requirement |
| Requirement | something the system must do, or a condition it must meet |
| RFP / RFQ | request for proposal / request for quotation (a price) |
| RTM | requirements traceability matrix |
| Snowcard (Volere) | one card per requirement |
| SRS | Software Requirements Specification (IEEE) |
| Survey (closed / open questions) | written questions to many people (given answers / free text) |
| System boundary | the rectangle separating the system from its actors |
| Traceable | can be followed from its origin to the design to the tests |
| Trigger | the event that starts a use case |
| Use case | a description of how a user reaches a goal with the system |
| User story | "As a …, I want … so that …" |
| User story map | columns of steps, cards sorted by priority, an MVP line |
| Validation / verification | the right thing? / built right? |
| XML, JSON | standard text formats for exchanging data |

---
➡️ Now open [[SE 02 Requirements Engineering]] and read it from the top. Next companion: [[SE 03 UML Class Diagrams and Object-Oriented Analysis - Clueless]]
