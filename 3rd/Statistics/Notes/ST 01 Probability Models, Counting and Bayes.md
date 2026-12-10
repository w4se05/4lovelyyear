---
title: Probability Models, Counting, Conditional Probability, Bayes and Independence
aliases:
  - ST 01
course: Statistics
code: ST 01
type: note
part: 1 (Probability), chapter 1
source: WS2627/Statistics/Lect/Statistics_Part_1_Nov_19_2026.pdf, chapter 1 (printed p. 5–18)
sheet: Ex01 (Intro to R), Ex02 (all 10 exercises), Monty Hall script
status:
up: "[[00 Statistics Plan]]"
prev:
next: "[[ST 02 Random Variables and Distributions]]"
clueless: "[[ST 01 Probability Models, Counting and Bayes - Clueless]]"
cards:
  - "[[ST-P1 Probability]]"
tags:
  - st
  - note
---

# ST 01 — Probability Models, Counting and Bayes

> [!nav] ↑ [[00 Statistics Plan|Plan]] · → [[ST 02 Random Variables and Distributions|ST 02]] · 🐣 [[ST 01 Probability Models, Counting and Bayes - Clueless|Clueless version]] · 🃏 [[ST-P1 Probability|Cards ST-P1]]

> [!abstract] The big picture
> A **probability model** describes a random experiment with three things: the set of all outcomes **$\Omega$**, the collection of events **$\mathcal{F}$** we may ask about, and a rule **$P$** that gives every event a number between 0 and 1.
> Almost every exam question in Part 1 reduces to one of four moves:
> 1. **Count** (uniform $\Omega$): $P(A) = |A| / |\Omega|$.
> 2. **Use the rules** (complement, inclusion–exclusion) to turn a hard event into easy ones.
> 3. **Condition** ($P(A \mid B)$, total probability, Bayes) when information arrives in stages.
> 4. **Simulate** in R and compare the estimate with the exact answer.
>
> The course always asks for **both**: the exact answer "with pen and paper" **and** an R check (exact with `choose()` etc., or a simulation with `sample()` + `mean()`).

> [!info] Exam focus (computer-based, R Markdown, 90 min, notes allowed)
> - Recognise the structure: ordered or not, with or without replacement, stages (tree), independence.
> - Write the exact formula ==and== the R line. A probability from simulation is always `mean(<logical vector>)`.
> - Bayes questions: build the ==tree / table==, then $P(\text{cause} \mid \text{evidence}) = \dfrac{\text{joint}}{\text{total}}$.
> - Explain in ==one sentence== what a result means (e.g. "only 1 in 6 positive tests comes from a sick person because the disease is rare").
> - The notes are on the PC: you do not need to memorise formulas, but you must know ==which== one to use, fast.

---

## 1. Probability models

> [!definition] Probability model $(\Omega, \mathcal{F}, P)$
> - **Sample space $\Omega$**: the set of all possible outcomes $\omega$. Examples: a die $\Omega = \{1, \dots, 6\}$; two dice $\Omega = \{1, \dots, 6\}^2$ (36 ordered pairs); a waiting time $\Omega = [0, \infty)$.
> - **Events** $A \subseteq \Omega$: the things we can ask about ("the sum is 10"). The collection $\mathcal{F}$ of events is a **$\sigma$-algebra**:
>   1. $\Omega \in \mathcal{F}$;
>   2. if $A \in \mathcal{F}$ then $A^c \in \mathcal{F}$ (closed under complement);
>   3. if $A_1, A_2, \dots \in \mathcal{F}$ then $\bigcup_i A_i \in \mathcal{F}$ (closed under countable unions).
>   For a finite $\Omega$ we simply take $\mathcal{F}$ = all subsets (the power set, $2^{|\Omega|}$ events).
> - **Probability measure $P: \mathcal{F} \to [0, 1]$** with
>   1. $P(\Omega) = 1$;
>   2. **countable additivity**: for pairwise **disjoint** $A_1, A_2, \dots$: $P\left(\bigcup_i A_i\right) = \sum_i P(A_i)$.

^def-probability-model-omega-mathcalf-p

> [!tip] Why a $\sigma$-algebra at all?
> On a finite $\Omega$ it is never a problem. On $\Omega = [0, 1]$ one cannot assign a "length" to every weird subset consistently, so we restrict to the Borel sets. Exam-wise: know the three closure properties and that the power set is the default for finite $\Omega$.

### 1.1 The rules you use all the time
| Rule                         | Formula                                         | Typical use                   |
| ---------------------------- | ----------------------------------------------- | ----------------------------- |
| Complement | $P(A^c) = 1 - P(A)$ | "at least one" $= 1 - P(\text{none})$ |
| Empty set | $P(\emptyset) = 0$ | |
| Monotonicity | $B \subseteq A \Rightarrow P(B) \leq P(A)$, and $P(A \setminus B) = P(A) - P(B)$ | bounds |
| Inclusion–exclusion (2 sets) | $P(A \cup B) = P(A) + P(B) - P(A \cap B)$ | "A or B" |
| Inclusion–exclusion (3 sets) | $P(A \cup B \cup C) = \sum P(\text{single}) - \sum P(\text{pairs}) + P(A \cap B \cap C)$ | |
| Union bound | $P(A \cup B) \leq P(A) + P(B)$ | quick upper bound |
| Finite $\Omega$ | $P(A) = \sum_{\omega \in A} P(\{\omega\})$ | add the outcome probabilities |


> [!example]- Ex02 ex. 1 = Exercise 1.2.10 ($\Omega = \{1,2,3\}$, $P(\{1\}) = 1/2$, $P(\{2\}) = 1/3$, $P(\{3\}) = 1/6$)
> **(a)** $\mathcal{F}$ = all $2^3 = 8$ subsets: $\emptyset, \{1\}, \{2\}, \{3\}, \{1,2\}, \{1,3\}, \{2,3\}, \Omega$.
> **(b)** $P(\{1,2\}) = 1/2 + 1/3 = \mathbf{5/6}$. **(c)** $P(\Omega) = \mathbf{1}$.
> **(d)** Events with probability $1/2$: **$\{1\}$** and **$\{2,3\}$** ($1/3 + 1/6 = 1/2$).
> ```r
> p <- c(`1` = 1/2, `2` = 1/3, `3` = 1/6)          # named vector: names = outcomes
> sum(p[c("1", "2")])                              # 0.8333
> subs <- list(c(), "1", "2", "3", c("1","2"), c("1","3"), c("2","3"), c("1","2","3"))
> vals <- sapply(subs, function(A) if (length(A)) sum(p[A]) else 0)
> names(vals) <- c("∅","{1}","{2}","{3}","{1,2}","{1,3}","{2,3}","Ω")
> vals[abs(vals - 0.5) < 1e-12]                    # {1} and {2,3}
> ```
> Bonus "automatically": `subs <- unlist(lapply(0:3, function(k) combn(c("1","2","3"), k, simplify = FALSE)), recursive = FALSE)`.
> ⚠️ Compare floating-point numbers with a tolerance (`abs(x - 0.5) < 1e-12`), never with `==`.

> [!example]- Exercise 1.2.12 and 1.2.13 (is this a valid P?)
> **1.2.12:** $P(\{1\}) = 1/2$, $P(\{1,2\}) = 2/3 \Rightarrow P(\{2\}) = 2/3 - 1/2 = \mathbf{1/6}$ (additivity on disjoint $\{1\}$, $\{2\}$).
> **1.2.13:** singletons $0.2 + 0.5 + 0.3 = 1$ ✓, $P(\{1,2\}) = 0.7 = 0.2 + 0.5$ ✓, $P(\{1,3\}) = 0.5 = 0.2 + 0.3$ ✓, but $P(\{2,3\}) = 0.7 \neq 0.5 + 0.3 = 0.8$ ✗. **Not valid**: additivity fails for $\{2\}$ and $\{3\}$.

> [!example]- Ex02 ex. 2 = Exercise 1.3.2 (divisible by 3 or 5, uniform on 1..100)
> Inclusion–exclusion: $\lfloor 100/3 \rfloor + \lfloor 100/5 \rfloor - \lfloor 100/15 \rfloor = 33 + 20 - 6 = 47 \Rightarrow P = \mathbf{0.47}$.
> ```r
> N <- 1e5
> x <- sample(1:100, N, replace = TRUE)            # N iid uniform draws
> c(estimate = mean(x %% 3 == 0 | x %% 5 == 0), exact = 47/100)
> ```
> `%%` is the remainder, `|` is the vectorised "or". `mean()` of a logical vector = proportion of TRUE.

> [!example]- Exercises 1.3.4 – 1.3.6 (inclusion–exclusion in words)
> **1.3.4** (6 pm news 2/3, 11 pm 1/2, both 1/3): only 6 pm $= 2/3 - 1/3 = \mathbf{1/3}$; neither $= 1 - (2/3 + 1/2 - 1/3) = \mathbf{1/6}$.
> **1.3.5** (late 10 %, early 20 %, both 5 %): $0.10 + 0.20 - 0.05 = \mathbf{0.25}$.
> **1.3.6** (right knee 15 %, left 10 %): P(at least one) is **largest** (0.25) if the two never happen together, **smallest** (0.15) if "left sore" always implies "right sore". Bounds: $\max(P(A), P(B)) \leq P(A \cup B) \leq P(A) + P(B)$.

---

## 2. Uniform probability and counting

> [!definition] Uniform (Laplace) model
> If $\Omega$ is finite and all outcomes are equally likely: **$P(A) = \dfrac{|A|}{|\Omega|}$** = favourable / possible.
> Everything is then a counting problem. **Choose $\Omega$ so that outcomes really are equally likely** (two dice: 36 *ordered* pairs, not 21 unordered ones).

^def-uniform-laplace-model

### 2.1 The counting table
| Select $k$ from $n$ | Order matters | Order does not matter |
|---|---|---|
| **with** replacement | $n^k$ | $\binom{n+k-1}{k}$ (rarely needed) |
| **without** replacement | $n(n-1)\cdots(n-k+1) = \dfrac{n!}{(n-k)!}$ | **$\binom{n}{k} = \dfrac{n!}{k!\,(n-k)!}$** |

R: `factorial(n)`, `choose(n, k)`, `prod(n:(n-k+1))`, all subsets of size k: `combn(x, k)`.

> [!example]- Ex02 ex. 3 = Example 1.4.6 (two dice, sum = 10)
> $\Omega$ = 36 ordered pairs, favourable (4,6), (5,5), (6,4) $\Rightarrow \mathbf{3/36 = 1/12} \approx 0.0833$.
> ```r
> N <- 1e6
> s <- rowSums(matrix(sample(1:6, 2 * N, replace = TRUE), ncol = 2))  # N rows = N throws of 2 dice
> c(exact = 3/36, mc = mean(s == 10))
> ```
> `matrix(…, ncol = 2)` fills **by column**: column 1 = first N draws, column 2 = next N draws. Each row is one experiment.
> Exact in R without thinking: `g <- expand.grid(1:6, 1:6); mean(rowSums(g) == 10)`.

> [!example]- Ex02 ex. 4 = Exercise 1.4.13 (five-card poker hands)
> $|\Omega| = \binom{52}{5} = 2\,598\,960$.
>
> | Event | Count | Probability |
> |---|---|---|
> | (a) four aces + king of spades | 1 | $3.85 \cdot 10^{-7}$ |
> | (b) all spades | $\binom{13}{5} = 1287$ | **0.000495** |
> | (c) no pair (5 different values) | $\binom{13}{5} \cdot 4^5$ | **0.5071** |
> | (d) full house | $13 \cdot \binom{4}{3} \cdot 12 \cdot \binom{4}{2} = 3744$ | **0.001441** |
>
> Logic of (c): choose 5 different values, then one of 4 suits for each card. Logic of (d): value of the triple (13), which 3 suits ($\binom{4}{3}$), value of the pair (12 left), which 2 suits ($\binom{4}{2}$).
> ```r
> total <- choose(52, 5)
> c(aces_K = 1/total, spades = choose(13,5)/total,
>   no_pairs = choose(13,5) * 4^5 / total,
>   full_house = 13*choose(4,3)*12*choose(4,2) / total)
> ```

> [!example]- Ex02 ex. 5 = Challenge 1.4.30 (birthday problem)
> **(a)** $C = 2$: $P(\text{same}) = \mathbf{1/365} \approx 0.00274$. **(b)** all $C$ share one day: $365 / 365^C = \mathbf{(1/365)^{C-1}}$.
> **(c)** some pair matches: $P = 1 - \dfrac{365 \cdot 364 \cdots (365 - C + 1)}{365^C} = 1 - \prod_{k=0}^{C-1} \left(1 - \dfrac{k}{365}\right)$.
> **(d)** smallest $C$ with $P > 0.5$: **$C = 23$** ($P = 0.5073$; for $C = 22$ it is 0.4757). Surprising because there are $\binom{23}{2} = 253$ pairs, each with a small chance.
> ```r
> p_match <- function(C) 1 - prod(1 - (0:(C - 1)) / 365)      # exact
> which(sapply(1:60, p_match) > 0.5)[1]                        # 23
> sim_match <- function(C, N = 2000)                            # simulation
>   mean(replicate(N, any(duplicated(sample(1:365, C, replace = TRUE)))))
> sim_match(23)                                                 # ≈ 0.51
> ```
> `duplicated(v)` marks repeats (first occurrence FALSE); `any()` collapses to one TRUE/FALSE per experiment; `replicate(N, …)` repeats the whole experiment.

> [!example]- More counting: Exercises 1.4.18 and 1.4.19
> **1.4.18** (first 7 on the third roll of two dice): $P(7) = 6/36 = 1/6$, so $(5/6)^2 (1/6) = \mathbf{25/216} \approx 0.116$.
> **1.4.19** (three dice, exactly two equal): value of the pair 6 · other value 5 · position of the odd die 3 $= 90 \Rightarrow 90/216 = \mathbf{5/12}$.

---

## 3. Conditional probability, total probability and Bayes

> [!definition] Conditional probability
> For $P(B) > 0$:
> $$P(A \mid B) = \frac{P(A \cap B)}{P(B)}$$
> Meaning: we learn that $B$ happened, so $B$ becomes the new sample space and we renormalise.
> **Multiplication rule:** $P(A \cap B) = P(B) \cdot P(A \mid B) = P(A) \cdot P(B \mid A)$ (this is how you read a tree diagram).

^def-conditional-probability

> [!definition] Law of total probability and Bayes' theorem
> Let $B_1, \dots, B_k$ be a **partition** of $\Omega$ (disjoint, together all of $\Omega$), all with $P(B_i) > 0$.
> - **Total probability:** $P(A) = \sum_i P(A \mid B_i) \cdot P(B_i)$.
> - **Bayes:**
> $$P(B_j \mid A) = \frac{P(A \mid B_j) \cdot P(B_j)}{\sum_i P(A \mid B_i) \cdot P(B_i)}$$
> In words: **$\text{posterior} = \dfrac{\text{likelihood} \times \text{prior}}{\text{total}}$**. Bayes "turns the condition around": from $P(\text{evidence} \mid \text{cause})$ to $P(\text{cause} \mid \text{evidence})$.

^def-law-of-total-probability-and-bayes-theor

> [!example]- Ex02 ex. 6 = Exercise 1.5.4 (three coins, first is H given exactly two H)
> $B$ = exactly two heads $= \{HHT, HTH, THH\}$ (3 equally likely outcomes); first H in HHT, HTH $\Rightarrow \mathbf{2/3}$.
> ```r
> N <- 1e6
> X <- matrix(sample(c("H","T"), 3 * N, replace = TRUE), ncol = 3)
> E <- rowSums(X == "H") == 2           # condition: exactly two heads
> mean(X[E, 1] == "H")                  # P(first H | E) ≈ 0.667
> ```
> **Conditioning in a simulation = keep only the rows where the condition holds**, then take the mean there. Equivalent: `mean(A & B) / mean(B)`.

> [!example]- Ex02 ex. 7 = Example 1.5.1 (two-stage urn, Bayes)
> Urn 1: 3 red, 2 blue. Urn 2: 4 red, 7 blue. Choose an urn with probability $1/2$ each, draw one ball.
> $P(\text{blue}) = \frac12 \cdot \frac25 + \frac12 \cdot \frac{7}{11} = 0.2 + 0.3182 = 0.5182$.
> $P(\text{urn 2} \mid \text{blue}) = \dfrac{\frac12 \cdot \frac{7}{11}}{0.5182} = \mathbf{0.614}$.
> ```r
> N <- 1e6
> urn  <- sample(1:2, N, replace = TRUE)
> blue <- ifelse(urn == 1, runif(N) < 2/5, runif(N) < 7/11)   # vectorised two-stage draw
> mean(urn == 2 & blue) / mean(blue)                          # ≈ 0.614
> ```

> [!example]- Gold example: medical test (base-rate effect)
> Prevalence 1 %, sensitivity $P(+ \mid \text{sick}) = 99\,\%$, false-positive rate $P(+ \mid \text{healthy}) = 5\,\%$.
>
> | | test + | test − | total |
> |---|---|---|---|
> | sick | $0.99 \cdot 0.01 = 0.0099$ | 0.0001 | 0.01 |
> | healthy | $0.05 \cdot 0.99 = 0.0495$ | 0.9405 | 0.99 |
> | total | **0.0594** | 0.9406 | 1 |
>
> $P(\text{sick} \mid +) = 0.0099 / 0.0594 = \mathbf{0.1667}$. **Interpretation:** only about 1 in 6 people with a positive test is sick, because healthy people are 99 times more common, so their 5 % false positives outnumber the true positives.
> ```r
> set.seed(1); B <- 1e6
> sick <- runif(B) < 0.01
> pos  <- ifelse(sick, runif(B) < 0.99, runif(B) < 0.05)
> mean(sick[pos])                        # ≈ 0.167
> ```

> [!example]- Ex02 ex. 10 = Example 1.5.3: Monty Hall (stay or switch?)
> Three doors, one car. You pick a door; the host, who **knows** where the car is, opens another door with a goat and offers a switch.
> - Stay wins iff your first pick was right: **1/3**.
> - Switch wins iff your first pick was wrong (then the host is forced to leave the car behind the remaining door): **2/3**. **Switch.**
> Bayes version (you pick door 1, host opens door 3): $P(\text{host opens 3} \mid \text{car 1}) = 1/2$, $\mid \text{car 2}) = 1$, $\mid \text{car 3}) = 0$ $\Rightarrow P(\text{car 2} \mid \text{opens 3}) = \dfrac{1 \cdot 1/3}{1/2 \cdot 1/3 + 1 \cdot 1/3} = 2/3$.
> ```r
> N <- 1e5
> prize <- sample(1:3, N, replace = TRUE); pick <- sample(1:3, N, replace = TRUE)
> # the host never opens the picked door or the prize door
> open <- ifelse(prize == pick,
>                sapply(prize, function(pr) sample(setdiff(1:3, pr), 1)),  # 2 choices: random
>                6 - prize - pick)                                         # 1 choice: forced
> switch_to <- 6 - pick - open            # doors are 1+2+3 = 6
> c(stay = mean(pick == prize), switch = mean(switch_to == prize))   # ≈ 0.333, 0.667
> ```
> ⚠️ `sample(x, 1)` with a single number x = 5 samples from 1:5! That is why the VGU script writes `sample(as.character(setdiff(…)), 1)`, and why the vectorised version above only uses `sample()` where `setdiff` has 2 elements.
> Discussion 1.5.23: if the host opens a door **at random** (and could reveal the car), switching no longer helps: given a goat was shown, it is 1/2 – 1/2. The host's rule is part of the model.

> [!example]- More conditional problems (Exercises 1.5.5, 1.5.7, 1.5.16, 1.5.20, 1.5.21)
> - **1.5.5** four dice: $P(\text{first} = 2 \mid \text{exactly three 2s}) = 15/20 = \mathbf{3/4}$; $\mid$ at least three 2s) $= 16/21 = \mathbf{0.762}$.
> - **1.5.7** three coins: $P(HHH) = 1/8$; $P(HHH \mid \text{odd \# heads}) = \dfrac{1/8}{4/8} = \mathbf{1/4}$; $P(HHH \mid \text{even \# heads}) = \mathbf{0}$.
> - **1.5.16** cards RR, BB, RB: $P(\text{red visible}) = 1/2$; $P(RR \mid \text{red visible}) = \dfrac{1/3 \cdot 1}{1/2} = \mathbf{2/3}$ (not 1/2: the RR card has two red faces).
> - **1.5.20** three dice: $P(\text{first} = 4 \mid \text{sum} = 12) = 5/25 = \mathbf{1/5}$.
> - **1.5.21** craps: $P(\text{win} \mid \text{point 4}) = P(\text{4 before 7}) = \dfrac{3}{3 + 6} = \mathbf{1/3}$; overall $P(\text{win}) = P(7) + P(11) + \sum_{\text{points}} \dfrac{P(i)^2}{P(i) + P(7)} = \mathbf{244/495} \approx 0.4929$.

---

## 4. Independence

> [!definition] Independent events
> $A$ and $B$ are **independent** if **$P(A \cap B) = P(A) \cdot P(B)$** (equivalently $P(A \mid B) = P(A)$: learning $B$ does not change $A$).
> $A_1, \dots, A_n$ are **mutually independent** if the product rule holds for **every** sub-collection: $P(A_{i_1} \cap \dots \cap A_{i_k}) = P(A_{i_1}) \cdots P(A_{i_k})$.
> **Pairwise independence does not imply mutual independence.**
> ⚠️ Independent $\neq$ disjoint. Disjoint events with positive probability are always **dependent** (if one happens the other cannot).

^def-independent-events

> [!example]- Ex02 ex. 8 = Exercise 1.5.13 (red and blue die)
> A: equal numbers ($P = 6/36 = 1/6$), B: sum 12 ($1/36$), C: red = 4 ($1/6$), D: blue = 4 ($1/6$).
>
> | Pair | $P(\text{intersection})$ | Product | Independent? |
> |---|---|---|---|
> | (a) A, B | $P(6,6) = 1/36$ | $1/216$ | **no** ($B \subset A$) |
> | (b) A, C | $P(4,4) = 1/36$ | $1/36$ | **yes** |
> | (c) A, D | $1/36$ | $1/36$ | **yes** |
> | (d) C, D | $1/36$ | $1/36$ | **yes** |
> | (e) A, C, D jointly | $P(4,4) = 1/36$ | $1/216$ | **no**: pairwise independent, but not mutually |
> ```r
> N <- 1e6; r <- sample(1:6, N, TRUE); b <- sample(1:6, N, TRUE)
> A <- r == b; C <- r == 4; D <- b == 4
> c(AC = mean(A & C), A_C = mean(A) * mean(C), ACD = mean(A & C & D), A_C_D = mean(A)*mean(C)*mean(D))
> ```

> [!example]- Ex02 ex. 9 = Challenge 1.5.19 (urn 8 red, 12 blue, draw 5 without replacement)
> $P(k \text{ red}) = \dfrac{\binom{8}{k} \binom{12}{5-k}}{\binom{20}{5}}$ (hypergeometric):
>
> | $k$ | 0 | 1 | 2 | 3 | 4 | 5 |
> |---|---|---|---|---|---|---|
> | $P$ | 0.0511 | 0.2554 | **0.3973** | 0.2384 | 0.0542 | 0.0036 |
> ```r
> k <- 0:5
> exact <- dhyper(k, m = 8, n = 12, k = 5)       # m = # red, n = # blue, k = # drawn
> sims  <- replicate(2e5, sum(sample(c(rep(1, 8), rep(0, 12)), 5)))   # 1 = red; no replacement by default
> cbind(k, exact, mc = as.numeric(table(factor(sims, levels = k))) / 2e5)
> ```
> `factor(…, levels = k)` makes sure every k appears in the table, even with count 0.

---

## 5. Probabilities by simulation: the recipe

> [!tip] Five lines that solve most "approximately via simulation" tasks
> ```r
> set.seed(1)                                   # reproducible
> N   <- 1e5                                    # number of independent experiments
> one <- function() { …one experiment…; return(TRUE/FALSE) }
> Y   <- replicate(N, one())                    # or a vectorised version (much faster)
> p_hat <- mean(Y); se <- sqrt(p_hat * (1 - p_hat) / N)
> c(p_hat = p_hat, lower = p_hat - 1.96 * se, upper = p_hat + 1.96 * se)
> ```
> - `sample(x, size, replace = TRUE)` draws with replacement (dice, coins); the default is **without** replacement (cards, urns).
> - `sample(x, size, replace = TRUE, prob = p)` for non-uniform outcomes.
> - **Vectorise** when you can: draw all N experiments at once into a matrix (`ncol` = draws per experiment) and use `rowSums`, `rowMeans`, `apply`.
> - The standard error shrinks like $1/\sqrt{N}$: 100 times more simulations = 10 times more precision. See [[ST 03 Expectation, Limit Theorems and Monte Carlo]].

---

## ✍️ Practice (answers hidden)

> [!question]- 1. Name the three axioms of a probability measure and the three properties of a $\sigma$-algebra.
> $P(A) \geq 0$ (values in $[0, 1]$), $P(\Omega) = 1$, countable additivity for disjoint events. $\sigma$-algebra: contains $\Omega$, closed under complement, closed under countable unions.

> [!question]- 2. $\Omega = \{1, \dots, 8\}$, uniform. (a) $P(\{1,2\})$? (b) $P(\{1,2,3\})$? (c) How many events have probability $1/2$? (Ex. 1.2.11)
> (a) $2/8 = 1/4$. (b) $3/8$. (c) all 4-element subsets: $\binom{8}{4} = \mathbf{70}$.

> [!question]- 3. $\Omega = \{1, \dots, 100\}$, $P(\{1\}) = 0.1$. (a) $P(\{2, \dots, 100\})$? (b) smallest possible $P(\{1, 2, 3\})$? (Ex. 1.3.3)
> (a) $1 - 0.1 = 0.9$. (b) **0.1** (put probability 0 on 2 and 3).

> [!question]- 4. Write one R line for the exact probability of at least one six in four rolls of a die, and one line that simulates it.
> Exact: `1 - (5/6)^4` = 0.5177. Simulation: `mean(replicate(1e5, any(sample(1:6, 4, TRUE) == 6)))`.

> [!question]- 5. Bridge: probability that all four aces go to the same hand (13 cards each). (Ex. 1.4.14b)
> Fix the hand of the ace of spades (any). The other 3 aces must be among the 12 remaining places of that hand out of 51 cards: $\frac{12}{51} \cdot \frac{11}{50} \cdot \frac{10}{49} = \mathbf{0.0106}$. In R: `choose(48, 9) / choose(52, 13) * 4` gives the same.

> [!question]- 6. A factory has machines M1 (60 % of output, 2 % defective) and M2 (40 %, 5 % defective). An item is defective. P(it came from M2)?
> $P(\text{def}) = 0.6 \cdot 0.02 + 0.4 \cdot 0.05 = 0.032$. $P(M_2 \mid \text{def}) = 0.02 / 0.032 = \mathbf{0.625}$. Even though M2 makes less, it produces most defectives.

> [!question]- 7. Can two disjoint events $A$, $B$ with $P(A), P(B) > 0$ be independent? Explain.
> No. $P(A \cap B) = 0$ but $P(A)P(B) > 0$. If $A$ happens, $B$ cannot: that is strong dependence.

> [!question]- 8. In a simulation you have logical vectors A and B of length N. Give two equivalent R expressions for an estimate of $P(A \mid B)$.
> `mean(A[B])` and `mean(A & B) / mean(B)`.

> [!question]- 9. Prize behind door 1, you picked door 2. What can `sample(setdiff(1:3, c(1, 2)), 1)` return, and why is it a bug?
> `setdiff` gives the single number **3**, and `sample(3, 1)` draws from **1:3**, so it returns 1, 2 or 3: the host could "open" the prize door. Guard against it: `x <- setdiff(1:3, c(1, 2)); x[sample(length(x), 1)]`, or convert to character as in the VGU Monty Hall script.

> [!question]- 10. Roll a die, then flip as many coins as the die shows. (a) $P(\text{exactly 3 heads})$? (b) $P(\text{die} = 5 \mid \text{3 heads})$? (Ex. 1.5.14)
> (a) $\sum_{d=3}^{6} \frac16 \cdot \dfrac{\binom{d}{3}}{2^d} = \frac16 \left(\frac18 + \frac{4}{16} + \frac{10}{32} + \frac{20}{64}\right) = \frac16 \cdot 1 = \mathbf{1/6}$. (b) $\dfrac{1/6 \cdot 10/32}{1/6} = \mathbf{10/32 = 0.3125}$.
> R: `d <- 1:6; pa <- sum(dbinom(3, d, 0.5) / 6); (dbinom(3, 5, 0.5) / 6) / pa`.

## ✅ Can I…?
- [ ] define (Ω, F, P) and check whether a given P is valid
- [ ] use complement, inclusion–exclusion and the union bound
- [ ] pick the right counting formula (ordered / unordered, with / without replacement) and write it with `choose()`
- [ ] solve the birthday problem exactly and by simulation
- [ ] compute a conditional probability by restricting the sample space, and in R with `mean(A[B])`
- [ ] build a tree / $2 \times 2$ table and apply total probability and Bayes, with a one-sentence interpretation
- [ ] check independence of 2 and 3 events, and explain pairwise vs. mutual
- [ ] explain and simulate Monty Hall

## 🔗 Sources
Lecture notes Part 1, chapter 1 (Ω, F, P §1.2; rules §1.3; counting §1.4; conditioning and independence §1.5) · Exercise sheets Ex01 (R basics), Ex02 (all ten exercises above) · `VGU_Monday/monty_hall.R` · Next: [[ST 02 Random Variables and Distributions]] · R help: [[ST R Cookbook]] · Plan: [[00 Statistics Plan]]
