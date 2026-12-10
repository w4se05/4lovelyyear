---
title: UML notation for the 4 report diagrams on one page, plus the check-before-you-submit lists
course: SWE-A (Software Engineering – Analysis)
type: practice
up: "[[00 SWE-A Plan]]"
tags:
  - se
  - practice
  - uml
---

# SE UML Notation and Mistakes

> [!info] How to use this
> - Keep this open **while drawing** in MagicDraw / draw.io, and run the matching **checklist** before you mark a diagram as done in [[SE Report Skeleton]].
> - The explanations and examples are in the notes: use case → [[SE 02 Requirements Engineering]], class → [[SE 03 UML Class Diagrams and Object-Oriented Analysis]], activity, sequence, state, object → [[SE 04 UML Behaviour Diagrams]].
> - Every mistake your tutor marks in your diagrams: add it to the **"My own mistakes"** list at the bottom, so you never make it twice.

---

## 1. Use case diagram

| Element | Notation | Rule |
|---|---|---|
| Actor | stick figure with a role name (Cyclist, Admin, GPS Service) | **outside** the system boundary; a role, not a person's name |
| System boundary | rectangle with the system name | all use cases inside |
| Use case | ellipse, **verb + object** ("Start navigation") | a goal of the actor, not a screen or a step |
| Association | solid line actor — use case | no arrowheads needed |
| `«include»` | dashed arrow **from base to included** | the included behaviour **always** happens (e.g. "Pay" includes "Authenticate") |
| `«extend»` | dashed arrow **from extension to base** | **optional / conditional** behaviour, with extension point and condition |
| Generalisation | solid line, hollow triangle at the general actor / use case | "Premium user is a User" |

> [!warning] Use case checklist
> - [ ] system boundary drawn and named; actors outside
> - [ ] every use case is a verb phrase and appears in the requirements spec (same ID / name)
> - [ ] `«include»` arrow points to the included use case; `«extend»` arrow points to the base
> - [ ] no flow / sequence shown (no arrows between use cases except include / extend / generalisation)
> - [ ] each use case has a textual description (template with the 9 fields)

## 2. Class diagram

| Element | Notation |
|---|---|
| Class | box: **Name** / attributes / operations; name singular UpperCamelCase |
| Attribute | `- name: Type` (`- postcode: String`, `- rooms: Room[*]`) |
| Operation | `+ name(param: Type, param2: Type): ReturnType` (`void` if nothing) |
| Visibility | `+` public · `#` protected · `~` package · `-` private |
| Static | underlined · Abstract: *italics* or `{abstract}` · Interface: `«interface»` · Enum: `«enumeration»` |
| Dependency | dashed line, open arrow to the used class, `«use»` |
| Association | solid line; arrow = navigable direction; name in the middle, roles at the ends |
| Aggregation | solid line, **hollow ◇ at the whole** (parts live on) |
| Composition | solid line, **filled ◆ at the whole** (parts die with the whole, 1 owner) |
| Generalisation | solid line, **hollow △ at the superclass** |
| Realisation | dashed line, hollow △ at the interface |
| Multiplicity | `1`, `0..1`, `*` / `0..*`, `1..*`, `n..m`, at **both ends** |

> [!warning] Class diagram checklist (the lecturer's mistakes A–H + syntax)
> - [ ] **A** only classes (no objects like `trump: Doctor`, no actors, no use cases)
> - [ ] **B** names: singular nouns, UpperCamelCase, no spaces, unique
> - [ ] **C** diamonds only for real whole–part; composition only with lifetime dependency
> - [ ] **D** every generalisation passes "every X is a Y"; triangle at the superclass; no multiple inheritance
> - [ ] **E** visibility on every attribute and operation
> - [ ] **F** every non-simple type (Address, RoomType) is its own class or enum in the diagram
> - [ ] **G** no kitchen-sink class with associations to everything
> - [ ] **H** nothing stored twice (inherited attributes not repeated; references shown as associations, not also as attributes)
> - [ ] attributes `name: Type`, operations `name(p: T, q: U): R` with commas, colons and a return type
> - [ ] multiplicity at **both** ends of every association; ranges valid (`2..4`, never `4..2`)
> - [ ] attribute and operation names lowerCamelCase, no abbreviations, operations are verbs
> - [ ] same class and operation names as in your sequence diagram
> - [ ] **light mode** export, readable font size

## 3. Activity diagram

| Element | Notation |
|---|---|
| Start / end | ● initial node · ◉ activity final · ⊗ flow final |
| Action | rounded rectangle, verb + object ("Scan barcode") |
| Decision / merge | ◇ with guards `[in stock]` / `[else]` on outgoing flows · ◇ to join the paths again |
| Fork / join | thick bar: split into parallel flows / wait for **all** |
| Swim lanes | partitions named by actor or system part |
| Object node | rectangle (Order, Invoice) |

> [!warning] Activity diagram checklist
> - [ ] exactly one start; every path reaches an end
> - [ ] every decision has guards that are complete and exclusive, and a **merge** afterwards
> - [ ] every fork has a **join** before work that needs both results
> - [ ] swim lanes when more than one actor / component is involved
> - [ ] the flow matches the main and alternative flows of the use case it describes

## 4. Sequence diagram

| Element | Notation |
|---|---|
| Actor | stick figure on the **left**, starts the interaction |
| Lifeline | box `name : Class` + dashed vertical line; ordered by first activity |
| Activation | thin rectangle while the object executes |
| Synchronous call | solid line, **filled** arrowhead, labelled `operation(args)` |
| Asynchronous | solid line, **open** arrowhead |
| Reply | **dashed** line, open arrowhead, labelled with the value |
| Create | dashed arrow `«create»` to the **head** of the new lifeline |
| Destroy | `«destroy»` + ✕; nothing below the ✕ |
| Self call | arrow back to the same lifeline |
| Fragments | `alt [g] / [else]`, `opt [g]`, `loop [g]`, `par`, `break`: always with guards |

> [!warning] Sequence diagram checklist
> - [ ] the actor is a stick figure, on the left; no methods called *on* the human actor
> - [ ] every message to an object is an **operation that exists in the class diagram** (same name and parameters)
> - [ ] calls solid, replies dashed; synchronous vs. asynchronous chosen on purpose; one style throughout
> - [ ] every activation starts with an incoming message
> - [ ] `alt`, `opt`, `loop` have guards; messages that belong to a branch are inside it
> - [ ] nothing continues after a ✕; numbering (if used) is continuous
> - [ ] it shows **one scenario** of a use case (name it in the caption)

## 5. State machine and object diagram (extras)

- **State machine**: ● initial → states (rounded boxes, adjectives / "being …") → ◉ final. Transition label **`trigger [guard] / action`**. Composite state = state with substates and its own initial state. One active state at a time; transitions take no time.
- **Object diagram**: <u>`name : Class`</u> underlined, attribute **values** `= …`, links without multiplicities, no operations.

## 6. The text under every diagram

> [!example] Guiding questions for the description (½–1 page per diagram, in your own words)
> 1. **What** does the diagram show, and which requirement IDs / use cases does it cover?
> 2. **Walk through** it: start at the actor or the central class and explain the elements in a sensible order.
> 3. **Why** did you model it this way: the 2–3 decisions a reader might question (composition vs. aggregation, role classes, include vs. extend, sync vs. async)?
> 4. **What was left out** on purpose (scope of the analysis model)?
> 5. **How** does it connect to the other diagrams (same classes, same operation names)?

---

## 7. My own mistakes (fill in from tutor feedback)

| Date | Diagram | What the tutor marked | Rule for next time |
|---|---|---|---|
| | | | |
| | | | |

## 🔗 Links
[[SE 02 Requirements Engineering]] · [[SE 03 UML Class Diagrams and Object-Oriented Analysis]] · [[SE 04 UML Behaviour Diagrams]] · [[SE Report Skeleton]] · [[00 SWE-A Plan]]
