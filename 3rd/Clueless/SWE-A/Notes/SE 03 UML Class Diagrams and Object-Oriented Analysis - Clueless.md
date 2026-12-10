---
title: UML Class Diagrams and Object-Oriented Analysis (explained from zero)
aliases:
  - SE 03 Clueless
course: SWE-A (Software Engineering – Analysis)
code: SE 03
type: clueless
companion-to: "[[SE 03 UML Class Diagrams and Object-Oriented Analysis]]"
assumes: SE 01–02, original and Clueless versions
up: "[[00 SWE-A Plan]]"
prev: "[[SE 02 Requirements Engineering - Clueless]]"
next: "[[SE 04 UML Behaviour Diagrams - Clueless]]"
tags:
  - se
  - clueless
---

# SE 03 — UML Class Diagrams and Object-Oriented Analysis, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[SE 03 UML Class Diagrams and Object-Oriented Analysis]]
> **Assumes you know:** SE 01–02 (requirements, analysis vs. design, UML as standard diagrams, use case diagrams with their generalisation triangle).
>
> 1. Read **[[#0. New tools for this lecture|§0]]** first. It explains objects and classes in plain words, data types, operations, naming styles, and how to read the few lines of Java in the original.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[SE 02 Requirements Engineering - Clueless]] · Next: [[SE 04 UML Behaviour Diagrams - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Objects and classes, in plain words
- Think of a **class** as a blank **form template**: "Car: brand ___, mileage ___, colour ___".
- An **object** is one **filled-in copy** of that form: "VW, 52 000 km, red". Each object is an **instance** of its class.
- **Attributes** are the fields of the form: the data each object stores.
- **Operations** (also called **methods**) are what the objects of that class can do, or what you can ask them to do: "drive 10 km", "tell me your mileage".
- **Inheritance:** a **subclass** (Cleaner) takes over everything from its **superclass** (Staff) and adds its own extras. "Every cleaner is a member of staff."
- An **abstract class** never has objects of its own, only through its subclasses. In the hotel model ([[#9. Exercise 4, task 2 the hotel management system, decoded|§9]]), every Person is either a Guest or a member of Staff.
- An **interface** is a named list of operations that a class promises to provide (a contract), with no data of its own. "Billable" = can create, update and delete a bill.
- A **reference**: one object can store a pointer to another object, and so "know" it. An order knows its customer.
- **OOP** (object-oriented programming) = programming in terms of such classes and objects (in Java, C++, Python).
- **OOA** (object-oriented analysis) = describing the problem domain in the same terms, before any programming. That's this lecture.

### 0.2 Data types

| Type | Holds | Example |
|---|---|---|
| `int` | whole numbers | 42 |
| `double` (or `float`) | decimal numbers | 19.99 |
| `boolean` | true or false | true |
| `String` | text | "Frankfurt" |
| `Date` | a calendar date | 2026-12-08 |
| `void` | "nothing": the operation gives back no result | |
| `List<Room>`, `Room[*]` | many values of one type | all the rooms of a hotel |

- The types above are **simple** types: they exist by default.
- **Complex** types are your own classes (`Address`) or enumerations (`RoomType`).
- An **enumeration** («enumeration») is a type with a fixed list of allowed values: SINGLE, DOUBLE, SUITE, DELUXE.

### 0.3 Operations: parameters and return types
- An operation can take **inputs**, called **parameters** or **arguments** ("drive **how far**?").
- It can also give back a **result**, the **return value**. The result's type is the **return type**.
- UML writes `drive(distance: int): void`, meaning: "drive, given a distance (a whole number); gives back nothing".

### 0.4 Naming styles

| Style | Looks like | Used for |
|---|---|---|
| UpperCamelCase | `HotelRoom` | class names |
| lowerCamelCase | `numberOfRooms` | attributes and operations |
| snake_case | `number_of_rooms` | not used in this course's class diagrams (it counts as a mistake) |
| UPPER_CASE | `NEEDS_CLEANING` | enumeration values |

### 0.5 Reading a little Java
The original shows tiny bits of **Java** (a programming language) to make the relationships concrete. You don't need to write Java; just read the snippets like this:

| Java | Read it as |
|---|---|
| `class Cleaner extends Staff` | "Cleaner is a subclass of Staff" |
| `class Room implements Billable` | "Room provides the operations promised by Billable" |
| `List<Journal> journals;` | "this object keeps a list of Journal objects, called journals" |
| `Student owner;` | "this object knows one Student, called owner" |
| `int room = lecture.getRoom();` | "ask the lecture for its room, and store the answer in a whole-number variable called room" |
| `static` | "belongs to the class itself, shared by all its objects" |

---

## The two opening boxes, decoded
- **Big picture:**
  - A **class diagram** is a **static structure** diagram. "Static" means it shows what exists and how it's connected, not what happens over time (that's SE 04's behaviour diagrams).
  - It shows the classes, their **attributes**, their **operations**, and the **relationships** between them.
  - In this course it's an **analysis / domain model**: the concepts of the problem domain (Hotel, Room, Guest), not the program code.
  - You build it with **OOA** in 6 steps ([[#5. Object-oriented analysis building the model|§5]]). To find candidates in a text you use **Abbott's heuristics** (rules of thumb based on grammar), then you think and correct.
  - The core skill is **choosing the right relationship** ([[#4. Relationships between classes|§4]]): dependency < association < aggregation < composition ("using < knowing < grouping < owning"), plus generalisation ("is a").
- **Project and exercise focus:**
  - For the report, each person draws at least 4 UML diagrams, and one of them must be a class diagram. Draw it in a UML tool, in **light mode** (white background), with visibility, types, return types and multiplicities (all explained below).
  - Exercise 4: find the mistakes in a given class diagram ([[#8. Exercise 4, task 1 the mistakes in the hospital class diagram, decoded|§8]]), and model a **hotel management system** ([[#9. Exercise 4, task 2 the hotel management system, decoded|§9]]).
  - The lecturer's **8 most popular mistakes** ([[#7. The lecturer's 8 most popular mistakes, decoded|§7]]) are the checklist your tutor uses. Check every diagram against it before you submit.

---

## 1. Object orientation recap, decoded
- An **object** represents one real-world item: Car1, Car2, the hotel "Maritim Frankfurt". It contains **data** (attributes, also called properties) and **actions** (methods, also called operations).
- A **class** is the abstraction of a group of objects of the same type: Car.
- Classes interact: they create objects, **call methods** (ask another object to do something), and inherit data and actions from other classes.
- OOP is popular, but it's not the only **paradigm** (style of programming). Functional, aspect-oriented, procedural and logic programming also exist; for this course, just know that they exist.

## 2. UML in a nutshell, decoded
- **UML** is:
  - **standardised**: an official specification exists;
  - **general-purpose**: usable for any kind of software;
  - **formal**: each symbol has one precise meaning.
- The current version is **2.5.1**, maintained by the **OMG** (Object Management Group, the industry body behind it). The specification is 751 pages long.
- **History:** the "**three amigos**", Grady Booch, Ivar Jacobson and James Rumbaugh, merged their earlier diagram notations at the company Rational Software (later bought by IBM). UML was **standardised in 1997**.
- **Uses:**
  - **communication** between stakeholders (including customers) and developers;
  - **documenting** the specification, analysis and design;
  - **generating code**: tools can produce program skeletons from design diagrams.
  - It's the **de-facto industry standard**: used everywhere, even though no law requires it.

**The diagram types, one line each:**

| Family | Diagram | Shows |
|---|---|---|
| **Structure** (what exists) | class | the kinds of things and their relationships (this lecture) |
| | object | a snapshot of concrete objects and their links at one moment |
| | package | how classes are grouped (a **package** = a named group of classes, like a folder) |
| | component | the big, replaceable parts of a system |
| | composite structure | the inside of one class |
| | deployment | which software runs on which hardware |
| | profile | your own extensions to UML |
| **Behaviour** (what happens) | use case | who can do what with the system (SE 02) |
| | activity | the steps of a process, like a flowchart |
| | state machine | the states of an object and the events that change them |
| | sequence | messages between objects, in time order |
| | communication | the same messages, arranged by who talks to whom |
| | timing | how states change along a time axis |
| | interaction overview | an activity diagram whose steps are interactions |

The behaviour diagrams are SE 04's topic.

---

## 3. The class symbol

### The box, decoded
A class is drawn as a box with **three compartments**: name, attributes, operations. The original's example, line by line:
- `Car` (top compartment): the class name, a **singular noun** in **UpperCamelCase**.
- `- brand: String`: a private attribute (`-`, see below) named brand, of type text.
- `- mileage: int`: a whole number.
- `- colour: Colour`: a **complex type**: `Colour` must exist in the diagram as its own class or enumeration.
- `- previousOwners: Person[*]`: **many** values. `[*]` means "any number"; `List<Person>` or an array would mean the same.
- `+ drive(distance: int): void`: a public operation with one parameter, giving back nothing.
- `+ getMileage(): int`: no parameter; gives back a whole number.
- `+ repaint(colour: Colour): void`: one parameter of the complex type Colour.

### The syntax rules (where most points are lost)
- **Attribute:** `visibility name: Type`, e.g. `- postcode: String`. Name first, then a **colon**, then the type.
- **Operation:** `visibility name(arg1: Type1, arg2: Type2): ReturnType`.
  - Arguments are separated by **commas**, and each is written `name: Type`.
  - The **return type** comes after the closing bracket (`void` if there's no result).
- **Simple types** (int, double, boolean, String, Date) exist by default. **Complex types** must be defined in the diagram, as a class or an «enumeration».
- **Class attributes** (one value shared by all objects; Java's `static`) are **underlined**.
- **Abstract** classes and operations are written in *italics*, or marked `{abstract}`.
- An **enumeration** is a box with the keyword `«enumeration»` and its allowed values as entries: `SINGLE, DOUBLE, SUITE, DELUXE`.

### Visibility, decoded
The symbol in front of a member's name says **who may use it**:

| Symbol | Name | Who can access it |
|:-:|---|---|
| `+` | public | everyone (the table's "World" column) |
| `#` | protected | the class itself, its package, and its subclasses |
| `~` | package | the class itself and the other classes in its package |
| `-` | private | only the class itself |

- **Rule of thumb:** attributes private (`-`), operations public (`+`), unless you have a reason.
- Why: an object's data should only change through its own operations, which can check every change.
- Leaving visibility out is mistake **E** ([[#7. The lecturer's 8 most popular mistakes, decoded|§7]]).

---

## 4. Relationships between classes
**The ladder of strength:** dependency < association < aggregation < composition, i.e. **using < knowing < grouping < owning**. Generalisation ("is a") is a different kind of relationship: it links classes, not objects.

**The six relationships, decoded:**
- **Dependency** (dashed line, open arrow towards the used class, often labelled «use»):
  - A **uses** B briefly: as an input, a temporary helper, or a result. A doesn't keep it.
  - Example: a ClassRoom uses a Lecture to look up the room. In Java: `int room = lecture.getRoom();` inside an operation.
  - Lifetimes: independent.
- **Association** (solid line; an arrowhead shows the direction you can navigate):
  - A **has / knows** B: A keeps a reference to B.
  - Example: a Reader knows the Journals they subscribe to. In Java: `List<Journal> journals;`.
  - Lifetimes: independent.
- **Aggregation** (solid line, **hollow diamond ◇ at the whole**):
  - a **weak whole–part** relationship: B is a member of the group A.
  - The parts can live without the whole, and can be shared by several wholes.
  - Example: a Class (a group of students) ◇— Student. In Java: `List<Student> students;`.
- **Composition** (solid line, **filled diamond ◆ at the whole**):
  - a **strong whole–part** relationship: A **owns** B.
  - A part is created and destroyed **with** its whole, and belongs to exactly one whole.
  - Examples: Hotel ◆— Room, House ◆— Wall. In Java, the whole creates its parts itself.
- **Generalisation** (solid line, **hollow triangle △ at the superclass**):
  - B **is a** special kind of A.
  - Example: Staff △— Cleaner. In Java: `class Cleaner extends Staff`.
- **Realisation** (dashed line, hollow triangle at the interface):
  - a class **implements** an interface, i.e. provides the operations it promises.
  - Example: Room implements Billable. In Java: `class Room implements Billable`.

How the six look when drawn (with the Mermaid diagram tool; in the original's example the school class is called "Class"):
```mermaid
classDiagram
    direction LR
    ClassRoom ..> Lecture : uses (dependency)
    Reader --> Journal : subscribes to (association)
    SchoolClass o-- Student : aggregation
    Hotel *-- Room : composition
    Staff <|-- Cleaner : generalisation
    Billable <|.. Room : realisation
```

### Associations in detail, decoded
- **Names and roles:**
  - an association can have a **name** in the middle of the line ("subscribes to");
  - each end can have a **role name**: the name under which one side knows the other. The Reader knows its `journals`; the Journal knows its `subscribers`;
  - a reference shown as a role is **not listed again as an attribute**. That would say the same thing twice (redundancy).
- **Direction (navigability):**
  - **no arrowhead** = **bi-directional**: both sides know each other, and both must be kept consistent;
  - **an arrowhead** = **directed**: only the class at the start knows the one at the arrow's tip. Order → Customer: every order knows its customer, but the customer doesn't need to know its orders;
  - whether you draw it directed or not is a **conceptual** decision.
- **In Java:**
  - directed: `class Student { List<Lecture> lectures; }`. The student knows its lectures, not the other way round;
  - bi-directional: `class Student { StudentCard card; }` plus `class StudentCard { Student owner; }`. Each side knows the other.

**Aggregation or composition?** Ask two questions:
1. "If I delete the whole, do the parts disappear (in this system)?"
2. "Can a part belong to two wholes?"

- Rooms disappear with their hotel and belong to one hotel → composition.
- Students still exist when a course is deleted, and can attend many courses → aggregation, or a plain association.
- When unsure, a **plain association is never wrong**. Over-using diamonds is mistake **C** ([[#7. The lecturer's 8 most popular mistakes, decoded|§7]]).

### Multiplicity (cardinality), decoded
The numbers at the ends of a line say **how many** objects take part:

| Notation | Meaning | Example |
|---|---|---|
| `1` | exactly one | a person has exactly one passport |
| `0..1` | zero or one | a person may have a driving licence |
| `0..*` or `*` | zero or more (`*` = "any number") | a customer has zero or more orders |
| `1..*` | at least one | a company has at least one employee |
| `n..m` | a range from n to m | a team has 5 to 10 members: `5..10` |
| `n` | exactly n | a car has 4 wheels |

- **How to read it:** start at one class, follow the line, and read the number at the **far end**: "Each A is associated with *that many* B's."
- `Hotel 1 ◆———— 5..* Room` reads both ways:
  - from Hotel: "each hotel has **at least 5** rooms" (the number at Room's end);
  - from Room: "each room belongs to **exactly one** hotel" (the number at Hotel's end).
- A range like `4..2` (lower bound above the upper bound) is invalid.

---

## 5. Object-oriented analysis: building the model

### The 6 steps of OOA
1. Identify the **system boundary and actors** (SE 02): what's inside the system, and who uses it.
2. **Identify the classes** from the requirements text (Abbott, below).
3. Find the **associations** between them.
4. Add the **multiplicities**.
5. Find the **attributes**.
6. Find the **methods**.

### Abbott's linguistic heuristics, decoded
In 1983, Russell Abbott suggested reading the requirements text **grammatically**: each kind of word hints at a kind of model element.

| Kind of word | What it is | Becomes | Example |
|---|---|---|---|
| Proper name | the name of **one specific** thing | an **object** (not a class!) | Mike, Mazda, FRA UAS (Frankfurt University of Applied Sciences) |
| Noun | a word for a kind of thing | a **class** | Customer, Account |
| Transitive verb | a verb with a direct object: you do it **to something** | an **operation** | help somebody, buy something |
| Intransitive verb | a verb without an object | an **event** | appear |
| Classifying verb ("to be") | says what kind something is | a **generalisation** | is a type of, is one of, is a kind of |
| Possessive verb ("have") | says what something has | an **aggregation / composition** | has, consists of |
| Modal verb | must, can, should | a **constraint** (a rule) | must be |
| Adjective | a describing word | an **attribute** | four-sided, heavy, green |

- Abbott only gives **candidates**. It **doesn't replace thinking**. The traps:
  - "Table **has** legs" → composition, fine. But "Customer **has** an account" → a plain association: an account isn't a physical part of a customer.
  - "Child **is a** person" → generalisation. But "**Mike** is a person" → Mike is an **object** of the class Person, not a subclass.

**The library example, decoded:**
- The text: librarians catalogue, organise and track library materials (books, journals, multimedia); users search, borrow, renew, place holds and manage their accounts online; librarians generate reports, analyse collection data and optimise how resources are allocated.
- **Nouns → classes:** Library, Book, User, Librarian, Report, plus Journal, MultimediaItem and Account. The umbrella term "library materials" becomes an **abstract superclass** `LibraryItem`.
- **Describing words → attributes:** a Book's `title` and `price`.
- **Verbs → operations:**
  - User: `search()`, `borrow()`, `renew()`, `reserve()` ("place a hold" = reserve);
  - Librarian: `catalog()`, `organize()`, `track()`, `analyze()`, `optimize()`.
- "**including** books, journals, multimedia" means "each is a kind of library material" → **generalisation**.

**Questions to ask while modelling:**
- Which class **holds** this piece of information? Which class **creates** these objects? Which class **calls** this operation?
- How are the classes **linked**? How are classes **grouped** into components or packages?

### Naming classes, decoded
- a **singular noun**: Room, not Rooms;
- **unique** in its package: no two classes with the same name;
- **descriptive, not generic**: avoid Manager, Controller, DataHandler, Helper, Misc, Thing, which say nothing about the domain;
- **consistent**: the same terms and conventions everywhere;
- **UpperCamelCase** with **no spaces** (`MyClassName`), the Java convention;
- **no abbreviations**; use the **domain's own terms**, so that domain experts can check the model.

### Deriving attributes, decoded
- Give each piece of data to the class that's **responsible** for it. **CRC cards** help: one index card per **C**lass, listing its **R**esponsibilities and its **C**ollaborators (the other classes it works with).
- Names: **nouns** or adjective + noun, never verbs, in **lowerCamelCase**. **Don't repeat the class name**: in `Room` write `number`, not `roomNumber`; in `Hotel` write `name`, not `hotelName`.
- No abbreviations; always give the **visibility**.
- Make it a **class attribute** (underlined) if its value is the same for all objects.
- **No redundancy**: don't store the same value in several classes, or the copies will drift apart.
- **Outsource** groups of attributes that form their own unit into their own class: street + postcode + city → `Address`; a person's details → `Person`.
- **Choose sensible types:**
  - a postcode is a `String`: it can start with 0 (German "01067"), and UK postcodes contain letters;
  - a number of rooms is an `int`;
  - money is a `double` (or its own `Money` class).

### Deriving methods, decoded
- Methods come from the behaviour a class shows **to the outside**: model its real interactions with other classes.
- **Single responsibility principle (SRP):** each operation does **one** thing. Split `orderAndPay()` into `order()` and `pay()`.
- Rank them by how important they are to the class's responsibility.
- **Descriptive names:** not `processData()`, `calculateResults()`, `helperMethod()` or `handleRequest()`, which could mean anything.
- Verbs in lowerCamelCase, with parameter types and a return type.

### Deriving associations, decoded
1. Start with a **simple association**: a plain line, with no multiplicities and no diamonds.
2. Check whether a more specific type applies:
   - is A a **physical part** of B (a wall of a house)?
   - a **logical part** (a chapter of a book)?
   - a **member** of B (a student in a course)?
   - does A **use** B? does A **own** B?
3. **Name** the association.
4. Add the **role names**.
5. Add the **multiplicities**.

---

## 6. Domain model vs. design model, and tools
- **Domain (analysis) model:**
  - the concepts of the problem domain;
  - attributes with simple types;
  - few or no methods;
  - no technical classes.
  - **This is what SWE-A expects.**
- **Design model:**
  - adds technical classes (controllers, repositories, interfaces; [[SE 01 Introduction and Motivation#3. Phases, analysis and design|SE 01 §3]]), full operation signatures and navigability;
  - it maps **one-to-one onto code**: each class box ↔ a Java class, attributes ↔ **fields** (Java's word for attributes), operations ↔ methods, generalisation ↔ `extends`.
- **Tools:**
  - drawing programs: Visio, Dia;
  - professional **CASE tools** (computer-aided software engineering: tools that understand UML's rules): **MagicDraw** is recommended in the exercise, with the licence available on **CampUAS** (the university's online portal); also StarUML, Visual Paradigm, Enterprise Architect, Astah;
  - online tools: Lucidchart, **draw.io**, Creately, Miro;
  - text-based tools: **PlantUML** and **Mermaid** turn typed text into diagrams ([[#9. Exercise 4, task 2 the hotel management system, decoded|§9]] uses Mermaid).
- ⚠️ draw.io starts in **dark mode**: switch to **light mode** for the submission.

---

## 7. The lecturer's 8 most popular mistakes, decoded

| | Mistake | In plain words | Fix |
|---|---|---|---|
| **A** | mixing elements of different diagram types | e.g. a specific doctor (`doctorTrump: Doctor`, an **object**) inside a class diagram | class diagrams contain classes only; objects go in an object diagram |
| **B** | class names in plural, lowercase or not nouns | `hospital`, `Departments`, `operate()` | a singular UpperCamelCase noun; actions become operations |
| **C** | over-using composition and aggregation | diamonds where there's no real whole–part relationship | a plain association, unless it's truly whole–part; composition only when the part lives and dies with the whole |
| **D** | incorrect generalisation | the triangle at the wrong end; an "is a" that isn't true; a class with two superclasses (**multiple inheritance**, not intended here) | the triangle points to the **superclass**; test the sentence "every X is a Y" |
| **E** | omitting visibility | no `+`/`-` signs | `-` for attributes, `+` for operations |
| **F** | undefined complex types | `Address` or `RoomType` used as a type, but with no box of its own | define every complex type as a class or «enumeration» |
| **G** | the "kitchen-sink" class | one central class connected to almost everything ("everything but the kitchen sink") | spread the responsibilities; only connect classes that really work together |
| **H** | redundant attributes and methods | `age` in both Person **and** Nurse; `hospitalName` in Department | put it once, in the superclass or the owning class, and inherit it or look it up via the association |

---

## 8. Exercise 4, task 1: the mistakes in the hospital class diagram, decoded
The original lists 24 mistakes (its own solution; there's no official one). Each one, with the rule it breaks:

| # | What the diagram shows | Why it's wrong | Fix |
|---|---|---|---|
| 1 | class `hospital` | class names start with a capital (B) | `Hospital` |
| 2 | class `Departments` | class names are singular (B) | `Department` |
| 3 | class `+Nurse` | visibility signs belong to attributes and operations, not to class names | `Nurse` |
| 4 | class `Doctor Trump` | that's one specific person, i.e. an **object**, not a class (A) | remove it, or show `trump: Doctor` in an object diagram |
| 5 | class `operate ()` | that's an action, i.e. an **operation**, not a class (B) | the operation `+ operate(patient: Patient): void` in `Doctor` |
| 6 | attribute names with spaces (`Hospital Name`) and mixed styles (`number_of_rooms`, `POSTCODE`) | names have no spaces, and attributes use lowerCamelCase | `name`, `numberOfRooms`, `postcode` |
| 7 | `number_of_rooms: float` | a count is a whole number (`float` is a decimal type) | `int` |
| 8 | `city` and `POSTCODE` typed as `int`, and scattered | a city is text, and so is a postcode (leading zeros, letters); and they belong together | an `Address` class with `- street: String`, `- postcode: String`, `- city: String` |
| 9 | everything public (`+`) | attributes should be private (E) | `-` for attributes |
| 10 | `+String ; type` | type before name, and a semicolon | `- name: String` |
| 11 | Person's attributes have no types | every attribute needs a type | add the types |
| 12 | `jump(height: int;speed int)` | `;` instead of `,`, no colon after `speed`, no return type | `+ jump(height: int, speed: int): void` |
| 13 | `Build()` | no return type; operations start in lowercase | `+ build(): void` |
| 14 | `Nurse` inherits from **both** `Doctor` and `Person` | a nurse isn't a doctor (the "is a" test fails), and multiple inheritance isn't intended (D) | Nurse and Doctor both inherit only from Person (or from Staff) |
| 15 | an arrow Doctor → Midwife | the wrong direction, and not a true "is a" (D) | Midwife inherits from Person (or Nurse), with the triangle at the superclass |
| 16 | a second `Nurse` box | a name may appear only once per package | one Nurse class |
| 17 | `+age` repeated in Nurse | Nurse already inherits age from Person: redundancy (H) | remove it |
| 18 | a line that ends nowhere ("dangling") | every line must connect two elements | remove it or connect it |
| 19 | hospital — Person marked `1..1` | `1..1` is simply written `1`; and a hospital has more than one person | `1` at Hospital, `1..*` at Person |
| 20 | `4 .. 2` | the lower bound is above the upper bound: invalid | e.g. `2..4` |
| 21 | an association labelled `Text` | a leftover placeholder | a real name ("employs"), or none |
| 22 | Person — Departments without multiplicities | every association needs them | add them |
| 23 | `Hospital Name` repeated in Departments | redundancy (H): it can be looked up through the association | remove it, and navigate instead |
| 24 | an empty, unconnected `Building` class | it adds nothing | model it (Hospital ◆— Building ◆— Room), or remove it |

---

## 9. Exercise 4, task 2: the hotel management system, decoded

### The task text, in plain words
- A hotel has a name and an address (street, postcode, city).
- Persons are linked to a hotel either as **staff** (working there) or as **guests** (staying there).
  - The special kinds of staff are **managers, receptionists and cleaners**.
  - A manager can also be a receptionist; a cleaner can't be a receptionist or a manager.
- A hotel consists of **at least 5 rooms**. A cleaner is assigned to **at most 10 rooms**.
- A guest:
  - can be associated with several hotels;
  - can **check in and check out**;
  - has a name and a telephone number;
  - can **update their personal details**, **view their booking history** and **access their bills**.
- A **booking** assigns a guest to a room **for a specific date**, and several guests can share a room on one date.
- A room:
  - consists of **one or more beds**;
  - has a **fixed rate** (price);
  - is a **billable resource**: it can create, update and delete a bill;
  - has a **type** (single, double, suite, deluxe) and a **cleaning status** (clean, being cleaned, needs cleaning).
- The system shows **real-time availability**: which rooms are free on a given date.

### The model, class by class

| Class | Kind | Attributes | Operations |
|---|---|---|---|
| Hotel | class | name; address (of type Address) | `getAvailableRooms(date)` → a list of rooms; `isRoomAvailable(room, date)` → true/false |
| Address | class | street, postcode, city (all text) | |
| Person | **abstract** | name, telephoneNumber | `updatePersonalDetails(name, telephoneNumber)` |
| Guest | subclass of Person | | `checkIn(booking)`, `checkOut(booking)`, `viewBookingHistory()` → a list of bookings, `getBills()` → a list of bills |
| Staff | subclass of Person | staffId | |
| StaffRole | **abstract** | | |
| Manager | subclass of StaffRole | | `assignCleaner(cleaner, room)` |
| Receptionist | subclass of StaffRole | | `createBooking(guests, room, date)` → a Booking |
| Cleaner | subclass of StaffRole | | `updateCleaningStatus(room, status)` |
| Room | class, realises Billable | number, rate, type (RoomType), cleaningStatus (CleaningStatus) | `isAvailable(date)` → true/false |
| Bed | class | size | |
| Billable | **interface** | | `createBill(booking)` → a Bill, `updateBill(bill)`, `deleteBill(bill)` |
| Booking | class | date, checkedIn, checkedOut (true/false) | |
| Bill | class | amount, issueDate, paid (true/false) | |
| RoomType | enumeration | SINGLE, DOUBLE, SUITE, DELUXE | |
| CleaningStatus | enumeration | CLEAN, BEING_CLEANED, NEEDS_CLEANING | |

### The relationships, read aloud
- Guest and Staff are both Persons; Manager, Receptionist and Cleaner are all StaffRoles (generalisations).
- Room realises the interface Billable.
- **Hotel ◆ Room** (composition): each hotel consists of at least 5 rooms; each room belongs to exactly 1 hotel.
- **Room ◆ Bed** (composition): each room has at least 1 bed; each bed belongs to 1 room.
- **Hotel ◇ Staff** (aggregation): a hotel employs 0 or more staff; each staff member belongs to 1 hotel.
- **Staff ◆ StaffRole** (composition): each staff member has 1 or 2 roles; each role belongs to 1 staff member.
- **Cleaner — Room**: a cleaner is assigned to 0 to 10 rooms; a room can have any number of cleaners.
- **Booking — Room**: each booking is for exactly 1 room; a room can have any number of bookings.
- **Booking — Guest**: each booking is for 1 or more guests; a guest can have any number of bookings.
- **Booking — Bill**: each booking has 0 or 1 bill; each bill belongs to exactly 1 booking.
- **The constraint note** `{a Staff with a Cleaner role has no other role}`: text in curly braces is a UML **constraint**, a rule the model must obey. Write it as a note in your UML tool.

### Reading the Mermaid code in the original
- `class Hotel { … }` is one class box. Inside it, `-` and `+` give the visibility.
- `List~Room~` is Mermaid's way of writing `List<Room>`.
- `<<abstract>>`, `<<interface>>` and `<<enumeration>>` are the keywords (UML writes them in guillemets: «interface»).
- The relationship arrows:
  - `A <|-- B` = B is a subclass of A (the triangle at A);
  - `A <|.. B` = B realises the interface A (dashed);
  - `A "1" *-- "5..*" B : consists of` = a composition with the filled diamond at A, the multiplicities in quotes, and a name after the colon;
  - `o--` = aggregation (hollow diamond); `--` = a plain association.

### Why it's modelled this way, decoded
- **Address** is its own class (an outsourced group of attributes) and serves as the type of `Hotel.address`. The postcode is a `String`.
- **Person** is abstract and holds `name` and `telephoneNumber`. The text gives these for guests, but staff are persons too, so both **inherit** them and nothing is stored twice.
- **The manager/receptionist problem:**
  - "A manager can also be a receptionist" can't be modelled with plain subclasses of Staff (Manager, Receptionist), because one object has exactly one class. It can't be both at once.
  - So the model uses **roles**: a Staff member **has** 1 or 2 StaffRole objects, and the constraint forbids combining Cleaner with anything else.
  - A simpler, also accepted alternative: make Manager a subclass of Receptionist. But that's only right if **every** manager is a receptionist, and the text says "**can** be", so roles fit better.
  - Whichever you choose, say which one and why.
- **Hotel ◆ Room (1 to 5..*)**: rooms are physical parts of exactly one hotel, and don't exist in the system without it. That's composition, with at least 5. **Room ◆ Bed (1..*)** follows the same reasoning.
- **Hotel ◇ Staff** (aggregation): staff are members of the hotel, but they exist as persons without it. A plain association would also be fine.
- **Cleaner — Room (0..10)**: "assigned to a maximum of 10 rooms". At the other end, `0..*`: a room may have several cleaners, or none.
- **Booking** is its own class because the link between a guest and a room carries **its own data, a date**. (A link with its own attributes becomes a class.)
  - Each booking is for exactly 1 room on 1 date, for `1..*` guests (several guests can share a room).
  - A guest has `0..*` bookings, so "a guest can be associated with several hotels" already follows **through the bookings**. An extra Guest–Hotel line would be redundant (mistake H).
  - If guests must be registered at a hotel even without a booking, add a `Guest "0..*" -- "1..*" Hotel` association.
- **Billable** is an «interface» that Room realises (dashed line, hollow triangle), because "a room is a billable resource that can create, update and delete a bill". A booking produces at most one bill.
- **RoomType** and **CleaningStatus** are «enumeration»s: every complex type is defined (mistake F avoided).
- **Availability:** `Room.isAvailable(date)` checks whether a booking exists for that date, and `Hotel.getAvailableRooms(date)` asks each of its rooms. The guest operations come straight from the text (check in and out, update details, booking history, bills).

---

## ✍️ The practice questions, decoded
1. "The postcode, visible only inside the class" → `- postcode: String` (`-` = private; text type, because of leading zeros and letters). "Public, books a room for a date, returns the booking" → `+ bookRoom(room: Room, date: Date): Booking`.
2. **Order of strength** → dependency (using) < association (knowing) < aggregation (grouping) < composition (owning).
3. **Which relationship?**
   - (a) Car and Engine: composition if, in this system, the engine is a part that doesn't exist separately; otherwise aggregation.
   - (b) Playlist and Song: **aggregation**. Songs exist without the playlist and can be in many playlists.
   - (c) Order and Customer: a **directed association**, Order → Customer.
   - (d) An Invoice uses a PdfPrinter once, inside `print()`: a **dependency** («use»).
   - (e) Student and Person: **generalisation**, with the triangle at Person.
4. `Company 1 ——— 1..* Employee` → each company has at least one employee; each employee works for exactly one company.
5. **Abbott on the customer text:**
   - Customer and Account → classes;
   - "must be registered" (a modal verb) → a constraint;
   - "premium" → an attribute, or a subclass `PremiumCustomer` ("is a" → generalisation);
   - "has an account" → an association, not a composition (an account isn't a physical part of a customer);
   - "transfer" → an operation, `+ transfer(amount: double, target: Account): void`, on Account or Customer;
   - "Anna" → an **object**, not a class.
6. **What's wrong?**
   - `class Rooms`: a plural class name (B);
   - `+ room_number`: a public attribute (E), snake_case, no type, and it repeats the class name;
   - `calculateAndPrintBill()`: two responsibilities in one operation, so split it (SRP);
   - a `Manager` with 14 associations: a kitchen-sink class (G).
7. **Object diagrams** show a **snapshot** of concrete objects and their links at one moment, e.g. `maritim: Hotel` linked to `room101: Room`. They're useful for checking that the multiplicities make sense. Mixing objects into a class diagram is mistake A. SE 04 continues this.
8. **Your own app:** e.g. for a museum-guide app, the classes Visitor, Exhibit, Tour, Annotation and Language. Two relationships:
   - `Tour "1" o-- "1..*" Exhibit`: aggregation, because exhibits exist outside a tour;
   - `Exhibit "1" *-- "0..*" Annotation`: composition, because an annotation belongs to one exhibit.
   - Then check the model against [[#7. The lecturer's 8 most popular mistakes, decoded|§7]].

## ✅ The "Can I…?" list, decoded

| Item | Section |
|---|---|
| draw a class box with correct syntax, visibility and types | [[#3. The class symbol\|§3]] |
| the visibility table (+ # ~ -) | [[#3. The class symbol\|§3]] |
| the 4 relationship strengths, plus generalisation and realisation | [[#4. Relationships between classes\|§4]] |
| read and write multiplicities; spot invalid ones | [[#4. Relationships between classes\|§4]] |
| the 6 OOA steps; Abbott, with its traps | [[#5. Object-oriented analysis building the model\|§5]] |
| the naming rules | [[#5. Object-oriented analysis building the model\|§5]] |
| check a diagram against mistakes A–H | [[#7. The lecturer's 8 most popular mistakes, decoded\|§7]] |
| model the hotel and justify each relationship | [[#9. Exercise 4, task 2 the hotel management system, decoded\|§9]] |

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| `+` `#` `~` `-` | public, protected, package, private |
| Abbott's heuristics | reading the text's grammar to find model elements |
| Abstract class | a class with no objects of its own, only via subclasses |
| Aggregation (◇) | a weak whole–part relationship: parts live on, and can be shared |
| Association | "knows": a solid line, optionally with a direction |
| Attribute | a data field of a class |
| CASE tool | a diagram tool that knows UML's rules |
| Class | the template for a group of similar objects |
| Class attribute | one value shared by all objects (underlined; `static`) |
| Composition (◆) | a strong whole–part relationship: parts live and die with the whole |
| Constraint `{…}` | a rule the model must obey |
| CRC card | Class, Responsibilities, Collaborators |
| Dependency | "uses briefly": a dashed arrow |
| Domain model | a class diagram of the problem domain (what SWE-A wants) |
| Enumeration | a type with a fixed list of allowed values |
| Generalisation (△) | "is a": the subclass inherits from the superclass |
| Inheritance | a subclass taking over everything from its superclass |
| Instance | an object of a class |
| Interface | a promised list of operations, with no data |
| Kitchen-sink class | a class connected to almost everything |
| Multiple inheritance | one class with two superclasses (not intended here) |
| Multiplicity | how many objects take part (`1`, `0..1`, `1..*`, …) |
| Navigability | which side knows the other (the arrowhead) |
| Object | one concrete thing: a filled-in copy of a class |
| OMG | the body that maintains UML |
| OOA / OOP | object-oriented analysis / programming |
| Operation (method) | something an object can do |
| Package | a named group of classes |
| Parameter, return type | an operation's input; the type of its result |
| Realisation | a class implements an interface (dashed, triangle) |
| Redundancy | the same information stored twice |
| Reference | a stored pointer from one object to another |
| Role name | the name under which one end knows the other |
| SRP | single responsibility principle: one job per operation |
| Static structure | what exists and how it's connected (no time) |
| UpperCamelCase / lowerCamelCase / snake_case | `HotelRoom` / `numberOfRooms` / `number_of_rooms` |
| `void` | no result |

---
➡️ Now open [[SE 03 UML Class Diagrams and Object-Oriented Analysis]] and read it from the top. Next companion: [[SE 04 UML Behaviour Diagrams - Clueless]]
