---
title: Expectation, Limit Theorems and Monte Carlo (explained from zero)
aliases:
  - ST 03 Clueless
course: Statistics
code: ST 03
type: clueless
companion-to: "[[ST 03 Expectation, Limit Theorems and Monte Carlo]]"
assumes: ST 01–02, original and Clueless versions
up: "[[00 Statistics Plan]]"
prev: "[[ST 02 Random Variables and Distributions - Clueless]]"
next: "[[ST 04 Describing One Variable - Clueless]]"
tags:
  - st
  - clueless
---

# ST 03 — Expectation, Limit Theorems and Monte Carlo, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[ST 03 Expectation, Limit Theorems and Monte Carlo]]
> **Assumes you know:**
> - ST 01: probability, conditioning, independence, simulation basics.
> - ST 02: random variables, pmf/density/cdf, the named distributions, `d`/`p`/`q`/`r`, standardising.
>
> 1. Read **[[#0. New tools for this lecture|§0]]** first: new symbols ($E$, $\bar X_n$, $\propto$, $\varepsilon$, …), one rule for areas, and new R commands.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[ST 02 Random Variables and Distributions - Clueless]] · Next: [[ST 04 Describing One Variable - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Symbols

| Symbol | Read it as | Meaning |
|---|---|---|
| $E[X]$ | "E of X", the **expectation** | the long-run average of $X$ ([[#1. Expectation\|§1]]) |
| $\text{Var}(X)$, $\text{Sd}(X)$ | variance, standard deviation | spread ([[#2. Variance, covariance, correlation\|§2]]) |
| $\text{Cov}(X, Y)$, $\text{Corr}(X, Y)$ | covariance, correlation | how two variables move together ([[#2. Variance, covariance, correlation\|§2]]) |
| $X_1, \dots, X_n$ | | $n$ repeated observations (usually i.i.d., ST 02 §0.5) |
| $\bar X_n$ | "X bar n" | their **average** $\frac{1}{n}(X_1 + \dots + X_n)$ |
| $S_n$ | | their **sum** $X_1 + \dots + X_n$ (but see the ⚠️ in [[#6. The Central Limit Theorem\|§6]]) |
| $\hat p$, $\hat\mu$ | "p hat", "mu hat" | an **estimate** of $p$ or $\mu$ from data or simulation |
| $X \perp Y$ | | $X$ and $Y$ are independent |
| $\propto$ | "proportional to" | equal up to a constant factor: $f \propto x^2$ means $f = c\,x^2$ for some number $c$ |
| $\varepsilon$ | epsilon | a small positive number: "any tolerance you like" |
| $\to$, $\lim$ | "tends to", "the limit" | gets as close as you like as $n$ grows |
| $\lesssim$, $\gtrsim$, $\ll$ | | roughly at most, roughly at least, much smaller than |
| $\iff$ | "if and only if" | the statement works in both directions |

### 0.2 One rule for areas
ST 02 [[#0.2 One rule for areas|§0.2]] introduced the area under a curve. Most areas in this lecture come from one rule: for any power $k \neq -1$,
$$\int_a^b x^k\,dx = \frac{b^{k+1} - a^{k+1}}{k + 1}$$
- Example: $\int_1^6 x\,dx = \frac{6^2 - 1^2}{2} = \frac{35}{2}$.
- A constant factor comes out front ($\int c\,f = c \int f$), and the area of a sum is the sum of the areas.
- A **double integral** $\iint f(x, y)\,dx\,dy$ is a **volume** under a surface. Do the inner one first, treating the other letter as a fixed number.
- R does areas numerically: `integrate(f, a, b)$value`. (`$` picks a named part out of a result; here the part called "value".)

### 0.3 New R commands

| Command | What it does |
|---|---|
| `rowMeans(m)` | the average of each row of a matrix |
| `apply(m, 1, max)` | run `max` on each **row** (1 = rows, 2 = columns) |
| `cumsum(Y)` | running totals: `cumsum(c(1, 0, 1))` gives 1, 1, 2 |
| `seq_len(N)` | 1, 2, …, N |
| `sd(Y)`, `var(Y)` | standard deviation and variance of data |
| `sample.int(m, n, replace = TRUE)` | n random whole numbers from 1 to m |
| `anyDuplicated(x)` | position of the first repeat in x, or 0 if there is none |
| `data.frame(a = …, b = …)` | a table with named columns |
| `plot(y, type = "l", log = "x")` | a line plot with a **logarithmic** x-axis (1, 10, 100, 1000 equally spaced) |
| `abline(h = v, lty = 2)` | a horizontal line at height v (`lty = 2`: dashed) |
| `rexp`, `rbinom`, `pgamma` | random exponential / binomial numbers; the gamma cdf ([[ST 02 Random Variables and Distributions#3.2 The four R functions\|ST 02 §3.2]]) |

---

## The two opening boxes, decoded
- **Big picture:** the **expectation** $E[X]$ is $X$'s long-run average. The **variance** says how far $X$ typically lands from it. Two famous theorems connect these to data:
  - the **Law of Large Numbers (LLN)**: the average of many observations, $\bar X_n$, gets close to $E[X]$. That's **why simulation works** ([[ST 01 Probability Models, Counting and Bayes#5. Probabilities by simulation the recipe|ST 01 §5]] relied on it);
  - the **Central Limit Theorem (CLT)**: that average is approximately **normal** around $E[X]$, with a spread shrinking like $1/\sqrt{n}$, **whatever** the shape of $X$. This tells you **how big the error is**, and explains why bell curves are everywhere.
  The course's **mock exam** (a practice exam) Question 1 is this whole chapter in one problem ([[#6. The Central Limit Theorem|§6]]).
- **Exam focus:**
  - averages of sums always split up; variances of sums only if the variables are **uncorrelated** ([[#2. Variance, covariance, correlation|§2]]);
  - approximating a sum or a binomial with the normal: mean, sd, `pnorm`, the rule of thumb, the continuity correction ([[#6. The Central Limit Theorem|§6]]);
  - explaining **why** the exact answer and the normal approximation differ ([[#6. The Central Limit Theorem|§6]], part d);
  - Monte Carlo: estimate, standard error, 95 % interval, how many runs ([[#7. Monte Carlo approximations|§7]]);
  - the Chebyshev bound vs. the true probability ([[#4. Inequalities (guaranteed bounds)|§4]]).

---

## 1. Expectation
- **Expectation** = the **probability-weighted average** of the values:
  - discrete: $E[X] = \sum_x x \cdot P(X = x)$. A die: $(1 + 2 + \dots + 6) \cdot \frac16 = 3.5$;
  - continuous: $E[X] = \int x\,f(x)\,dx$ (the same idea with a density).
  - It's the **balance point** of the distribution, and needn't be a possible value (no die shows 3.5).
- **It can be infinite.** The **St. Petersburg game** (Ex. 3.1.3), in its usual form: flip a coin until the first head; if that takes $k$ flips, you win $2^k$.
  - Each $k$ adds $\frac{1}{2^k} \cdot 2^k = 1$ to the average, for ever, so $E = \infty$.
  - Distributions whose huge values aren't rare enough are called **heavy-tailed**.
- **The average of a function of $X$**: weight $g(x)$ directly, with no new distribution needed: $E[g(X)] = \sum g(x)\,p(x)$. A die: $E[X^2] = \frac{1 + 4 + 9 + 16 + 25 + 36}{6} = \frac{91}{6}$.
- **Indicator:** $E[\mathbb{1}_A] = 1 \cdot P(A) + 0 \cdot P(A^c) = P(A)$. Every probability is an average; that's what `mean(<TRUE/FALSE>)` uses.
- **Linearity:** $E[aX + bY + c] = aE[X] + bE[Y] + c$, **always**, even if $X$ and $Y$ depend on each other.
- **Products** split only for **independent** variables: $E[XY] = E[X]\,E[Y]$.
- **Monotonicity:** if $X \leq Y$ always, their averages are in the same order.

**The exercises, decoded:**
- **3.1.8:** a Bernoulli($p$) has mean $p$ and a Binomial($n$, $q$) mean $nq$ ([[ST 02 Random Variables and Distributions#3.1 Which distribution when?|ST 02 §3.1]]). Linearity gives $4p + 3nq$.
- **3.1.9:** the sum of two dice has mean $3.5 + 3.5 = 7$ (linearity). The product has mean $3.5 \cdot 3.5 = 12.25$ (allowed because the dice are independent).
- **3.2.3 (find the constant, then the mean):** first make the total area 1 ([[ST 02 Random Variables and Distributions#2. pmf, density and cdf|ST 02 §2]]), then compute $E = \int x\,f(x)\,dx$ with the rule of [[#0.2 One rule for areas|§0.2]].
  - (i) $f = C$ on $[5, 9]$: area $4C = 1 \Rightarrow C = \frac14$. The mean is the midpoint, 7.
  - (ii) $f = Cx$ on $[1, 6]$: area $C \cdot \frac{35}{2} = 1 \Rightarrow C = \frac{2}{35}$. Then $E = C \int_1^6 x^2\,dx = \frac{2}{35} \cdot \frac{6^3 - 1^3}{3} = \frac{2}{35} \cdot \frac{215}{3} \approx 4.095$.
  - (iii) $f = Cx^4$ on $[-5, 2]$: area $C \cdot \frac{2^5 - (-5)^5}{5} = C \cdot \frac{3157}{5} \Rightarrow C = \frac{5}{3157}$. Then $E = C \cdot \frac{2^6 - (-5)^6}{6} = C \cdot \frac{-15561}{6} \approx -4.108$. It's negative because $x^4$ is huge near −5, so most of the area sits on the negative side.
  - R: `integrate` computes the same areas numerically, as a quick check.
- **3.2.4:** a uniform's mean is the midpoint, $(3 + 7)/2 = 5$; an Exp(9)'s mean is $1/9$. So $E = 5 \cdot 5 - 6 \cdot \frac19 \approx 24.33$.

---

## 2. Variance, covariance, correlation

### Variance
$$\text{Var}(X) = E\big[(X - E X)^2\big] = E[X^2] - (E X)^2$$
- The average **squared distance from the mean**. The second form ("mean of the square minus square of the mean") is easier to compute. A die: $\frac{91}{6} - 3.5^2 = \frac{35}{12} \approx 2.917$.
- $\text{Sd} = \sqrt{\text{Var}}$, back in the original units.
- $\text{Var}(aX + b) = a^2\,\text{Var}(X)$:
  - adding $b$ **shifts** everything and leaves the spread alone;
  - multiplying by $a$ stretches distances by $\lvert a \rvert$, so squared distances by $a^2$.

### Covariance and correlation
$$\text{Cov}(X, Y) = E\big[(X - EX)(Y - EY)\big] = E[XY] - E[X]\,E[Y]$$
- **Positive** if $X$ and $Y$ tend to be above their averages **together** (height and weight). **Negative** if one tends to be high when the other is low. **0** if there's no straight-line tendency.
- **Correlation** $\text{Corr} = \dfrac{\text{Cov}}{\text{Sd}\,X \cdot \text{Sd}\,Y}$ is the covariance rescaled to lie between **−1 and +1**, with no units. ±1 means a perfect straight-line relationship.
- **Bilinear** = covariance multiplies out like brackets: $\text{Cov}(aX + bY, Z) = a\,\text{Cov}(X, Z) + b\,\text{Cov}(Y, Z)$. Also $\text{Cov}(X, X) = \text{Var}(X)$.
- **Variance of a sum:** $\text{Var}(X + Y) = \text{Var}\,X + \text{Var}\,Y + 2\,\text{Cov}(X, Y)$. Variances simply add **only** if the covariance is 0 (for example, independent variables).
- **Variance of a difference:** $\text{Var}(X - Y) = \text{Var}\,X + \text{Var}\,Y - 2\,\text{Cov}(X, Y)$. For independent variables the variances **still add**: combining two uncertain quantities, in either direction, gives more uncertainty.
- **Independent ⇒ uncorrelated, but not the reverse.**
  - Example: $X$ standard normal and $Y = X^2$. $Y$ is completely determined by $X$, yet $\text{Cov} = E[X^3] - E[X]\,E[X^2] = 0 - 0 = 0$ (the normal is symmetric, so positive and negative cubes cancel).
  - Correlation only detects **straight-line** patterns, and this one is a U-shape.
- **Cauchy–Schwarz:** $\lvert\text{Cov}\rvert \leq \text{Sd}\,X \cdot \text{Sd}\,Y$, which is why the correlation can't leave $[-1, 1]$.

**The exercises, decoded:**
- **3.3.3:** for Uniform[$L$, $R$], $E[X^2] = \frac{L^2 + LR + R^2}{3}$. Subtract the squared mean $\left(\frac{L + R}{2}\right)^2$, and the algebra leaves $\frac{(R - L)^2}{12}$ (the variance in ST 02's table).
- **3.3.4:** a binomial is the sum of $n$ independent Bernoulli trials, each with variance $p(1 - p)$. Independence removes all covariance terms, giving $np(1 - p)$.
- **3.3.5:** $X$ = first die, $Y$ = the sum $= X + X_2$, where $X_2$ is the second die.
  - $E[XY] = E[X(X + X_2)] = E[X^2] + E[X]\,E[X_2] = \frac{91}{6} + 12.25 \approx 27.42$, so $\text{Cov} = 27.42 - 3.5 \cdot 7 \approx 2.917$.
  - Shortcut with bilinearity: $\text{Cov}(X, X + X_2) = \text{Var}(X) + \text{Cov}(X, X_2) = \frac{35}{12} + 0$.
  - R: `expand.grid` lists all 36 equally likely outcomes, so plain `mean`s over them are **exact** expectations, not estimates.

---

## 3. Conditional expectation (advanced)
- $E[X \mid Y = y]$ = the average of $X$ **among only the cases where $Y = y$** (using the conditional distribution of [[ST 02 Random Variables and Distributions#5. Joint distributions, conditioning, independence|ST 02 §5]]).
- $E[X \mid Y]$ = "the conditional average, for whatever value $Y$ turns out to have". It's itself a random variable.
- **Tower rule:** $E\big[E[X \mid Y]\big] = E[X]$. Averaging the group averages, weighted by how likely each group is, gives the overall average. It's like getting a school's mean grade from each class's mean, weighted by class size.
- **Pull out what's known:** once $Y$ is known, $g(Y)$ is just a number, so $E[g(Y)\,X \mid Y] = g(Y)\,E[X \mid Y]$.
- **Total variance:** $\text{Var}(X) = \text{Var}(E[X \mid Y]) + E[\text{Var}(X \mid Y)]$. Total spread = spread **between** the group averages + average spread **within** the groups.

**The exercises, decoded:**
- **3.4.3:**
  - If the first die shows 1, the sum is 1 + (second die), on average $1 + 3.5 = 4.5$. If it shows 6, the average is $9.5$.
  - Given "the sum is 2, 4, 6, 7 or 11": those sums occur in $1 + 3 + 5 + 6 + 2 = 17$ of the 36 outcomes. Their first dice add up to $1 + 6 + 15 + 21 + 11 = 54$, so the average is $\frac{54}{17} \approx 3.18$.
- **3.4.4:** a joint density $\propto x^2 y$ on the triangle $0 < x < y < 1$ (the constant 15 makes the total volume 1).
  - Given $Y = y$, $x$ ranges over $(0, y)$ with density $\propto x^2$. Normalised, that's $\frac{3x^2}{y^3}$, whose average is $\frac{3y}{4}$.
  - $Y$ alone has density $5y^4$, so $E[Y] = \frac56$.
  - Tower rule: $E[X] = \frac34 \cdot \frac56 = \frac58$. Computing $E[X]$ directly gives the same ✓.

---

## 4. Inequalities (guaranteed bounds)
- **Markov:** for an $X$ that's never negative, $P(X \geq a) \leq \dfrac{E[X]}{a}$. Intuition: if the average income is 30 000, at most $\frac{1}{10}$ of people can earn 300 000 or more, or they alone would push the average above 30 000.
- **Chebyshev:** $P(\lvert X - \mu \rvert \geq a) \leq \dfrac{\text{Var}(X)}{a^2}$. Being far from the mean is unlikely when the variance is small.
  - For an average of $n$ (variance $\sigma^2/n$): $P(\lvert \bar X_n - \mu \rvert \geq \varepsilon) \leq \dfrac{\sigma^2}{n\varepsilon^2}$.
- **Jensen:** for a **convex** $f$ (bowl-shaped, curving upwards, like $t^2$), $f(E[X]) \leq E[f(X)]$. With $f(t) = t^2$: $(E X)^2 \leq E[X^2]$, i.e. a variance is never negative.
- They need only a mean or a variance, **no distribution**. So they always hold, but they're usually far from the true value.

**The exercises, decoded:**
- **3.5.6:** Exp(1) with $a = 3$. Markov says at most $\frac13$; the truth is $e^{-3} \approx 0.0498$ ([[ST 02 Random Variables and Distributions#3. The standard distributions|ST 02 §3]]: $P(X > x) = e^{-\lambda x}$).
- **3.5.7:** $N(5, 9)$ has sd 3, so "at least 3 away from 5" = "at least 1 sd away".
  - Chebyshev: at most $\frac99 = 1$, which says nothing.
  - Truth (both tails): $2\Phi(-1) \approx 0.317$.
- **3.5.8:**
  - Jensen with $f(t) = t^2$, applied to the variable $X^2$: $(E[X^2])^2 \leq E[(X^2)^2] = E[X^4]$.
  - Second way: $\text{Var}(X^2) = E[X^4] - (E[X^2])^2 \geq 0$.

---

## 5. Convergence and the laws of large numbers

### What "a random sequence converges" means
Three strengths, strongest first:

| Name | In words |
|---|---|
| **almost surely (a.s.)** | with probability 1, the sequence of numbers you actually observe settles down to the limit |
| **in probability** | for any tolerance $\varepsilon$, the **chance** of being more than $\varepsilon$ away shrinks to 0 (rare far-off values may still pop up for ever) |
| **in distribution** | only the **cdfs** approach the limit's cdf: the **shape** of the histogram converges (points where the limit's cdf jumps are skipped) |

a.s. ⇒ in probability ⇒ in distribution. Never automatically the other way.

### The laws of large numbers
- **Weak LLN:** independent observations with mean $\mu$ and bounded variance → $\bar X_n$ converges to $\mu$ **in probability**.
  - The proof in words: the average has mean $\mu$ and variance $\sigma^2/n$, which shrinks. Chebyshev then says the chance of being $\varepsilon$ away is at most $\frac{\sigma^2}{n\varepsilon^2} \to 0$.
- **Strong LLN:** i.i.d. with a finite average size ($E\lvert X_1 \rvert < \infty$) → $\bar X_n$ converges **almost surely**.
- **Meaning:** the average of many independent repetitions settles at the expectation. A running average wobbles on the way; it needn't approach steadily.

**The examples, decoded:**
- **Ex04 ex. 1 (= 4.2.4):** average $n$ uniform numbers. How likely is the average to be more than 0.05 away from $\frac12$?
  - Each uniform has variance $\frac{1}{12}$, so the average has variance $\frac{1}{12n}$. Chebyshev gives at most $\frac{1/12}{0.05^2\,n} = \frac{33.3}{n}$.
  - The table puts this bound next to the (CLT-based) true values. For $n = 10$ the bound is 3.33 (above 1, useless), while the truth is ≈ 0.58. For $n = 100$: bound 0.333, truth ≈ 0.083. The bound is **valid, but very conservative**.
  - The R code, line by line:
    - `matrix(runif(N * n), nrow = N)` holds $N$ samples, one per **row**;
    - `rowMeans` gives their $N$ averages;
    - `abs(… - 0.5) > eps` marks the averages that are too far;
    - `mean` gives the share of those;
    - `sapply` repeats all this for each $n$;
    - `data.frame` prints simulation and bound side by side.
- **4.4.5:** $X_n \sim N(0, \frac1n)$ is a bell curve around 0 with sd $\frac{1}{\sqrt n}$, getting ever narrower.
  - The chance of being beyond $\varepsilon$ is $2\Phi(-\varepsilon\sqrt{n}) \to 0$. So $X_n \to 0$ in probability, and hence in distribution.
  - At $x = 0$, every $F_n(0) = \frac12$ (by symmetry), while the limit's cdf jumps from 0 to 1 there. That's exactly the kind of point the definition skips.
- **The bonus:** independent $X_n$ that equal 1 with probability $\frac1n$ (else 0).
  - In probability: $P(X_n = 1) = \frac1n \to 0$ ✓.
  - Not almost surely: $1 + \frac12 + \frac13 + \dots$ grows without limit. The **Borel–Cantelli lemma** says: if **independent** events have probabilities adding up to infinity, infinitely many of them happen (with probability 1). So every path keeps showing 1s for ever and never settles at 0.

---

## 6. The Central Limit Theorem
- **In words:** take $n$ i.i.d. values with mean $\mu$ and (finite) variance $\sigma^2$, and standardise their average ([[ST 02 Random Variables and Distributions#4. Transformations (change of variable)|ST 02 §4]]): $Z_n = \dfrac{\sqrt{n}\,(\bar X_n - \mu)}{\sigma}$. As $n$ grows, $Z_n$ behaves more and more like a **standard normal**, whatever the shape of the original distribution (dice, waiting times, yes/no answers).
- **The practical forms:** $\bar X_n \approx N\!\left(\mu, \frac{\sigma^2}{n}\right)$, and the sum $S_n \approx N(n\mu, n\sigma^2)$.
- $\dfrac{\sigma}{\sqrt n}$ is the **standard error**: the typical error of an average of $n$ values.
- ⚠️ When $\sigma$ is unknown, you plug in the spread computed from the data (ST 04). The original writes that as $S_n$, **the same letter** as the sum just above, so read it from context.
- $\bar X_n \pm 1.96\,\frac{\sigma}{\sqrt n}$ catches $\mu$ about **95 %** of the time, and $\pm 3\,\frac{\sigma}{\sqrt n}$ about 99.74 %.
- **Binomial as a sum:** Bin($n$, $p$) is the sum of $n$ Bernoulli trials, so it's approximately $N(np,\ np(1 - p))$.
  - **Rule of thumb:** use this only if $np \geq 10$ **and** $n(1 - p) \geq 10$ (enough expected successes and failures).
  - **Continuity correction:** a binomial lives on whole numbers. Drawn as a bar chart, the bar for $k$ covers $k - 0.5$ to $k + 0.5$. To include the whole bar at $k$ in $P(X \geq k)$, start the normal area at $k - 0.5$.

**Ex04 = 4.4.4, decoded** ($P(\text{sum of 1600 Exp(3)} \leq 540)$):
- Each Exp(3) has mean $\frac13$ and variance $\frac19$ ([[ST 02 Random Variables and Distributions#3.1 Which distribution when?|ST 02 §3.1]]).
- The sum has mean $\frac{1600}{3} \approx 533.33$, variance $\frac{1600}{9}$, and sd $\frac{40}{3} \approx 13.33$.
- Standardise: $\frac{540 - 533.33}{13.33} = 0.5$, so the answer is $\Phi(0.5) \approx 0.6915$.
- Exact check: a sum of exponentials is a gamma ([[ST 02 Random Variables and Distributions#3.1 Which distribution when?|ST 02 §3.1]]), and `pgamma(540, shape = 1600, rate = 3)` ≈ 0.6937. That's very close, because $n$ is large.
- R: `replicate(20000, sum(rexp(1600, 3)))` simulates 20 000 such sums.

**Mock exam Question 1 (Titanic), decoded step by step:**
- **The data:** `Titanic` is a table built into R. It counts the 2201 people aboard the Titanic (the liner that sank in 1912) by **Class** (1st, 2nd, 3rd, Crew), **Sex**, **Age** (Child/Adult) and **Survived** (No/Yes).
  - `Titanic[, "Male", "Adult", ]` keeps every class and both outcomes, for adult males only: a 4 × 2 table.
  - `sum(tab)` = 1667 men; `sum(tab[, "Yes"])` = 338 survivors; so $\hat p = \frac{338}{1667} \approx 0.2028$.
- **(a)** Each man either survived or didn't → **Bernoulli($p$)**.
- **(b)** Drawing 200 men **with replacement** gives 200 independent trials with the same $p$ → **Binomial(200, 0.2028)**. $P(X \geq 50) = 1 - P(X \leq 49)$ = `1 - pbinom(49, n, p_hat)` ≈ 0.0604.
- **(c)** CLT: mean $np = 200 \times 0.2028 \approx 40.55$; variance $np(1 - p) = 40.55 \times 0.7972 \approx 32.33$; sd $\sqrt{32.33} \approx 5.686$.
  - Without correction: $1 - \Phi\left(\frac{50 - 40.55}{5.686}\right) = 1 - \Phi(1.66) \approx 0.0483$.
  - With correction: $1 - \Phi\left(\frac{49.5 - 40.55}{5.686}\right) = 1 - \Phi(1.57) \approx 0.0578$.
- **(d) Why the exact answer (0.0604) is above the CLT's (0.0483):**
  1. **discreteness**: the bar at 50 belongs to the event, but a normal area starting at 50 misses half of it (the correction repairs most of this);
  2. **skewness**: with $p \approx 0.2$ the binomial has a longer right tail than the symmetric normal, so the normal **underestimates** upper-tail probabilities.
  - The rule of thumb holds ($40.6$ and $159.4$ are both ≥ 10), so the centre is approximated well; the tails are the weak point. Here the relative error is $\frac{0.0604 - 0.0483}{0.0604} \approx 20\,\%$.
- **(e)** 200 000 simulated binomials, looking further out, at $P(X \geq 60)$:
  - exact ≈ 0.000713;
  - CLT ≈ 0.000313 (0.000430 with the correction), off by a factor of about 2;
  - simulation ≈ 0.0007 ± 0.00006, agreeing with the exact value.
  - Only about $200\,000 \times 0.000713 \approx 143$ hits are expected, so even 200 000 runs give a noticeably wobbly estimate.

---

## 7. Monte Carlo approximations
**Monte Carlo** (named after the casino) = estimating a number (an area, an expectation, a probability) by **averaging many simulated random values**.
- **An area:** $\int_a^b g(x)\,dx = (b - a)\,E[g(U)]$, with $U$ uniform on $[a, b]$. In words: average height × width.
- **Importance sampling:** draw $X$ from some density $f$ instead, and average $\frac{g(X)}{f(X)}$. Dividing by $f$ corrects for some places being drawn more often. It works on infinite ranges too (4.5.2).
- **A probability:** $P(A) = E[\mathbb{1}_A]$. Repeat the **whole experiment** $N$ times independently; $\hat p_N$ is the share of successes, with variance $\frac{p(1 - p)}{N}$.
- **LLN** → $\hat p_N \to p$: the estimate is **consistent** (it converges to the truth).
- **CLT** → the standard error $\text{SE} = \sqrt{\hat p(1 - \hat p)/N}$ and the **95 % confidence interval** $\hat p \pm 1.96 \cdot \text{SE}$. For a general average: $\hat\mu \pm 1.96\,\frac{s_N}{\sqrt N}$, where $s_N$ is the sd of the simulated values.
- The error shrinks like $\frac{1}{\sqrt N}$: **halving** it takes **4 times** as many runs.
- **Small n vs. big N:**
  - $n$ = the observations **inside one** experiment (23 keys in one table, 200 passengers);
  - $N$ = how many times you **repeat** the experiment.
  - A bigger $N$ pins down the behaviour of the experiment's result more precisely. It can't change that behaviour or rescue a wrong model.

**How many simulations?** ($\varepsilon$ = the accuracy you need)

| Requirement | Formula | Where it comes from | $\varepsilon = 0.03$, 95 % |
|---|---|---|---|
| Chebyshev guarantee | $N \geq \dfrac{1}{4\alpha\varepsilon^2}$ | Chebyshev, using $\text{Var}(\hat p) \leq \frac{1}{4N}$ ($p(1 - p)$ is at most $\frac14$, at $p = \frac12$); $\alpha$ = allowed failure chance (0.05) | $\frac{1}{4 \cdot 0.05 \cdot 0.0009} \approx$ **5556** |
| CLT half-width ≤ $\varepsilon$ | $N \gtrsim \dfrac{1.96^2}{4\varepsilon^2}$ | solve $1.96\sqrt{\frac{1/4}{N}} \leq \varepsilon$ for $N$ | $\frac{3.8416}{0.0036} \approx$ **1068** |
| **relative** half-width $r \cdot p$ for a rare $p$ | $N \gtrsim \dfrac{1.96^2 (1 - p)}{r^2 p}$ | the same, but the error must be a **share** $r$ of $p$ | $p = 10^{-4}$, $r = 0.2$: **960 304** |

- The Chebyshev number is a guarantee for every $N$; the CLT number is an approximate planning rule.
- For a tiny $p$, an absolute accuracy like ±0.03 is meaningless (the whole $p$ is 0.0001). Hence the relative rule.

**Hash collisions (4.5.4, 4.5.5), decoded:**
- A **hash table** stores items in numbered **buckets**. A **hash function** gives each item (a **key**) a bucket. A **collision** is two keys in the same bucket.
- 23 keys and 365 equally likely buckets is exactly the birthday problem ([[ST 01 Probability Models, Counting and Bayes#2.1 The counting table|ST 01 §2.1]]): $p \approx 0.507297$.
- One table = one Bernoulli trial (collision yes/no). With $N = 5000$ tables: $\text{SE} = \sqrt{p(1 - p)/5000} \approx 0.00707$, and the half-width is $1.96 \times 0.00707 \approx 0.0139$.
- The R code:
  - `sample.int(m, n, replace = TRUE)` gives 23 random buckets;
  - `anyDuplicated(…) > 0` asks "collision?";
  - `sd(Y) / sqrt(N)` is the SE estimated from the data;
  - the `plot` draws the running estimate `cumsum(Y) / seq_len(N)` on a log x-axis, and `abline` draws the exact value as a dashed line.

**The other exercises, decoded:**
- **4.5.1:** the area under $\cos(x^2)\sin(x^4)$ on $[0, 1]$ is the average of $g(U)$, ≈ 0.1396. The code also prints the SE.
- **4.5.2:** the range is $[0, \infty)$, so a uniform won't do. Use $X \sim$ Exp(5), with density $5e^{-5x}$. Integrand ÷ density $= \frac{1 + 4x^2}{5}$, whose average is ≈ 0.264 (exact: $\frac15 + \frac{8}{125} = 0.264$).
- **4.5.3:** 238 hits in 10 000 runs.
  - $\hat p = 0.0238$ and $\text{SE} = \sqrt{0.0238 \times 0.9762/10\,000} \approx 0.00152$.
  - CI $= 0.0238 \pm 1.96 \times 0.00152 = [0.0208, 0.0268]$.
  - Assumptions: independent, identical repetitions, and $N$ large enough for the CLT.
- **4.5.6 (empty buckets):** $X$ = the number of empty buckets = the sum of indicators $I_j$ ("bucket $j$ is empty").
  - A given bucket is empty if all $n$ keys miss it: $q = (1 - \frac1m)^n$. So $E[X] = mq$ (linearity!).
  - Two given buckets are both empty with probability $r = (1 - \frac2m)^n$. The indicators are **dependent** (keys that avoid one bucket crowd into the others), so covariance terms count: $\text{Var}(X) = mq(1 - q) + m(m - 1)(r - q^2)$.
  - For $n = m = 500$: $E \approx 183.756$ and $\text{Var} \approx 48.624$.
  - Separate tables are still independent of each other, so the CLT applies to their average.
- **4.5.7:** $p = 0.0001$ and $N = 10\,000$ give $P(\text{no hits at all}) = (1 - 0.0001)^{10\,000} \approx 0.368$.
  - Over a third of the time the estimate is 0, with an interval of width 0: a confidently wrong answer.
  - Plan $N$ with the relative rule instead.

**The checklist tip, decoded:**
1. Call `set.seed()`.
2. Plot the running estimate. A log x-axis spreads out the early wobbles; don't expect steady convergence.
3. Report the SE and a CI, with their assumptions.
4. Compare with the exact value when there is one.
5. Choose $N$ from the precision you need.

---

## 8. Normal distribution theory (groundwork for Part 3)
- **Weighted sums of independent normals are normal:** $\sum a_i X_i + b \sim N\!\left(\sum a_i \mu_i + b,\ \sum a_i^2 \sigma_i^2\right)$. This is [[ST 02 Random Variables and Distributions#4. Transformations (change of variable)|ST 02 §4]]'s rule, for many variables.
- **Jointly normal** variables follow, together, a multi-dimensional bell curve (like ST 02's bivariate normal). For these, and only these, $\text{Cov} = 0$ means independent.
- Three distributions are **built from standard normals** $Z_i$ and used for tests in Part 3. The number attached to each is its **degrees of freedom** ("**df**"):
  - **$\chi^2_n$** ("chi-squared"; chi rhymes with "sky") $= Z_1^2 + \dots + Z_n^2$. Its mean is $n$; it's a gamma with shape $\frac n2$ and rate $\frac12$.
  - **$t_\nu$** ($\nu$ = "nu") $= \dfrac{Z}{\sqrt{V/\nu}}$, with $V \sim \chi^2_\nu$ independent of $Z$. A bell curve with **heavier tails**, becoming the standard normal as $\nu$ grows.
  - **$F_{m,n}$** $= \dfrac{U/m}{V/n}$ for independent $\chi^2_m$ and $\chi^2_n$. $\frac1F$ swaps the two numbers, and the square of a $t_\nu$ is an $F_{1,\nu}$.
- **A normal sample of size $n$:**
  - $\bar X \sim N(\mu, \frac{\sigma^2}{n})$;
  - $S^2$ (the data's variance, ST 04) satisfies $\frac{(n - 1)S^2}{\sigma^2} \sim \chi^2_{n-1}$;
  - $\bar X$ and $S^2$ are independent;
  - $E[S^2] = \sigma^2$: on average, $S^2$ hits the true variance.
- R: `pchisq`, `qt`, `pf` and so on, with `df =` (and `df1`, `df2` for F).

**The exercises, decoded:**
- **4.6.7:** $4X - Y + 3$ has mean $4 \cdot 3 - 7 + 3 = 8$ and variance $4^2 \cdot 5 + (-1)^2 \cdot 2 = 82$, so it's $N(8, 82)$. $\text{Cov}(X, 4X - Y + 3) = 4\,\text{Var}(X) - \text{Cov}(X, Y) + 0 = 20 - 0 = 20$.
- **4.6.8:** with $X_1, \dots, X_{100}$ i.i.d. standard normal, the first 30 squares add to a $\chi^2_{30}$ and the other 70 to an independent $\chi^2_{70}$. Dividing each by its df gives an $F_{30,70}$; the raw ratio is $\frac{30}{70}$ times that.

---

## ✍️ The practice questions, decoded
1. $\text{Cov} = \text{Corr} \times \text{Sd}\,X \times \text{Sd}\,Y = 0.5 \times 2 \times 3 = 3$. Then use the sum formula, and for $2X - Y$ use bilinearity: $\text{Var}(2X - Y) = 4\,\text{Var}\,X + \text{Var}\,Y - 2 \cdot 2\,\text{Cov}$.
2. Uncorrelated but dependent → $Y = X^2$ ([[#2. Variance, covariance, correlation|§2]]).
3. 100 Exp(1) times, each with mean 1 and variance 1 → the sum is ≈ $N(100, 100)$ with sd 10 → $1 - \Phi(1)$. The exact value comes from `pgamma`.
4. 400 fair flips: mean 200, sd $\sqrt{400 \cdot \frac12 \cdot \frac12} = 10$. $z = 2$ without the correction; $\frac{219.5 - 200}{10} = 1.95$ with it. The corrected answer lands almost exactly on the exact value.
5. SE and CI as in 4.5.3. Then solve $1.96\sqrt{\frac{0.31 \cdot 0.69}{N}} = 0.005$ for $N$: $N = \frac{1.96^2 \cdot 0.31 \cdot 0.69}{0.005^2}$.
6. A bound above 1 → true but useless ([[#4. Inequalities (guaranteed bounds)|§4]]).
7. LLN: **where** the average goes. CLT: **how far off** it typically is (the SE).
8. a.s. ⇒ in probability ⇒ in distribution. Example: the Bernoulli($\frac1n$) bonus of [[#5. Convergence and the laws of large numbers|§5]].
9. With replacement → independent draws with constant $p$ → binomial. Without → dependent draws → hypergeometric (`phyper`, ST 02). 200 is small compared with 1667, so the two hardly differ.
10. The max of 3 uniforms has cdf $x^3$ ([[ST 02 Random Variables and Distributions#5. Joint distributions, conditioning, independence|ST 02 §5]]), so density $3x^2$ (its slope) and mean $\int_0^1 x \cdot 3x^2\,dx = \frac34$. In R, `apply(…, 1, max)` takes each row's maximum.

## ✅ The "Can I…?" list, decoded

| Item | Section |
|---|---|
| E, Var, Cov, Corr, linearity | [[#1. Expectation\|§1–2]] |
| $\text{Var}(aX + b)$, $\text{Var}(X \pm Y)$ | [[#2. Variance, covariance, correlation\|§2]] |
| Markov / Chebyshev vs. the exact probability | [[#4. Inequalities (guaranteed bounds)\|§4]] |
| the three kinds of convergence | [[#5. Convergence and the laws of large numbers\|§5]] |
| LLN, CLT, continuity correction | [[#5. Convergence and the laws of large numbers\|§5–6]] |
| mock Question 1 | [[#6. The Central Limit Theorem\|§6]] |
| Monte Carlo SE, CI, choosing $N$ | [[#7. Monte Carlo approximations\|§7]] |
| zero estimate for a rare event | [[#7. Monte Carlo approximations\|§7]] (4.5.7) |
| $\chi^2$, $t$, $F$ | [[#8. Normal distribution theory (groundwork for Part 3)\|§8]] |

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| $\bar X_n$, $S_n$ | the average / sum of $n$ observations |
| $\chi^2$, $t$, $F$ distributions | distributions built from normals, used for tests |
| $\propto$ | proportional to |
| a.s., in probability, in distribution | the three strengths of convergence |
| Bilinear | covariance multiplies out like brackets |
| Borel–Cantelli | independent events whose probabilities sum to infinity happen infinitely often |
| Cauchy–Schwarz | $\lvert\text{Cov}\rvert \leq$ the product of the sds |
| Central Limit Theorem (CLT) | averages and sums are approximately normal |
| Chebyshev, Markov | guaranteed but crude bounds |
| Collision, hash table, bucket, key | two keys in one bucket; storage in numbered slots |
| Confidence interval (95 %) | estimate ± 1.96 SE |
| Consistent | converges to the true value |
| Continuity correction | start at $k - 0.5$ when a smooth curve approximates counts |
| Convex | bowl-shaped |
| Correlation | covariance rescaled to $[-1, 1]$ |
| Covariance | do X and Y move together? |
| Degrees of freedom (df) | the number attached to $\chi^2$, $t$, $F$ |
| Expectation $E[X]$ | the long-run, probability-weighted average |
| Heavy-tailed | huge values not rare enough (the average may be infinite) |
| Importance sampling | simulate from f, average g/f |
| Jensen | $f(E X) \leq E f(X)$ for convex f |
| Jointly normal | variables that together follow a multi-dimensional bell curve |
| Law of Large Numbers (weak/strong) | averages settle at the expectation |
| Linearity | $E[aX + bY + c] = aE[X] + bE[Y] + c$ |
| Mock exam | the course's practice exam |
| Monte Carlo | estimating by averaging simulations |
| n vs. N | observations per experiment vs. number of repetitions |
| Rule of thumb ($np \geq 10$, $n(1 - p) \geq 10$) | when the normal approximates a binomial well |
| Skewness (right) | a longer right tail |
| St. Petersburg game | a game with an infinite expected payout |
| Standard error (SE) | the typical error of an estimate: $\sigma/\sqrt n$ or $\sqrt{\hat p(1 - \hat p)/N}$ |
| Total variance | between-group + within-group spread |
| Tower rule | averaging conditional averages gives the overall average |
| Uncorrelated | covariance 0 (weaker than independent) |
| Variance | the average squared distance from the mean |
| `integrate`, `$value` | a numerical area; pick a named part |
| `rowMeans`, `apply(m, 1, f)` | row averages; apply f to each row |
| `cumsum`, `seq_len` | running totals; 1 to N |
| `sample.int`, `anyDuplicated` | random whole numbers; the first repeat (0 = none) |
| `Titanic` | R's built-in table of the ship's passengers and crew |

---
➡️ Now open [[ST 03 Expectation, Limit Theorems and Monte Carlo]] and read it from the top. Next companion: [[ST 04 Describing One Variable - Clueless]]
