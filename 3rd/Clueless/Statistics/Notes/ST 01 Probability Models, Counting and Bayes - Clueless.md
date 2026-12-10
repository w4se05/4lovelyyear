---
title: Probability Models, Counting and Bayes (explained from zero)
aliases:
  - ST 01 Clueless
course: Statistics
code: ST 01
type: clueless
companion-to: "[[ST 01 Probability Models, Counting and Bayes]]"
assumes: nothing (first note of the course)
up: "[[00 Statistics Plan]]"
prev:
next: "[[ST 02 Random Variables and Distributions - Clueless]]"
tags:
  - st
  - clueless
---

# ST 01 — Probability Models, Counting and Bayes, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[ST 01 Probability Models, Counting and Bayes]] · **Assumes:** nothing at all. This is where the Statistics course starts.
> 1. Read **[[#0. Before you start|§0]]** first. It covers: what probability means, the maths symbols the original uses, and how to read **R** code (the programming language every example is written in).
> 2. Then go section by section; the numbers match the original.
> 3. Unknown symbol or R command? See the **📖 Mini-dictionary** at the bottom.
>
> Next: [[ST 02 Random Variables and Distributions - Clueless]]

---

## 0. Before you start

### 0.1 What is a probability?
- A **random experiment** is something whose result you can't predict for sure: rolling a die, flipping a coin, drawing a card.
- Each possible result is an **outcome**. A die has 6 outcomes: 1, 2, 3, 4, 5, 6.
- A **probability** is a number from **0** (impossible) to **1** (certain) saying how likely something is. 0.5 = 50 % = "half the time".
- Intuition: if you repeated the experiment very often, the probability is the **share of times** the thing happens. A fair die shows a 6 in about 1/6 of all rolls.

### 0.2 Sets and their symbols
- A **set** is a collection of things, written in curly brackets: $\{1, 2, 3\}$. Order and repeats don't matter.

| Symbol | Read it as | Example |
|---|---|---|
| $\omega \in A$ | $\omega$ **is in** $A$ | $3 \in \{1, 2, 3\}$ |
| $B \subseteq A$ | $B$ is a **subset** of $A$ (all of B is in A) | $\{1, 2\} \subseteq \{1, 2, 3\}$ |
| $A \cup B$ | **union**: in $A$ **or** $B$ (or both) | |
| $A \cap B$ | **intersection**: in $A$ **and** $B$ | |
| $A^c$ | **complement**: everything **not** in $A$ | for a die, $\{6\}^c = \{1, \dots, 5\}$ |
| $A \setminus B$ | in $A$ but not in $B$ | |
| $\emptyset$ | the **empty set** | |
| $\lvert A \rvert$ | **how many** elements $A$ has | $\lvert\{1, 2, 3\}\rvert = 3$ |
| $\{1, \dots, 6\}^2$ | all **ordered pairs** of two numbers from 1 to 6 | (1,1), (1,2), …, (6,6): 36 pairs |
| $[0, 1]$ | all numbers from 0 to 1 (an **interval**) | |
| $[0, \infty)$ | all numbers from 0 upwards ($\infty$ = infinity) | |

- **Disjoint** sets = sets with **nothing in common** ($A \cap B = \emptyset$).
- $\bigcup_i A_i$ = the union of **all** the sets $A_1, A_2, A_3, \dots$ together.

### 0.3 Sums, products, factorials, "choose"
- $\sum$ (Greek capital **sigma**) = "**add up**": $\sum_{i=1}^{3} i = 1 + 2 + 3 = 6$.
- $\prod$ (capital **pi**) = "**multiply**": $\prod_{k=1}^{3} k = 1 \times 2 \times 3 = 6$.
- **Factorial** $n!$ = $1 \times 2 \times \dots \times n$: $4! = 24$. It counts the ways to **arrange** $n$ things in a row.
- **Binomial coefficient** $\binom{n}{k}$, read "**n choose k**" = the number of ways to **pick $k$ things out of $n$** when the order doesn't matter: $\binom{5}{2} = 10$ (from 5 friends, 10 different pairs). Formula: $\dfrac{n!}{k!\,(n-k)!}$.
- $\lfloor x \rfloor$ = round **down**: $\lfloor 100/3 \rfloor = \lfloor 33.3 \rfloor = 33$.
- $\approx$ = "approximately"; $\Rightarrow$ = "so / implies"; $\neq$ = "not equal".
- $10^{-7}$ = 0.0000001; in R, `1e5` = $1 \times 10^5$ = 100 000 and `1e-12` = 0.000000000001.

### 0.4 What R is, and how to read it
- **R** is a free programming language made for statistics. The exam is **on a computer, in R Markdown**: a document mixing normal text and boxes of R code ("**chunks**") that you run.
- R code reads top to bottom; each line is a command. `#` starts a **comment** (ignored by R).

| You see | Meaning |
|---|---|
| `x <- 5` | **store** 5 under the name `x` (the arrow means "gets") |
| `c(1, 2, 3)` | **c**ombine values into a **vector** (a list of values) |
| `1:6` | the numbers 1, 2, 3, 4, 5, 6 |
| `x[2]` | the **2nd** element of x; `x[x > 3]` = the elements bigger than 3 |
| `f(a, b)` | run the **function** `f` with inputs a and b |
| `function(A) …` | **define** your own little function with input A |
| `==`, `!=`, `<`, `>=` | equal?, not equal?, less?, at least? (answer: `TRUE` or `FALSE`) |
| `&`, `\|`, `!` | and, or, not (for TRUE/FALSE values) |
| `%%` | **remainder** of a division: `7 %% 3` = 1 |
| `sum(x)`, `prod(x)`, `mean(x)` | add up, multiply, average |
| `set.seed(1)` | fix the random generator so the "random" results are the same each run |

- **The key trick:** `mean()` of TRUE/FALSE values gives the **share of TRUEs** (TRUE counts as 1, FALSE as 0). `mean(c(TRUE, FALSE, TRUE, TRUE))` = 0.75. That's how R estimates probabilities.

### 0.5 How to read the original's boxes
`[!definition]` = definition · `[!example]-` = worked example, folded (click to open) · `[!warning]` (⚠️) = trap · `[!question]-` = practice question with hidden answer · `[!tip]` = advice. The front matter at the top names the **source** (the lecture notes, "Part 1") and the **sheets** (Ex01, Ex02 = exercise sheets).

---

## The two opening boxes, decoded
- **Big picture:** a **probability model** describes a random experiment with three ingredients ([[#1. Probability models|§1]]): **$\Omega$** (Greek capital **omega**) = the set of **all outcomes**; **$\mathcal{F}$** (a curly F) = the **events** you may ask about; **$P$** = the rule giving each event a probability between 0 and 1.
  Almost every exam question in Part 1 is solved by one of four moves:
  1. **count** outcomes when all are equally likely ([[#2. Uniform probability and counting|§2]]);
  2. **use the rules** to turn a hard event into easier ones ([[#1.1 The everyday rules|§1.1]]);
  3. **condition** on information, with total probability and Bayes ([[#3. Conditional probability, total probability and Bayes|§3]]);
  4. **simulate** in R and compare with the exact answer ([[#5. The simulation recipe, decoded|§5]]).
  The course always wants **both**: the exact answer with pen and paper, **and** an R check.
- **Exam focus:** a 90-minute computer exam in R Markdown, notes allowed. Recognise the structure (ordered? with replacement? stages? independent?), write the formula and the R line (a simulated probability is always `mean(<TRUE/FALSE vector>)`), build a tree or table for Bayes, and explain each result **in one sentence**. You don't need to memorise formulas (your notes are on the PC), but you must know **which** one to use, fast.

---

## 1. Probability models

### The three ingredients, decoded
- **Sample space $\Omega$**: the set of **all possible outcomes** $\omega$ (small **omega**). A die: $\Omega = \{1, \dots, 6\}$. Two dice: $\Omega = \{1, \dots, 6\}^2$, the 36 **ordered pairs** (first die, second die). A waiting time: $\Omega = [0, \infty)$, any number from 0 up.
- **Event** = a **set of outcomes**, i.e. a subset of $\Omega$: something you can ask about. "The sum is 10" = $\{(4,6), (5,5), (6,4)\}$. "It happens" means the outcome lies in that set.
- **$\mathcal{F}$** = the collection of all events you're allowed to ask about. It must be a **$\sigma$-algebra** (sigma-algebra), which just means three tidiness rules:
  1. $\Omega$ itself is an event ("something happens");
  2. if $A$ is an event, so is "not $A$" ($A^c$);
  3. if $A_1, A_2, \dots$ are events, so is "at least one of them happens" ($\bigcup_i A_i$; "countable" = you can number them 1, 2, 3, …).
  For a **finite** $\Omega$ you simply allow **every** subset. That collection is the **power set**; it has $2^{|\Omega|}$ members (each outcome is either in or out).
- **Probability measure $P$** assigns each event a number in $[0, 1]$ such that:
  1. $P(\Omega) = 1$ (something certainly happens);
  2. **countable additivity**: for events that **can't happen together** (disjoint), the probability that one of them happens = the **sum** of their probabilities.

**The tip box ("why a σ-algebra at all?"):** on finite sample spaces it never matters. On a continuous one like $[0, 1]$, mathematicians found bizarre subsets to which no sensible "length" can be assigned, so they restrict to well-behaved sets (the "**Borel sets**"). For the exam: know the three rules, and that finite $\Omega$ → all subsets.

### 1.1 The everyday rules

| Rule | Formula | In words |
|---|---|---|
| Complement | $P(A^c) = 1 - P(A)$ | "**at least one**" = 1 − P("**none**"): often far easier |
| Empty set | $P(\emptyset) = 0$ | |
| Monotonicity | $B \subseteq A \Rightarrow P(B) \leq P(A)$ | a smaller event can't be more likely; also $P(A \setminus B) = P(A) - P(B)$ |
| Inclusion–exclusion | $P(A \cup B) = P(A) + P(B) - P(A \cap B)$ | adding both **double-counts** the overlap, so subtract it once |
| … for 3 sets | add the singles, subtract the pairs, add back the triple | |
| Union bound | $P(A \cup B) \leq P(A) + P(B)$ | quick upper limit |
| Finite $\Omega$ | $P(A) = \sum_{\omega \in A} P(\{\omega\})$ | add up the probabilities of the outcomes inside $A$ |

**The worked examples, decoded:**
- **Ex. 1.2.10:** $\Omega = \{1, 2, 3\}$ with probabilities ½, ⅓, ⅙.
  - (a) $\mathcal{F}$ = all $2^3 = 8$ subsets (listed in the original).
  - (b) $P(\{1, 2\}) = ½ + ⅓ = 5/6$ (add the outcomes).
  - (d) Which events have probability ½? $\{1\}$, and $\{2, 3\}$ ($⅓ + ⅙ = ½$).
  - **The R code:** `p` is a vector whose entries are **named** by the outcomes (the backticks allow names like `1`); `sum(p[c("1","2")])` adds the probabilities of outcomes 1 and 2. `sapply(subs, function(A) …)` runs the little function on **every** subset in the list and collects the results. The final line keeps the subsets whose value is ½.
  - ⚠️ **Floating-point warning:** computers store decimals approximately ($⅓$ isn't exact), so test "is it ½?" as `abs(x - 0.5) < 1e-12` ("is the distance tiny?"), never with `==`.
- **Ex. 1.2.12:** $P(\{1\}) = ½$ and $P(\{1, 2\}) = ⅔$. Since $\{1\}$ and $\{2\}$ are disjoint, $P(\{2\}) = ⅔ - ½ = ⅙$.
- **Ex. 1.2.13 ("is this a valid P?"):** check additivity everywhere: $P(\{2, 3\})$ is given as 0.7 but should be $0.5 + 0.3 = 0.8$ → **not valid**.
- **Ex. 1.3.2 (divisible by 3 or 5, numbers 1–100):** multiples of 3: $\lfloor 100/3 \rfloor = 33$; of 5: 20; of **both** (= of 15): 6, counted twice → $33 + 20 - 6 = 47$ → $P = 0.47$.
  - **The R code:** `sample(1:100, N, replace = TRUE)` draws N random numbers from 1–100 (**with replacement** = a number can come up again). `x %% 3 == 0` = "remainder 0 when divided by 3" = divisible by 3. `|` = or. `mean(…)` = the share of TRUEs = the estimated probability.
- **Ex. 1.3.4–1.3.6** use inclusion–exclusion in words. E.g. "watch the 6 pm news with ⅔, the 11 pm news with ½, both with ⅓" → only 6 pm = $⅔ - ⅓ = ⅓$; neither = $1 - (⅔ + ½ - ⅓) = ⅙$.
  - Ex. 1.3.6 asks for the **largest and smallest possible** $P(A \cup B)$: largest = $P(A) + P(B)$ (if they never overlap), smallest = the bigger of the two (if one always includes the other).

---

## 2. Uniform probability and counting
- **Uniform (Laplace) model:** if all outcomes are **equally likely**, then
$$P(A) = \frac{|A|}{|\Omega|} = \frac{\text{favourable outcomes}}{\text{possible outcomes}}$$
- So probability becomes **counting**. **Trap:** pick $\Omega$ so outcomes **really** are equally likely. With two dice, use the 36 **ordered** pairs: "a 4 and a 6" can happen two ways, (4,6) and (6,4), while "two 5s" only one way. The 21 unordered combinations are **not** equally likely.

### 2.1 The counting table, with everyday examples
Picking $k$ items from $n$:

| | Order matters | Order doesn't matter |
|---|---|---|
| **with** replacement (repeats allowed) | $n^k$, e.g. a 4-digit PIN: $10^4$ | $\binom{n+k-1}{k}$ (rarely needed) |
| **without** replacement (no repeats) | $\dfrac{n!}{(n-k)!}$, e.g. gold/silver/bronze among 10 runners: $10 \cdot 9 \cdot 8$ | $\binom{n}{k}$, e.g. lottery numbers, a card hand |

R: `factorial(n)`, `choose(n, k)`, `prod(n:(n-k+1))` (the product $n(n-1)\cdots(n-k+1)$), `combn(x, k)` (lists all $k$-element subsets).

**The worked examples, decoded:**
- **Two dice, sum 10:** 36 ordered pairs; favourable: (4,6), (5,5), (6,4) → $3/36 = 1/12$.
  - **R:** `sample(1:6, 2 * N, replace = TRUE)` rolls 2N dice; `matrix(…, ncol = 2)` arranges them into N rows of 2 (it fills **column by column**: the first N rolls go into column 1). Each **row** is one experiment; `rowSums` adds each row; `mean(s == 10)` = share of sums equal to 10.
  - `expand.grid(1:6, 1:6)` lists all 36 pairs, giving the **exact** answer by counting.
- **Poker hands** (a deck: 52 cards = 13 values × 4 suits; a hand = 5 cards, order irrelevant) → $|\Omega| = \binom{52}{5} = 2\,598\,960$.
  - (a) one specific hand → 1 way.
  - (b) all spades: choose 5 of the 13 spades → $\binom{13}{5} = 1287$.
  - (c) no two cards of the same value: choose 5 different values ($\binom{13}{5}$), then a suit for each card ($4^5$).
  - (d) **full house** (three of one value + two of another): the triple's value (13 ways) × which 3 of its 4 suits ($\binom{4}{3}$) × the pair's value (12 left) × which 2 suits ($\binom{4}{2}$) = 3744.
- **The birthday problem:** among $C$ people, what's the chance that **two share a birthday** (365 days, all equally likely)?
  - (a) two people: the second must match the first's day: $1/365$.
  - (b) **all** share one day: $365 / 365^C$.
  - (c) **some pair** matches: easier via the complement "**all different**": the first person has 365 free days, the second 364, … so $P(\text{all different}) = \dfrac{365 \cdot 364 \cdots (365 - C + 1)}{365^C}$, and $P(\text{match}) = 1 -$ that.
  - (d) Already **23** people give more than 50 %, because there are $\binom{23}{2} = 253$ **pairs**, each a small chance.
  - **R:** `p_match(C)` computes the exact formula with `prod`. `which(sapply(1:60, p_match) > 0.5)[1]` = the first C where it passes 0.5. The simulation: `sample(1:365, C, replace = TRUE)` gives C random birthdays; `duplicated()` marks repeats; `any()` asks "is there at least one?"; `replicate(N, …)` repeats the whole experiment N times.
- **Ex. 1.4.18** (first 7 on the third roll of two dice): a sum of 7 has probability 6/36 = 1/6; "not 7, not 7, then 7" = $(5/6)^2 (1/6)$.
- **Ex. 1.4.19** (three dice, exactly two equal): the pair's value (6) × the odd die's value (5) × which die is the odd one (3) = 90 of 216.

---

## 3. Conditional probability, total probability and Bayes

### 3.1 Conditional probability
$$P(A \mid B) = \frac{P(A \cap B)}{P(B)}$$
- Read "**the probability of A given B**": once you **know** $B$ happened, only the outcomes in $B$ are still possible. $B$ becomes the new "whole world", and you rescale ("**renormalise**") so it totals 1.
- Example: a die shows an even number ($B = \{2, 4, 6\}$); probability it's a 6? $P(\{6\} \cap B)/P(B) = (1/6)/(1/2) = 1/3$.
- **Multiplication rule** (the same formula rearranged): $P(A \cap B) = P(B) \cdot P(A \mid B)$. That's how you read a **tree diagram**: multiply along the branches.

### 3.2 Total probability and Bayes
- A **partition** = events $B_1, \dots, B_k$ that **don't overlap** and **together cover everything** (like the possible causes: urn 1 or urn 2).
- **Total probability:** $P(A) = \sum_i P(A \mid B_i) \cdot P(B_i)$: add up "probability of $A$ along each path of the tree".
- **Bayes' theorem:**
$$P(B_j \mid A) = \frac{P(A \mid B_j) \cdot P(B_j)}{\sum_i P(A \mid B_i) \cdot P(B_i)}$$
  In words: **posterior = likelihood × prior / total**.
  - **Prior** $P(B_j)$: how likely a cause was **before** the evidence;
  - **likelihood** $P(A \mid B_j)$: how likely the evidence is **if** that cause holds;
  - **posterior** $P(B_j \mid A)$: how likely the cause is **after** seeing the evidence.
  - Bayes "**turns the condition around**": from "evidence given cause" (easy to know) to "cause given evidence" (what you want).

**The worked examples, decoded:**
- **Three coins, first is heads given exactly two heads:** the condition leaves HHT, HTH, THH (equally likely); the first is H in two of them → $2/3$.
  - **R:** `X` is a matrix of N rows × 3 coin flips. `E <- rowSums(X == "H") == 2` marks the rows with exactly two heads. `mean(X[E, 1] == "H")` = among **only those rows**, the share where coin 1 is H.
  - **The key simulation idea: conditioning = keep only the rows where the condition holds**, then average there. Equivalent: `mean(A & B) / mean(B)` (the definition of [[#3.1 Conditional probability|§3.1]]).
- **Two urns:** urn 1 has 3 red and 2 blue balls, urn 2 has 4 red and 7 blue; pick an urn by coin flip, draw a ball.
  - Total: $P(\text{blue}) = ½ \cdot ⅖ + ½ \cdot \tfrac{7}{11} \approx 0.518$.
  - Bayes: $P(\text{urn 2} \mid \text{blue}) = (½ \cdot \tfrac{7}{11}) / 0.518 \approx 0.614$. Seeing blue makes urn 2 (the bluer one) more likely.
  - **R:** `runif(N)` makes N random numbers between 0 and 1 (**u**niform); `runif(N) < 2/5` is TRUE with probability 2/5. `ifelse(urn == 1, a, b)` takes `a` where the urn is 1 and `b` otherwise.
- **The medical test (the "base-rate" effect):** a disease affects 1 % of people (**prevalence**). The test catches 99 % of sick people (**sensitivity**) but also wrongly flags 5 % of healthy people (**false-positive rate**).
  - Build the **2 × 2 table** of shares (sick/healthy × positive/negative): sick and positive = $0.99 \times 0.01 = 0.0099$; healthy and positive = $0.05 \times 0.99 = 0.0495$; all positives = 0.0594.
  - $P(\text{sick} \mid +) = 0.0099 / 0.0594 \approx 0.167$.
  - **One-sentence interpretation:** only about **1 in 6** people with a positive test is actually sick, because healthy people are 99 times as common, so their 5 % false alarms outnumber the true cases.
- **Monty Hall:** a game show with three doors, a **car** behind one and **goats** behind the others. You pick a door; the host, who **knows** where the car is, opens **another** door showing a goat, and offers you a switch.
  - **Staying** wins only if your first pick was right: $1/3$.
  - **Switching** wins whenever your first pick was wrong ($2/3$): the host had to avoid the car, so the remaining door hides it. **Switch.**
  - The Bayes version in the original does the same with the host's door-opening probabilities.
  - **R:** `setdiff(1:3, pr)` = the doors other than `pr`. `6 - prize - pick` uses that the doors add up to $1 + 2 + 3 = 6$, so subtracting two door numbers gives the third.
  - ⚠️ **A nasty R trap:** `sample(x, 1)` where `x` is a **single number**, e.g. 5, does **not** return 5. It samples from **1:5**! So `sample(setdiff(…), 1)` breaks when only one door is left. The fix: only use `sample()` when there really are 2 choices, or convert to text first.
  - **Discussion 1.5.23:** if the host opens a door **at random** (and might have shown the car), then, given he showed a goat, switching gives only ½. **The host's rule is part of the model.**
- **The other conditional examples:**
  - **1.5.5:** among outcomes with exactly three 2s on four dice, count those where die 1 is a 2.
  - **1.5.7:** an "odd number of heads" leaves 4 of the 8 outcomes, one of them HHH.
  - **1.5.16 (three cards: red/red, blue/blue, red/blue):** if a red face is showing, the red/red card is twice as likely as the mixed one, because it has **two** red faces → $2/3$, not ½.
  - **1.5.20:** among the 25 ways three dice sum to 12, five start with a 4.
  - **1.5.21 (craps,** a dice game where certain first sums win immediately and others set a "point" you must roll again before a 7): the original gives the full calculation.

---

## 4. Independence
- $A$ and $B$ are **independent** if $P(A \cap B) = P(A) \cdot P(B)$. Equivalently, $P(A \mid B) = P(A)$: **knowing $B$ doesn't change the chance of $A$**. Two different coins: the first landing heads tells you nothing about the second.
- Several events are **mutually independent** if the product rule holds for **every** group of them (every pair, every triple, …).
- **Pairwise independence** (every **pair** works) does **not** guarantee mutual independence (example below).
- ⚠️ **Independent ≠ disjoint.** Disjoint events (with positive probability) are strongly **dependent**: if one happens, the other **can't**.

**The worked examples, decoded:**
- **Red and blue die** (A = equal numbers, B = sum 12, C = red shows 4, D = blue shows 4):
  - A and B: "sum 12" is only (6,6), which is also "equal", so $P(A \cap B) = 1/36$, but $P(A)P(B) = 1/216$ → **dependent**.
  - A and C, A and D, C and D: each product rule works → independent **in pairs**.
  - All three: "equal **and** red 4 **and** blue 4" = (4,4), probability $1/36$, but the product would be $1/216$ → **not mutually independent**. (If red and blue both show 4, they're automatically equal.)
- **The urn with 8 red and 12 blue balls, draw 5 without putting back:** the probability of exactly $k$ red is
$$\frac{\binom{8}{k}\binom{12}{5-k}}{\binom{20}{5}}$$
  (ways to choose k reds × ways to choose the rest from the blues ÷ all ways to choose 5). This pattern is called **hypergeometric**; `dhyper(k, m = 8, n = 12, k = 5)` computes it in R. The simulation draws from `c(rep(1, 8), rep(0, 12))` (eight 1s for red, twelve 0s for blue; `rep` = repeat), sums the 1s, and `table` counts how often each k occurred. `factor(…, levels = k)` makes sure even values that never came up get counted (as 0).

---

## 5. The simulation recipe, decoded
- `set.seed(1)`: makes the "random" numbers repeatable, so others can reproduce your result.
- `N <- 1e5`: the number of repetitions (100 000).
- `one <- function() {…}`: one run of the experiment, returning TRUE if the event happened.
- `replicate(N, one())`: run it N times → a vector of TRUE/FALSE.
- `p_hat <- mean(Y)`: the share of TRUEs = the **estimated probability** ("p hat": a hat means "estimate").
- `se <- sqrt(p_hat * (1 - p_hat) / N)`: the **standard error**, how much the estimate typically wobbles (`sqrt` = square root).
- `p_hat ± 1.96 * se`: a range that contains the true probability with about **95 %** certainty (a **confidence interval**; explained in ST 03).
- `sample(…, replace = TRUE)` = with replacement (dice, coins); the **default is without** (cards, urns); `prob = p` gives unequal chances.
- **Vectorise** when you can: generate all N experiments at once in a matrix and use `rowSums`/`rowMeans`. It's far faster than `replicate`.
- **Precision grows slowly:** the error shrinks like $1/\sqrt{N}$, so **100 times** more simulations give only **10 times** more precision (ST 03).

---

## ✍️ The practice questions, decoded
1. **The three axioms and σ-algebra rules** → [[#1. Probability models|§1]].
2. **Uniform on 1–8:** $P(\{1, 2\}) = 2/8$; events with probability ½ = all sets of 4 outcomes = $\binom{8}{4} = 70$ of them.
3. **$P(\{1\}) = 0.1$:** the rest has $1 - 0.1$; the smallest possible $P(\{1, 2, 3\})$ is 0.1 (give 2 and 3 probability 0).
4. **At least one six in four rolls:** complement "no six" = $(5/6)^4$ → $1 - (5/6)^4$. Simulation: roll 4 dice, `any(… == 6)`, repeat, `mean`.
5. **All four aces in one bridge hand** (four hands of 13): wherever the ace of spades lands, the other 3 aces must land in **the same** hand: 12 of the remaining 51 places, then 11 of 50, then 10 of 49.
6. **Defective item from M2?** → Bayes, like the urn: total defective rate 0.032; $0.4 \times 0.05 / 0.032 = 0.625$.
7. **Disjoint and independent?** → No ([[#4. Independence|§4]]).
8. **Two R expressions for $P(A \mid B)$** → `mean(A[B])` and `mean(A & B) / mean(B)` ([[#3.2 Total probability and Bayes|§3.2]]).
9. **The `sample` bug** → the ⚠️ trap in [[#3.2 Total probability and Bayes|§3.2]] (Monty Hall).
10. **Die, then that many coins:** total probability over the die's value (each ⅙), with `dbinom(3, d, 0.5)` = the probability of exactly 3 heads among d coins (ST 02 explains `dbinom`); then Bayes for "die = 5 given 3 heads".

## ✅ The "Can I…?" list, decoded
(Ω, F, P) → [[#1. Probability models|§1]] · rules → [[#1.1 The everyday rules|§1.1]] · counting → [[#2.1 The counting table, with everyday examples|§2.1]] · birthday → [[#2.1 The counting table, with everyday examples|§2.1]] · conditioning → [[#3.1 Conditional probability|§3.1]] · trees, Bayes → [[#3.2 Total probability and Bayes|§3.2]] · independence → [[#4. Independence|§4]] · Monty Hall → [[#3.2 Total probability and Bayes|§3.2]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| $\Omega$, $\omega$ | sample space (all outcomes), one outcome |
| $\mathcal{F}$, σ-algebra, power set | allowed events; the three tidiness rules; all subsets |
| $P$, probability measure | the rule assigning probabilities |
| $P(A \mid B)$ | probability of A given B |
| $\binom{n}{k}$, `choose(n, k)` | ways to pick k of n, order irrelevant |
| $n!$, `factorial(n)` | 1 × 2 × … × n |
| $\sum$, $\prod$ | add up / multiply |
| $\cup$, $\cap$, $A^c$, $\setminus$ | or / and / not A / without |
| Base-rate effect | rare causes give many false positives |
| Bayes' theorem | posterior = likelihood × prior / total |
| `c()`, `<-`, `1:6` | combine values / store / the numbers 1 to 6 |
| Complement rule | P(not A) = 1 − P(A) |
| Conditioning (simulation) | keep only rows where the condition holds |
| Confidence interval | range likely to contain the true value (ST 03) |
| Countable additivity | P of "one of several disjoint events" = sum |
| Disjoint | no outcome in common |
| `dhyper`, `dbinom` | R's exact hypergeometric / binomial probabilities |
| `duplicated`, `any`, `which` | marks repeats / "is any TRUE?" / positions of TRUEs |
| Event | a set of outcomes |
| `expand.grid` | all combinations of the given values |
| Floating-point tolerance | compare decimals with `abs(x - y) < tiny` |
| Hypergeometric | drawing without replacement, counting successes |
| `ifelse(cond, a, b)` | a where cond is TRUE, b elsewhere |
| Inclusion–exclusion | P(A or B) = P(A) + P(B) − P(A and B) |
| Independent (pairwise / mutual) | knowing one doesn't change the other (in pairs / for every group) |
| `matrix(…, ncol = 2)`, `rowSums` | arrange into rows of 2 (filled column-wise) / add each row |
| `mean` of TRUE/FALSE | share of TRUEs = estimated probability |
| Monty Hall | game-show puzzle: switching wins 2/3 |
| Partition | non-overlapping events covering everything |
| Prevalence, sensitivity, false-positive rate | share sick / P(+ given sick) / P(+ given healthy) |
| Prior, likelihood, posterior | before evidence / evidence given cause / after evidence |
| R, R Markdown, chunk | statistics language / text + code document / a code box |
| `replicate(N, …)` | repeat an experiment N times |
| `runif(N)` | N random numbers between 0 and 1 |
| `sample(x, size, replace)` | random draws (watch the single-number trap) |
| `sapply(list, f)` | apply f to each element |
| `set.seed` | make random results repeatable |
| Standard error (se) | typical wobble of an estimate |
| Uniform (Laplace) model | all outcomes equally likely: favourable / possible |
| Union bound | P(A or B) ≤ P(A) + P(B) |

---
➡️ Now open [[ST 01 Probability Models, Counting and Bayes]] and read it from the top. Next companion: [[ST 02 Random Variables and Distributions - Clueless]]
