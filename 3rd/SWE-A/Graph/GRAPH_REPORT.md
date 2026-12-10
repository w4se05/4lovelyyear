---
title: SWE-A knowledge graph report
course: SWE-A (Software Engineering – Analysis)
type: graph-report
up: "[[00 SWE-A Plan]]"
tags:
  - se
  - graph
---

# Graph Report - g-SWE-A  (2026-12-01)

## Corpus Check
- Corpus is ~20,273 words - fits in a single context window. You may not need a graph.

## Summary
- 255 nodes · 424 edges · 10 communities (9 shown, 1 thin omitted)
- Extraction: 92% EXTRACTED · 8% INFERRED · 0% AMBIGUOUS · INFERRED: 35 edges (avg confidence: 0.8)
- Token cost: 126,636 input · 0 output

## Community Hubs (Navigation)
- UML Behaviour Diagrams
- Requirements Engineering
- Class Diagrams and OO Analysis
- Scrum Events and Artifacts
- Process Models and Course Project
- SE Phases and Project Failure
- Software Quality (ISO 25010)
- Agile and Scrum Foundations
- Use Case Diagrams
- User vs Developer Perspective

## God Nodes (most connected - your core abstractions)
1. `Activity Diagram` - 16 edges
2. `SE 02 Requirements Engineering` - 14 edges
3. `Sequence Diagram` - 14 edges
4. `UML Class Diagram` - 13 edges
5. `SE 05 Software Process Models` - 13 edges
6. `SE 06 Scrum` - 12 edges
7. `Large Project Failure` - 11 edges
8. `ISO/IEC 25010 Product Quality` - 11 edges
9. `Software Process Model` - 11 edges
10. `Agile Development` - 11 edges

## Surprising Connections (you probably didn't know these)
- `Cost of Requirement Errors` --conceptually_related_to--> `Large Project Failure`  [INFERRED]
  SE 02 Requirements Engineering.md → SE 01 Introduction and Motivation.md
- `Software Requirements Specification` --semantically_similar_to--> `Requirements Specification`  [INFERRED] [semantically similar]
  SE 02 Requirements Engineering.md → SE 01 Introduction and Motivation.md
- `Acceptance Criteria` --semantically_similar_to--> `Fit Criterion`  [INFERRED] [semantically similar]
  SE 06 Scrum.md → SE 02 Requirements Engineering.md
- `Activity Diagram` --conceptually_related_to--> `Basic Flow`  [INFERRED]
  SE 04 UML Behaviour Diagrams.md → SE 02 Requirements Engineering.md
- `Event` --conceptually_related_to--> `Abbott's Linguistic Heuristics`  [INFERRED]
  SE 04 UML Behaviour Diagrams.md → SE 03 UML Class Diagrams and Object-Oriented Analysis.md

## Hyperedges (group relationships)
- **Scrum artifacts and their commitments** — se_06_scrum_product_backlog, se_06_scrum_product_goal, se_06_scrum_sprint_backlog, se_06_scrum_sprint_goal, se_06_scrum_increment, se_06_scrum_definition_of_done [EXTRACTED 1.00]
- **Required UML diagrams per person (use case, class, activity, sequence)** — se_02_requirements_engineering_uml_use_case_diagram, se_03_uml_class_diagrams_and_object_oriented_analysis_uml_class_diagram, se_04_uml_behaviour_diagrams_activity_diagram, se_04_uml_behaviour_diagrams_sequence_diagram [EXTRACTED 1.00]
- **Process models from plan-driven to change-driven** — se_05_software_process_models_ad_hoc_development, se_05_software_process_models_waterfall_model, se_05_software_process_models_v_model, se_05_software_process_models_v_modell_xt, se_05_software_process_models_prototyping, se_05_software_process_models_incremental_development, se_05_software_process_models_spiral_model, se_05_software_process_models_agile_development, se_06_scrum_scrum [EXTRACTED 1.00]

## Communities (10 total, 1 thin omitted)

### Community 0 - "UML Behaviour Diagrams"
Cohesion: 0.07
Nodes (43): Behaviour Diagrams, OMG, Three Amigos, UML, SE 04 UML Behaviour Diagrams, Action, Activation Box, Activity Diagram (+35 more)

### Community 1 - "Requirements Engineering"
Cohesion: 0.07
Nodes (39): Analysis Phase, Requirements Specification, SE 02 Requirements Engineering, Atomic Requirements, Cost of Requirement Errors, CRUD Check, Customer Satisfaction and Dissatisfaction, Document Analysis (+31 more)

### Community 2 - "Class Diagrams and OO Analysis"
Cohesion: 0.09
Nodes (39): Use Case Generalisation, SE 03 UML Class Diagrams and Object-Oriented Analysis, Abbott's Linguistic Heuristics, Abstract Class, Aggregation, Association, Attribute, Billable Interface (+31 more)

### Community 3 - "Scrum Events and Artifacts"
Cohesion: 0.12
Nodes (32): Agile Roles, Iteration, Time Boxing, SE 06 Scrum, Acceptance Criteria, Burndown Chart, Daily Scrum, Definition of Done (+24 more)

### Community 4 - "Process Models and Course Project"
Cohesion: 0.10
Nodes (30): Custom Software, Pass/Fail Course Assessment, Smart Glasses App Project, Standard Software, Unethical Face Recognition Glasses Example, SE 05 Software Process Models, Agile Development, Agile Principles (+22 more)

### Community 5 - "SE Phases and Project Failure"
Cohesion: 0.09
Nodes (26): SE 01 Introduction and Motivation, Analysis Model, Deployment Phase, Design Model, Design Phase, Developing Phase, Diva Behaviour, Integration Failure (+18 more)

### Community 6 - "Software Quality (ISO 25010)"
Cohesion: 0.12
Nodes (17): Compatibility, Functional Suitability, ISO/IEC 25010 Product Quality, Maintainability, Performance Efficiency, Portability, Reliability, Security (+9 more)

### Community 7 - "Agile and Scrum Foundations"
Cohesion: 0.16
Nodes (14): Agile Manifesto, Adaptation, Empiricism, Five Scrum Values, Horizontal Component Teams, Inspection, Jeff Sutherland and Ken Schwaber, Lean Thinking (+6 more)

### Community 8 - "Use Case Diagrams"
Cohesion: 0.20
Nodes (12): Actor, Alternative Flow, Basic Flow, Extend Relationship, Extension Point, Include Relationship, Primary Actor, Secondary Actor (+4 more)

## Knowledge Gaps
- **87 isolated node(s):** `Scope Creep`, `Management Interference`, `Integration Failure`, `Outdated Estimates`, `Late Redesign` (+82 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 88 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **1 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `SE 02 Requirements Engineering` connect `Requirements Engineering` to `UML Behaviour Diagrams`, `Class Diagrams and OO Analysis`, `Scrum Events and Artifacts`, `SE Phases and Project Failure`, `Use Case Diagrams`?**
  _High betweenness centrality (0.389) - this node is a cross-community bridge._
- **What connects `Scope Creep`, `Management Interference`, `Integration Failure` to the rest of the system?**
  _87 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `UML Behaviour Diagrams` be split into smaller, more focused modules?**
  _Cohesion score 0.06533776301218161 - nodes in this community are weakly interconnected._
- **Why does `SE 04 UML Behaviour Diagrams` connect `UML Behaviour Diagrams` to `Requirements Engineering`, `Class Diagrams and OO Analysis`, `Process Models and Course Project`?**
  _High betweenness centrality (0.246) - this node is a cross-community bridge._
- **Should `Requirements Engineering` be split into smaller, more focused modules?**
  _Cohesion score 0.06612685560053981 - nodes in this community are weakly interconnected._
- **Why does `SE 05 Software Process Models` connect `Process Models and Course Project` to `UML Behaviour Diagrams`, `Scrum Events and Artifacts`, `SE Phases and Project Failure`, `Software Quality (ISO 25010)`?**
  _High betweenness centrality (0.213) - this node is a cross-community bridge._
- **Should `Class Diagrams and OO Analysis` be split into smaller, more focused modules?**
  _Cohesion score 0.09041835357624832 - nodes in this community are weakly interconnected._