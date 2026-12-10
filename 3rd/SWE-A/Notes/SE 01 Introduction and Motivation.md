---
title: 'Introduction and Motivation: Course Organisation, Why Software Engineering, Analysis vs. Design, Software Quality'
aliases:
  - SE 01
course: SWE-A (Software Engineering – Analysis)
code: SE 01
type: note
lecture: 1
source: WS2627/SWA-E/SWEA_2026_1.pdf
sheet: Exercise 1
status:
up: "[[00 SWE-A Plan]]"
prev:
next: "[[SE 02 Requirements Engineering]]"
clueless: "[[SE 01 Introduction and Motivation - Clueless]]"
tags:
  - se
  - note
---

# SE 01 — Introduction and Motivation

> [!nav] ↑ [[00 SWE-A Plan|Plan]] · → [[SE 02 Requirements Engineering|SE 02]] · 🐣 [[SE 01 Introduction and Motivation - Clueless|Clueless version]]

> [!abstract] The big picture
> **Software engineering** is the systematic way to build large software with many people, so that it does what the customer needs, on time, within budget and with good quality. Programming alone is not enough: large projects fail mostly because of **unclear requirements, poor communication and missing structure**, not because of bad code.
> This course (SWE-**A**nalysis) covers the **analysis** side: understanding **what** the system must do (requirements) and modelling it in **UML**, plus the **process** (process models, agile, Scrum) a team uses to get there.
> Everything is practised in one team project: an **innovative smart glasses app**, analysed and modelled but **not implemented**.

> [!info] What this course needs from you (no written exam)
> - **Credit points: no exam, Pass / Fail.** You need regular, active participation in the exercise groups (prepared tasks), a **project presentation** in class, and the **final project report** (submission period 9 weeks, processing time 60 h). Registration in HIS was required.
> - So this note is background for the **introduction** of your report and for the prepared exercise questions. The details of the report are in [[SE Report Skeleton]].
> - Know the analysis/design difference and the quality characteristics: you will use them to justify requirements and non-functional requirements.

---

## 1. The project scenario

> [!definition] What the project asks for
> - Ideate an **innovative smart glasses app** that uses the device's **sensors and AR features**: high-resolution cameras, eye tracking, hand gestures, lidar (distance measurement), gyroscope / accelerometer, ambient light, microphone, plus internet connectivity.
> - Sectors suggested: health, navigation, education, news, travel, business, shopping, social network, productivity. **No gaming, no gambling, no adult content; ethical apps only; no copy of an existing smartphone app**; it must interact with the physical world through the glasses.
> - Steps: collect and analyse requirements → design in UML → UI prototype → simulate Scrum (meetings in class) → final report.
> - **Analysis only, no implementation.**

^def-what-the-project-asks-for

> [!warning] The unethical example from the lecture
> Smart glasses with a camera + **face recognition similarity search** (PimEyes) + **profiling via an LLM**: the wearer looks at a stranger and gets their name, address and personal details within seconds, without the person knowing or agreeing. This violates **privacy and informed consent** (and GDPR: biometric data of third parties), enables stalking and doxxing, and the people affected have no way to opt out. Use this as the test for your own idea: **who is affected who did not agree?**

---

## 2. Why software engineering?

> [!definition] Software engineering (IEEE 610.12, 1990)
> Software engineering is a discipline that applies a **systematic approach** (a **software process**) to the development of software. It is the application of **theories, methods and tools** to design and build software that **meets the specification** efficiently, cost-effectively and with **quality**. It includes not only the technical process but also **project management** and the development of tools, methods and theories that support software production.

^def-software-engineering-ieee-610-12-1990

**Software engineering vs. programming:** programming is writing code for a problem you understand; software engineering is organising many people over a long time so that the *right* system is built and can be maintained: requirements, models, process, quality, communication.

**Why it is needed (motivation slides)**
- **Programming is teamwork**: popular Java projects on GitHub have hundreds to thousands of contributors and millions of lines of code (elasticsearch: 2 210 contributors, 5.5 M LOC).
- **Software is a product** paid for by customers: it must meet **their** needs (user-centric design, usability), reduce development risk and adapt to changing needs.
- **Large projects often fail**: in US government data (2013) only a small part of delivered software was used without (major) changes; many systems were delivered but unusable, or paid for and never delivered. Systems over 10 000 function points (≈ 500 000 LOC) are among the riskiest business undertakings; the failure / cancellation rate of large systems is **over 20 %** (Capers Jones 2007). Cases discussed: Commercial Bank of Ethiopia glitch (2024), Boeing 737 MAX (MCAS software), VW's Cariad.
- Software is **everywhere** and often **safety-critical** (air traffic control, medical implants, automated driving, power plants).

**Frequent problems and mistakes (know the names)**

| Situation | Name |
|---|---|
| "Let's also add a chat feature." | **Scope creep** |
| "Switch the framework, we saw a great demo." | **Management interference** |
| "Each module works, together they crash." | **Integration failure** |
| Twice the requirements, same deadline | **Outdated estimates** |
| "Testing starts tomorrow, let's rewrite the core." | **Late redesign** |
| "Nobody remembers why the database was chosen." | **Undocumented decisions** |
| "My code doesn't need reviews." | **Diva behaviour** |

---

## 3. Phases, analysis and design

> [!definition] The 7 phases of software engineering
> 1. **Planning**: project plan, timeline, resources, budget.
> 2. **Analysis**: gather and analyse requirements from stakeholders. ← this course
> 3. **Design**: architecture and technical design.
> 4. **Developing**: coding.
> 5. **Testing**.
> 6. **Deployment** to production.
> 7. **Maintenance**: keep it working correctly, efficiently and securely.

^def-the-7-phases-of-software-engineering

> [!definition] Analysis vs. design
> **Real world** → (abstraction) → **analysis level** → (implementation concepts) → **design level** → (coding) → **program**.
> - **Analysis model**: *what* the system must do, in the language of the **problem domain** (the hospital has doctors, patients, wards). No technical decisions.
> - **Design model**: *how* the system will do it: classes, interfaces, data structures, frameworks, architecture (Hospital.java, repositories, controllers).
> - Analysis and design are both on the **logical level** (models); the program is the **physical level**.
> **Why not start with design?** Because you would fix technical solutions before you know the problem: wrong or missing requirements found late are very expensive (see [[SE 02 Requirements Engineering]]), and the customer cannot check a technical model.

^def-analysis-vs-design

During analysis we: understand the problem domain, gather requirements (lecture 2), define **what** the system should do (lecture 3) and **how users interact** with it (lecture 4). In UML: **use case diagram** = functional requirements, **class diagram** = conceptual model, **activity diagram** = which activities occur.

---

## 4. Types of software and perspectives

- **Custom software** (built for one customer to fulfil a contract) vs. **standard software** (built for a market from studies and feedback). Your smart glasses app is **standard software** for a new market.
- Classes: system, real-time, business, games, engineering / scientific, embedded, web-based, AI software.
- **Developer perspective**: software = programs + documents + data; moral obligation to build safe, reliable software that does no harm.
- **User perspective**: "Users don't want software! They want to get a task done!" The views differ, so **a lot of communication is needed**.

---

## 5. Good software and software quality

**Good software design** maximises benefit, minimises cost, reduces implementation time, increases quality and reduces maintenance time.

> [!definition] ISO/IEC 25010 product quality (8 characteristics)
> | Characteristic | Sub-characteristics |
> |---|---|
> | **Functional suitability** | completeness, correctness, appropriateness |
> | **Performance efficiency** | time behaviour, resource utilisation, capacity |
> | **Compatibility** | co-existence, interoperability |
> | **Usability** | appropriateness recognisability, learnability, operability, user error protection, UI aesthetics, accessibility |
> | **Reliability** | maturity, availability, fault tolerance, recoverability |
> | **Security** | confidentiality, integrity, non-repudiation, accountability, authenticity |
> | **Maintainability** | modularity, reusability, analysability, modifiability, testability |
> | **Portability** | adaptability, installability, replaceability |
>
> Use this list as a **checklist for non-functional requirements** in your report (one NFR per relevant characteristic).

^def-iso-iec-25010-product-quality-8-characte

**Software properties and what they mean for the process**

| Property | Consequence |
|---|---|
| **Intangible** | use models, documentation and prototypes to make it visible |
| **Highly complex** | abstraction, modular design, clear interfaces, systematic testing |
| **Changeable** | design for likely change, version control, continuous integration, plan maintenance |
| **Cheap to reproduce** | costs are in development and maintenance → reuse, automated distribution |
| **Environment-dependent** | manage dependencies, integration tests on different devices and OS versions |

---

## ✍️ Practice: Exercise 1 (answers hidden)

> [!question]- 1. What is the primary goal of the analysis phase? (determine the language / design the UI / define architecture and deployment diagrams / test algorithms)
> **None of the four is the analysis goal**: all are design, implementation or testing activities. The goal of analysis is to **understand the problem domain and specify what the system must do** (requirements, analysis model). If one option must be ticked, the intended one is probably "design the user interface", because analysis defines **how users interact** with the system; say why the others are design / testing. *(My reading: no official solution.)*

> [!question]- 2. Why is an analysis phase necessary? A project without it, and the consequences?
> Without analysis the team builds what it *thinks* the customer wants. Requirements are misunderstood or missing, errors are found late (10–100× more expensive after release), scope creeps, and the product may be delivered but unusable. Example: a quick hackathon prototype can skip analysis, but a hospital or banking system without it risks failure, safety problems and huge rework.

> [!question]- 3. Analysis model vs. design model; why not start with the design model?
> Analysis = *what*, in domain terms, independent of technology; design = *how*, with technical decisions. Starting with design fixes solutions before the problem is understood, the customer cannot validate it, and changes later are expensive.

> [!question]- 4. Which noun is the key output of analysis that captures all functional and non-functional requirements?
> **Specification** (requirements specification).

> [!question]- 5. A big failed software project: reasons, consequences, how it could have been avoided.
> Example you can research: the UK **Post Office Horizon** scandal, the UK **NHS National Programme for IT** (≈ £10 bn, abandoned 2011), Germany's **Toll Collect** or VW **Cariad**. Structure your answer: what was planned → what went wrong (unclear requirements, scope creep, big-bang delivery, no user involvement, management pressure) → consequences (cost, delays, harm) → what would have helped (incremental delivery, early user validation, realistic estimates, independent reviews).

> [!question]- 6. Why is the smart glasses example from the lecture unethical?
> It identifies strangers via face recognition and builds a profile of them with an LLM **without their knowledge or consent**: privacy violation, biometric data processing against GDPR, risk of stalking and harassment, no opt-out for the people affected.

## ✅ Can I…?
- [ ] explain how SWE-A is graded (no exam, pass / fail, participation + presentation + report)
- [ ] state the IEEE definition of software engineering and the difference from programming
- [ ] name the 7 phases and place analysis in them
- [ ] explain analysis vs. design with the real world → analysis → design → program chain
- [ ] name the typical project mistakes (scope creep, …)
- [ ] list the 8 ISO 25010 quality characteristics and use them to find non-functional requirements
- [ ] test an app idea for ethical problems

## 🔗 Sources
Slides: [SWEA_2026_1.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/SWEA_2026_1.pdf) · Exercise 1 · Project description [Project description.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/Templates/Project%20description.pdf) · Next: [[SE 02 Requirements Engineering]] · Report: [[SE Report Skeleton]] · Plan: [[00 SWE-A Plan]]
