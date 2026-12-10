---
title: 'UML Behaviour Diagrams: Object Diagrams, Activity Diagrams, Sequence Diagrams, State Machine Diagrams, Package Diagrams'
aliases:
  - SE 04
course: SWE-A (Software Engineering – Analysis)
code: SE 04
type: note
lecture: 4
source: WS2627/SWA-E/SWEA_2026_4.pdf, UMLNotationSummary.pdf
sheet: Exercise 5, Exercise 6
status:
up: "[[00 SWE-A Plan]]"
prev: "[[SE 03 UML Class Diagrams and Object-Oriented Analysis]]"
next: "[[SE 05 Software Process Models]]"
clueless: "[[SE 04 UML Behaviour Diagrams - Clueless]]"
tags:
  - se
  - note
---

# SE 04 — UML Behaviour Diagrams

> [!nav] ↑ [[00 SWE-A Plan|Plan]] · ← [[SE 03 UML Class Diagrams and Object-Oriented Analysis|SE 03]] · → [[SE 05 Software Process Models|SE 05]] · 🐣 [[SE 04 UML Behaviour Diagrams - Clueless|Clueless version]]

> [!abstract] The big picture
> The class diagram ([[SE 03 UML Class Diagrams and Object-Oriented Analysis]]) shows the **static** structure. **Behaviour diagrams** show the **dynamic** side: what happens over time. Each one answers a different question:
>
> | Diagram | Question it answers | Typical source in your project |
> |---|---|---|
> | **Use case** ([[SE 02 Requirements Engineering]]) | *Who* can do *what* with the system? | functional requirements |
> | **Activity** | In which **order** do activities happen, with decisions and parallel steps? | one use case's flow / a business process |
> | **Sequence** | Which objects send which **messages** to each other, in which order? | one scenario of a use case, over your classes |
> | **State machine** | Which **states** does one object go through, and which events change them? | an object with a lifecycle (order, session, device) |
>
> Plus two **structure** diagrams from this lecture: the **object diagram** (a snapshot of instances) and the **package diagram** (grouping classes).
> Modelling is **iterative**: drawing a sequence diagram often reveals missing classes or methods, which you then add to the class diagram. The diagrams must be **consistent** with each other (same class and method names).

> [!info] Project and exercise focus
> - Report: each person needs **at least 4 UML diagrams: use case, class, activity, sequence**. State machine diagrams are a good extra.
> - Exercise 5: find mistakes in a sequence diagram (§4.5), and draw sequence diagrams of the Java "Ark" program (§4.6).
> - Exercise 6: prepared questions on parallelism, decisions and composite states ([[#7. Exercise 6, prepared questions (answers hidden)|§7]]), and a full model of a translation service: activity, class, sequence and state machine diagram ([[#6. Exercise 6, in-class task translation service (my solution)|§6]]).

---

## 1. Object diagrams

> [!definition] Object diagram
> A **snapshot of the instances** (objects) of the classes at **one point in time**: their attribute **values** and the **links** between them. The class diagram shows what *can* exist, the object diagram shows what *does* exist at a moment.

^def-object-diagram

| | Class diagram | Object diagram |
|---|---|---|
| Name | `Hotel` | <u>`maritim : Hotel`</u> (object name **and** class, **both underlined**); anonymous: <u>`: Room`</u> |
| Attributes | `- name: String` (type) | `name = "Maritim"` (concrete **value** with `=`) |
| Operations | declared | **none** (already declared in the class) |
| Lines | associations with multiplicities | **links** between concrete objects, no multiplicities |

Use it to explain a tricky class diagram with an example, or to check that multiplicities make sense. Do **not** mix objects into a class diagram (mistake A).

---

## 2. Activity diagrams

> [!definition] Activity diagram
> Models the **flow from one activity to another**: the dynamic aspect of a process or use case. It starts from a **pre-condition** (initial node), usually takes some **actor input** as the first step, models the activities, and ends with a **post-condition** (final node).

^def-activity-diagram

> [!definition] Notation
> | Element | Symbol | Meaning |
> |---|---|---|
> | Initial node | ● filled circle | start |
> | Activity / action | rounded rectangle | something that is done ("Check availability") — verb + object |
> | Control flow | arrow | order |
> | **Decision** (split) | ◇ diamond with one incoming, several outgoing arrows | if / switch; each outgoing arrow has a **guard** `[condition]`; more than two options are allowed; guards must be **complete and exclusive** |
> | **Merge** | ◇ diamond with several incoming, one outgoing arrow | the alternative paths **join again** after a decision |
> | **Fork** | thick black bar, one in, several out | the following activities run **in parallel** |
> | **Join** | thick black bar, several in, one out | **waits for all** parallel paths before continuing |
> | Activity final | ◉ circle with a filled circle inside | the whole activity ends |
> | Flow final | ⊗ circle with a cross | only this path ends |
> | Partitions (**swim lanes**) | vertical / horizontal lanes with a name | **who** does the activity (Customer, System, Contractor) |
> | Object node | rectangle | data / document passed along (Order, Invoice) |

^def-notation

> [!warning] Decision + merge, fork + join
> - Every **decision** is closed again by a **merge** (otherwise flows hang in the air).
> - Every **fork** needs a matching **join** before you continue with something that needs both results. Car rental example: *prepare the car* and *prepare the rental agreement* run in parallel (fork); the **join** waits for both before *hand over the car*.
> - Don't confuse them: a decision means **one** path is taken; a fork means **all** paths are taken at the same time.
> - Normal program code is linear; parallelism appears when processes fork, threads are used, or different people work at the same time.

---

## 3. Sequence diagrams

> [!definition] Sequence diagram
> Models the **flow of events** through the system as **messages** between actors and objects in time order. A message between objects is typically a **method call**.
> - **Lifelines**: each participant is a box (`object : Class`) at the top with a dashed line downward. Objects are ordered left to right by **when they first become active**; the **actor** who starts everything stands on the **left**.
> - **Time runs downward**; read from the top left. The diagram shows **order, not duration**.
> - **Activation box** (focus of control): thin rectangle on the lifeline while the object is executing.
> - A **human actor has no methods**: you never call a method *on* the actor; the system replies to it with a return / display message.
> - The typical shape is a rotated pyramid ("wedding cake"): calls go deeper to the right and return to the left.

^def-sequence-diagram

> [!definition] Message types
> | Message | Arrow | Meaning |
> |---|---|---|
> | **Synchronous call** | solid line, **filled** arrowhead ➜ | sender **waits** for the answer (normal method call) |
> | **Asynchronous call** | solid line, **open** arrowhead → | sender does **not wait** (event, notification) |
> | **Reply / return** | **dashed** line, open arrowhead ⇠ | the answer, labelled with the returned value; a void return is implicit (draw it only for clarity) |
> | **Create** | dashed arrow with `«create»` to the **head** of the new lifeline | the lifeline starts lower down, where the object is created |
> | **Destroy** | message with `«destroy»`, lifeline ends with a **✕** | after the ✕ the lifeline **must not continue** |
> | **Self-message** | arrow from the lifeline back to itself | the object calls one of its own methods |
>
> Messages can be **numbered** (1, 2, 3 …) and are labelled like method calls: `getWeight(): double`, `addAnimal(elephant)`.

^def-message-types

> [!definition] Combined fragments (a box with an operator in the corner)
> | Operator | Meaning | Code |
> |---|---|---|
> | `alt` | alternatives, sections separated by a dashed line, **each with a guard** `[balance ≥ amount]` / `[else]` | if / else |
> | `opt` | optional: runs only if the guard is true | if without else |
> | `loop` | repeats while the guard is true: `loop [i < animalCount]` | for / while |
> | `par` | the sections run in parallel | threads |
> | `break` | if the guard is true, run this and leave the enclosing fragment | break / exception |
> | `neg` | invalid interaction (must not happen) | – |
> | `assert` | the only valid interaction | – |
>
> Every `alt`, `opt` and `loop` needs a **guard** in square brackets.

^def-combined-fragments-a-box-with-an-operato

### 3.1 Exercise 5, task 1: mistakes in the bank sequence diagram

> [!example]- The mistakes I found (my solution, no official one)
> **Participants**
> 1. The **actor** is drawn as a box instead of a stick figure (or `«actor»`).
> 2. An **unnamed stick figure** that is never used → remove it or give it a role and messages.
> 3. Lifeline names are **inconsistent** (some `name : Class`, some just text) → use one style everywhere.
>
> **Message arrows**
> 4. Message 1 `startApp` is drawn as a **dashed reply-style** arrow → a call is a **solid** line.
> 5. Message 3 uses an **asynchronous open arrowhead** where the sender waits for the result → synchronous (filled) arrowhead; also the typo `Adress` → `Address`.
> 6. **Arrowhead styles are inconsistent** throughout → one style per message type.
> 7. Message 9 `stopApp` is drawn as a **reply** although it is a call.
> 8. Message 8 has **no label**.
> 9. Numbering jumps to **"16"** instead of 6.
>
> **Create / destroy**
> 10. `«destroy»` is written on the **startServer** call: starting is not destroying.
> 11. The app is destroyed (✕) but its **lifeline continues** below → nothing may happen after ✕.
> 12. The Bank Server is destroyed **inside the alt** fragment but used again afterwards.
>
> **Fragments**
> 13. The `alt` fragment has **no guards** → `[PIN correct]` / `[else]`.
> 14. Message 5 lies **outside** the alt fragment although it belongs to one branch.
> 15. The `loop` has **no guard**.
>
> **Receiver and other**
> 16. The Receiver has an **activation box with no incoming message**: something must call it.
> 17. **Nothing links** the server to the receiver: the message that triggers the receiver is missing.
> 18. A **stray line** that is not a message.

### 3.2 Exercise 5, task 2: the Ark program

> [!example]- The code (`Templates/Java Application.zip`)
> ```java
> // Main.main
> ElephantPair elephant = new ElephantPair();   // weight 12 000.0
> GiraffePair giraffe = new GiraffePair();      // weight 1 600.0
> Ark ark = new Ark();                          // CAPACITY = 10
> ark.addAnimal(elephant);  System.out.print(ark);   // print calls ark.toString()
> ark.addAnimal(giraffe);   System.out.print(ark);
> System.out.println(ark.getTotalWeight());           // 13600.0
> Files.writeString(Path.of("Ark.txt"), ark.toString(), UTF_8);
>
> // Ark
> public void addAnimal(AnimalPair animal) {
>     if (animal == null) throw new IllegalArgumentException(...);
>     if (animalCount == CAPACITY) throw new IllegalStateException("The ark is full.");
>     animals[animalCount++] = animal;
> }
> public double getTotalWeight() {
>     double totalWeight = 0.0;
>     for (int i = 0; i < animalCount; i++) totalWeight += animals[i].getWeight();
>     return totalWeight;
> }
> // toString(): loop over animals, append animals[i].getSpecies()
> ```
> The sheet uses the German names: **Arche** = Ark, **Giraffen** = GiraffePair, **Elefanten** = ElephantPair.

> [!example]- Diagram 1: the main program (my solution)
> ```mermaid
> sequenceDiagram
>     actor User
>     participant Main
>     participant elephant as elephant : ElephantPair
>     participant giraffe as giraffe : GiraffePair
>     participant ark as ark : Ark
>     User->>+Main: 1 start program (main)
>     Main->>elephant: 2 «create» new ElephantPair()
>     Main->>giraffe: 3 «create» new GiraffePair()
>     Main->>ark: 4 «create» new Ark()
>     Main->>+ark: 5 addAnimal(elephant)
>     ark-->>-Main: void
>     Main->>+ark: 6 toString()
>     ark->>+elephant: 6.1 getSpecies()
>     elephant-->>-ark: "Elephant"
>     ark-->>-Main: "Elephant"
>     Main->>+ark: 7 addAnimal(giraffe)
>     ark-->>-Main: void
>     Main->>+ark: 8 toString()
>     ark->>+elephant: 8.1 getSpecies()
>     elephant-->>-ark: "Elephant"
>     ark->>+giraffe: 8.2 getSpecies()
>     giraffe-->>-ark: "Giraffe"
>     ark-->>-Main: "Elephant, Giraffe"
>     Main->>+ark: 9 getTotalWeight()
>     ark-->>-Main: 13600.0
>     Main->>+ark: 10 toString()
>     ark-->>-Main: text
>     Main->>Main: 11 Files.writeString("Ark.txt", text)
>     Main-->>-User: output on console + Ark.txt
> ```
> In the UML tool: draw the `«create»` messages as **dashed arrows to the head** of each new lifeline (the lifelines start lower), and the program end can be shown by the return to the actor. Printing via `System.out` can be left out or shown as a message to a `System.out` lifeline; the points are in the calls to your own objects. You may collapse 6 and 8 into one reference to diagram 2 style if space is short.

> [!example]- Diagram 2: getTotalWeight in detail (my solution)
> ```mermaid
> sequenceDiagram
>     participant Main
>     participant ark as ark : Ark
>     participant elephant as elephant : ElephantPair
>     participant giraffe as giraffe : GiraffePair
>     Main->>+ark: getTotalWeight()
>     ark->>ark: totalWeight = 0.0
>     loop [i < animalCount]
>         alt [animals[i] is ElephantPair]
>             ark->>+elephant: getWeight()
>             elephant-->>-ark: 12000.0
>         else [animals[i] is GiraffePair]
>             ark->>+giraffe: getWeight()
>             giraffe-->>-ark: 1600.0
>         end
>         ark->>ark: totalWeight += weight
>     end
>     ark-->>-Main: totalWeight = 13600.0
> ```
> - The `for` loop becomes a **loop fragment with the guard** `[i < animalCount]`.
> - The code has no `if`: it calls `animals[i].getWeight()` and Java's **dynamic dispatch** picks the object. The sheet asks for "conditions" and messages to Giraffen and Elefanten, so show which object receives the call with an **`alt`** (guards: which type `animals[i]` is). Explain this in one sentence when you present it.
> - `getWeight()` is inherited from `AnimalPair`; the return values come from the constructors (`super(12_000.0)`, `super(1_600.0)`).
> - With the elephant added first, the loop runs twice: 12 000 + 1 600 = **13 600.0**.

---

## 4. State machine diagrams

> [!definition] State machine diagram
> Models the **internal states** of one object, module or system and the **transitions** between them (a finite state machine).
> - **Exactly one state is active** at any time (per region).
> - Transitions are triggered by **events**; an event that makes no sense in the current state is **ignored**.
> - Transitions are **instantaneous**. If something takes time, it is a **state** itself ("Being cleaned").

^def-state-machine-diagram

> [!definition] Notation
> - **Initial pseudo-state**: ● with an arrow to the first state. **Final state**: ◉; the region (or the whole machine) is completed.
> - **State**: rounded box with a name (an adjective or "being …": `Open`, `Paid`, `Being translated`). Optional internal activities: `entry / …`, `do / …`, `exit / …`.
> - **Transition**: arrow labelled **`trigger [guard] / action`**, e.g. `pay(amount) [amount ≥ total] / sendReceipt()`.
>   - **trigger** = the event that starts the transition;
>   - **guard** = condition, the transition happens only if it is true;
>   - **action** = what is done during the change.
> - **Composite state**: a state containing **substates** (with its own initial state). It groups related substates under one larger state and keeps the model modular. A transition out of the composite state leaves whichever substate is active.

^def-notation-v2

> [!example]- Composite state example
> A smart glasses session: state **`Navigating`** contains the substates `Calculating route` → `Guiding` ⇄ `Rerouting`. The transition `stopNavigation` leaves `Navigating` from any substate to `Idle`. Another classic: a phone call `Connected` with substates `Talking` ⇄ `On hold`.

---

## 5. Package diagrams (structure, preview of SWE-D)

- A **package** is a named container (tab-folder symbol) that groups related classes; also known as module, library or folder.
- **Dashed arrows** show **dependencies** between packages. Packages provide separate **namespaces** and can be **nested**.
- Example: a car rental system with the packages `Payment`, `Rental`, `Invoice`.

---

## 6. Exercise 6, in-class task: translation service (my solution)

> [!question]- The requirement
> A customer sends a translation order to the system. The system stores this order and notifies a contractor. If the contractor denies the order, the system sends the request to another contractor. The contractor picks up the document and sends the translation back to the system. The system then sends the translated document to the customer and sends an invoice.

> [!example]- 1) Activity diagram (with swim lanes)
> Mermaid has no real activity diagram, so this is the flow as a flowchart. In the UML tool use **swim lanes** Customer | System | Contractor, a **decision + merge** for accept / deny, and a **fork + join** at the end.
> ```mermaid
> flowchart TD
>     start((●)) --> A[Customer: send translation order]
>     A --> B[System: store order]
>     B --> M{{merge}}
>     M --> C[System: notify contractor]
>     C --> D{Contractor: accept?}
>     D -- "[denied]" --> E[System: select another contractor]
>     E --> M
>     D -- "[accepted]" --> F[Contractor: pick up document]
>     F --> G[Contractor: translate and send translation]
>     G --> H[System: receive translation]
>     H --> FORK[[fork]]
>     FORK --> I[System: send translated document to customer]
>     FORK --> J[System: send invoice to customer]
>     I --> JOIN[[join]]
>     J --> JOIN
>     JOIN --> stop((◉))
> ```
> - The deny loop goes back to a **merge** before "notify contractor" (a decision's paths must be merged).
> - Sending the document and the invoice are independent, so a **fork / join** fits; sending them one after the other is also correct if you say so.
> - Optional: a guard `[no contractor left]` → "inform customer" → flow final.

> [!example]- 2) Nouns, 3) actors, 4) classes, 5) interactions
> - **Nouns**: customer, translation order, system, order, contractor, request, document, translation, translated document, invoice.
> - **Actors** (outside the system): **Customer** and **Contractor**. "System" is the system itself, not a class.
> - **Classes**: `Customer`, `Contractor`, `TranslationOrder` (= order = request), `Document` (original and translated: one class with a language attribute, or two objects of it), `Invoice`. Actors that the system must store data about also become classes.
> - **Interactions**: Customer *creates* an order and *receives* the translated document and the invoice; the system *notifies* a contractor about an order; the contractor *accepts / denies* the order, *picks up* the source document and *uploads* the translation; the order *produces* an invoice.

> [!example]- 6–8) Class diagram with attributes and methods
> ```mermaid
> classDiagram
>     class Customer {
>         -name: String
>         -email: String
>         +placeOrder(document: Document, targetLanguage: String) TranslationOrder
>         +receiveTranslation(document: Document) void
>         +receiveInvoice(invoice: Invoice) void
>     }
>     class Contractor {
>         -name: String
>         -languages: List~String~
>         +notify(order: TranslationOrder) void
>         +acceptOrder(order: TranslationOrder) boolean
>         +pickUpDocument(order: TranslationOrder) Document
>         +sendTranslation(order: TranslationOrder, translation: Document) void
>     }
>     class TranslationOrder {
>         -orderId: String
>         -sourceLanguage: String
>         -targetLanguage: String
>         -orderDate: Date
>         -status: OrderStatus
>         +assignContractor(contractor: Contractor) void
>         +setStatus(status: OrderStatus) void
>     }
>     class Document {
>         -fileName: String
>         -language: String
>         -wordCount: int
>     }
>     class Invoice {
>         -invoiceNumber: String
>         -amount: double
>         -issueDate: Date
>         +send(customer: Customer) void
>     }
>     class OrderStatus {
>         <<enumeration>>
>         RECEIVED
>         OFFERED
>         ACCEPTED
>         IN_TRANSLATION
>         TRANSLATED
>         DELIVERED
>         INVOICED
>         CANCELLED
>     }
>     Customer "1" -- "0..*" TranslationOrder : places
>     Contractor "0..1" -- "0..*" TranslationOrder : works on
>     TranslationOrder "1" *-- "1" Document : source
>     TranslationOrder "1" *-- "0..1" Document : translation
>     TranslationOrder "1" -- "0..1" Invoice : billed by
> ```
> Contractor `0..1`: an order has no contractor until one accepts. The documents belong to the order (composition). The `OrderStatus` enum is used again in the state machine (consistency between diagrams).

> [!example]- 9) Sequence diagram
> ```mermaid
> sequenceDiagram
>     actor Customer
>     participant sys as : TranslationSystem
>     participant order as order : TranslationOrder
>     actor Contractor
>     Customer->>+sys: 1 sendOrder(document, targetLanguage)
>     sys->>order: 2 «create» new TranslationOrder(...)
>     sys->>sys: 3 store(order)
>     loop [order not accepted and contractor available]
>         sys-)Contractor: 4 notify(order)
>         Contractor->>sys: 5 answer(order, accepted)
>         opt [denied]
>             sys->>sys: 6 selectNextContractor()
>         end
>     end
>     Contractor->>sys: 7 pickUpDocument(order)
>     sys-->>Contractor: document
>     Contractor->>sys: 8 sendTranslation(order, translation)
>     sys->>order: 9 setStatus(TRANSLATED)
>     sys-)Customer: 10 sendTranslatedDocument(translation)
>     sys-)Customer: 11 sendInvoice(invoice)
>     deactivate sys
> ```
> - The **notification** to the contractor is **asynchronous** (open arrowhead `-)`): the system does not wait for a human.
> - Messages **to actors** are deliveries / notifications, not method calls on a person.
> - The "deny → another contractor" rule is a **loop** with a guard (or an `alt` inside a loop).
> - Here a `TranslationSystem` lifeline stands for the system; in a finer design it would be a controller class.

> [!example]- 10) State machine of the order status
> ```mermaid
> stateDiagram-v2
>     [*] --> Received : sendOrder / store order
>     Received --> Offered : notify contractor
>     Offered --> Offered : deny [another contractor available] / notify next contractor
>     Offered --> Cancelled : deny [no contractor left] / inform customer
>     Offered --> InProgress : accept
>     state InProgress {
>         [*] --> DocumentPickedUp
>         DocumentPickedUp --> InTranslation : start translation
>     }
>     InProgress --> Translated : translation received
>     Translated --> Delivered : send document to customer
>     Delivered --> Invoiced : send invoice
>     Invoiced --> [*]
>     Cancelled --> [*]
> ```
> `InProgress` is a **composite state** (answers prepared question 5 as well). Labels follow `trigger [guard] / action`.

---

## 7. Exercise 6, prepared questions (answers hidden)

> [!question]- 1. Three scenarios where parallelism is crucial
> (1) A **web server** handling many user requests at the same time. (2) **Real-time / embedded** systems: smart glasses reading camera, eye-tracking and gyroscope sensors while rendering the AR overlay. (3) **Order processing**: payment check and stock reservation in parallel, or downloading files while the UI stays responsive. Also: parallel computation (image processing, ML training), car rental "prepare car ∥ prepare contract".

> [!question]- 2. How is parallelism shown in activity diagrams?
> With a **fork** (thick black bar, one incoming, several outgoing flows) where the parallel activities start, and a **join** (thick bar, several incoming, one outgoing) that waits until **all** of them are finished.

> [!question]- 3. How do you model Java's switch-case?
> One **decision node** with **one outgoing flow per case**, each with a guard `[day == MONDAY]`, `[day == TUESDAY]`, …, plus `[else]` for `default`; all branches meet again in **one merge node**. (Fall-through without `break` would be a flow from one case's activity into the next case's activity.)

> [!question]- 4. What happens after a decision branch? (activities terminate / a merge is required / a new actor is introduced / the process ends)
> **A merge is required**: the alternative paths are joined again by a merge node.

> [!question]- 5. Example of a composite state
> An ATM in state **`Serving customer`** with substates `Card inserted` → `PIN entered` → `Selecting transaction` → `Dispensing`; `cancel` leaves the whole composite state to `Idle`. (Or the `InProgress` state of the translation order in [[#6. Exercise 6, in-class task translation service (my solution)|§6]].)

> [!question]- 6. Primary focus of behavioural diagrams? (internal structure / dynamic interactions and processes / attributes and methods / class hierarchies)
> **Modelling the dynamic interactions and processes within a system.** The other three are structure (class diagram) topics.

## ✍️ More practice (answers hidden)

> [!question]- 7. Which arrow for: (a) a normal method call (b) the return value (c) sending a push notification without waiting (d) `new Order()`?
> (a) solid line, filled arrowhead (synchronous); (b) dashed line, open arrowhead, labelled with the value; (c) solid line, open arrowhead (asynchronous); (d) dashed arrow with `«create»` to the head of the new lifeline.

> [!question]- 8. Translate to a fragment: `if (stock > 0) reserve(); else notifyCustomer();` and `while (!paid) remind();`
> `alt [stock > 0]` reserve() / dashed separator / `[else]` notifyCustomer(); `loop [not paid]` remind().

> [!question]- 9. Write the transition label: when the event `timeout` occurs and the battery is below 5 %, the glasses switch off the display.
> `timeout [battery < 5 %] / switchOffDisplay()`.

> [!question]- 10. Object diagram: show a hotel "Maritim" with room 101 (double, clean).
> <u>`maritim : Hotel`</u> with `name = "Maritim"`, linked to <u>`room101 : Room`</u> with `number = 101`, `type = DOUBLE`, `cleaningStatus = CLEAN`. No operations, no multiplicities.

> [!question]- 11. Which diagram would you use to show (a) the steps of registering a new user incl. the e-mail check (b) the life of a user account: unverified, active, locked, deleted (c) how `LoginController`, `UserRepository` and `EmailService` cooperate on login?
> (a) activity, (b) state machine, (c) sequence.

## ✅ Can I…?
- [ ] tell class and object diagrams apart (underlined `name : Class`, values, no operations)
- [ ] draw an activity diagram with decision + merge, fork + join, swim lanes, guards
- [ ] draw a sequence diagram with lifelines, activations, the 5 message types and alt / opt / loop with guards
- [ ] spot the classic sequence diagram mistakes (reply vs. call arrows, ✕ with a continuing lifeline, missing guards)
- [ ] draw both Ark sequence diagrams and explain the loop and dynamic dispatch
- [ ] draw a state machine with `trigger [guard] / action` labels and a composite state
- [ ] choose the right diagram for a question and keep all diagrams consistent with the class diagram

## 🔗 Sources
Slides: [SWEA_2026_4.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/SWEA_2026_4.pdf) · [UMLNotationSummary.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/SWA-E/UMLNotationSummary.pdf) · Exercises 5 and 6 · Code `Templates/Java Application.zip` · Previous: [[SE 03 UML Class Diagrams and Object-Oriented Analysis]] · Next: [[SE 05 Software Process Models]] · Checklist: [[SE UML Notation and Mistakes]] · Report: [[SE Report Skeleton]] · Plan: [[00 SWE-A Plan]]
