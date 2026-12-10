---
title: UML Behaviour Diagrams (explained from zero)
aliases:
  - SE 04 Clueless
course: SWE-A (Software Engineering – Analysis)
code: SE 04
type: clueless
companion-to: "[[SE 04 UML Behaviour Diagrams]]"
assumes: SE 01–03, original and Clueless versions
up: "[[00 SWE-A Plan]]"
prev: "[[SE 03 UML Class Diagrams and Object-Oriented Analysis - Clueless]]"
next: "[[SE 05 Software Process Models - Clueless]]"
tags:
  - se
  - clueless
---

# SE 04 — UML Behaviour Diagrams, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[SE 04 UML Behaviour Diagrams]]
> **Assumes you know:** SE 01–03, especially SE 03: classes, objects, attributes, operations, multiplicities, and the hotel model.
>
> 1. Read **[[#0. New tools for this lecture|§0]]** first: static vs. dynamic, method calls and parallelism, the Java needed for the Ark exercise, and how to read the Mermaid diagram code.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[SE 03 UML Class Diagrams and Object-Oriented Analysis - Clueless]] · Next: [[SE 05 Software Process Models - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Static vs. dynamic
- **Static** = what exists and how it's connected, frozen in time. The class diagram (SE 03) is static.
- **Dynamic** = what **happens** over time: steps, messages, changes. **Behaviour diagrams** show the dynamic side.
- A **scenario** is one particular run through a use case ("the customer withdraws 50 € and the balance is enough").

### 0.2 Calls, parallelism, states
- A **method call** (or **message**) is one object asking another to do something (SE 03: operations).
  - **Synchronous:** the caller **waits** for the answer, like a phone call.
  - **Asynchronous:** the caller sends the message and **carries on without waiting**, like a text message.
- **Parallel** (or **concurrent**) = happening at the same time.
  - Inside one program, a **thread** is a separate line of execution that lets the program do several things at once.
  - Two different people working at the same time are also parallel.
- A **state** is a situation an object is in for a while ("Paid", "Being translated").
  - An **event** is something that happens at one instant ("payment received").
  - A **transition** is the switch from one state to another, caused by an event.
- A **guard** is a condition written in square brackets, `[balance ≥ amount]`: the path is only taken if it's true.

### 0.3 The Java you need for the Ark exercise (§3.2)

| Java | Read it as |
|---|---|
| `new ElephantPair()` | create a new ElephantPair object |
| `ElephantPair elephant = …` | …and call it `elephant` |
| `ark.addAnimal(elephant)` | call the operation `addAnimal` on `ark`, with `elephant` as the input |
| `public void …`, `double` | usable by everyone; gives back nothing; a decimal number (SE 03 [[#0. New tools for this lecture\|§0]]) |
| `null` | "nothing": no object at all |
| `throw new IllegalStateException("The ark is full.")` | stop right here with an error message |
| `animals[animalCount++] = animal` | store the animal in the next free slot of the list `animals`, then raise the counter by 1 |
| `for (int i = 0; i < animalCount; i++) { … }` | repeat for i = 0, 1, 2, … as long as i is below animalCount |
| `totalWeight += x` | add x to totalWeight |
| `return totalWeight` | give back the result |
| `System.out.print(x)` | print x in the console (the program's text window). Printing an object makes Java call its `toString()` operation, which turns the object into text |
| `Files.writeString(Path.of("Ark.txt"), text, UTF_8)` | write the text into a file called Ark.txt. UTF-8 is the standard way of storing letters as bytes |
| **constructor**, `super(12_000.0)` | the special operation that sets up a new object. `super(…)` hands a value to the superclass's constructor; the `_` in `12_000.0` only separates the digits |

### 0.4 Reading the Mermaid code in the original
The original draws its diagrams with **Mermaid**, a tool that turns typed text into pictures ([[SE 03 UML Class Diagrams and Object-Oriented Analysis#6. Domain model vs. design model, tools|SE 03 §6]]). The symbols:

**Sequence diagrams:**
- `actor User` = a stick figure; `participant ark as ark : Ark` = a lifeline box, with the label after `as`;
- `A->>B: text` = a solid arrow with a filled head: a **synchronous call**;
- `A-->>B: text` = a dashed arrow: a **reply**;
- `A-)B: text` = an open arrowhead: an **asynchronous** message;
- a `+` or `-` right after the arrow (`->>+`, `-->>-`) starts or ends the receiver's **activation box**; `deactivate sys` ends one explicitly;
- `loop [...]`, `alt [...] … else [...]`, `opt [...]`, each closed by `end` = **combined fragments** ([[#3. Sequence diagrams|§3]]).

**State diagrams:**
- `[*]` = the start (on the left of an arrow) or the end (on the right);
- `A --> B : label` = a transition from A to B;
- `state X { … }` = a composite state containing substates.

**Flowcharts** (used to approximate activity diagrams):
- `((●))` and `((◉))` = round start and end nodes;
- `[text]` = a step;
- `{text}` = a diamond (decision);
- `{{merge}}` and `[[fork]]` = shapes standing in for the merge diamond and the fork/join bars;
- `-- "[denied]" -->` = an arrow labelled with a guard.

---

## The two opening boxes, decoded
- **Big picture:** the class diagram shows the **static** structure; **behaviour diagrams** show the **dynamic** side. Each answers a different question:

| Diagram | The question | In your project, it usually comes from… |
|---|---|---|
| **Use case** (SE 02) | **Who** can do **what** with the system? | the functional requirements |
| **Activity** | In which **order** do things happen, with decisions and parallel steps? | one use case's flow, or a business process |
| **Sequence** | Which objects send which **messages** to each other, and in which order? | one scenario of a use case, using your classes |
| **State machine** | Which **states** does one object pass through, and which events change them? | an object with a lifecycle (an order, a session, a device) |

- Two more **structure** diagrams appear here as well: the **object diagram** (a snapshot of objects, [[#1. Object diagrams|§1]]) and the **package diagram** (groups of classes, [[#5. Package diagrams (a preview of the design course)|§5]]).
- Modelling is **iterative** (done in rounds): drawing a sequence diagram often reveals missing classes or operations, which you then add to the class diagram.
- All diagrams must be **consistent**: the same class and operation names everywhere.
- **Project and exercise focus:**
  - For the report, each person needs **at least 4 UML diagrams: use case, class, activity and sequence**. A state machine diagram is a good extra.
  - **Exercise 5:** find the mistakes in a sequence diagram, and draw sequence diagrams of a small Java program, the "Ark". ⚠️ The box says "§4.5" and "§4.6", but in this note those tasks are **[[#3.1 Exercise 5, task 1 the mistakes in the bank sequence diagram, decoded|§3.1]] and [[#3.2 Exercise 5, task 2 the Ark program, decoded|§3.2]]**.
  - **Exercise 6:** prepared questions ([[#7. Exercise 6, prepared questions, decoded|§7]]), and a full model of a translation service: activity, class, sequence and state machine diagrams ([[#6. Exercise 6, in-class task the translation service, decoded|§6]]).

---

## 1. Object diagrams
- An **object diagram** is a **snapshot**: which objects exist at **one moment**, the **values** of their attributes, and the **links** between them.
- The class diagram shows what **can** exist; the object diagram shows what **does** exist at that moment.

**The comparison table, decoded:**

| | Class diagram | Object diagram |
|---|---|---|
| Name | `Hotel` | <u>`maritim : Hotel`</u>: the object's name, a colon, its class, **all underlined**. An object without a name: <u>`: Room`</u> |
| Attributes | `- name: String` (the **type**) | `name = "Maritim"` (the concrete **value**, with `=`) |
| Operations | listed | **none** (they're already in the class) |
| Lines | associations, with multiplicities | **links** between concrete objects, with no multiplicities (each link joins exactly two objects) |

**Uses:** explaining a tricky class diagram with an example, or checking that its multiplicities make sense. **Never** mix objects into a class diagram (mistake A of SE 03).

---

## 2. Activity diagrams
- An activity diagram shows the **flow from one activity to the next**: the dynamic side of a process or a use case.
- It starts at a **pre-condition** (the initial node), usually takes some **input from an actor** as its first step, models the activities, and ends at a **post-condition** (the final node).

**The notation, decoded:**

| Element | Looks like | Meaning |
|---|---|---|
| Initial node | ● a filled circle | the start |
| Activity / action | a rounded rectangle | something that is done, named verb + object: "Check availability" |
| Control flow | an arrow | what comes next |
| **Decision** | ◇ a diamond: one arrow in, several out | a choice (like "if"). Each outgoing arrow carries a **guard** `[condition]`. More than two options are allowed. The guards must be **complete** (one always applies) and **exclusive** (never two at once) |
| **Merge** | ◇ a diamond: several arrows in, one out | the alternative paths **come together again** after a decision |
| **Fork** | a thick black bar: one arrow in, several out | the following activities run **in parallel** |
| **Join** | a thick black bar: several arrows in, one out | **waits until all** the parallel paths are finished |
| Activity final | ◉ a circle with a filled circle inside | the **whole** activity ends |
| Flow final | ⊗ a circle with a cross | only **this path** ends; others carry on |
| Partitions (**swim lanes**) | named vertical or horizontal strips, like lanes in a pool | **who** does each activity (Customer, System, Contractor) |
| Object node | a rectangle | a thing passed along between activities (an Order, an Invoice) |

**The warning box, decoded:**
- Every **decision** must be closed again by a **merge**; otherwise the flows "hang in the air".
- Every **fork** needs a matching **join** before any step that needs both results.
  - The car-rental example: *prepare the car* and *prepare the rental agreement* run in parallel (fork); the **join** waits for **both** before *hand over the car*.
- Don't confuse them: at a decision, **one** path is taken; at a fork, **all** paths are taken at the same time.
- Normal program code runs in a straight line. Parallelism appears when processes split up, threads are used, or different people work at the same time.

A made-up car-rental flow with both pairs. Mermaid has no real activity-diagram shapes, so the bars appear as boxes:
```mermaid
flowchart TD
    start((●)) --> A[Receive rental request]
    A --> D{Car available?}
    D -- "[no]" --> W[Put customer on waiting list]
    D -- "[yes]" --> F[[fork]]
    F --> P1[Prepare the car]
    F --> P2[Prepare the rental agreement]
    P1 --> J[[join]]
    P2 --> J
    J --> H[Hand over the car]
    H --> M{{merge}}
    W --> M
    M --> stop((◉))
```

---

## 3. Sequence diagrams
A sequence diagram shows the **flow of events** as **messages** between actors and objects, **in time order**. A message between objects is usually a **method call** ([[#0.2 Calls, parallelism, states|§0.2]]).

**The parts, decoded:**
- **Lifelines:** each participant is a box at the top (`object : Class`) with a dashed line hanging down.
  - Participants are placed left to right in the order they **first become active**.
  - The **actor** who starts everything stands on the **far left**.
- **Time runs downwards**: read from the top left. The diagram shows the **order** of events, not how **long** they take.
- **Activation box** (also called "focus of control"): a thin rectangle on a lifeline, for as long as that object is busy.
- **A human actor has no methods.** You never "call" a person. The system answers them with a return or display message.
- The typical shape is a sideways pyramid (a "wedding cake"): calls go deeper to the right, and the answers come back to the left.

**The message types, decoded:**

| Message | Arrow | Meaning |
|---|---|---|
| **Synchronous call** | solid line, **filled** arrowhead ➜ | the sender **waits** for the answer (a normal method call) |
| **Asynchronous call** | solid line, **open** arrowhead → | the sender does **not** wait (an event, a notification) |
| **Reply / return** | **dashed** line, open arrowhead ⇠ | the answer, labelled with the value returned. If nothing is returned (`void`), the reply is understood and only drawn for clarity |
| **Create** | dashed arrow labelled `«create»`, pointing at the **head** of the new lifeline | the new object's lifeline starts lower down, at the moment it's created |
| **Destroy** | a message labelled `«destroy»`; the lifeline ends in an **✕** | after the ✕ the lifeline **must not continue** |
| **Self-message** | an arrow from a lifeline back to itself | the object calls one of its own operations |

Messages can be **numbered** (1, 2, 3, …) and are labelled like method calls: `getWeight(): double`, `addAnimal(elephant)`.

**Combined fragments, decoded.** A fragment is a box drawn around some messages, with an **operator** in its top-left corner:

| Operator | Meaning | Like this in code |
|---|---|---|
| `alt` | alternatives: sections separated by a dashed line, **each with a guard** (`[balance ≥ amount]`, `[else]`) | if / else |
| `opt` | optional: runs only if its guard is true | if, with no else |
| `loop` | repeats as long as its guard is true: `loop [i < animalCount]` | for / while |
| `par` | the sections run in parallel | threads |
| `break` | if the guard is true, run this, then leave the surrounding fragment | break / an error |
| `neg` | an interaction that must **not** happen | |
| `assert` | the **only** valid interaction | |

Every `alt`, `opt` and `loop` needs a **guard** in square brackets.

A tiny made-up example with `alt`, to see the parts together:
```mermaid
sequenceDiagram
    actor Customer
    participant atm as atm : ATM
    participant bank as bank : BankServer
    Customer->>+atm: withdraw(50)
    atm->>+bank: checkBalance(50)
    bank-->>-atm: ok / not ok
    alt [balance ≥ amount]
        atm-->>Customer: cash
    else [else]
        atm-->>Customer: "insufficient funds"
    end
    deactivate atm
```

### 3.1 Exercise 5, task 1: the mistakes in the bank sequence diagram, decoded
The original lists 18 mistakes (its own solution; there's no official one):

| # | What's wrong | The rule |
|---|---|---|
| 1 | the actor is drawn as a box | actors are stick figures (or boxes marked «actor») |
| 2 | an unnamed stick figure that's never used | remove it, or give it a role and messages |
| 3 | lifeline names in mixed styles | one style everywhere: `name : Class` |
| 4 | message 1 `startApp` is dashed, like a reply | calls are **solid** lines |
| 5 | message 3 has an open (asynchronous) arrowhead, though the sender waits for the result; also the typo `Adress` | waiting = synchronous = a **filled** arrowhead; `Address` |
| 6 | the arrowhead styles change throughout | one style per message type |
| 7 | message 9 `stopApp` is drawn as a reply | it's a call: solid line |
| 8 | message 8 has no label | every message needs a label |
| 9 | the numbering jumps to "16" instead of 6 | consecutive numbers |
| 10 | `«destroy»` is written on the `startServer` call | starting isn't destroying |
| 11 | the app is destroyed (✕), but its lifeline continues below | nothing may happen after the ✕ |
| 12 | the bank server is destroyed **inside** the alt fragment, but used again afterwards | a destroyed object can't be used |
| 13 | the alt fragment has no guards | e.g. `[PIN correct]` / `[else]` |
| 14 | message 5 lies **outside** the alt fragment, though it belongs to one of its branches | put it inside that branch |
| 15 | the loop has no guard | add the repeat condition |
| 16 | the Receiver has an activation box with no incoming message | something must call it first |
| 17 | nothing connects the server to the Receiver | the message that triggers the Receiver is missing |
| 18 | a stray line that isn't a message | remove it |

### 3.2 Exercise 5, task 2: the Ark program, decoded

**What the code does** (using [[#0.3 The Java you need for the Ark exercise (§3.2)|§0.3]]):
- **Main** creates three objects: `elephant` (an ElephantPair, weight 12 000.0), `giraffe` (a GiraffePair, weight 1 600.0) and `ark` (an Ark with room for 10 pairs).
- It adds the elephants and prints the ark, then adds the giraffes and prints the ark again. Each print makes Java call `ark.toString()`.
- It prints the total weight, 13600.0, and finally writes the ark's text into the file `Ark.txt`.
- **`addAnimal`**:
  - if no animal was given (`null`), stop with an error;
  - if the ark is full (the count equals the capacity), stop with "The ark is full.";
  - otherwise, store the animal in the next free slot and raise the count by 1.
- **`getTotalWeight`** starts at 0.0, adds the weight of each animal on board, and gives back the sum.
- **`toString`** goes through the animals and joins their species names into one text.
- The exercise sheet uses German names: **Arche** = Ark, **Giraffen** = GiraffePair, **Elefanten** = ElephantPair.

**Diagram 1 (the main program), decoded:**
- Participants: the User (an actor), Main, and the three objects.
- Messages 2–4 create the objects («create»).
- Messages 5 and 7 call `addAnimal`; each returns `void`.
- Messages 6 and 8 call `toString()`, which in turn asks each animal for its species. **6.1**, **8.1** and **8.2** are numbered as **sub-steps** of 6 and 8 because they happen inside those calls.
- Message 9 `getTotalWeight()` returns 13600.0. Message 10 gets the text, and 11 (a self-message) writes it to the file.
- The final reply goes to the User: the console output and Ark.txt.
- **Advice for drawing it in your UML tool:**
  - draw the «create» messages as **dashed arrows to the head** of each new lifeline, so the lifelines start lower down;
  - the program's end can be shown by the reply to the actor;
  - printing via `System.out` can be left out, or shown as messages to a `System.out` lifeline. The points are for the calls to your own objects;
  - if space is short, you may shorten steps 6 and 8, in the style of diagram 2.

**Diagram 2 (`getTotalWeight` in detail), decoded:**
- The code's `for` loop becomes a **`loop` fragment** with the guard `[i < animalCount]`.
- Inside it, an **`alt`** fragment shows which object receives the `getWeight()` call: the elephants or the giraffes.
- **Why `alt`, when the code has no "if"?**
  - The code simply calls `animals[i].getWeight()`, and Java automatically runs the version belonging to whichever object is actually in that slot. This is called **dynamic dispatch**.
  - The sheet asks for "conditions" and for messages to Giraffen and Elefanten, so the `alt` (with guards naming the type of `animals[i]`) makes the receiver visible.
  - Say this in one sentence when you present it.
- `getWeight()` is inherited from the superclass `AnimalPair`. The weights come from the constructors: `super(12_000.0)` and `super(1_600.0)`.
- The elephants were added first, so the loop runs twice: 12 000 + 1 600 = **13 600.0**.

---

## 4. State machine diagrams
- A state machine diagram shows the **states** of **one** object (or module, or system) and the **transitions** between them. It's a **finite state machine**: a fixed list of states.
- **Exactly one state is active** at any moment (per **region**, i.e. per independent part of the machine).
- **Events** trigger the transitions. An event that makes no sense in the current state is simply **ignored**.
- Transitions take **no time**. If something takes time, it's a **state** itself ("Being cleaned").

**The notation, decoded:**
- **Initial pseudo-state** ●, with an arrow to the first state ("pseudo" because nothing is ever *in* it). **Final state** ◉: that region (or the whole machine) is finished.
- **State**: a rounded box with a name, usually an adjective or "being …": `Open`, `Paid`, `Being translated`. It can list internal activities:
  - `entry / …` = done on entering the state;
  - `do / …` = done while in it;
  - `exit / …` = done on leaving it.
- **Transition**: an arrow labelled **`trigger [guard] / action`**. Example: `pay(amount) [amount ≥ total] / sendReceipt()` reads "when a payment arrives, and it covers the total, send a receipt (and change state)":
  - **trigger** = the event that starts the transition;
  - **guard** = the condition; the transition only happens if it's true;
  - **action** = what is done during the change.
- **Composite state**: a state that contains **substates**, with its own initial state inside.
  - It groups related substates under one bigger state and keeps the model tidy.
  - A transition **out of** the composite state leaves it from **whichever** substate is active.

**The examples, decoded:**
- A smart-glasses session has the state **Navigating**, with the substates `Calculating route` → `Guiding` ⇄ `Rerouting` (⇄ = there and back).
  - The single transition `stopNavigation` leads from Navigating to `Idle`, from **any** of its substates. You don't need three separate arrows.
- A phone call in state `Connected` has the substates `Talking` ⇄ `On hold`.

---

## 5. Package diagrams (a preview of the design course)
- A **package** is a named container, drawn like a folder with a tab, that groups related classes. Other names for the idea: module, library, folder.
- **Dashed arrows** between packages show **dependencies**: this package uses that one.
- Each package is its own **namespace** (a separate naming area): two packages may each contain a class called `Item` without a clash. Packages can be **nested** inside each other.
- Example: a car-rental system with the packages `Payment`, `Rental` and `Invoice`.
- "SWE-D" is the follow-up course on design, where packages matter more.

---

## 6. Exercise 6, in-class task: the translation service, decoded

### The requirement, in steps
1. A customer sends a translation order to the system; the system stores it and notifies a contractor (a freelance translator).
2. If the contractor **denies** the order, the system sends the request to **another** contractor.
3. The contractor who accepts picks up the document, translates it, and sends the translation back.
4. The system sends the translated document to the customer, and sends an invoice.

### 1) The activity diagram, decoded
- In the UML tool, use **swim lanes** for Customer, System and Contractor; a **decision + merge** for accept/deny; and a **fork + join** at the end. (The Mermaid flowchart only approximates this.)
- **The deny loop:** "denied" → "select another contractor" → back to a **merge** placed just before "notify contractor". A decision's paths must always be merged again.
- **The ending:** sending the document and sending the invoice don't depend on each other, so a **fork/join** fits. Doing them one after the other is also correct, if you say so.
- **Optional extra:** a guard `[no contractor left]` → "inform customer" → a flow final.

### 2)–5) Nouns, actors, classes, interactions, decoded
- **Nouns** in the text (Abbott, SE 03): customer, translation order, system, order, contractor, request, document, translation, translated document, invoice.
- **Actors** (outside the system): **Customer** and **Contractor**. "System" is the system itself, not a class.
- **Classes:**
  - `Customer` and `Contractor`: actors whose data the system must store also become classes;
  - `TranslationOrder`: "order" and "request" are the same thing, so they become one class;
  - `Document`: the original and the translation can be one class with a language attribute (two objects of it);
  - `Invoice`.
- **Interactions:**
  - the customer **creates** an order, and **receives** the translated document and the invoice;
  - the system **notifies** a contractor about an order;
  - the contractor **accepts or denies** it, **picks up** the source document, and **uploads** the translation;
  - the order **produces** an invoice.

### 6)–8) The class diagram, decoded
- **Customer:** name, e-mail; can place an order (giving a document and the target language), and receive the translation and the invoice.
- **Contractor:** name, a list of the languages they work in; can be notified, accept an order (giving back true/false), pick up a document, and send a translation.
- **TranslationOrder:** an ID, the source and target languages, the date, and a **status**; can be assigned a contractor, and have its status set.
- **Document:** a file name, a language, a word count. **Invoice:** a number, an amount, an issue date; can be sent to a customer.
- **OrderStatus** (an enumeration): RECEIVED, OFFERED, ACCEPTED, IN_TRANSLATION, TRANSLATED, DELIVERED, INVOICED, CANCELLED.
- **The relationships, read aloud:**
  - a customer places 0 or more orders; each order belongs to exactly 1 customer;
  - a contractor works on 0 or more orders; each order has **0 or 1** contractor (none until someone accepts);
  - each order **owns** (composition) exactly 1 source document and 0 or 1 translation;
  - each order is billed by 0 or 1 invoice.
- The same `OrderStatus` reappears in the state machine below: that's the **consistency between diagrams** the lecture asks for.

### 9) The sequence diagram, decoded
1. The customer sends the order (message 1). The system creates a `TranslationOrder` object (2) and stores it (3, a self-message).
2. A **loop** runs as long as the order isn't accepted and a contractor is available:
   - the system **notifies** a contractor (4). This is **asynchronous** (`-)`): the system doesn't sit waiting for a human;
   - the contractor answers (5);
   - if they denied (an **opt** fragment), the system selects the next contractor (6).
3. The contractor picks up the document (7, with the document as the reply) and sends the translation (8). The system sets the order's status to TRANSLATED (9).
4. The system delivers the translation (10) and the invoice (11) to the customer, again asynchronously.

- Messages **to actors** are deliveries or notifications, not method calls on a person ([[#3. Sequence diagrams|§3]]).
- The rule "denied → another contractor" becomes a **loop** with a guard (or an `alt` inside a loop).
- The lifeline `: TranslationSystem` stands for the whole system. In a finer design it would be a controller class ([[SE 01 Introduction and Motivation#3. Phases, analysis and design|SE 01 §3]]).

### 10) The state machine of the order, decoded
- The start: the event `sendOrder` leads to **Received**, with the action "store order".
- **Received** → **Offered** when the contractor is notified.
- In **Offered**, the event `deny` can lead to two places:
  - `[another contractor available]` → back to **Offered** itself, with the action "notify the next contractor". An arrow from a state back to itself is a **self-transition**;
  - `[no contractor left]` → **Cancelled**, with the action "inform the customer".
- `accept` → **InProgress**, a **composite state** with the substates `DocumentPickedUp` → `InTranslation` ("start translation").
- Then: **Translated** (translation received) → **Delivered** (document sent) → **Invoiced** (invoice sent) → end. Cancelled also leads to the end.
- All the labels follow `trigger [guard] / action`, and InProgress also answers prepared question 5.

---

## 7. Exercise 6, prepared questions, decoded
1. **Three scenarios where parallelism is crucial:**
   - a **web server** handling many users' requests at the same time;
   - **real-time / embedded** systems: smart glasses reading the camera, eye-tracking and gyroscope sensors while drawing the AR overlay;
   - **order processing**: checking the payment and reserving the stock in parallel, or downloading files while the screen stays responsive.
   - Also: parallel computing (image processing, training AI models), and the car rental's "prepare the car ∥ prepare the contract" (∥ = in parallel).
2. **Parallelism in activity diagrams** → a **fork** where the parallel activities start, and a **join** that waits for **all** of them ([[#2. Activity diagrams|§2]]).
3. **Java's switch-case** (a statement choosing one of several cases, e.g. by weekday):
   - one **decision node** with **one outgoing arrow per case**, each with a guard (`[day == MONDAY]`, `[day == TUESDAY]`, …), plus `[else]` for the `default` case;
   - all branches meet again in **one merge node**;
   - **fall-through** (when a case has no `break`, Java carries on into the next case's code) would be an arrow from one case's activity into the next case's activity.
4. **After a decision branch** → **a merge is required** ([[#2. Activity diagrams|§2]]).
5. **A composite state:** an ATM in **Serving customer**, with the substates `Card inserted` → `PIN entered` → `Selecting transaction` → `Dispensing`. `cancel` leaves the whole composite state, back to `Idle`. Or use InProgress from [[#6. Exercise 6, in-class task the translation service, decoded|§6]].
6. **The focus of behaviour diagrams** → **the dynamic interactions and processes within a system**. The other three options (internal structure, attributes and methods, class hierarchies) are class-diagram topics.

## ✍️ More practice, decoded
7. **Which arrow?**
   - (a) a normal method call: solid line, filled arrowhead;
   - (b) the return value: dashed line, labelled with the value;
   - (c) a push notification sent without waiting: solid line, open arrowhead;
   - (d) `new Order()`: a dashed «create» arrow to the head of the new lifeline ([[#3. Sequence diagrams|§3]]).
8. **Code to fragments:**
   - `if (stock > 0) reserve(); else notifyCustomer();` → `alt [stock > 0]` with reserve(), a dashed separator, then `[else]` with notifyCustomer();
   - `while (!paid) remind();` (`!` = not) → `loop [not paid]` with remind().
9. **The transition label:** the event is `timeout`, the condition is a battery below 5 %, and the action is switching off the display → `timeout [battery < 5 %] / switchOffDisplay()`.
10. **The object diagram:** <u>`maritim : Hotel`</u> with `name = "Maritim"`, linked to <u>`room101 : Room`</u> with `number = 101`, `type = DOUBLE`, `cleaningStatus = CLEAN`. No operations, and no multiplicities ([[#1. Object diagrams|§1]]).
11. **Which diagram?**
    - (a) the steps of registering a user, including the e-mail check → **activity**;
    - (b) the life of a user account (unverified, active, locked, deleted) → **state machine**;
    - (c) how three classes cooperate on login → **sequence**.

## ✅ The "Can I…?" list, decoded

| Item | Section |
|---|---|
| class vs. object diagram | [[#1. Object diagrams\|§1]] |
| activity diagrams: decision + merge, fork + join, swim lanes, guards | [[#2. Activity diagrams\|§2]] |
| sequence diagrams: lifelines, activations, the message types, alt / opt / loop | [[#3. Sequence diagrams\|§3]] |
| the classic sequence-diagram mistakes | [[#3.1 Exercise 5, task 1 the mistakes in the bank sequence diagram, decoded\|§3.1]] |
| both Ark diagrams; loop and dynamic dispatch | [[#3.2 Exercise 5, task 2 the Ark program, decoded\|§3.2]] |
| state machines: `trigger [guard] / action`, composite states | [[#4. State machine diagrams\|§4]] |
| choosing the right diagram; consistency with the class diagram | the opening boxes; [[#6. Exercise 6, in-class task the translation service, decoded\|§6]] |

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| Activation box | a thin bar on a lifeline while that object is busy |
| Activity diagram | a flowchart of activities, with decisions and parallel steps |
| `alt` / `opt` / `loop` / `par` / `break` / `neg` / `assert` | if-else / if / repeat / in parallel / leave / forbidden / the only valid way |
| Asynchronous | send and carry on without waiting |
| Combined fragment | a box around messages, with an operator |
| Composite state | a state containing substates |
| Constructor | the operation that sets up a new object |
| Decision / merge | a diamond that splits into alternatives / joins them again |
| Dynamic | what happens over time |
| Dynamic dispatch | Java running the version of an operation that belongs to the actual object |
| Event | something that happens at one instant |
| Final node (activity / flow) | the whole activity ends / only this path ends |
| Fork / join | a bar starting parallel paths / waiting for all of them |
| Guard `[…]` | the condition for taking a path |
| Lifeline | a participant's box plus its dashed line downwards |
| Link | a connection between two concrete objects |
| Namespace | a separate naming area (a package) |
| Object diagram | a snapshot of objects, with their values and links |
| Package | a named group of classes (a folder with a tab) |
| Parallel / concurrent | at the same time |
| Scenario | one particular run through a use case |
| Self-message / self-transition | an object calling itself / a state leading back to itself |
| Sequence diagram | messages between objects, in time order |
| State | a situation an object stays in for a while |
| State machine diagram | the states of one object and the events between them |
| Swim lane | a strip showing who does each activity |
| Synchronous | send and wait for the answer |
| Thread | a separate line of execution inside a program |
| Transition `trigger [guard] / action` | event, condition, what is done |
| «create» / «destroy», ✕ | start / end an object's life |

---
➡️ Now open [[SE 04 UML Behaviour Diagrams]] and read it from the top. Next companion: [[SE 05 Software Process Models - Clueless]]
