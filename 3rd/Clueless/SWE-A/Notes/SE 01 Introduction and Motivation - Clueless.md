---
title: Introduction and Motivation (explained from zero)
aliases:
  - SE 01 Clueless
course: SWE-A (Software Engineering – Analysis)
code: SE 01
type: clueless
companion-to: "[[SE 01 Introduction and Motivation]]"
assumes: nothing (first note of the course)
up: "[[00 SWE-A Plan]]"
prev:
next: "[[SE 02 Requirements Engineering - Clueless]]"
tags:
  - se
  - clueless
---

# SE 01 — Introduction and Motivation, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[SE 01 Introduction and Motivation]] · **Assumes:** nothing at all. This is where the SWE-A course starts.
> 1. Read **[[#0. Before you start|§0]]** first. It covers what software, code and "models" are, the smart-glasses vocabulary, and how to read the original's boxes.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Next: [[SE 02 Requirements Engineering - Clueless]]

---

## 0. Before you start

### 0.1 Software, code, programming
- **Software** = the instructions that tell a computer (or a phone, or a pair of smart glasses) what to do. An **app** (application) is a piece of software for one purpose, like a map app or a banking app.
- Those instructions are written as **code**: text in a **programming language** (Java, Python, …) that the computer can run.
  - Writing code is **programming**.
  - One line of it is a **line of code (LOC)**.
- A program is built from **modules**: parts that each do one job, and that must fit together.
- The people around software:
  - a **user** is the person using it;
  - a **customer** is whoever pays for it;
  - **stakeholders** are everyone affected by it (users, customers, staff, regulators).

### 0.2 Models
- A **model** is a simplified picture of something. It leaves out the details that don't matter for the question at hand: a city map is a model of a city.
- Software engineers draw models (diagrams) before writing code, so that people can discuss and check the plan.
- **UML** (Unified Modeling Language) is the standard set of diagram types for this. SE 03 and SE 04 teach it.

### 0.3 The smart-glasses vocabulary (the course project)

| Term | Meaning |
|---|---|
| Smart glasses | glasses with a tiny computer, sensors and a see-through display |
| **AR** (augmented reality) | digital images laid over the real world you see (an arrow floating on the street) |
| Sensor | a component that measures something about the world |
| High-resolution camera | films what the wearer sees, in fine detail |
| Eye tracking | detects where the wearer is looking |
| Hand gestures | recognises hand movements as commands (a pinch = "select") |
| Lidar | measures distances by bouncing laser light off objects |
| Gyroscope / accelerometer | detect how the head turns and moves |
| Ambient light sensor | measures how bright the surroundings are |
| Internet connectivity | the glasses can send and receive data online |

### 0.4 How to read the original's boxes and front matter

| You see | Meaning |
|---|---|
| `lecture: 1` | the lecture number |
| `source:` | the lecture slides (a PDF) the note was written from |
| `sheet: Exercise 1` | the exercise sheet whose questions appear at the end |
| `tags:` | labels for searching the notes |
| `[!abstract]` | the big picture |
| `[!info]` | practical information (here: how you're graded) |
| `[!definition]` | a definition to learn |
| `[!warning]` | a trap or a cautionary example |
| `[!question]-` | a practice question; the answer is folded away (click to open) |
| `[[…]]` | a link to another note, e.g. [[SE Report Skeleton]], the outline of the project report |

---

## The two opening boxes, decoded
- **Big picture:**
  - **Software engineering** = building large software **systematically**, with many people, so that it does what the customer needs, on time, within budget and with good quality.
  - Writing code isn't enough. Big projects mostly fail because of **unclear requirements** (nobody pinned down what was needed), **poor communication** and **missing structure**, not because of bad code.
  - **SWE-A** = Software Engineering – **Analysis**. It covers:
    - working out **what** a system must do (its **requirements**);
    - drawing that in **UML**;
    - the **process** a team follows: process models, agile methods and **Scrum** (SE 05–06).
  - Everything is practised in one team project: an **innovative smart-glasses app**, analysed and modelled, but **not programmed**.
- **What the course needs from you:**
  - There's **no written exam**. The course is graded **Pass / Fail**, and passing earns its **credit points** (the study points a course is worth).
  - To pass, you need all three:
    1. regular, active participation in the exercise groups, with the tasks prepared;
    2. a **project presentation** in class;
    3. the **final project report**. You get a 9-week submission window, and the report is sized at 60 hours of work.
  - You also had to register in **HIS** (the university's online exam-registration system).
  - So this lecture mainly feeds the **introduction** of your report and the exercise questions. The analysis/design difference and the quality characteristics ([[#3. Phases, analysis and design|§3]], [[#5. Good software and software quality|§5]]) are what you'll use to justify your requirements.

---

## 1. The project scenario
- **The task:** invent a new smart-glasses app that uses the glasses' **sensors and AR** ([[#0.3 The smart-glasses vocabulary (the course project)|§0.3]]) and interacts with the **physical world** through them.
- **Suggested areas:** health, navigation, education, news, travel, business, shopping, social networks, productivity.
- **Not allowed:** games, gambling, adult content, unethical apps, or a copy of an existing smartphone app.
- **The steps:**
  1. collect and analyse requirements;
  2. design the app in UML;
  3. build a **UI prototype**: a mock-up of the screens the user would see (UI = user interface), not working software;
  4. simulate **Scrum** meetings in class;
  5. write the final report.
- **Analysis only**: nothing gets programmed.

**The unethical example from the lecture, decoded:**
- **The idea:**
  1. the glasses film a stranger;
  2. **face recognition** (software that identifies people from their face) searches the internet for matching photos. The website **PimEyes** does exactly this;
  3. an **LLM** (large language model: an AI text system like ChatGPT) assembles everything found into a **profile**.
  - Within seconds, the wearer knows the stranger's name, address and personal details, and the stranger has no idea.
- **What's wrong with it:**
  - **privacy** and **informed consent**: the person never agreed, and wasn't even told;
  - the **GDPR** (the EU's data-protection law) strictly limits processing **biometric data** (body measurements such as face geometry) of **third parties** (people other than the user);
  - it enables **stalking** (following and harassing someone) and **doxxing** (publishing someone's private details, like their home address);
  - those affected **can't opt out** (choose not to take part).
- **The test for your own idea:** *who is affected who did not agree?*

---

## 2. Why software engineering?

### The definition, decoded
The **IEEE** (Institute of Electrical and Electronics Engineers, a professional body that publishes technical standards) gave this definition in its 1990 glossary of terms (standard 610.12). In plain words, software engineering:
- applies a **systematic approach** to building software: a defined **software process**, i.e. an agreed sequence of steps;
- uses **theories, methods and tools** to build software that **meets its specification** (the written description of what it must do), efficiently, cheaply and with **quality**;
- includes not only the technical work, but also **project management** (planning people, time and money) and developing the tools and methods themselves.

**Software engineering vs. programming:**
- **Programming** = writing code for a problem you already understand.
- **Software engineering** = organising many people over a long time, so that the **right** system gets built and can be kept running. That takes requirements, models, process, quality and communication.

### Why it's needed, decoded
- **Programming is teamwork.**
  - **GitHub** is a website where programmers share code and build it together.
  - Popular projects there have hundreds to thousands of **contributors** (people who added code) and millions of lines of code. The search-engine software **elasticsearch** has 2 210 contributors and 5.5 million lines (5.5 M LOC).
- **Software is a product** that customers pay for, so it must meet **their** needs. That calls for:
  - **user-centric design** (designing around the users) and **usability** (being easy to use);
  - reducing the **risk** of the project failing;
  - adapting when needs change.
- **Large projects often fail:**
  - In US government figures from 2013, only a small part of the software delivered was used without (major) changes. Much of it was delivered but unusable, or paid for and never delivered.
  - **Function points** measure software size by counting its functions (inputs, outputs, queries, stored data) instead of its lines. Systems above 10 000 function points (≈ 500 000 lines) are among the riskiest projects any business undertakes.
  - More than **20 %** of large systems fail or are cancelled, according to **Capers Jones** (a well-known researcher of software project statistics, 2007).
  - Cases from the lecture:
    - the **Commercial Bank of Ethiopia** (2024): a system fault let customers withdraw far more money than they had;
    - the **Boeing 737 MAX**: its flight-control software **MCAS** relied on one faulty sensor and pushed the planes' noses down, contributing to two crashes in 2018–19;
    - **VW's Cariad**: Volkswagen's software company, whose delays held back new car models.
- Software is **everywhere**, and often **safety-critical** (its failures can kill people): air traffic control, medical implants such as pacemakers, self-driving cars, power plants.

### Frequent problems and mistakes, decoded

| Situation | Name | What it means |
|---|---|---|
| "Let's also add a chat feature." | **Scope creep** | the **scope** (what's included) keeps growing, without more time or money |
| "Switch the framework, we saw a great demo." | **Management interference** | managers overrule technical decisions on a whim. (A **framework** is a ready-made software skeleton you build on, so switching it means rebuilding a lot) |
| "Each module works, together they crash." | **Integration failure** | parts built separately don't work together (**integration** = joining the parts) |
| Twice the requirements, same deadline | **Outdated estimates** | the plan for time and cost isn't updated when the work grows |
| "Testing starts tomorrow, let's rewrite the core." | **Late redesign** | rebuilding the central part (the **core**) just before the end |
| "Nobody remembers why the database was chosen." | **Undocumented decisions** | no record of why choices were made (a **database** is the organised store of the system's data) |
| "My code doesn't need reviews." | **Diva behaviour** | someone refusing checks and teamwork (a **code review** = colleagues reading your code to catch mistakes) |

---

## 3. Phases, analysis and design

### The 7 phases, decoded
1. **Planning**: the project plan, timeline, people and budget.
2. **Analysis**: finding out from the stakeholders what's needed (the **requirements**). ← this course.
3. **Design**: deciding how to build it. That includes its **architecture** (the big structure: which main parts exist and how they connect) and the technical details.
4. **Developing**: writing the code.
5. **Testing**: checking that it works.
6. **Deployment**: putting it into **production**, the live system that real users use.
7. **Maintenance**: keeping it working correctly, efficiently and securely afterwards (fixing faults, adapting it).

### Analysis vs. design, decoded
**Real world** → (leave out irrelevant detail: **abstraction**) → **analysis level** → (add technical concepts) → **design level** → (write the code) → **program**.
- The **analysis model** describes **what** the system must do, in the language of the **problem domain** (the real-world area the software is about). For a hospital: doctors, patients, wards. It contains **no technical decisions**.
- The **design model** describes **how** the system will do it, with programmers' building blocks:
  - **classes** and **interfaces** (units of program structure, SE 03);
  - **data structures** (ways of organising data in memory);
  - **frameworks** and the **architecture**.
  - The slide's example names: `Hospital.java` (a code file in the Java language), **repositories** (components that store and fetch data) and **controllers** (components that handle user requests).
- Analysis and design are both on the **logical level** (models on paper). The running program is the **physical level**.
- **Why not start with design?**
  - You'd fix technical solutions before understanding the problem.
  - Wrong or missing requirements found late are very expensive to fix (SE 02).
  - The customer can't check a technical model. They can check a description of their own world.

**What happens during analysis:**
- understand the problem domain;
- gather the requirements (lecture 2);
- define **what** the system does (lecture 3);
- define **how users interact** with it (lecture 4).

Three UML diagrams carry this work:
- the **use case diagram**: who can do what with the system (the **functional requirements**);
- the **class diagram**: the important things in the domain and how they relate (the **conceptual model**);
- the **activity diagram**: the steps of a process, like a flowchart.

---

## 4. Types of software and perspectives
- **Custom vs. standard software:**
  - **Custom software** is built for **one** customer, under a contract (a hospital's own patient system).
  - **Standard software** is built for a **market** of many buyers, guided by studies and feedback (an app in an app store).
  - Your smart-glasses app is **standard software** for a new market.
- **Classes of software:**
  - **system** software: runs the computer itself (an operating system, such as Windows or Android);
  - **real-time**: must react within strict time limits (an airbag controller);
  - **business**: accounting, orders, payroll;
  - **games**;
  - **engineering / scientific**: calculations and simulations;
  - **embedded**: hidden inside devices (a washing machine, a car);
  - **web-based**: runs in a web browser;
  - **AI software**: learns from data (speech recognition, chatbots).
- **Developer perspective:** software = programs + documents + data. Developers have a **moral obligation** to build software that is safe, reliable and does no harm.
- **User perspective:** "Users don't want software! They want to get a task done!" The two views differ, so developers and users need **a lot of communication**.

---

## 5. Good software and software quality
**Good software design** maximises the benefit, minimises the cost, shortens building time, raises quality, and reduces the time spent on maintenance.

### ISO/IEC 25010, decoded
**ISO** and **IEC** are international standards bodies. **ISO/IEC 25010** is their standard list of what "quality" means for a software product: 8 characteristics, each split into sub-characteristics.

| Characteristic | Plain question | Sub-characteristics, in plain words |
|---|---|---|
| **Functional suitability** | Does it do the right things? | completeness (every needed function is there), correctness (the results are right), appropriateness (the functions really help with the user's task) |
| **Performance efficiency** | Is it fast and frugal? | time behaviour (response times), resource utilisation (memory, battery and network use), capacity (how many users, or how much data, it can handle) |
| **Compatibility** | Does it get along with other systems? | co-existence (runs next to other software without disturbing it), interoperability (exchanges data with other systems) |
| **Usability** | Is it easy to use? | appropriateness recognisability (users can tell whether it suits their needs), learnability, operability (easy to control), user error protection (prevents mistakes), UI aesthetics (pleasant to look at), accessibility (usable by people with disabilities) |
| **Reliability** | Does it keep working? | maturity (no failures in normal use), availability (up when needed), fault tolerance (keeps going despite faults), recoverability (gets data and state back after a failure) |
| **Security** | Is it protected? | confidentiality (only authorised people see the data), integrity (no unauthorised changes), non-repudiation (actions can be proven later, so nobody can deny them), accountability (actions can be traced to whoever did them), authenticity (identities can be proven) |
| **Maintainability** | Is it easy to change? | modularity (made of separate parts), reusability (parts usable elsewhere), analysability (easy to find the cause of a problem), modifiability (changeable without breaking things), testability (easy to test) |
| **Portability** | Can it move to other environments? | adaptability (works on other hardware or software), installability (easy to install and remove), replaceability (can take the place of another product) |

- **How to use it:** as a **checklist for non-functional requirements (NFRs)**.
  - A **functional** requirement says **what** the system does ("show the route").
  - A **non-functional** one says **how well** it does it ("show the route within 1 second").
  - Go down the list and write one NFR for each characteristic that matters for your app. (SE 02 covers requirements in depth.)
- 💡 A 2023 edition of the standard has 9 characteristics (it adds safety and renames two). The lecture uses the classic 8, so stick to those.

### Software's special properties, decoded

| Property | What it means | So the process needs… |
|---|---|---|
| **Intangible** | you can't touch or see software | models, documents and prototypes to make it visible |
| **Highly complex** | far too many parts for one head | **abstraction** (leave out detail), **modular design** (split it into parts), clear **interfaces** (agreed connection points between parts), systematic testing |
| **Changeable** | it can be, and will be, changed | design for likely changes; **version control** (a system recording every change so you can go back, e.g. Git); **continuous integration** (automatically combining and testing everyone's changes, many times a day); planned maintenance |
| **Cheap to reproduce** | a copy costs nothing | the costs are in building and maintaining, so **reuse** parts and **automate distribution** (e.g. through app stores) |
| **Environment-dependent** | it relies on other software, devices and operating-system versions | managed **dependencies** (the other software it relies on); integration tests on different devices and OS versions |

---

## ✍️ The practice questions (Exercise 1), decoded
1. **What is the goal of analysis?**
   - The four options, decoded:
     - choosing the programming language: a design/implementation decision;
     - designing the UI: design;
     - defining the architecture and **deployment diagrams** (UML diagrams showing which software runs on which machine): design;
     - testing algorithms: testing.
   - None of them is the real analysis goal, which is to **understand the problem domain and specify what the system must do**.
   - If you must tick one, "design the user interface" is probably the intended answer, since analysis does define **how users interact** with the system. Say why the others are design or testing. (The original marks this as its own reading; there's no official solution.)
2. **Why is analysis needed?**
   - Without it, the team builds what it **thinks** the customer wants. The results: misunderstood or missing requirements, errors found late (fixing an error after release costs 10–100 times as much as during analysis), scope creep, and maybe an unusable product.
   - A quick **hackathon** prototype (from a weekend coding competition) can skip analysis; a hospital or banking system can't.
3. **Analysis model vs. design model** → [[#3. Phases, analysis and design|§3]]. *What* in domain terms vs. *how* in technical terms. Starting with design fixes solutions too early, the customer can't check them, and later changes are expensive.
4. **The key output of analysis** → the (requirements) **specification**: the document describing all the functional and non-functional requirements.
5. **A failed project.**
   - Examples to research, in plain words:
     - the UK **Post Office Horizon** scandal: faulty accounting software showed shortfalls that didn't exist, and hundreds of branch managers were wrongly prosecuted;
     - the UK **NHS National Programme for IT**: a national health-records system costing about £10 billion, abandoned in 2011;
     - Germany's **Toll Collect** (the motorway toll system for lorries, launched far too late) and **VW Cariad** ([[#2. Why software engineering?|§2]]).
   - Structure the answer:
     1. what was planned;
     2. what went wrong: unclear requirements, scope creep, **big-bang delivery** (everything delivered at once at the end), no user involvement, management pressure;
     3. the consequences: cost, delays, harm;
     4. what would have helped: **incremental delivery** (delivering in small working pieces), early checks with users, realistic estimates, independent reviews.
6. **Why the lecture's smart-glasses idea is unethical** → [[#1. The project scenario|§1]]. It identifies strangers and profiles them without their knowledge or consent: privacy, the GDPR and biometric data, stalking and harassment, no opt-out.

## ✅ The "Can I…?" list, decoded

| Item | Section |
|---|---|
| how SWE-A is graded | the opening boxes |
| the IEEE definition; engineering vs. programming | [[#2. Why software engineering?\|§2]] |
| the 7 phases and where analysis sits | [[#3. Phases, analysis and design\|§3]] |
| real world → analysis → design → program | [[#3. Phases, analysis and design\|§3]] |
| the typical project mistakes | [[#2. Why software engineering?\|§2]] |
| the 8 ISO 25010 characteristics, used to find NFRs | [[#5. Good software and software quality\|§5]] |
| testing an app idea for ethical problems | [[#1. The project scenario\|§1]] |

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Abstraction | leaving out details that don't matter |
| Activity diagram | a UML flowchart of the steps of a process |
| Analysis | working out **what** the system must do |
| App, software, code | a program for one purpose; computer instructions; their written text |
| AR (augmented reality) | digital images over the real world |
| Architecture | the big structure of a system |
| Big-bang delivery | delivering everything at once at the end |
| Biometric data | body measurements, such as face geometry |
| Class diagram | a UML picture of the domain's things and their relations |
| Code review | colleagues reading your code to catch mistakes |
| Continuous integration | automatically combining and testing everyone's changes |
| Custom vs. standard software | built for one customer vs. for a market |
| Database | the organised store of a system's data |
| Deployment, production | putting the software live; the live system |
| Design | deciding **how** to build it |
| Doxxing | publishing someone's private details |
| Framework | a ready-made software skeleton to build on |
| Function points | software size, measured by counting functions |
| Functional / non-functional requirement | what it does / how well it does it |
| GDPR | the EU's data-protection law |
| GitHub | a website for sharing code and building it together |
| IEEE, ISO, IEC | bodies that publish technical standards |
| Incremental delivery | delivering in small working pieces |
| Informed consent | agreeing after being told what will happen |
| Integration | joining separately built parts |
| Interface | the agreed connection point between parts |
| LLM | large language model, an AI text system |
| LOC | lines of code |
| Maintenance | keeping software working after delivery |
| Model | a simplified picture that leaves out irrelevant detail |
| Module | a part of a program with one job |
| Problem domain | the real-world area the software is about |
| Safety-critical | its failures can harm or kill people |
| Scope creep | the project keeps growing without more time or money |
| Scrum | a team method that works in short cycles (SE 06) |
| Software engineering | building large software systematically, as a team |
| Specification | the document describing what the system must do |
| Stakeholder | anyone affected by the system |
| UI, UI prototype | the user interface; a mock-up of the screens |
| UML | Unified Modeling Language: standard diagram types |
| Use case diagram | a UML picture of who can do what with the system |
| Version control | a system recording every change (e.g. Git) |

---
➡️ Now open [[SE 01 Introduction and Motivation]] and read it from the top. Next companion: [[SE 02 Requirements Engineering - Clueless]]
