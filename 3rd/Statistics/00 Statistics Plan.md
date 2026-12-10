---
title: Statistics study plan
course: Statistics
type: plan
lecturer: Prof. Simon, Prof. Falkenberg
semester: WS2627
updated: 2026-11-27
update-note: 'notes rewritten: ST 01–05, cookbook, timed tasks, template, cheat sheet draft'
up: "[[00 Start Here]]"
tags:
  - study-plan
  - statistics
  - R
---

# 📊 Statistics — Study Plan (target 1.0)

> [!abstract] Exam facts (campUAS course page)
> - **Written computer-based exam, 90 min** — tasks combine theory with **data analysis in R** (R Markdown, like the mock exam).
> - **Allowed:** "An Introduction to R" + the **lecture notes** (both provided on the lab PCs) + **one double-sided handwritten cheat sheet** (e.g. R commands). VGU students may bring **their own keyboard** (at own risk).
> - **Mock exam** (campUAS → Mock Exam folder): Question 1 = 40 + 10 bonus points — Titanic data → Bernoulli/Binomial setup → exact probability → CLT approximation → comparison and interpretation → simulation (bonus).
> - Last year's exam was on **Mon 9 Feb 2026** → expect early/mid February 2027 (TBA).
> - VGU exercise groups: **Mon 09:00–11:30** (1-248) or **Fri 14:15–16:45** (1-250), Prof. Falkenberg.
> - **What this means:** you don't need to memorize formulas (the notes are there). You need (1) **speed in R**, (2) **choosing the right method**, (3) **clear interpretation sentences**, (4) **knowing where things are in the notes**.
> - Back to [[00 Start Here]] · [[Master Calendar]]

## 📊 Dashboard
Every note, practice page and card deck of this course. Set `status` in a note's properties (to-learn, learning, review, solid) and it shows here.

![[Study Dashboard.base#Statistics]]

## 🗺️ Course mind map
```mermaid
mindmap
  root((Statistics))
    Part 1 Probability
      models conditional Bayes
      discrete and continuous distributions
      expectation variance covariance
      LLN CLT Monte Carlo
    Part 2 Descriptive
      tables and plots
      location and spread
      correlation Pearson Spearman
      contingency tables RR OR
      DWD lab tidyverse
    Part 3 Inferential coming
      least squares and regression
      R squared ANOVA residuals
      estimation bias MSE MLE
      confidence intervals
      tests p-values errors
      chi squared and Wilcoxon
    Exam skills
      Rmd workflow
      d p q r and simulation
      interpretation sentences
      cheat sheet and page index
```

## 📍 Topic tracker
| Part | Topic | Note | Deck | Practice | Conf. | Status |
|---|---|---|---|---|---|---|
| 1 | Probability models, counting, Bayes, independence | [[ST 01 Probability Models, Counting and Bayes]] | [[ST-P1 Probability]] | [Ex02](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Statistics/Ex/Week2/Ex02_Probability_Theory.Rmd) · [Monty Hall](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Statistics/Ex/VGU_Monday/monty_hall.R) | | ☐ |
| 1 | Random variables, distributions, simulation | [[ST 02 Random Variables and Distributions]] | [[ST-P1 Probability]] | [Ex03](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Statistics/Ex/Week3/Ex03_Probability_Theory.Rmd) · [redraw game](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Statistics/Ex/Week4/Challenge_redraw_game.pdf) | | ☐ |
| 1 | Expectation, LLN, CLT, Monte Carlo | [[ST 03 Expectation, Limit Theorems and Monte Carlo]] | [[ST-P1 Probability]] | [Ex04](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Statistics/Ex/Week5/Ex04_Probability_Theory.Rmd) · [mock Q1](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Statistics/Ex/MockExam/Question1_Exam_Binomial_CLT_Titanic.Rmd) | | ☐ |
| 2 | One variable: tables, plots, centre, spread | [[ST 04 Describing One Variable]] | [[ST-P2 Descriptive]] | exercises in Notes Part 2, sections 2–9 | | ☐ |
| 2 | Two variables, contingency tables, DWD, tidyverse | [[ST 05 Two Variables, Contingency Tables and Data Workflow]] | [[ST-P2 Descriptive]] | [Ex05 DWD lab](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Statistics/Ex/Week6/Ex05_DWD_Data.pdf) + Notes Part 2, sections 10–15 | | ☐ |
| 3 | Inferential statistics | — (write ST 06+ when Part 3 is out) | — | coming | | ☐ |
| — | R basics and exam workflow | [[ST R Cookbook]] · [[ST Exam Template.Rmd]] | — | [Ex01](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Statistics/Ex/Week1/Ex01_Intro_to_R.Rmd) · [[ST Timed Tasks]] | | ☐ |

Every note follows the same layout: big picture → exam focus → sections with worked exercise solutions (collapsed) → ✍️ practice with hidden answers → ✅ Can I…? checklist. All numbers in the notes were checked (exact formulas, or the same datasets loaded outside R); simulation values vary with the seed.

Solutions: `WS2627/Statistics/Ex/WeekN/…_with_Solutions.Rmd` — open them **only after** your own attempt. Part 3: no note yet, practise it in blank Rmds.

## ⚡ R reflex drills (20 min, timed — repeat until each takes < 1 min)
1. P(X = 3), P(X ≤ 3), P(X ≥ 3) for X ~ Bin(10, 0.3)
2. 95 % quantile of N(100, 15²) · P(|Z| > 1.96)
3. Simulate 10⁵ throws of 3 dice → P(sum ≥ 15)
4. Monty Hall: win probability when switching, by simulation
5. `table` + `prop.table` of `mtcars$cyl`; barplot with ggplot
6. Quartiles, IQR and a boxplot of `iris$Sepal.Length` by species
7. Pearson and Spearman correlation of `mtcars$wt` and `mtcars$mpg` + one interpretation sentence
8. Titanic sex × survived: odds ratio, relative risk, expected counts
9. ECDF of `faithful$waiting` at 70 · histograms with 3 bin widths
10. `dplyr`: mean mpg per number of cylinders
*(after Part 3)* `lm(mpg ~ wt, mtcars)` + `summary` + R² + `confint` · `t.test` · `prop.test` · `chisq.test` · `wilcox.test`

## 🛠️ Method: get fast in R, because the notes are allowed anyway
- **One session a week (45 min, Wednesday):** open a **blank Rmd**, set a timer, solve the exercise, knit it, and only then compare with the `…_with_Solutions.Rmd` file. Write what was different into the [[Error Log]].
- **Write one interpretation sentence after every result** ("The odds of … are … times …", "p = … < 0.05, so …"). That is where points are lost, not in the code.
- **Cheat sheet grows as you go:** start from [[ST Cheat Sheet Draft]], copy it by hand, and add every R line you had to look up. Start v1 on 21–27 Dec.
- **Timed tasks:** [[ST Timed Tasks]] has three 45-minute sets in mock style (with checked answers). Use them in Phase B instead of re-doing the same sheets.
- **Know where things are in the notes PDF** (page index on side B of the cheat sheet).
- **Cards: optional.** Formulas are in the allowed notes. The ST decks ([[ST-P1 Probability]], [[ST-P2 Descriptive]]) are kept for 10-minute gaps; the R reflex drills above are the better use of time.

## 📅 Week by week (matches the [[Master Calendar]])
**Phase A, one Stats session a week (30 Nov – 24 Jan)**
- [ ] **30 Nov – 6 Dec:** Ex02 in a blank Rmd
- [ ] **7–13 Dec:** Ex03 (simulation)
- [ ] **14–20 Dec:** Ex04 (LLN / CLT)
- [ ] **21–27 Dec:** cheat sheet v1
- [ ] **28 Dec – 3 Jan:** DWD lab (Ex05) end-to-end in a new Rmd
- [ ] **4–10 Jan · 11–17 Jan:** Part 3 exercise of the week in a blank Rmd

**Phase B, build-up (25 Jan until E−14)**
- [ ] 🧪 **Mock Q1** under exam conditions (45 min, only notes PDF + Intro to R)
- [ ] **"Which test when" table** (H0, assumptions, R function, interpretation template)
- [ ] 🧪 **Full mock 1** (90 min, own keyboard): Q1 probability · Q2 descriptive on a built-in dataset · Q3 regression or a test
- [ ] Cheat sheet v2

**Phase C, exam mode**
- [ ] **E−14 … E−8:** one test type a day (H0/H1 → R → interpretation sentence) + one R reflex drill
- [ ] **E−7 and E−4:** 🧪 **full mocks 2 and 3** · final cheat sheet · practise finding things in the notes PDF fast
- [ ] **E−2 … E−1:** Error Log · check your keyboard works with the lab layout · sleep

## ⭐ Gold examples — master these
1. **Mock Q1**: exact Binomial vs. CLT vs. simulation, and *why* they differ → [[ST 03 Expectation, Limit Theorems and Monte Carlo#6. The Central Limit Theorem|ST 03 §6]]
2. **Bayes / medical test** with simulation check → [[ST 01 Probability Models, Counting and Bayes#3. Conditional probability, total probability and Bayes|ST 01 §3]]
3. **Monty Hall** → [[ST 01 Probability Models, Counting and Bayes#3. Conditional probability, total probability and Bayes|ST 01 §3]] · **redraw game** → [[ST 02 Random Variables and Distributions#7. The redraw game (Week 4 challenge) conditional distributions in action|ST 02 §7]]
4. **Birthday problem / hash collisions**: exact, simulation, SE, how many N → [[ST 01 Probability Models, Counting and Bayes#2. Uniform probability and counting|ST 01 §2]] and [[ST 03 Expectation, Limit Theorems and Monte Carlo#7. Monte Carlo approximations|ST 03 §7]]
5. **Titanic odds ratio / relative risk / expected counts** → [[ST 05 Two Variables, Contingency Tables and Data Workflow#3. Contingency tables|ST 05 §3–4]]
6. **Bin choice** and the bimodal faithful data → [[ST 04 Describing One Variable#2. Continuous data histograms|ST 04 §2]]
7. **Robustness with an outlier** (mean / sd vs. median / IQR) → [[ST 04 Describing One Variable#5. Measures of variability (spread)|ST 04 §5]]
8. **Simpson's paradox** in penguins (overall r < 0, within species r > 0) → [[ST 05 Two Variables, Contingency Tables and Data Workflow#2. Covariance and correlation|ST 05 §2]]
9. **DWD workflow** under time pressure → [[ST 05 Two Variables, Contingency Tables and Data Workflow#5. The DWD data workflow (Ex05)|ST 05 §5]]

## 📝 Your cheat sheet (double-sided, handwritten) → full draft: [[ST Cheat Sheet Draft]]
- **Side A — R syntax:** d/p/q/r table with the parameter names (`sd`, `rate`!) · `1 - p…(k - 1)` for "≥ k" · simulation recipe · `table/prop.table/addmargins` · `quantile/IQR/summary` · `cor(…, method =)` · `chisq.test()$expected` · ggplot templates (bar, histogram, boxplot, scatter) · dplyr verbs · Rmd chunk basics.
- **Side B — decisions & sentences:** which distribution when · which plot when · robust vs. non-robust · which test when (Part 3) · interpretation templates ("The odds of … are … times …", "With 95 % confidence …", "p = … < 0.05, so we reject H0 …") · **page index** of Notes Part I and II.
