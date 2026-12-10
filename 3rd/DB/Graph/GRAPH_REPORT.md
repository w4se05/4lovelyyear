---
title: Databases knowledge graph report
course: Databases
type: graph-report
up: "[[00 DB Plan]]"
tags:
  - db
  - graph
---

# Graph Report - g-DB  (2026-12-04)

## Corpus Check
- 7 files · ~20,696 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 255 nodes · 501 edges · 10 communities
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 29 edges (avg confidence: 0.84)
- Token cost: 0 input · 0 output

## Community Hubs (Navigation)
- ER Model and Cardinalities
- Subqueries and Aggregation
- Relational Algebra Operators
- DBMS Concepts and Views
- SQL Basics, DDL, NULL
- Modification, Recursion, Sheet 8
- Tuple Calculus
- Quantifiers and Division
- Data Models and Design Phases
- Keys and Schema

## God Nodes (most connected - your core abstractions)
1. `DB 07 ER Model and Conceptual Design` - 46 edges
2. `DB 06 SQL Quantifiers, Recursion, Modification and Views` - 19 edges
3. `DB 04 SQL Basics` - 16 edges
4. `DB 01 Introduction` - 14 edges
5. `Relational algebra` - 14 edges
6. `Subquery (nested query)` - 11 edges
7. `DB 03 Relational Tuple Calculus` - 11 edges
8. `Join (cross product + selection)` - 10 edges
9. `SQL` - 10 edges
10. `Aggregate functions (count, sum, avg, max, min)` - 10 edges

## Surprising Connections (you probably didn't know these)
- `Comparison atom` --semantically_similar_to--> `Selection (sigma)`  [INFERRED] [semantically similar]
  DB 03 Relational Tuple Calculus.md → DB 02 Relational Model and Relational Algebra.md
- `Simple cardinality (1:1, 1:N, N:M)` --semantically_similar_to--> `Cardinality`  [INFERRED] [semantically similar]
  DB 07 ER Model and Conceptual Design.md → DB 02 Relational Model and Relational Algebra.md
- `Existential quantifier (exists)` --semantically_similar_to--> `Join (cross product + selection)`  [INFERRED] [semantically similar]
  DB 03 Relational Tuple Calculus.md → DB 02 Relational Model and Relational Algebra.md
- `exists` --semantically_similar_to--> `Join (cross product + selection)`  [INFERRED] [semantically similar]
  DB 05 SQL Subqueries, Aggregation and Grouping.md → DB 02 Relational Model and Relational Algebra.md
- `Self-join` --semantically_similar_to--> `Rename (rho)`  [INFERRED] [semantically similar]
  DB 04 SQL Basics.md → DB 02 Relational Model and Relational Algebra.md

## Hyperedges (group relationships)
- **select-from-where = pi(sigma(x))** — db_04_sql_basics_select_from_where, db_04_sql_basics_select_clause, db_04_sql_basics_from_clause, db_04_sql_basics_where_clause, db_02_relational_model_and_relational_algebra_projection, db_02_relational_model_and_relational_algebra_selection, db_02_relational_model_and_relational_algebra_cross_product [EXTRACTED 1.00]
- **NULL / empty-set traps** — db_04_sql_basics_null, db_04_sql_basics_three_valued_logic, db_05_sql_subqueries_aggregation_and_grouping_null_in_subquery_edge_case, db_05_sql_subqueries_aggregation_and_grouping_empty_subquery_edge_case, db_05_sql_subqueries_aggregation_and_grouping_not_in, db_05_sql_subqueries_aggregation_and_grouping_all, db_06_sql_quantifiers_recursion_modification_and_views_vacuous_truth [INFERRED 0.85]
- **'For all' across RA, tuple calculus and SQL** — db_02_relational_model_and_relational_algebra_division, db_03_relational_tuple_calculus_universal_quantifier, db_03_relational_tuple_calculus_quantifier_rule, db_06_sql_quantifiers_recursion_modification_and_views_double_not_exists, db_06_sql_quantifiers_recursion_modification_and_views_for_all_by_counting [INFERRED 0.95]

## Communities (10 total, 0 thin omitted)

### Community 0 - "ER Model and Cardinalities"
Cohesion: 0.10
Nodes (42): Aggregation (part-of), Attribute (ER), Binary vs. ternary relationship, Composite key, Connection trap, DB 07 ER Model and Conceptual Design, Design decisions, Phases of database design (+34 more)

### Community 1 - "Subqueries and Aggregation"
Cohesion: 0.10
Nodes (34): Closure (set-oriented, closed operators), between, distinct, like with % and _ wildcards (case-sensitive), order by, select clause, where clause, Aggregate functions (count, sum, avg, max, min) (+26 more)

### Community 2 - "Relational Algebra Operators"
Cohesion: 0.10
Nodes (32): Declarative query, Imperative query, Cross product (x), Dangling tuple, DB 02 Relational Model and Relational Algebra, Division via pi, x and set difference, Equi-join, Full outer join (+24 more)

### Community 3 - "DBMS Concepts and Views"
Cohesion: 0.10
Nodes (29): Application programmer, Data independence, Data integrity, Database, Database administrator (DBA), DB 01 Introduction, Database Management System (DBMS), Efficiency and scalability (+21 more)

### Community 4 - "SQL Basics, DDL, NULL"
Cohesion: 0.12
Nodes (24): DDL (create table), cast, create table, DB 04 SQL Basics, DB Test Database, DCL (Data Control Language: grant, revoke), DDL (Data Definition Language), DRL (Data Retrieval Language) (+16 more)

### Community 5 - "Modification, Recursion, Sheet 8"
Cohesion: 0.15
Nodes (23): Alias / qualified names, DML (Data Manipulation Language), insert, Self-join, Anchor query, Best average grade (<= all over averages), Best per group (correlated on grouping attribute), Count of older students (correlated count) (+15 more)

### Community 6 - "Tuple Calculus"
Cohesion: 0.14
Nodes (21): Atom, Bound variable, Comparison atom, DB 03 Relational Tuple Calculus, Domain of a formula, Existential quantifier (exists), Expressive power, First-order predicate logic (+13 more)

### Community 7 - "Quantifiers and Division"
Cohesion: 0.16
Nodes (18): Division (for-all operator), Empty divisor, De Morgan laws, Implication, Implication rule: P => Q = not P or Q, Quantifier rule: forall = not exists not, Example: students who attend all 4-credit lectures, Example: students who attend all lectures (+10 more)

### Community 8 - "Data Models and Design Phases"
Cohesion: 0.16
Nodes (16): Conceptual model, Data model, Entity-Relationship (ER) model, Logical model, Relational model, Schema, UML, Cardinality (+8 more)

### Community 9 - "Keys and Schema"
Cohesion: 0.20
Nodes (10): Attribute, Candidate key, Domain, Key, Primary key, Relation instance, Superkey, Tuple (+2 more)

## Knowledge Gaps
- **35 isolated node(s):** `Application programmer`, `End user`, `HSQLDB`, `Lost update`, `NoSQL systems` (+30 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 35 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `DB 07 ER Model and Conceptual Design` connect `ER Model and Cardinalities` to `Data Models and Design Phases`?**
  _High betweenness centrality (0.272) - this node is a cross-community bridge._
- **What connects `Application programmer`, `End user`, `HSQLDB` to the rest of the system?**
  _35 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `ER Model and Cardinalities` be split into smaller, more focused modules?**
  _Cohesion score 0.09523809523809523 - nodes in this community are weakly interconnected._
- **Why does `DB 06 SQL Quantifiers, Recursion, Modification and Views` connect `Modification, Recursion, Sheet 8` to `ER Model and Cardinalities`, `Subqueries and Aggregation`, `DBMS Concepts and Views`, `Quantifiers and Division`?**
  _High betweenness centrality (0.245) - this node is a cross-community bridge._
- **Should `Subqueries and Aggregation` be split into smaller, more focused modules?**
  _Cohesion score 0.10338680926916222 - nodes in this community are weakly interconnected._
- **Why does `DB 02 Relational Model and Relational Algebra` connect `Relational Algebra Operators` to `DBMS Concepts and Views`, `SQL Basics, DDL, NULL`, `Tuple Calculus`, `Data Models and Design Phases`, `Keys and Schema`?**
  _High betweenness centrality (0.216) - this node is a cross-community bridge._
- **Should `Relational Algebra Operators` be split into smaller, more focused modules?**
  _Cohesion score 0.09848484848484848 - nodes in this community are weakly interconnected._