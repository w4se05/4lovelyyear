---
title: ER Model (flashcards)
aliases:
  - DB-3 cards
course: Databases
type: cards
source: "[[DB 07 ER Model and Conceptual Design]]"
up: "[[00 DB Plan]]"
tags:
  - db
  - cards
---

#flashcards/db/3-er

# DB-3 ER Model — Cards (Database Design 1–2)

> [!info] How to use
> Answer from memory, then check in [[DB 07 ER Model and Conceptual Design|DB 07]]. The real practice is **drawing**: model the restaurant text and the library drill on paper. Plan: [[00 DB Plan]]

## Design phases

Phases of database design and their results?::Requirements analysis → specification; conceptual design → conceptual schema (ER); logical design → logical schema (relations); physical design → physical schema (storage, indexes).

Why model with ER before writing tables?::DBMS-independent and graphical: contains all concepts, good for communication with users, translates straightforwardly into a logical schema.

## Building blocks

Entity vs. entity type?::Entity: one real-world object (thing, person, concept). Entity type/set: the collection of similar entities. Drawn as a rectangle.

Attribute and key in ER?::Attribute: property with a domain, drawn as an oval. Key: attribute(s) that uniquely identify an entity (can be composite), underlined.

Relationship (formally)?::Connects two or more entity types, drawn as a diamond; R ⊆ E1 × … × En. Can have own attributes.

Role?::Says how an entity takes part in a relationship; needed for recursive relationships (prerequisite: predecessor / successor).

## Cardinalities

1:N between Building and Room means?::A building can have many rooms; a room belongs to at most one building.

Meaning of (min, max) at entity Ei?::Each entity of Ei takes part in at least min and at most max tuples of R.

Chen 1:N vs. (min, max): where do the numbers sit?::Opposite sides. Chen: Polyhedron 1 — surface — N Face. (min, max): Polyhedron (4,*), Face (1,1). Chen describes the partner, (min, max) describes the entity it stands next to.

Polyhedron: meaning of Face (1,1) at surface and Edge (2,2) at bounded?::Each face belongs to exactly one polyhedron; each edge borders exactly two faces.

supervise(Student N, Professor 1, Seminar topic 1): which functions?::Professor × Student → Seminar topic and Seminar topic × Student → Professor.

supervise: may a student do the same topic with two professors?::No: topic + student determine the professor.

supervise: may a professor give the same topic to two students?::Yes.

## Special constructs

Weak entity?::Cannot be identified on its own, needs an owner (usually 1:N). Double rectangle, identifying double diamond, partial key dashed. Room in Building: key (BNr, RoomNr).

Generalization?::is_a: subtypes inherit attributes and key of the supertype (Assistant, Professor is_a Employee).

Aggregation?::part-of: an object composed of parts, no inheritance (Engine, Chassis, Wheel part-of Car).

Restaurants: why is Restaurant a weak entity?::Names are unique only within a city → key (CName, RName), RName is a partial key.

## Design decisions

Entity or attribute?::Entity if it can have several values, has relevant parts (street/ZIP/city) or own relationships. Attribute is simpler.

Entity or relationship?::Relationships have no identity: a combination exists at most once. Need repeats (exam retake) → entity Examination with own key.

When is a "ternary" relationship better binary?::When one entity alone determines the others (Thesis: student → first advisor, second advisor) → two binary N:1 relationships. Keep ternary only when the combination matters (supervise).

Connection trap (my reading)?::Reading a connection out of a path of relationships that the model does not actually store (Professor–gives–Lecture–attends–Student does not say who taught whom).
