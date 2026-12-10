---
title: Random Variables and Distributions (explained from zero)
aliases:
  - ST 02 Clueless
course: Statistics
code: ST 02
type: clueless
companion-to: "[[ST 02 Random Variables and Distributions]]"
assumes: "[[ST 01 Probability Models, Counting and Bayes - Clueless]] and [[ST 01 Probability Models, Counting and Bayes]]"
up: "[[00 Statistics Plan]]"
prev: "[[ST 01 Probability Models, Counting and Bayes - Clueless]]"
next: "[[ST 03 Expectation, Limit Theorems and Monte Carlo - Clueless]]"
tags:
  - st
  - clueless
---

# ST 02 — Random Variables and Distributions, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[ST 02 Random Variables and Distributions]] · **Assumes you know:** ST 01 (Ω and events, P, counting with $\binom{n}{k}$, conditional probability, independence, R basics like `sample`, `mean`, `runif`).
> 1. Read **[[#0. New tools for this lecture|§0]]** first: a little calculus (**area under a curve** and **slope**), Greek letters, and what "mean" and "variance" mean.
> 2. Then go section by section; the numbers match the original.
> 3. Unknown symbol or R command? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[ST 01 Probability Models, Counting and Bayes - Clueless]] · Next: [[ST 03 Expectation, Limit Theorems and Monte Carlo - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Functions and the arrow notation
- A **function** turns each input into one output: "$f(x) = x^2$" turns 3 into 9.
- $X: \Omega \to \mathbb{R}$ reads "**X** turns each element of Ω into a **real number**" ($\mathbb{R}$ = all ordinary numbers, including decimals and negatives).
- $B \mapsto P(X \in B)$ reads "to each set B, assign the number $P(X \in B)$".

### 0.2 Area under a curve (the integral)
- Draw a curve $f(x)$ above the horizontal axis. The **area** between the curve and the axis, from $x = a$ to $x = b$, is written
$$\int_a^b f(x)\,dx$$
  The $\int$ is a stretched S for "sum": you add up infinitely thin strips of width $dx$.
- Example: $f(x) = 2$ from 0 to 3 is a rectangle: area $2 \times 3 = 6$.
- A rule you'll see: the area under $x^n$ from 0 to 1 is $\dfrac{1}{n+1}$ (for $n > -1$). So under $x$ (i.e. $n = 1$) it's ½; that's a triangle of base 1 and height 1.

### 0.3 Slope (the derivative)
- The **derivative** $f'(x)$ is the **slope** (steepness) of a curve at a point. Where a curve has its **peak**, its slope is **0**: that's how you find maximums ([[#3.2 R's four letters|§3.2]], ex. 3).

### 0.4 Greek letters and constants

| Symbol | Name | Usually means |
|---|---|---|
| $\mu$ | mu | the mean (centre) |
| $\sigma$ | sigma | the standard deviation (spread); $\sigma^2$ = variance |
| $\lambda$ | lambda | a rate ("how many per unit") |
| $\alpha$ | alpha | a shape number |
| $\rho$ | rho | correlation ([[#5. Two (or more) random variables together\|§5]]) |
| $\Phi$ | capital phi | the standard normal cdf ([[#2. pmf, density and cdf\|§2]]) |
| $\Gamma$ | capital gamma | the gamma function, a smooth version of the factorial: $\Gamma(n) = (n-1)!$ |
| $e$ | | Euler's number, about 2.718; $e^{-x}$ shrinks fast as $x$ grows |
| $\pi$ | pi | 3.14159… |
| $\ln$ | | natural logarithm: undoes $e^x$ ($\ln e^x = x$) |
| $\lvert x \rvert$ | | absolute value: drop the minus sign ($\lvert -3 \rvert = 3$) |

### 0.5 Mean, variance, standard deviation (the intuition; ST 03 makes it formal)
- **Mean** (expected value): the **long-run average** value. A die's mean is 3.5.
- **Variance**: how **spread out** the values are: the average **squared distance** from the mean.
- **Standard deviation (sd)** = the square root of the variance: spread in the **original units**.
- **i.i.d.** = *independent and identically distributed*: repeated draws that don't influence each other and follow the same rule (a fair random sample).

---

## The two opening boxes, decoded
- **Big picture:** a **random variable** $X$ attaches a **number** to every outcome (e.g. "the sum of two dice"). Then you stop thinking about outcomes and think about the **distribution** of $X$: which values it takes and how likely each is. Three ways to describe a distribution:
  - the **pmf** $p(x) = P(X = x)$, for counts (discrete values);
  - the **density** $f(x)$, for measurements (continuous values), where probabilities are **areas** under $f$;
  - the **cdf** $F(x) = P(X \leq x)$, which works for every kind.
  Most exam work: **recognise the named distribution** (binomial, Poisson, normal, …), write its parameters, compute with R's `d`/`p`/`q`/`r` functions ([[#3.2 R's four letters|§3.2]]), and check by simulation.
- **Exam focus:** which distribution when, and R's exact **parameter names** (`size`, `prob`, `rate`, `sd`); "at least k" for counts = $1 - P(X \leq k-1)$; for continuous variables "≤" and "<" give the same probability; the two **geometric** conventions; transforming a variable; simulating from uniforms; reading cdf plots.

---

## 1. Random variables and their distribution
- A **random variable** is just a **rule that turns each outcome into a number**: $X: \Omega \to \mathbb{R}$ ([[#0.1 Functions and the arrow notation|§0.1]]). Two dice → "their sum". Weather → "the heating cost". You can add random variables outcome by outcome ("pointwise").
- An **indicator** $\mathbb{1}_A$ is the random variable that is **1 if event A happens, else 0**. Its average is exactly $P(A)$. That's why `mean()` of TRUE/FALSE values estimates a probability (ST 01 [[#0.4 Greek letters and constants|§0.4]]).
- The **distribution** of $X$ = the rule "**for any set B of numbers, how likely is X to land in B?**"
- **Example 2.2.2 (weather):** rain/snow/clear have probabilities 0.40/0.15/0.45 and cause heating costs 3/6/2.7. So $X$ = 3 with probability 0.40, 6 with 0.15, 2.7 with 0.45. The formula with $\mathbb{1}_B(3)$ etc. just says: "add 0.40 if 3 is in B, add 0.15 if 6 is in B, …".

**The exercises, decoded:**
- **2.1.4:** outcomes 1, 2, 3; $X = \omega^2$ gives 1, 4, 9 (min 1, max 9); $Y = 1/\omega$ gives 1, ½, ⅓.
- **2.2.3:** two coins; $X$ = number of heads: 0 (¼), 1 (½: HT or TH), 2 (¼).
- **2.2.4:** two dice, $Y$ = the sum. Its probabilities rise from 2 to 7 and fall again: $P(Y = y) = \dfrac{6 - |y - 7|}{36}$ (for $y = 7$: $6/36$; for $y = 2$ or $12$: $1/36$). R: `outer(1:6, 1:6, "+")` builds the 6 × 6 table of all sums; `table(…)` counts how often each sum appears; dividing by 36 gives the probabilities.

---

## 2. pmf, density and cdf

### Discrete: the pmf
- $X$ is **discrete** if its values can be listed (0, 1, 2, …), like counts. Its **pmf** (*probability mass function*) is $p_X(x) = P(X = x)$: a list of "value → probability" that adds up to 1.
- Total probability (ST 01 [[#3.2 R's four letters|§3.2]]) works with it: $P(A) = \sum_x P(X = x) \cdot P(A \mid X = x)$.

### Continuous: the density
- $X$ is **continuous** if it can take **any** value in a range (a height, a waiting time). Then there's a **density** $f$: a curve ≥ 0 with total area 1, and
$$P(a < X \leq b) = \int_a^b f(x)\,dx \quad \text{= the area under } f \text{ between } a \text{ and } b$$
- Consequence: **$P(X = a) = 0$ for any single value** (a line has no area). The chance someone is **exactly** 178.000000… cm is zero; only ranges have probability. So "≤" and "<" give the same answer.
- **A density value is not a probability** and can be bigger than 1; only **areas** are probabilities.

### The cdf
$$F_X(x) = P(X \leq x) \quad \text{("the probability of being at most } x\text{")}$$
- Properties of every cdf: between 0 and 1; **never goes down** as $x$ grows (non-decreasing); starts at 0 far left, ends at 1 far right; **right-continuous** (at a jump, the value belongs to the **upper** step).
- **Discrete:** F is a **staircase** that jumps by $p(x)$ at each possible value.
- **Continuous:** F is the area under $f$ up to $x$; conversely $f$ is F's slope ($f = F'$).
- **Useful:** $P(a < X \leq b) = F(b) - F(a)$; $P(X > x) = 1 - F(x)$.
- **$\Phi(x)$** = the cdf of the **standard normal** distribution ([[#3. The standard distributions|§3]]), with the symmetry $\Phi(-x) = 1 - \Phi(x)$.
- **Mixture:** a weighted average of cdfs (weights ≥ 0, adding to 1) is again a cdf.

**The examples, decoded:**
- **Ex. 2.5.3 (a die divided by 6):** values ⅙, 2/6, …, 1, each with probability ⅙ → a staircase with 6 steps of height ⅙. R: `ecdf(X)` builds the **empirical cdf** from simulated data (the share of data ≤ x, for every x); `plot` draws it; `abline(h = …)` adds horizontal reference lines; `mean(X <= 0.5)` estimates $F(0.5)$ = 0.5.
- **Ex. 2.4.3 (Uniform[0, 1]**: all values between 0 and 1 equally likely; density 1 on that range): $P(U \leq ½) = ½$; $P(⅓ \leq U \leq ⅔) = ⅓$ (the width); $P(U = 1) = 0$ (a single value).
- **Ex. 2.4.5 (find c so $f$ is a density):** the total area must be 1. Area under $c\,x$ on [0, 1] = $c/2$ → $c = 2$. Under $c\,x^n$: $c/(n + 1)$ → $c = n + 1$, but only for $n > -1$ (otherwise the area is infinite).
- **The simulation idea:** an area $\int_0^1 g(x)\,dx$ equals the **average** of $g(U)$ for uniform random $U$, so `mean(g(runif(N)))` estimates it (ST 03 builds on this).

---

## 3. The standard distributions

### 3.1 Which distribution when?
Each row is a **story**; recognise the story, and you know the formulas.

| Story | Distribution | Mean · Variance | R name |
|---|---|---|---|
| **one** yes/no trial with success probability $p$ (one coin flip) | **Bernoulli($p$)** | $p$ · $p(1-p)$ | `binom(…, size = 1, prob = p)` |
| number of **successes in $n$ independent** yes/no trials (heads in 10 flips) | **Binomial($n$, $p$)**: $\binom{n}{x} p^x (1-p)^{n-x}$ | $np$ · $np(1-p)$ | `binom(x, size = n, prob = p)` |
| number of **failures before the first success** (rolls before the first six) | **Geometric($p$)**: $(1-p)^k p$ | $\frac{1-p}{p}$ · $\frac{1-p}{p^2}$ | `geom(k, prob = p)` |
| failures before the **r-th** success | **Negative binomial($r$, $p$)** | $\frac{r(1-p)}{p}$ · $\frac{r(1-p)}{p^2}$ | `nbinom(k, size = r, prob = p)` |
| number of **rare events in a fixed time or space** (calls per minute, typos per page) | **Poisson($\lambda$)**: $\dfrac{e^{-\lambda}\lambda^y}{y!}$ | $\lambda$ · $\lambda$ | `pois(y, lambda = λ)` |
| successes when drawing **without replacement** ([[ST 01 Probability Models, Counting and Bayes#4. Independence\|ST 01 §4]]) | **Hypergeometric** | $nM/N$ | `hyper(x, m, n, k)` ⚠️ |
| any value in $[L, R]$ **equally likely** | **Uniform[$L$, $R$]**: density $\frac{1}{R-L}$ | $\frac{L+R}{2}$ · $\frac{(R-L)^2}{12}$ | `unif(x, min = L, max = R)` |
| a **waiting time** that's **memoryless** ([[#5. Two (or more) random variables together\|§5]]) | **Exponential($\lambda$)**: $\lambda e^{-\lambda x}$ | $1/\lambda$ · $1/\lambda^2$ | `exp(x, rate = λ)` |
| the **sum of α exponential** waiting times | **Gamma($\alpha$, $\lambda$)** | $\alpha/\lambda$ · $\alpha/\lambda^2$ | `gamma(x, shape = α, rate = λ)` |
| **sums, averages, measurement errors**: the bell curve | **Normal $N(\mu, \sigma^2)$** | $\mu$ · $\sigma^2$ | `norm(x, mean = μ, sd = σ)` ⚠️ |

- **Skewness** = how **lopsided** a distribution is (0 = symmetric; positive = a long tail to the right). **Excess kurtosis** = how **heavy the tails** are compared with the normal (0 = like the normal). The original lists them for four distributions (e.g. exponential: skewness 2, a long right tail).
- **Family ties:** an exponential is a gamma with $\alpha = 1$; a gamma with large $\alpha$ looks normal; a binomial with many trials and a tiny $p$ (with $np = \lambda$) looks like a Poisson($\lambda$); uniform random numbers are the raw material for simulating all the others ([[#6. Simulating any distribution from uniforms|§6]]).

**The R parameter traps, explained:**
- `dhyper(x, m, n, k)`: **m** = number of **successes** in the urn, **n** = number of **failures** in the urn (not the total!), **k** = how many you draw.
- `pnorm(x, mean, sd)` wants the **standard deviation**, not the variance: $N(5, 9)$ has variance 9, so sd = 3 → `pnorm(x, 5, 3)`.
- `pexp(x, rate)`: the **rate** $\lambda$ = 1/mean. A mean of 4 means `rate = 1/4`.
- `pgeom`/`rgeom` count **failures**. "Trials until the first success" = failures + 1.
- "At least k" for counts: $P(X \geq k) = 1 - P(X \leq k - 1)$ = `1 - pbinom(k - 1, n, p)`.

### 3.2 R's four letters
Every distribution has four R functions, named by a letter + the distribution's name:

| Letter | Gives | Example with $X \sim \text{Bin}(10, 0.3)$ |
|---|---|---|
| **d** | the pmf/density: $P(X = x)$ | `dbinom(3, 10, 0.3)` = $P(X = 3)$ = 0.2668 |
| **p** | the cdf: $P(X \leq x)$ | `pbinom(3, 10, 0.3)` = 0.6496 |
| **q** | the **quantile**: the value below which a given share lies (the cdf backwards) | `qnorm(0.95, 100, 15)` = 124.67: 95 % of $N(100, 15^2)$ lies below 124.67 |
| **r** | **random** draws | `rbinom(5, 10, 0.3)` = five random counts |

- `lower.tail = FALSE` turns "≤" into "**>**": `pexp(5, 4, lower.tail = FALSE)` = $P(Z > 5)$.
- The other examples in the original: $P(X \geq 3)$ via `1 - pbinom(2, …)`; $P(|Z| > 1.96)$ = `2 * pnorm(-1.96)` = 0.05 (both tails); Poisson probabilities; the median (50 % quantile) of an exponential.

**The sheet's examples, decoded:**
- **Ex. 2.3.3 (product of two dice):** count, for each product, how many of the 36 pairs give it (e.g. 6 = 1×6, 6×1, 2×3, 3×2 → 4 pairs). The most likely products are 6 and 12. R: `outer(1:6, 1:6)` (all products), `table` counts; `prop.table(table(Y))` turns simulated counts into shares.
- **Ex. 2.3.4 (geometric, two conventions):** with $p = 0.3$:
  - counting **failures** (the notes, and R): $P(Z \geq k) = (1-p)^k$ ("the first k trials all fail"), so $P(5 \leq Z \leq 9) = 0.7^5 - 0.7^{10} = 0.1398$;
  - counting **trials** (the sheet): shift by one → $0.7^4 - 0.7^9 = 0.1997$.
  - **Say which convention you use** in the exam.
- **Ex. 2.3.5 (which p makes 11 successes in 12 most likely?):** $g(p) = 12 p^{11}(1-p)$. At the peak the slope is 0 ([[#0.3 Slope (the derivative)|§0.3]]): $g'(p) = 12 p^{10}(11 - 12p) = 0$ → $p = 11/12$. Sensible: the best guess for $p$ is the observed share 11/12 (the "**maximum likelihood**" idea). R: `seq(0, 1, by = 0.001)` = all values 0, 0.001, …, 1; `which.max` finds the position of the largest; `optimize` finds the maximum directly.
- **Ex. 2.4.4 (Exponential(4)):** $P(Z > z) = e^{-4z}$. $P(Z > 5) = e^{-20} \approx 0.000000002$. ⚠️ A simulation with a million draws almost certainly sees **zero** such cases (you'd expect 0.002 of them), so **for tiny probabilities, use the exact formula**.
- **Ex. 2.5.4 (standard normal $N(0, 1)$**, mean 0 and sd 1): $P(2 < X < 7) = \Phi(7) - \Phi(2) \approx 1 - 0.97725$; $P(X \leq -3) = \Phi(-3) = 0.00135$.
  - **Quantiles to know:** `qnorm(0.95)` = 1.645, `qnorm(0.975)` = **1.960** (the 1.96 of [[ST 01 Probability Models, Counting and Bayes#5. Probabilities by simulation the recipe|ST 01 §5]]), `qnorm(0.995)` = 2.576.

---

## 4. Transformations (change of variable)
If you know $X$'s distribution, what's the distribution of $Y = h(X)$?
- **Discrete:** add up the probabilities of all $x$ that land on the same $y$: $p_Y(y) = \sum_{x:\,h(x) = y} p_X(x)$.
- **Continuous**, for $h$ strictly increasing or decreasing:
$$f_Y(y) = f_X\big(h^{-1}(y)\big) \cdot \left| \frac{d\,h^{-1}(y)}{dy} \right|$$
  $h^{-1}$ = the **inverse** of $h$ (it undoes $h$). The extra factor (a slope, [[#0.3 Slope (the derivative)|§0.3]]) corrects for **stretching**: if $h$ stretches the axis, the density must get thinner so the area stays 1.
- **Linear transformations** $Y = cX + d$ keep these families:
  - **Uniform** $[L, R]$ → **Uniform** $[cL + d, cR + d]$ (for $c > 0$);
  - **Normal** $N(\mu, \sigma^2)$ → **Normal** $N(c\mu + d,\ c^2\sigma^2)$ (the mean is moved and scaled; the variance is scaled by $c^2$).
- **Standardising:** $Z = \dfrac{X - \mu}{\sigma}$ turns any normal into the **standard normal** $N(0, 1)$. So $P(X \leq x) = \Phi\big((x - \mu)/\sigma\big)$: "how many standard deviations above the mean is x?".

**The exercises, decoded:**
- **2.6.2:** $L = -2$, $R = 5$, $c = 1.5$, $d = -0.25$ → new ends $1.5 \cdot (-2) - 0.25 = -3.25$ and $1.5 \cdot 5 - 0.25 = 7.25$ → Uniform[−3.25, 7.25].
- **2.6.3:** $\mu = 1.2$, $\sigma = 0.7$, $c = -2$, $d = 0.3$ → mean $-2 \cdot 1.2 + 0.3 = -2.1$; variance $(-2)^2 \cdot 0.49 = 1.96$ (sd 1.4). The R check simulates and compares `mean` and `var` (variance).
- **2.6.4:** $Y = X^3$; the inverse is the cube root $y^{1/3}$; its slope is $\frac13 y^{-2/3}$; plug into the formula.

---

## 5. Two (or more) random variables together
- **Joint distribution:** the probabilities of **pairs** of values, $p(x, y) = P(X = x, Y = y)$, best written as a **table** (X in rows, Y in columns). For continuous variables, probabilities are **volumes** under a surface (written with a double integral $\iint$).
- **Marginals:** the distribution of **one** variable alone = the **row sums** (for X) or **column sums** (for Y) of the table (they're written in the table's **margins**, hence the name).
- **Conditional distribution** of Y given X = x: take **that row** and **divide by its sum** (ST 01's "renormalise").
- **Independent** ⟺ **every** cell equals (row sum × column sum). **One** failing cell proves dependence.
- **Bivariate normal:** two normal variables together, with a **correlation** $\rho$ (between −1 and 1) measuring how strongly they move together (ST 05).

**The table example, decoded:**
- Row sums: $p_X(2) = 0.30$, $p_X(9) = 0.30$, $p_X(13) = 0.40$; column sums: 0.50 and 0.50.
- Given $X = 9$: the row (0.15, 0.15) divided by 0.30 → (0.5, 0.5).
- Independence check: the cell (2, 3) is 0.10, but $0.30 \times 0.50 = 0.15$ → **dependent**.
- **R:** `matrix(…, nrow = 3, byrow = TRUE, dimnames = …)` builds the table row by row with labels; `rowSums`, `colSums` give the marginals; `P["9", ]` takes the row for X = 9; `outer(pX, pY)` builds the table of all products; `all(abs(… ) < 1e-12)` checks whether every cell matches (with the floating-point tolerance from ST 01).

**Order statistics, memorylessness, sums**, decoded:
- **Maximum** of $n$ i.i.d. values ([[#0.5 Mean, variance, standard deviation (the intuition; ST 03 makes it formal)|§0.5]]): "max ≤ x" means **all** are ≤ x → $F(x)^n$ (multiply, by independence).
- **Minimum:** "min ≤ x" = not all are above x → $1 - (1 - F(x))^n$.
- **Memoryless** (exponential only): having already waited $h$ minutes doesn't change how long you'll still wait: $P(Y > h + y \mid Y > h) = P(Y > y)$. A light bulb that "doesn't age".
- **Sum of independent variables** = **convolution**: add up all the ways to make the total, e.g. $P(Z = z) = \sum_k P(X = k) P(Y = z - k)$.
- Two independent binomials with the same $p$: $\text{Bin}(n_1, p) + \text{Bin}(n_2, p) = \text{Bin}(n_1 + n_2, p)$ (it's just $n_1 + n_2$ trials in total).
- The **Jacobian** formula is the two-variable version of [[#4. Transformations (change of variable)|§4]]'s stretching factor (it uses a **determinant**, the 2-D measure of stretching). You won't need to compute it by hand.

---

## 6. Simulating any distribution from uniforms
**The inversion method:** if $U$ is uniform on [0, 1] and $F$ is a cdf, then $Y = F^{-1}(U)$ (feed $U$ into the cdf **backwards**) has cdf $F$.
- **Why it works, intuitively:** $U$ picks a random "share" between 0 and 1; going backwards through $F$ finds the value with that share below it. Values where $F$ rises steeply (lots of probability) catch many $U$'s.
- Uniform[L, R]: $L + (R - L)U$ (stretch and shift).
- Exponential(λ): $-\ln(1 - U)/\lambda$.
- Discrete: lay the probabilities end to end on [0, 1] and see which piece $U$ falls into ("inverse table method").
- **Box–Muller** makes normal numbers from **two** uniforms with the formula in the original; then $\mu + \sigma Z$ gives any $N(\mu, \sigma^2)$.

**The exercises, decoded:**
- **2.10.2:** $F(x) = x^2$ on [0, 1]. Solve $u = x^2$ for $x$ → $x = \sqrt{u}$. So `sqrt(runif(n))` produces this distribution; its mean should come out near ⅔.
- **2.10.3:** $N(5, 9)$ → sd 3 → multiply Box–Muller's output by 3 and add 5. The R check: `mean` ≈ 5 and `sd` ≈ 3.

---

## 7. The redraw game (Week 4 challenge), decoded
- **The game:** Alice and Bob each get a random number between 0 and 2 (uniform). Each may **redraw once** (and must accept the new number). Bob sees **whether** Alice redrew, but not her number. The higher final number wins.
- **Alice's strategy:** keep her first number if it's at least a cutoff $a$, else redraw.
- **What Bob learns:**
  - if Alice **kept**, her number is somewhere between $a$ and 2, equally likely: **$A \mid K \sim \text{Uniform}[a, 2]$** (a "**truncated**" uniform: cut off below $a$);
  - if she **redrew**, her number is a **fresh** uniform on [0, 2]: the redraw tells nothing about the new number.
- **Bob's best replies:** after a redraw, keep his number if it's above 1 (better than even against a fresh uniform); after a keep, his cutoff rises to $1 + a^2/4$.
- **Alice's best cutoff** solves $a^3 + 4a - 6 = 0$ → $a \approx 1.1347$; Bob's cutoff after a keep is then ≈ 1.3219. Alice wins **49.43 %**, Bob **50.57 %**: Bob's **information advantage** (he reacts to her move) tips the game.
- **The simulation:** generate all random numbers in advance (`x`, `xr` for Alice's first and second draw; `y`, `yr` for Bob's); `ifelse(x < a, xr, x)` = Alice's final number; Bob's cutoff depends on what Alice did; `mean(A > B)` = Alice's win rate, with its standard error. The course version also searches for the best cutoffs, and tests the final choice on **fresh** games (re-using the same games would flatter the result: "optimistically biased").

---

## ✍️ The practice questions, decoded
1. **Calls per minute** → the "rare events in a fixed interval" story → Poisson(3); "at least 5" = $1 - P(X \leq 4)$.
2. **Rolls before the first six** → geometric (failures), $p = 1/6$; mean $\frac{1-p}{p} = 5$.
3. **Hearts in a 5-card hand** → drawing without replacement → hypergeometric with m = 13 hearts, n = 39 others, k = 5.
4. **Heights $N(178, 7^2)$** → `pnorm` with **sd** 7; the tallest 5 % start at the 95 % quantile, `qnorm(0.95, 178, 7)`.
5. **Bulbs, exponential with mean 1000 h** → rate 1/1000; "already lasted 1000 h" changes nothing (memoryless).
6. **Density 3?** → densities aren't probabilities; only areas are ([[#2. pmf, density and cdf|§2]]).
7. **$Y = -2\ln X$** → work out $P(Y > y)$ → it's $e^{-y/2}$: the exponential with rate ½ (inversion in reverse).
8. **Max/min of 10 uniforms** → [[#5. Two (or more) random variables together|§5]]: $0.9^{10}$ and $1 - 0.9^{10}$.
9. **Sum of 3 dice ≥ 15** → the matrix trick from [[ST 01 Probability Models, Counting and Bayes#2.1 The counting table|ST 01 §2.1]]; exactly 20 of the 216 outcomes qualify.
10. **"At least 50"** → `1 - pbinom(49, …)`; with 50 you'd get "at least 51".

## ✅ The "Can I…?" list, decoded
Random variable, indicator, distribution → [[#1. Random variables and their distribution|§1]] · pmf, density, cdf → [[#2. pmf, density and cdf|§2]] · named distributions → [[#3.1 Which distribution when?|§3.1]] · d/p/q/r and "≥ k" → [[#3.2 R's four letters|§3.2]] · geometric conventions → [[#3.2 R's four letters|§3.2]] ex. 2.3.4 · transformations, standardising → [[#4. Transformations (change of variable)|§4]] · joint tables, independence → [[#5. Two (or more) random variables together|§5]] · inversion, Box–Muller → [[#6. Simulating any distribution from uniforms|§6]] · redraw game → [[#7. The redraw game (Week 4 challenge), decoded|§7]].

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| $\int_a^b f(x)\,dx$ | area under f from a to b |
| $f'$, derivative | slope |
| $\mathbb{1}_A$, indicator | 1 if A happens, else 0 |
| $\mathbb{R}$ | all real numbers |
| $\Phi$ | standard normal cdf |
| Bernoulli, Binomial, Geometric, Negative binomial | one trial; successes in n; failures before 1st success; before r-th |
| Box–Muller | normal numbers from two uniforms |
| cdf $F(x) = P(X \leq x)$ | cumulative distribution function |
| Conditional distribution | a table row divided by its sum |
| Continuous / discrete | any value in a range / listable values |
| Convolution | the distribution of a sum |
| `d`/`p`/`q`/`r` functions | density/pmf, cdf, quantile, random draws |
| Density | curve whose areas are probabilities |
| ECDF, `ecdf()` | empirical cdf from data |
| Exponential, Gamma | memoryless waiting time; sum of exponentials |
| Hypergeometric (`dhyper(x, m, n, k)`) | successes drawing without replacement |
| i.i.d. | independent, identically distributed |
| Inversion method | $F^{-1}(U)$ has cdf F |
| Joint distribution, marginal | probabilities of pairs; row/column sums |
| Kurtosis (excess), skewness | heavy tails; lopsidedness |
| `lower.tail = FALSE` | ask for "greater than" instead of "at most" |
| Maximum likelihood | choosing the parameter that makes the data most likely |
| Mean, variance, sd | long-run average; spread (squared); spread in original units |
| Memoryless | past waiting doesn't change future waiting |
| Normal $N(\mu, \sigma^2)$, standard normal | the bell curve; mean 0 and sd 1 |
| `outer`, `table`, `prop.table` | all pairwise results; counts; shares |
| pmf | probability mass function $P(X = x)$ |
| Poisson | count of rare events in a fixed interval |
| Quantile | value below which a given share lies |
| Random variable | a rule giving each outcome a number |
| `seq`, `which.max`, `optimize` | a sequence of values; position of the largest; find a maximum |
| Standardising | $Z = (X - \mu)/\sigma$ |
| Truncated uniform | uniform cut down to a smaller range |
| Uniform[L, R] | all values in [L, R] equally likely |

---
➡️ Now open [[ST 02 Random Variables and Distributions]] and read it from the top. Next companion: [[ST 03 Expectation, Limit Theorems and Monte Carlo - Clueless]]
