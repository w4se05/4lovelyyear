---
title: 'UML Class Diagrams and Object-Oriented Analysis: Classes, Visibility, Relationships, Multiplicity, Abbott''s Heuristics, Naming Rules, Typical Mistakes'
aliases:
  - SE 03
course: SWE-A (Software Engineering – Analysis)
code: SE 03
type: note
lecture: 3
source: WS2627/SWA-E/SWEA_2026_3.pdf, class_diagram_wrapup.pdf, UMLNotationSummary.pdf
sheet: Exercise 4
status:
up: "[[00 SWE-A Plan]]"
prev: "[[SE 02 Requirements Engineering]]"
next: "[[SE 04 UML Behaviour Diagrams]]"
clueless: "[[SE 03 UML Class Diagrams and Object-Oriented Analysis - Clueless]]"
tags:
  - se
  - note
---

# SE 03 — UML Class Diagrams and Object-Oriented Analysis

> [!nav] ↑ [[00 SWE-A Plan|Plan]] · ← [[SE 02 Requirements Engineering|SE 02]] · → [[SE 04 UML Behaviour Diagrams|SE 04]] · 🐣 [[SE 03 UML Class Diagrams and Object-Oriented Analysis - Clueless|Clueless version]]

> [!abstract] The big picture
> A **class diagram** is a *static structure* diagram: it shows the classes of a system, their **attributes**, **operations** and the **relationships** between them. In this course it is used as an **analysis / domain model**: the concepts of the problem domain (Hotel, Room, Guest), not the Java code.
> You build it with **object-oriented analysis (OOA)** in 6 steps: system boundary and actors → classes → associations → multiplicities → attributes → methods. To find candidates in a text you use **Abbott's linguistic heuristics** (noun → class, verb → operation, adjective → attribute), then you **think and correct**.
> The whole skill is **choosing the right relationship**: dependency < association < aggregation < composition ("using < knowing < grouping < owning"), plus generalisation ("is a").

> [!info] Project and exercise focus
> - Report: **one class diagram per person** (part of the ≥ 4 UML diagrams each), drawn in a UML tool, in **light mode**, with visibility, types, return types and multiplicities.
> - Exercise 4: find the mistakes in a given class diagram ([[#8. Exercise 4, task 1 mistakes in the hospital class diagram|§8]]) and model a **Hotel Management System** ([[#9. Exercise 4, task 2 Hotel Management System (my model)|§9]]).
> - The lecturer's list of **8 most popular mistakes** ([[#7. The lecturer's 8 most popular mistakes|§7]]) is the checklist your tutor uses: check every diagram against it before you submit.

---

## 1. Object orientation recap

> [!definition] Object and class
> - An **object** represents a real-world item (Car1, Car2, the hotel "Maritim Frankfurt"). It contains **data** (attributes, properties) and **actions** (methods, operations).
> - A **class** is the abstraction of a group of objects of the same type (Car). Classes interact: they create objects, call methods, and inherit data and actions from other classes.
> - OOP is popular (Java, C++, Python) but not the only paradigm: functional, aspect-oriented, procedural and logic programming also exist.

^def-object-and-class

## 2. UML in a nutshell

- **UML (Unified Modeling Language)** is a standardised, general-purpose, **formal** modelling language for object-oriented software. Current version **2.5.1** by the **OMG** (Object Management Group), 751 pages.
- Developed by the **"three amigos" Grady Booch, Ivar Jacobson and James Rumbaugh** at Rational Software (now IBM) as a unification of earlier notations; **standardised in 1997**.
- Uses: **communication** between stakeholders (incl. customers) and developers; **documenting** specification, analysis and design; **generating code** from the design model. De-facto industry standard.
- Diagram types: **structure diagrams** (class, object, package, component, composite structure, deployment, profile) and **behaviour diagrams** (use case, activity, state machine, and the interaction diagrams: sequence, communication, timing, interaction overview). Behaviour diagrams are in [[SE 04 UML Behaviour Diagrams]].

---

## 3. The class symbol

> [!definition] A class is a box with three compartments
> ```
> ┌──────────────────────────────────────┐
> │                Car                   │  ← name: singular noun, UpperCamelCase
> ├──────────────────────────────────────┤
> │ - brand: String                      │  ← attributes: visibility name: Type
> │ - mileage: int                       │
> │ - colour: Colour                     │  ← complex type = own class or enum in the diagram
> │ - previousOwners: Person[*]          │  ← multiple values: [*], array or List<Person>
> ├──────────────────────────────────────┤
> │ + drive(distance: int): void         │  ← operations: visibility name(param: Type, …): ReturnType
> │ + getMileage(): int                  │
> │ + repaint(colour: Colour): void      │
> └──────────────────────────────────────┘
> ```

^def-a-class-is-a-box-with-three-compartments

**Syntax rules (this is where most points are lost)**
- Attribute: `visibility name: Type` (e.g. `- postcode: String`). Name first, then **colon**, then type.
- Operation: `visibility name(arg1: Type1, arg2: Type2): ReturnType`. Arguments are separated by **commas**, each is `name: Type`, and the **return type** comes after the closing bracket (`void` if nothing).
- **Simple types** (int, double, boolean, String, Date) are available by default. **Complex types** must be defined in the diagram as a class or an «enumeration».
- **Class attributes** (same value for all objects, Java `static`) are **underlined**. **Abstract** classes and methods are written in *italics* or with `{abstract}`.
- An **enumeration** is a box with the keyword `«enumeration»` and the literals as entries (e.g. `SINGLE, DOUBLE, SUITE, DELUXE`).

> [!definition] Visibility (symbol in front of the name)
> | Symbol | Modifier | Class | Package | Subclass | World |
> |:-:|---|:-:|:-:|:-:|:-:|
> | `+` | public | ✔ | ✔ | ✔ | ✔ |
> | `#` | protected | ✔ | ✔ | ✔ | ✘ |
> | `~` | package (default) | ✔ | ✔ | ✘ | ✘ |
> | `-` | private | ✔ | ✘ | ✘ | ✘ |
>
> Rule of thumb: **attributes private (`-`), operations public (`+`)** unless you have a reason. Leaving visibility out is mistake **E**.

^def-visibility-symbol-in-front-of-the-name

---

## 4. Relationships between classes

> [!definition] The ladder of strength
> **Dependency < Association < Aggregation < Composition**
> **using < knowing < grouping < owning**
> Plus **generalisation** ("is a"), which is a different kind of relationship (between classes, not between objects).

^def-the-ladder-of-strength

| Relationship | Notation | Meaning | Lifetime | Example | Java idea |
|---|---|---|---|---|---|
| **Dependency** | dashed line, open arrow to the used class, often `«use»` | A **uses** B at some point (parameter, local variable, return value) | independent | ClassRoom uses Lecture to get the room | `int room = lecture.getRoom();` inside a method |
| **Association** | solid line (arrow = navigable direction) | A **has a / knows** B: A holds a reference | independent | Reader — Journal | `List<Journal> journals;` |
| **Aggregation** | solid line, **hollow diamond ◇ at the whole** | weak **whole–part**: B is a member of the group A | parts can live without the whole, can be shared | Class ◇— Student | `List<Student> students;` |
| **Composition** | solid line, **filled diamond ◆ at the whole** | strong **whole–part**: A **owns** B | part is created and destroyed with the whole, belongs to exactly one whole | Hotel ◆— Room, House ◆— Wall | part created inside the whole |
| **Generalisation** | solid line, **hollow triangle △ at the superclass** | B **is a** A (B is a specialisation) | – | Staff △— Cleaner | `class Cleaner extends Staff` |
| **Realisation** | dashed line, hollow triangle at the interface | class implements an interface | – | Room implements Billable | `class Room implements Billable` |

**Associations in detail**
- Can have a **name** in the middle of the line (e.g. "subscribes to") and **role names** at the ends. The role name is the name of the reference: Reader has `journals`, Journal has `subscribers`. A reference shown as a role **is not listed again as an attribute** (otherwise it is redundant).
- **Without an arrow: bi-directional** (both sides know each other; both sides must be kept consistent). **With an arrow: directed**, from the class that uses / depends to the class that is used. Order → Customer: every order knows its customer, the customer does not need to know its orders. Whether you draw it directed or not is a **conceptual** decision.
- Code: directed `class Student { List<Lecture> lectures; }`; bi-directional `class Student { StudentCard card; }` + `class StudentCard { Student owner; }`.

**How to tell aggregation from composition**: ask "if I delete the whole, do the parts disappear (in this system)?" and "can a part belong to two wholes?". Rooms disappear with their hotel and belong to one hotel → composition. Students still exist when a course is deleted and can attend many → aggregation (or plain association). When unsure, a **plain association is never wrong**: over-using diamonds is mistake **C**.

> [!definition] Multiplicity (cardinality)
> | Notation | Meaning | Example |
> |---|---|---|
> | `1` | exactly one | a person has exactly one passport |
> | `0..1` | zero or one | a person may have a driving licence |
> | `0..*` or `*` | zero or more | a customer has zero or more orders |
> | `1..*` | at least one | a company has at least one employee |
> | `n..m` | a range, n ≤ m | a team has 5 to 10 members (`5..10`) |
> | `n` | exactly n | a car has 4 wheels |
>
> **How to read it**: follow the line from the start class and read the number at the **far end**: "Each A is associated with *multiplicity* B's."
> `Hotel 1 ◆———— 5..* Room` reads "each hotel has at least 5 rooms; each room belongs to exactly one hotel".
> A range like `4..2` (lower bound bigger than upper bound) is invalid.

^def-multiplicity-cardinality

---

## 5. Object-oriented analysis: building the model

> [!definition] The 6 steps of OOA
> 1. Identify the **system boundary and actors** (what is inside the system, who uses it).
> 2. **Identify classes** (from the requirements text: Abbott).
> 3. Find **associations** between classes.
> 4. Add **multiplicities**.
> 5. Find **attributes**.
> 6. Find **methods**.

^def-the-6-steps-of-ooa

> [!definition] Abbott's linguistic heuristics (Abbott 1983)
> | Grammatical construct | Model component | Example |
> |---|---|---|
> | Proper name | **Object / instance** (not a class!) | Mike, Mazda, FRA UAS |
> | Noun | **Class** | Customer, Account |
> | Transitive verb (has an accusative object) | **Operation** | help somebody, buy something |
> | Intransitive verb | **Event** | appear |
> | Classifying verb, "to be" | **Generalisation** | is a type of, is one of, is a kind of |
> | Possessive verb, "have" | **Aggregation / composition** | has, consists of |
> | Modal verb | **Constraint** | must be |
> | Adjective | **Attribute** | four-sided, heavy, green |
>
> Abbott gives candidates, it **does not replace thinking**: "Table has legs" (composition, fine) but "Customer has account" (association, not ownership of a part); "Child is a person" (generalisation) but "**Mike** is a person" (an **object** of Person, not a subclass).

^def-abbott-s-linguistic-heuristics-abbott-19

> [!example]- Library example from the lecture
> Text: "… librarians catalog, organize and track library materials, including books, journals, multimedia … Users can search for and borrow books, renew items, place holds, and manage their accounts online … librarians generate reports, analyze collection data and optimize resource allocation."
> - Nouns → classes: **Library, Book, User, Librarian, Report** (also Journal, MultimediaItem, Account; "library materials" → abstract superclass `LibraryItem`).
> - Adjectives / descriptive nouns → attributes: Book `title`, `price`.
> - Verbs → operations: User `search()`, `borrow()`, `renew()`, `reserve()` (place hold); Librarian `catalog()`, `organize()`, `track()`, `analyze()`, `optimize()`.
> - "including books, journals, multimedia" (= is a kind of library material) → **generalisation**.

**Questions to ask while modelling**
- Which class **holds** this information? Which class **creates** objects? Which class **calls** the operations?
- How are the classes **linked**? How are classes **grouped** into components / packages?

> [!definition] Naming classes
> - A **noun in singular** (Room, not Rooms).
> - **Unique** in the package: no two classes with the same name.
> - **Descriptive, not generic**: avoid Manager, Controller, DataHandler, Helper, Misc, Thing.
> - **Consistent**: same terms and conventions everywhere.
> - Java convention: **UpperCamelCase**, starts uppercase, **no spaces** (`MyClassName`).
> - **No abbreviations**; use **domain terms** so domain experts can check the model.

^def-naming-classes

> [!definition] Deriving attributes
> - Chosen by the class's **responsibility** for the data (CRC cards: Class, Responsibilities, Collaborators).
> - **Nouns or adjective-nouns**, not verbs; **lowerCamelCase**; do **not repeat the class name** (in `Room` write `number`, not `roomNumber`; in `Hotel` write `name`, not `hotelName`).
> - No abbreviations. Use **visibility**.
> - **Class attribute** (underlined, static) if the value is the same for all objects.
> - **No redundancy**: do not store the same value in several classes (it becomes inconsistent).
> - **Outsource** groups of attributes with their own identity into their own class: street + postcode + city → `Address`; a person's details → `Person`.
> - Choose sensible types: a postcode is a `String` (leading zeros, letters in UK codes), a count of rooms is an `int`, money is `double` (or a `Money` class).

^def-deriving-attributes

> [!definition] Deriving methods
> - Defined by the behaviour the class shows **externally**; model the real-world interactions with other classes.
> - **Single responsibility principle**: atomic operations; split `orderAndPay()` into `order()` and `pay()`.
> - Prioritise by importance to the class's responsibility.
> - **Descriptive** names: not `processData()`, `calculateResults()`, `helperMethod()`, `handleRequest()`.
> - Verbs, lowerCamelCase, with parameter types and return type.

^def-deriving-methods

> [!definition] Deriving associations
> 1. Start with a **simple association** (a plain line, no multiplicity, no diamonds).
> 2. Check for a specific type: is A a **physical component** of B? a **logical component**? an **element / member** of B? does A **use** B? does A **own** B?
> 3. **Name** the association. 4. Add **roles**. 5. Add **multiplicities**.

^def-deriving-associations

---

## 6. Domain model vs. design model, tools

- **Domain (analysis) model**: concepts of the problem domain, attributes with simple types, few or no methods, no technical classes. This is what SWE-A expects.
- **Design model**: adds technical classes (controllers, repositories, interfaces), full method signatures, navigability; it maps 1:1 to code (a class box ↔ a Java class, attributes ↔ fields, operations ↔ methods, generalisation ↔ `extends`).
- Tools: drawing tools (Visio, Dia), professional CASE tools (**MagicDraw** recommended in the exercise, licence on CampUAS; StarUML, Visual Paradigm, Enterprise Architect, Astah), cloud (Lucidchart, **draw.io**, Creately, Miro), text-based (**PlantUML**, **Mermaid**). ⚠️ draw.io defaults to dark mode: **switch to light mode for the submission**.

---

## 7. The lecturer's 8 most popular mistakes

> [!warning] Check every class diagram against this list
> | | Mistake | Fix |
> |---|---|---|
> | **A** | Mixing elements of different diagram types (e.g. objects `doctorTrump: Doctor` in a class diagram) | Class diagram = classes only; instances go in an object diagram |
> | **B** | Class names in plural, lowercase or not nouns (`hospital`, `Departments`, `operate()`) | Singular UpperCamelCase noun; behaviour becomes an operation |
> | **C** | Over-using composition and aggregation | Plain association unless it is really whole–part; composition only with lifetime dependency |
> | **D** | Incorrect generalisation (wrong direction, "is a" that is not true, multiple inheritance) | Triangle points to the **superclass**; test the sentence "every X is a Y" |
> | **E** | Omitting visibility modifiers | `-` attributes, `+` operations |
> | **F** | Using non-trivial data types that are not defined (`Address`, `RoomType` without a box) | Define every complex type as a class or «enumeration» |
> | **G** | "Kitchen-sink" class: one central class associated with nearly everything | Distribute responsibilities; associate classes that really collaborate |
> | **H** | Redundant attributes and methods in several classes (e.g. `age` in Person **and** Nurse, `hospitalName` in Department) | Put it once in the superclass or the owning class; inherit or navigate |

---

## 8. Exercise 4, task 1: mistakes in the hospital class diagram

> [!example]- The mistakes I found (my solution, no official one)
> **Class names** (mistake B, A)
> 1. `hospital` is lowercase → `Hospital`.
> 2. `Departments` is plural → `Department`.
> 3. `+Nurse`: a visibility sign belongs to members, not to a class name → `Nurse`.
> 4. `Doctor Trump` is a **person (object)** shown as a class (mistake A) → remove it, or show it in an object diagram as `trump: Doctor`.
> 5. `operate ()` is a **method drawn as a class** → make it an operation `+ operate(patient: Patient): void` of `Doctor`.
>
> **Attributes and syntax** (mistakes E, F, naming)
> 6. Attribute names with **spaces** (`Hospital Name`) and **mixed naming styles** (`number_of_rooms`, `POSTCODE`) → lowerCamelCase: `name`, `numberOfRooms`, `postcode`.
> 7. `number_of_rooms: float`: a count is an `int`.
> 8. `city` and `POSTCODE` as `int`, and not grouped → own class `Address` with `- street: String`, `- postcode: String`, `- city: String`.
> 9. **Everything public** → attributes private.
> 10. `+String ; type` has wrong syntax (type before name, semicolon) → `- name: String`.
> 11. Person's attributes have **no types**.
> 12. `jump(height: int;speed int)`: wrong separator (`;` instead of `,`), missing colon after `speed`, no return type → `+ jump(height: int, speed: int): void`.
> 13. `Build()` has no return type and is uppercase → `+ build(): void`.
>
> **Generalisations** (mistake D)
> 14. `Nurse` inherits from **both** `Doctor` and `Person`: a nurse is not a doctor, and multiple inheritance is not intended → `Nurse` and `Doctor` both inherit only from `Person` (or from `Staff`).
> 15. The arrow **Doctor → Midwife** points the wrong way / is not an "is a" → `Midwife` inherits from `Person` (or `Nurse`), triangle at the superclass.
> 16. A **duplicate `Nurse`** box → one class per name in a package.
> 17. `+age` repeated in Nurse although Nurse inherits it from Person (mistake H) → remove.
> 18. A **dangling line** that ends nowhere → remove or connect.
>
> **Associations and multiplicities**
> 19. hospital — Person is `1..1`: write `1`, and a hospital surely has more than one person on the other end (`1..*`).
> 20. `4 .. 2` is an **invalid range** (lower > upper) → e.g. `2..4`.
> 21. The association label `Text` is a placeholder → a real name ("employs") or none.
> 22. Person — Departments has **no multiplicities**.
>
> **Other**
> 23. `Hospital Name` stored again in Departments (mistake H, redundancy) → navigate the association instead.
> 24. The **empty, unconnected `Building`** class → either model it (Hospital ◆— Building ◆— Room) or remove it.

---

## 9. Exercise 4, task 2: Hotel Management System (my model)

> [!question]- The task text (key sentences)
> A hotel has a name and an address (street, postcode, city). A hotel is associated with persons: staff (working) and guests (staying). Special staff: **managers, receptionists, cleaners**; a manager can also be a receptionist; a cleaner cannot be a receptionist or manager. A hotel consists of **at least 5 rooms**. A cleaner is assigned to **at most 10 rooms**. A guest can be associated with several hotels, can **check in / check out**, has a name and a telephone number, can **update personal details, view booking history, access bills**. A booking assigns a guest to a room **for a specific date**; several guests can share a room on a date. A room consists of **one or more beds**, has a **fixed rate** and is a **billable resource** (create, update, delete a bill). Rooms have a **type** (single, double, suite, deluxe) and a **cleaning status** (clean, being cleaned, needs cleaning). The system gives **real-time availability** of rooms for a date.

> [!example]- My solution as a diagram (Mermaid, renders in Obsidian)
> ```mermaid
> classDiagram
>     direction TB
>     class Hotel {
>         -name: String
>         -address: Address
>         +getAvailableRooms(date: Date) List~Room~
>         +isRoomAvailable(room: Room, date: Date) boolean
>     }
>     class Address {
>         -street: String
>         -postcode: String
>         -city: String
>     }
>     class Person {
>         <<abstract>>
>         -name: String
>         -telephoneNumber: String
>         +updatePersonalDetails(name: String, telephoneNumber: String) void
>     }
>     class Guest {
>         +checkIn(booking: Booking) void
>         +checkOut(booking: Booking) void
>         +viewBookingHistory() List~Booking~
>         +getBills() List~Bill~
>     }
>     class Staff {
>         -staffId: String
>     }
>     class StaffRole {
>         <<abstract>>
>     }
>     class Manager {
>         +assignCleaner(cleaner: Cleaner, room: Room) void
>     }
>     class Receptionist {
>         +createBooking(guests: List~Guest~, room: Room, date: Date) Booking
>     }
>     class Cleaner {
>         +updateCleaningStatus(room: Room, status: CleaningStatus) void
>     }
>     class Room {
>         -number: int
>         -rate: double
>         -type: RoomType
>         -cleaningStatus: CleaningStatus
>         +isAvailable(date: Date) boolean
>     }
>     class Bed {
>         -size: String
>     }
>     class Billable {
>         <<interface>>
>         +createBill(booking: Booking) Bill
>         +updateBill(bill: Bill) void
>         +deleteBill(bill: Bill) void
>     }
>     class Booking {
>         -date: Date
>         -checkedIn: boolean
>         -checkedOut: boolean
>     }
>     class Bill {
>         -amount: double
>         -issueDate: Date
>         -paid: boolean
>     }
>     class RoomType {
>         <<enumeration>>
>         SINGLE
>         DOUBLE
>         SUITE
>         DELUXE
>     }
>     class CleaningStatus {
>         <<enumeration>>
>         CLEAN
>         BEING_CLEANED
>         NEEDS_CLEANING
>     }
>     Person <|-- Guest
>     Person <|-- Staff
>     StaffRole <|-- Manager
>     StaffRole <|-- Receptionist
>     StaffRole <|-- Cleaner
>     Billable <|.. Room
>     Hotel "1" *-- "5..*" Room : consists of
>     Room "1" *-- "1..*" Bed : consists of
>     Hotel "1" o-- "0..*" Staff : employs
>     Staff "1" *-- "1..2" StaffRole : has
>     Cleaner "0..*" -- "0..10" Room : is assigned to
>     Booking "0..*" -- "1" Room : for
>     Booking "0..*" -- "1..*" Guest : of
>     Booking "1" -- "0..1" Bill : billed by
> ```
> Constraint note on `Staff`–`StaffRole` (write it as a UML note in the tool): `{a Staff with a Cleaner role has no other role}`.

> [!example]- Why I modelled it this way (be ready to explain this to the tutor)
> - **Address** is its own class (outsourced attribute group) and the attribute type of `Hotel.address`; a postcode is a `String`.
> - **Person** is abstract with `name` and `telephoneNumber` (the text gives these for guests; staff are persons too, so they are inherited, no redundancy).
> - **"A manager can also be a receptionist"** cannot be modelled with plain subclasses `Manager extends Staff`, `Receptionist extends Staff`, because one object can have only one class. I used **roles**: a `Staff` member has 1 or 2 `StaffRole`s (Manager, Receptionist, Cleaner), and a **constraint** forbids combining Cleaner with another role. A simpler accepted alternative is `Manager` as a subclass of `Receptionist` *if* every manager is a receptionist; the text says "can", so roles fit better. Say which one you chose and why.
> - **Hotel ◆— Room `1` to `5..*`**: rooms are physical parts of exactly one hotel and do not exist in the system without it (composition), at least 5. **Room ◆— Bed `1..*`**: same reasoning.
> - **Hotel ◇— Staff** (aggregation): staff are members of the hotel but exist as persons without it. A plain association would also be fine.
> - **Cleaner — Room `0..10`**: "assigned to a maximum of 10 rooms". The other end `0..*`: a room may have several or no cleaners.
> - **Booking** is a class of its own (an association with attributes: a guest, a room **and a date**). One booking is for exactly one room and one date and for `1..*` guests (several guests share a room). A guest has `0..*` bookings, so "a guest can be associated to multiple hotels" follows **via the bookings** (no extra Guest–Hotel line, which would be redundant, mistake H). If you want guests registered at a hotel without a booking, add `Guest "0..*" -- "1..*" Hotel`.
> - **Billable** is an «interface» realised by Room (dashed line, hollow triangle), because "a room is a billable resource which has the capability to create, update and delete a bill". A booking produces at most one bill.
> - **RoomType** and **CleaningStatus** are «enumeration»s (mistake F: every complex type is defined).
> - **Availability**: `Room.isAvailable(date)` checks whether a booking exists for that date; `Hotel.getAvailableRooms(date)` asks each room. Guest operations come straight from the text (check in/out, update details, booking history, bills).

---

## ✍️ Practice (answers hidden)

> [!question]- 1. Write the attribute "the postcode of an address, visible only inside the class" and the operation "public, books a room for a date, returns the booking".
> `- postcode: String` and `+ bookRoom(room: Room, date: Date): Booking`.

> [!question]- 2. Put in order of strength and give the keyword: aggregation, dependency, composition, association.
> Dependency (using) < association (knowing) < aggregation (grouping) < composition (owning).

> [!question]- 3. Which relationship? (a) Car and Engine (b) Playlist and Song (c) Order and Customer (d) Invoice and PdfPrinter used once in `print()` (e) Student and Person
> (a) composition if the engine is considered a part that does not exist separately in the system, otherwise aggregation; (b) **aggregation**: songs exist without the playlist and can be in many playlists; (c) **directed association** Order → Customer; (d) **dependency** `«use»`; (e) **generalisation**, triangle at Person.

> [!question]- 4. Read the multiplicity: `Company 1 ——— 1..* Employee`.
> Each company has at least one employee; each employee works for exactly one company.

> [!question]- 5. Apply Abbott: "A **customer** **must be** registered. Every **premium** customer **is a** customer. A customer **has** an **account** and can **transfer** money. **Anna** is a customer."
> Customer, Account → classes; "must be registered" → constraint; premium → attribute or subclass `PremiumCustomer` ("is a" → generalisation); "has" → association (not composition: the account is not a physical part); transfer → operation `+ transfer(amount: double, target: Account): void` on Account or Customer; Anna → an **object**, not a class.

> [!question]- 6. What is wrong with: `class Rooms`, `+ room_number`, `calculateAndPrintBill()`, `Manager` with 14 associations?
> Plural class name (B); no visibility rule for attributes, snake_case, no type, repeats the class name (E, naming); two responsibilities in one method (SRP: split); kitchen-sink class (G).

> [!question]- 7. When is an object diagram the right choice instead of a class diagram?
> To show a **snapshot** of concrete instances and their links at one moment (e.g. `maritim: Hotel` with `room101: Room`), for example to check that multiplicities make sense. Mixing objects into a class diagram is mistake A. See [[SE 04 UML Behaviour Diagrams]].

> [!question]- 8. For your smart glasses app: name 5 domain classes and 2 relationships.
> Depends on your idea. Example for a museum guide app: `Visitor`, `Exhibit`, `Tour`, `Annotation`, `Language`; `Tour "1" o-- "1..*" Exhibit` (aggregation: exhibits exist outside a tour), `Exhibit "1" *-- "0..*" Annotation` (composition: an annotation belongs to one exhibit). Check against [[#7. The lecturer's 8 most popular mistakes|§7]].

## ✅ Can I…?
- [ ] draw a class box with correct attribute and operation syntax, visibility and types
- [ ] give the visibility table (+ # ~ -)
- [ ] name the 4 relationship strengths with notation, meaning and a code example, plus generalisation and realisation
- [ ] read and write multiplicities, and spot invalid ones
- [ ] list the 6 OOA steps and apply Abbott's heuristics to a text, including the traps (proper names, "has")
- [ ] apply the naming rules for classes, attributes and methods
- [ ] check a diagram against the 8 popular mistakes (A–H)
- [ ] model the hotel system and justify each relationship

## 🔗 Sources
Slides: [SWEA_2026_3.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/SWEA_2026_3.pdf) · [class_diagram_wrapup.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/class_diagram_wrapup.pdf) · [UMLNotationSummary.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/UMLNotationSummary.pdf) · Exercise 4 · Previous: [[SE 02 Requirements Engineering]] · Next: [[SE 04 UML Behaviour Diagrams]] · Checklist: [[SE UML Notation and Mistakes]] · Report: [[SE Report Skeleton]] · Plan: [[00 SWE-A Plan]]
