---
title: Statistics knowledge graph report
course: Statistics
type: graph-report
up: "[[00 Statistics Plan]]"
tags:
  - st
  - graph
---

# Graph Report - g-Statistics  (2026-12-01)

## Corpus Check
- Corpus is ~17,791 words - fits in a single context window. You may not need a graph.

## Summary
- 187 nodes · 283 edges · 12 communities (11 shown, 1 thin omitted)
- Extraction: 92% EXTRACTED · 8% INFERRED · 0% AMBIGUOUS · INFERRED: 23 edges (avg confidence: 0.82)
- Token cost: 133,163 input · 0 output

## Community Hubs (Navigation)
- Probability Rules and Bayes
- Covariance, Correlation, Chi-square
- Describing Data and Plots
- Distributions and cdf/pdf
- Expectation and Inequalities
- Simulation and Monte Carlo
- Counting and Discrete Families
- Binomial, Poisson, Normal Approx
- Data Workflow (dplyr, DWD)
- Frequency Tables and Charts
- Sampling Distributions
- R Datasets and NA

## God Nodes (most connected - your core abstractions)
1. `ST 04 Describing One Variable` - 14 edges
2. `ST 01 Probability Models, Counting and Bayes` - 11 edges
3. `ST 03 Expectation, Limit Theorems and Monte Carlo` - 11 edges
4. `Cumulative Distribution Function (cdf)` - 10 edges
5. `ST 05 Two Variables, Contingency Tables and Data Workflow` - 10 edges
6. `Contingency Table` - 10 edges
7. `ST 02 Random Variables and Distributions` - 9 edges
8. `Central Limit Theorem` - 9 edges
9. `Pearson Correlation r` - 9 edges
10. `Expectation E[X]` - 8 edges

## Surprising Connections (you probably didn't know these)
- `Medical Test Base-Rate Effect` --conceptually_related_to--> `Contingency Table`  [INFERRED]
  ST 01 Probability Models, Counting and Bayes.md → ST 05 Two Variables, Contingency Tables and Data Workflow.md
- `Contingency Table` --semantically_similar_to--> `Joint Distribution and Marginals`  [INFERRED] [semantically similar]
  ST 05 Two Variables, Contingency Tables and Data Workflow.md → ST 02 Random Variables and Distributions.md
- `Covariance` --semantically_similar_to--> `Sample Covariance s_xy`  [INFERRED] [semantically similar]
  ST 03 Expectation, Limit Theorems and Monte Carlo.md → ST 05 Two Variables, Contingency Tables and Data Workflow.md
- `Hash Collisions = Birthday Problem` --semantically_similar_to--> `Birthday Problem`  [INFERRED] [semantically similar]
  ST 03 Expectation, Limit Theorems and Monte Carlo.md → ST 01 Probability Models, Counting and Bayes.md
- `Relative Risk (RR)` --conceptually_related_to--> `Conditional Probability`  [INFERRED]
  ST 05 Two Variables, Contingency Tables and Data Workflow.md → ST 01 Probability Models, Counting and Bayes.md

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **LLN + CLT justify Monte Carlo estimates with SE and CI** — st_03_expectation_limit_theorems_and_monte_carlo_weak_lln, st_03_expectation_limit_theorems_and_monte_carlo_central_limit_theorem, st_03_expectation_limit_theorems_and_monte_carlo_monte_carlo_confidence_interval, st_01_probability_models_counting_and_bayes_simulation_recipe, st_03_expectation_limit_theorems_and_monte_carlo_simulation_size [EXTRACTED 1.00]
- **Conditional probability, total probability and Bayes chain** — st_01_probability_models_counting_and_bayes_conditional_probability, st_01_probability_models_counting_and_bayes_multiplication_rule, st_01_probability_models_counting_and_bayes_law_of_total_probability, st_01_probability_models_counting_and_bayes_bayes_theorem, st_01_probability_models_counting_and_bayes_tree_diagram [EXTRACTED 1.00]
- **Robust vs non-robust one-variable summaries** — st_04_describing_one_variable_mean, st_04_describing_one_variable_median, st_04_describing_one_variable_iqr, st_04_describing_one_variable_sample_standard_deviation, st_04_describing_one_variable_range, st_04_describing_one_variable_robustness [EXTRACTED 1.00]

## Communities (12 total, 1 thin omitted)

### Community 0 - "Probability Rules and Bayes"
Cohesion: 0.11
Nodes (16): Bayes' Theorem, Conditional Probability, Countable Additivity, Counting Table (ordered/unordered, with/without replacement), Independent Events, Medical Test Base-Rate Effect, Monty Hall Problem, Pairwise vs Mutual Independence (+8 more)

### Community 1 - "Covariance, Correlation, Chi-square"
Cohesion: 0.12
Nodes (18): Cauchy-Schwarz Inequality, Correlation, Covariance, Var(X + Y) = Var X + Var Y + 2 Cov, Chi-Square Statistic, R chisq.test(), Contingency Table, R cor() (+10 more)

### Community 2 - "Describing Data and Plots"
Cohesion: 0.15
Nodes (18): Bimodality, Bin Rules (sqrt n, Sturges, Rice), Boxplot, Density Plot (KDE), Empirical cdf (ECDF), Old Faithful Dataset, ggplot2, Histogram (+10 more)

### Community 3 - "Distributions and cdf/pdf"
Cohesion: 0.13
Nodes (22): Law of Total Probability, Bivariate Normal Distribution, Box-Muller Transform, Cumulative Distribution Function (cdf), Change of Variable (Transformation), Conditional Distribution, Probability Density Function, Distribution of a Random Variable (+14 more)

### Community 4 - "Expectation and Inequalities"
Cohesion: 0.11
Nodes (21): mean() of a Logical Vector, Indicator Variable, Borel-Cantelli Example, Chebyshev Inequality, Conditional Expectation, Expectation E[X], E[1_A] = P(A), Importance Sampling (+13 more)

### Community 5 - "Simulation and Monte Carlo"
Cohesion: 0.15
Nodes (12): Birthday Problem, Monte Carlo Standard Error (ST01), R replicate(), Probability by Simulation Recipe, Exponential Distribution, Gamma Distribution, Memorylessness, Central Limit Theorem (+4 more)

### Community 6 - "Counting and Discrete Families"
Cohesion: 0.18
Nodes (11): Binomial Coefficient n choose k, R dhyper(), Hypergeometric Urn (draw without replacement), Poker Hands Example, Geometric Distribution, Hypergeometric Distribution, Negative Binomial Distribution, R d/p/q/r Distribution Functions (+3 more)

### Community 7 - "Binomial, Poisson, Normal Approx"
Cohesion: 0.17
Nodes (9): Bernoulli Distribution, Binomial Distribution, Convolution (Sum of Independent Variables), i.i.d. Random Sample, Independence of Random Variables, Maximum Likelihood Idea, Order Statistics (max/min of i.i.d.), Poisson Distribution (+1 more)

### Community 8 - "Data Workflow (dplyr, DWD)"
Cohesion: 0.17
Nodes (8): dplyr group_by + summarise, Confounder (season), dplyr Verbs (filter, select, arrange, mutate, summarise), DWD Data Workflow (Ex05), dplyr Joins, Pipe Operator %>% / |>, rdwd Package, Variable Dictionary (DWD KL)

### Community 9 - "Frequency Tables and Charts"
Cohesion: 0.20
Nodes (8): Bar Chart, Descriptive Statistics, Frequency Table (absolute/relative), Measurement Scales (nominal, ordinal, numerical), Pie Chart, R table(), Filled/Stacked Bar Chart, R margin.table()

### Community 10 - "Sampling Distributions"
Cohesion: 0.33
Nodes (7): Chi-Square Distribution, F Distribution, (n-1)S^2/sigma^2 ~ chi^2_{n-1}, Linear Combinations of Normals, Student t Distribution, Sample Standard Deviation, Sample Variance s^2 (n-1)

## Knowledge Gaps
- **37 isolated node(s):** `Sample Space Omega`, `Sigma-Algebra`, `Countable Additivity`, `Poker Hands Example`, `Two-Stage Urn Example` (+32 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 59 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **1 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `ST 03 Expectation, Limit Theorems and Monte Carlo` connect `Expectation and Inequalities` to `Probability Rules and Bayes`, `Describing Data and Plots`, `Distributions and cdf/pdf`, `Simulation and Monte Carlo`, `Counting and Discrete Families`, `Sampling Distributions`?**
  _High betweenness centrality (0.414) - this node is a cross-community bridge._
- **What connects `Sample Space Omega`, `Sigma-Algebra`, `Countable Additivity` to the rest of the system?**
  _37 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Probability Rules and Bayes` be split into smaller, more focused modules?**
  _Cohesion score 0.10507246376811594 - nodes in this community are weakly interconnected._
- **Why does `ST 04 Describing One Variable` connect `Describing Data and Plots` to `Frequency Tables and Charts`, `Expectation and Inequalities`, `Covariance, Correlation, Chi-square`?**
  _High betweenness centrality (0.315) - this node is a cross-community bridge._
- **Should `Covariance, Correlation, Chi-square` be split into smaller, more focused modules?**
  _Cohesion score 0.1225296442687747 - nodes in this community are weakly interconnected._
- **Why does `ST 01 Probability Models, Counting and Bayes` connect `Probability Rules and Bayes` to `Distributions and cdf/pdf`, `Expectation and Inequalities`, `Simulation and Monte Carlo`?**
  _High betweenness centrality (0.246) - this node is a cross-community bridge._
- **Should `Describing Data and Plots` be split into smaller, more focused modules?**
  _Cohesion score 0.14624505928853754 - nodes in this community are weakly interconnected._