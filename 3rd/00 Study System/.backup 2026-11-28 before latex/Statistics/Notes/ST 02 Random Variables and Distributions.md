---
course: Statistics
part: 1 (Probability), chapter 2
title: Random Variables, pmf, Density, cdf, the Standard Distributions, Transformations, Joint Distributions and Simulation
source: WS2627/Statistics/Lect/Statistics_Part_1_Nov_19_2026.pdf, chapter 2 (printed p. 19–27)
sheet: Ex03 (all 10 exercises), redraw game (Week 4)
tags: [st, note]
---

# ST 02 — Random Variables and Distributions

> [!abstract] The big picture
> A **random variable** X turns every outcome ω into a number X(ω). Instead of working with Ω we then work with the **distribution** of X: which values it takes and how likely they are.
> Three ways to describe a distribution:
> - **pmf** p(x) = P(X = x) for discrete X (counts);
> - **density** f(x) for continuous X: probabilities are **areas** under f;
> - **cdf** F(x) = P(X ≤ x) for every X.
>
> Most exam work is: **recognise the named distribution**, write its parameters, and compute with R's `d`/`p`/`q`/`r` functions. Then check by simulation.

> [!info] Exam focus
> - **Which distribution when** (section 3 table) and its **R parameter names** (`size`, `prob`, `rate`, `sd`!).
> - "At least k" for discrete X: **P(X ≥ k) = 1 − P(X ≤ k − 1) = `1 - pbinom(k - 1, n, p)`**.
> - For continuous X: P(X = x) = 0, so ≤ and < give the same probability.
> - R's **geometric** counts **failures before the first success** (like the lecture notes). Ex03 counts **trials**: then use `rgeom(…) + 1`.
> - Transform a variable: Y = cX + d (uniform and normal stay in their family).
> - Simulate a distribution from uniforms (inversion), and read a **cdf** / **ECDF** plot.

---

## 1. Random variables and their distribution

> [!definition] Random variable and distribution
> - A **random variable** is any function **X: Ω → ℝ**. Arithmetic is pointwise: (X + Y)(ω) = X(ω) + Y(ω).
> - **Indicator** of an event A: 1_A(ω) = 1 if ω ∈ A, else 0. It is a random variable with E[1_A] = P(A) (used in every simulation).
> - The **distribution** of X is the rule B ↦ P(X ∈ B) = P({ω : X(ω) ∈ B}).
> - Example 2.2.2: weather rain/snow/clear with P = 0.40/0.15/0.45 and heating cost X = 3/6/2.7 ⇒ P(X ∈ B) = 0.40·1_B(3) + 0.15·1_B(6) + 0.45·1_B(2.7).

> [!example]- Exercises 2.1.4, 2.2.3, 2.2.4
> - **2.1.4** Ω = {1,2,3}, X = ω², Y = 1/ω: min X = 1, max X = 9, min Y = 1/3, max Y = 1.
> - **2.2.3** two coins, X = # heads: P(X = 0) = 1/4, P(X = 1) = 1/2, P(X = 2) = 1/4 (= Binomial(2, 1/2)).
> - **2.2.4** two dice, Y = sum: **P(Y = y) = (6 − |y − 7|)/36** for y = 2, …, 12; P(Y ∈ B) = Σ_{y ∈ B} P(Y = y).
>   ```r
>   table(outer(1:6, 1:6, "+")) / 36        # exact pmf of the sum
>   ```

---

## 2. pmf, density and cdf

> [!definition] Discrete random variable: pmf
> X is **discrete** if it takes countably many values x ∈ S with Σ P(X = x) = 1. The **pmf** is p_X(x) = P(X = x).
> **Total probability:** P(A) = Σ_x P(X = x) · P(A | X = x).

> [!definition] (Absolutely) continuous random variable: density
> X is **absolutely continuous** if there is a **density** f ≥ 0 with ∫ f = 1 and
> **P(a < X ≤ b) = ∫_a^b f(x) dx** (an area).
> Then **P(X = a) = 0 for every a**. A density value f(x) is **not** a probability and can be > 1.

> [!definition] Cumulative distribution function (cdf)
> **F_X(x) = P(X ≤ x)**. Properties (every cdf): 0 ≤ F ≤ 1, **non-decreasing**, F(−∞) = 0, F(∞) = 1, **right-continuous**.
> - Discrete X: F is a **step function**, jumping by p(x) at each value x.
> - Density f: F(x) = ∫_{−∞}^x f(t) dt and f = F′.
> - P(a < X ≤ b) = F(b) − F(a) (always), P(X > x) = 1 − F(x).
> - Standard normal cdf: **Φ(x) = P(Z ≤ x)**, with Φ(−x) = 1 − Φ(x).
> - **Mixture:** G = Σ pᵢ Fᵢ with pᵢ ≥ 0, Σ pᵢ = 1 is again a cdf.

> [!example]- Ex03 ex. 7 = Exercise 2.5.3 (cdf of a die divided by 6)
> X ∈ {1/6, 2/6, …, 1}, each with probability 1/6. F(x) = 0 for x < 1/6, = k/6 for k/6 ≤ x < (k+1)/6, = 1 for x ≥ 1: a staircase with 6 steps of height 1/6, right-continuous (the dot is on the upper step).
> ```r
> X <- sample(1:6, 1e5, replace = TRUE) / 6
> plot(ecdf(X), main = "ECDF of die/6"); abline(h = (0:6)/6, lty = 3)
> c(F_at_0 = mean(X <= 0), F_at_half = mean(X <= 0.5), F_at_1 = mean(X <= 1))   # 0, 0.5, 1
> ```

> [!example]- Ex03 ex. 4 and 6 = Exercises 2.4.3 and 2.4.5
> **2.4.3** U ~ Uniform[0, 1]: P(U ≤ 1/2) = **1/2**, P(U ∈ [1/3, 2/3]) = **1/3**, P(U = 1) = **0**.
> **2.4.5** (i) ∫₀¹ c·x dx = c/2 = 1 ⇒ **c = 2**. (ii) ∫₀¹ c·xⁿ dx = c/(n + 1) = 1 ⇒ **c = n + 1**, which needs **n > −1** (otherwise the integral is infinite).
> Simulation idea (Ex03): ∫₀¹ g(x) dx = E[g(U)] ≈ `mean(g(runif(N)))`, so c ≈ `1 / mean(runif(N)^n)`.

---

## 3. The standard distributions

### 3.1 Which distribution when?
| Situation | Distribution | pmf / density | Mean | Variance | R name and parameters |
|---|---|---|---|---|---|
| one yes/no trial | **Bernoulli(p)** | P(1) = p, P(0) = 1 − p | p | p(1−p) | `binom(…, size = 1, prob = p)` |
| # successes in n independent trials | **Binomial(n, p)** | C(n,x) pˣ(1−p)ⁿ⁻ˣ, x = 0..n | np | np(1−p) | `binom(x, size = n, prob = p)` |
| # **failures** before the 1st success | **Geometric(p)** | (1−p)ᵏ p, k = 0, 1, … | (1−p)/p | (1−p)/p² | `geom(k, prob = p)` |
| # failures before the r-th success | **NegBin(r, p)** | C(r+k−1, k)(1−p)ᵏ pʳ | r(1−p)/p | r(1−p)/p² | `nbinom(k, size = r, prob = p)` |
| # rare events in a fixed interval | **Poisson(λ)** | e^{−λ} λʸ / y! | λ | λ | `pois(y, lambda = λ)` |
| draws **without replacement** | **Hypergeometric(N, M, n)** | C(M,x)C(N−M,n−x)/C(N,n) | nM/N | (see notes) | `hyper(x, m = M, n = N − M, k = n)` ⚠️ |
| all values in [L, R] equally likely | **Uniform[L, R]** | 1/(R−L) | (L+R)/2 | (R−L)²/12 | `unif(x, min = L, max = R)` |
| waiting time, memoryless | **Exponential(λ)** | λe^{−λx}, x > 0 | 1/λ | 1/λ² | `exp(x, rate = λ)` |
| sum of α Exp(λ) waiting times | **Gamma(α, λ)** | λ^α x^{α−1} e^{−λx} / Γ(α) | α/λ | α/λ² | `gamma(x, shape = α, rate = λ)` |
| sums, averages, measurement errors | **Normal N(μ, σ²)** | (1/(√(2π)σ)) e^{−(x−μ)²/(2σ²)} | μ | σ² | `norm(x, mean = μ, sd = σ)` ⚠️ sd, not σ² |

Skewness / excess kurtosis from the notes' table: Uniform 0 / −1.2 · Exponential 2 / 6 · Gamma 2/√α / 6/α · Normal 0 / 0.
**Relationships:** Exponential = Gamma with α = 1; Gamma → Normal for large α (CLT); Binomial(n, λ/n) → Poisson(λ); Uniform is the raw material for simulation.

> [!warning] R parameter traps
> - `dhyper(x, m, n, k)`: **m = # successes in the urn, n = # failures in the urn** (not the population size!), k = # drawn.
> - `pnorm(x, mean, sd)` wants the **standard deviation**: N(5, 9) is `pnorm(x, 5, 3)`.
> - `pexp(x, rate)`: the **rate** λ = 1 / mean. Exponential with mean 4 is `rate = 1/4`.
> - `pgeom` / `rgeom` count **failures**. "Number of trials until the first success" T = failures + 1.
> - Discrete "≥ k": `1 - pbinom(k - 1, n, p)` or `pbinom(k - 1, n, p, lower.tail = FALSE)`.

### 3.2 The four R functions
| Prefix | Gives | Example (X ~ Bin(10, 0.3)) | Value |
|---|---|---|---|
| `d` | pmf / density | `dbinom(3, 10, 0.3)` = P(X = 3) | 0.2668 |
| `p` | cdf P(X ≤ x) | `pbinom(3, 10, 0.3)` | 0.6496 |
| `q` | quantile (inverse cdf) | `qnorm(0.95, 100, 15)` | 124.67 |
| `r` | random draws | `rbinom(5, 10, 0.3)` | 5 random counts |
More: P(X ≥ 3) = `1 - pbinom(2, 10, 0.3)` = 0.6172 · P(|Z| > 1.96) = `2 * pnorm(-1.96)` = 0.05 · Poisson(5): P(X = 3) = `dpois(3, 5)` = 0.1404, P(X ≤ 3) = 0.2650 · median of Exp(4) = `qexp(0.5, 4)` = 0.1733.

> [!example]- Ex03 ex. 1 = Exercise 2.3.3 (pmf of the product of two dice)
> Count the 36 pairs: P(Y = y) = (# pairs with product y)/36.
> | y | 1 | 2 | 3 | 4 | 5 | 6 | 8 | 9 | 10 | 12 | 15 | 16 | 18 | 20 | 24 | 25 | 30 | 36 |
> |---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
> | count | 1 | 2 | 2 | 3 | 2 | **4** | 2 | 1 | 2 | **4** | 2 | 1 | 2 | 2 | 2 | 1 | 2 | 1 |
> The most likely products are 6 and 12 (4/36 each). 18 values, total count 36 ✓.
> ```r
> table(outer(1:6, 1:6)) / 36                                       # exact
> N <- 1e6; Y <- sample(1:6, N, TRUE) * sample(1:6, N, TRUE)
> prop.table(table(Y))                                              # simulation
> ```

> [!example]- Ex03 ex. 2 = Exercise 2.3.4 (geometric: P(5 ≤ Z ≤ 9)), both conventions
> **Notes' convention** (Z = failures before the first success): P(Z ≥ k) = (1 − p)ᵏ, so
> P(5 ≤ Z ≤ 9) = **(1 − p)⁵ − (1 − p)¹⁰**. For p = 0.3: 0.7⁵ − 0.7¹⁰ = **0.1398**. R: `pgeom(9, 0.3) - pgeom(4, 0.3)`.
> **Ex03's convention** (Z = number of trials, Z ∈ {1, 2, …}): Z − 1 is the failure count, so
> P(5 ≤ Z ≤ 9) = (1 − p)⁴ − (1 − p)⁹ = **0.1997**. R: `pgeom(8, 0.3) - pgeom(3, 0.3)`; simulation `Z <- rgeom(N, 0.3) + 1; mean(Z >= 5 & Z <= 9)`.
> ⚠️ In the exam, **say which convention you use**.

> [!example]- Ex03 ex. 3 = Exercise 2.3.5 (maximise P(X = 11) for X ~ Bin(12, p))
> g(p) = 12 p¹¹ (1 − p). g′(p) = 12(11p¹⁰ − 12p¹¹) = 12p¹⁰(11 − 12p) = 0 ⇒ **p = 11/12 ≈ 0.917** (the maximum likelihood idea: the best p is the observed proportion 11/12).
> ```r
> p <- seq(0, 1, by = 0.001)
> p[which.max(dbinom(11, 12, p))]      # 0.917, exact: no simulation needed
> optimize(function(p) dbinom(11, 12, p), c(0, 1), maximum = TRUE)$maximum
> ```

> [!example]- Ex03 ex. 5 = Exercise 2.4.4 (Z ~ Exponential(4))
> P(Z > z) = e^{−4z}. **P(Z > 5) = e^{−20} = 2.06 · 10⁻⁹**; **P(2 < Z ≤ 5) = e^{−8} − e^{−20} = 3.35 · 10⁻⁴**.
> R: `pexp(5, 4, lower.tail = FALSE)` and `pexp(5, 4) - pexp(2, 4)`.
> ⚠️ With N = 10⁶ simulations, the estimate of P(Z > 5) is almost surely **0**: the event is far too rare (expected number of hits 0.002). Exact formulas beat simulation for tiny probabilities (see Monte Carlo rare events in [[ST 03 Expectation, Limit Theorems and Monte Carlo]]).

> [!example]- Ex03 ex. 8 = Exercise 2.5.4 (standard normal)
> P(2 < X < 7) = Φ(7) − Φ(2) = 1 − 0.97725 ≈ **0.02275** (Φ(7) is 1 to 11 decimals). P(X ≤ −3) = Φ(−3) = **0.00135**.
> R: `pnorm(7) - pnorm(2)`, `pnorm(-3)`.
> Quantiles to know: `qnorm(0.95)` = 1.645, `qnorm(0.975)` = **1.960**, `qnorm(0.995)` = 2.576.

---

## 4. Transformations (change of variable)

> [!definition] One-dimensional change of variable
> - **Discrete:** p_Y(y) = Σ_{x: h(x) = y} p_X(x) (collect all x mapped to y).
> - **Continuous, h strictly monotone and differentiable:** **f_Y(y) = f_X(h⁻¹(y)) · |d h⁻¹(y)/dy|**.
> - Linear maps: if X ~ Uniform[L, R] and Y = cX + d (c > 0), then **Y ~ Uniform[cL + d, cR + d]**; if X ~ N(μ, σ²) then **Y = cX + d ~ N(cμ + d, c²σ²)** (c ≠ 0).
> - Standardising: **Z = (X − μ)/σ ~ N(0, 1)**, so P(X ≤ x) = Φ((x − μ)/σ).

> [!example]- Ex03 ex. 9 and 10 = Exercises 2.6.2 and 2.6.3
> **2.6.2** P(Y ≤ y) = P(X ≤ (y − d)/c) = ((y − d)/c − L)/(R − L) = (y − (cL + d))/((cR + d) − (cL + d)): the Uniform cdf on [cL + d, cR + d]. Sheet values L = −2, R = 5, c = 1.5, d = −0.25 ⇒ **Y ~ Uniform[−3.25, 7.25]**.
> **2.6.3** with μ = 1.2, σ = 0.7, c = −2, d = 0.3 ⇒ Y ~ N(−2.1, 1.96), i.e. **mean −2.1, variance 4 · 0.49 = 1.96** (sd 1.4). Check: `Y <- -2 * rnorm(1e6, 1.2, 0.7) + 0.3; c(mean(Y), var(Y))`.

> [!example]- Exercise 2.6.4 (Y = X³ with X ~ Exp(λ))
> h⁻¹(y) = y^{1/3}, derivative (1/3) y^{−2/3}. **f_Y(y) = λ e^{−λ y^{1/3}} · (1/3) y^{−2/3}** for y > 0.

---

## 5. Joint distributions, conditioning, independence

> [!definition] Joint distributions and marginals
> - Joint cdf F_{X,Y}(x, y) = P(X ≤ x, Y ≤ y).
> - Discrete: joint pmf p(x, y) = P(X = x, Y = y); **marginals** p_X(x) = Σ_y p(x, y) (row sums of the table), p_Y(y) = Σ_x p(x, y) (column sums).
> - Continuous: P(a < X ≤ b, c < Y ≤ d) = ∫∫ f(x, y) dy dx; marginal f_X(x) = ∫ f(x, y) dy.
> - **Conditional:** p_{Y|X}(y | x) = p(x, y) / p_X(x) (divide the row by its sum); f_{Y|X}(y | x) = f(x, y) / f_X(x).
> - **Independent** ⇔ joint = product of marginals for **all** (x, y). One cell that fails is enough to show dependence.
> - **i.i.d.** = independent and identically distributed (a random sample).
> - **Bivariate normal**(μ₁, μ₂, σ₁, σ₂, ρ): marginals N(μ₁, σ₁²), N(μ₂, σ₂²); ρ is the correlation.

> [!example]- How to work a joint pmf table (Exercises 2.7.4 and 2.8.3 style)
> Example table (X rows, Y columns):
> | | Y = 3 | Y = 5 | p_X |
> |---|---|---|---|
> | X = 2 | 0.10 | 0.20 | 0.30 |
> | X = 9 | 0.15 | 0.15 | 0.30 |
> | X = 13 | 0.25 | 0.15 | 0.40 |
> | p_Y | 0.50 | 0.50 | 1 |
> p_{Y|X}(· | 9) = (0.15, 0.15)/0.30 = (0.5, 0.5). Independence? p(2, 3) = 0.10 but p_X(2) p_Y(3) = 0.15 ⇒ **dependent**.
> ```r
> P <- matrix(c(.10,.20, .15,.15, .25,.15), nrow = 3, byrow = TRUE,
>             dimnames = list(X = c(2, 9, 13), Y = c(3, 5)))
> pX <- rowSums(P); pY <- colSums(P)
> P["9", ] / pX["9"]                       # conditional pmf of Y given X = 9
> all(abs(P - outer(pX, pY)) < 1e-12)      # FALSE -> dependent
> ```

> [!definition] Order statistics, memorylessness, sums
> - For i.i.d. X₁..Xₙ with cdf F: **max** has cdf F(x)ⁿ, **min** has cdf 1 − (1 − F(x))ⁿ.
> - **Memoryless** (Ex. 2.8.5): P(Y > h + y | Y > h) = e^{−λ(h+y)} / e^{−λh} = e^{−λy} = P(Y > y) for Exponential(λ).
> - **Sum of independent variables = convolution:** p_Z(z) = Σ_k p_X(k) p_Y(z − k); f_Z(z) = ∫ f_X(t) f_Y(z − t) dt.
> - Bin(n₁, p) + Bin(n₂, p) independent = **Bin(n₁ + n₂, p)** (Ex. 2.9.2: n₁ + n₂ Bernoulli trials in total).
> - 2-D change of variable uses the **Jacobian**: f_{Z,W}(z, w) = f_{X,Y}(h⁻¹(z, w)) · |det J_{h⁻¹}(z, w)|.

---

## 6. Simulating a distribution from uniforms

> [!definition] Inversion method (Theorem 2.10.1)
> If U ~ Uniform[0, 1] and F is a cdf, then **Y = F⁻¹(U) has cdf F**.
> - Uniform[L, R]: Y = L + (R − L)U.
> - Exponential(λ): Y = −ln(1 − U)/λ.
> - Discrete pmf p₁, p₂, …: take Y = x_j where p₁ + … + p_{j−1} ≤ U < p₁ + … + p_j (inverse table method).
> - **Box–Muller** for the normal: Z₁ = √(−2 ln(1 − U₁)) cos(2πU₂) ~ N(0, 1); X = μ + σZ₁ ~ N(μ, σ²).

> [!example]- Exercises 2.10.2 and 2.10.3
> **2.10.2** F(x) = x² on [0, 1]: u = x² ⇒ **F⁻¹(u) = √u**. Sampler: `X <- sqrt(runif(n))`. Check: `mean(X)` ≈ ∫ x · 2x dx = 2/3.
> **2.10.3** N(5, 9) means σ = 3: X = 3√(−2 ln(1 − U₁)) cos(2πU₂) + 5, so **c₁ = 3√(−2 ln(1 − U₁)), c₂ = 5**.
> ```r
> u1 <- runif(1e5); u2 <- runif(1e5)
> x <- 3 * sqrt(-2 * log(1 - u1)) * cos(2 * pi * u2) + 5
> c(mean(x), sd(x))                         # ≈ 5, 3
> e <- -log(1 - runif(1e5)) / 4; mean(e)    # inversion for Exp(4): ≈ 0.25
> ```

---

## 7. The redraw game (Week 4 challenge): conditional distributions in action

> [!example]- Problem, idea and result
> Alice and Bob each draw from Uniform[0, 2] and may **redraw once** (must accept the new number). Bob sees **whether** Alice redrew, but not her number. Higher final number wins.
> **Key facts (conditional distributions):**
> - If Alice keeps when X₁ ≥ a: given "keep", **A | K ~ Uniform[a, 2]** (truncated uniform: P(A ≤ z | K) = (z − a)/(2 − a)).
> - Given "redraw", Alice uses a **fresh** X₂, so **A | R ~ Uniform[0, 2]** (the signal says nothing about X₂).
> **Bob's best replies:** after R, keep y iff y/2 > 1/2 ⇒ **cutoff 1**; after K, cutoff **b = 1 + a²/4**.
> **Alice's optimum:** the root of **a³ + 4a − 6 = 0**, **a = 1.1347**, so b = 1.3219. Alice wins with **49.43 %**, Bob with 50.57 % (Bob has the information advantage).
> **Simulation (course Rmd):** pre-generate x, xr, y, yr; for each candidate a, minimise Alice's win rate over Bob's cutoffs separately on the "redraw" and "keep" games, weight with P(R) = `mean(redraw)` and P(K) by **total probability**, then maximise over a. Evaluate the chosen cutoffs on **fresh** simulated games (otherwise the estimate is optimistically biased) and report a 95 % Monte Carlo interval p̂ ± 1.96√(p̂(1 − p̂)/M).
> ```r
> set.seed(2); M <- 1e6; a <- 1.1347; bR <- 1; bK <- 1 + a^2/4
> x <- runif(M, 0, 2); xr <- runif(M, 0, 2); y <- runif(M, 0, 2); yr <- runif(M, 0, 2)
> A <- ifelse(x < a, xr, x)                       # Alice's final number
> B <- ifelse(y < ifelse(x < a, bR, bK), yr, y)   # Bob reacts to Alice's action only
> p <- mean(A > B); c(p = p, se = sqrt(p * (1 - p) / M))   # ≈ 0.494
> ```

---

## ✍️ Practice (answers hidden)

> [!question]- 1. A call centre gets on average 3 calls per minute. Which distribution for the number of calls in one minute? P(at least 5 calls)? R line?
> Poisson(3). P(X ≥ 5) = 1 − P(X ≤ 4) = `1 - ppois(4, 3)` = **0.1847**.

> [!question]- 2. A die is rolled until the first six. P(exactly 3 non-sixes before it)? Mean number of non-sixes?
> Geometric(1/6) (failures): (5/6)³(1/6) = `dgeom(3, 1/6)` = **0.0965**. Mean (1 − p)/p = **5**.

> [!question]- 3. Five cards from 52. X = number of hearts. Distribution, P(X = 2), R line?
> Hypergeometric: `dhyper(2, m = 13, n = 39, k = 5)` = C(13,2)C(39,3)/C(52,5) = **0.2743**.

> [!question]- 4. Heights ~ N(178, 7²). Proportion taller than 190 cm? Height of the tallest 5 %?
> `1 - pnorm(190, 178, 7)` = **0.0432**. `qnorm(0.95, 178, 7)` = **189.5 cm**.

> [!question]- 5. Light bulbs last Exponential with mean 1000 h. P(a bulb lasts more than 1500 h)? Given it has lasted 1000 h, P(it lasts 1500 h more)?
> rate = 1/1000. `pexp(1500, 1/1000, lower.tail = FALSE)` = e^{−1.5} = **0.2231**. Memoryless: the same **0.2231**.

> [!question]- 6. Why can a density value be 3, but a pmf value cannot?
> A pmf value is a probability (≤ 1). A density is probability **per unit length**; only areas are probabilities. Uniform[0, 1/3] has f = 3.

> [!question]- 7. X ~ Uniform[0, 1], Y = −2 ln(X). What is the distribution of Y?
> P(Y > y) = P(X < e^{−y/2}) = e^{−y/2} ⇒ **Exponential(1/2)** (mean 2). This is inversion in reverse (1 − U and U have the same law).

> [!question]- 8. Max of 10 i.i.d. Uniform[0, 1]: P(max ≤ 0.9)? And P(min ≤ 0.1)?
> 0.9¹⁰ = **0.3487**. 1 − 0.9¹⁰ = **0.6513**.

> [!question]- 9. Write R code that simulates the sum of 3 dice 10⁵ times and estimates P(sum ≥ 15). What is the exact answer?
> `s <- rowSums(matrix(sample(1:6, 3e5, TRUE), ncol = 3)); mean(s >= 15)`. Exact: 20 of 216 outcomes ⇒ **0.0926**.

> [!question]- 10. Which is right for P(X ≥ 50), X ~ Bin(200, 0.2): `1 - pbinom(50, 200, 0.2)` or `1 - pbinom(49, 200, 0.2)`?
> `1 - pbinom(49, 200, 0.2)`: P(X ≥ 50) = 1 − P(X ≤ 49). The first gives P(X ≥ 51).

## ✅ Can I…?
- [ ] define a random variable, an indicator and a distribution
- [ ] tell pmf, density and cdf apart, and state the cdf properties
- [ ] choose the right named distribution from a story and give its parameters, mean and variance
- [ ] use d/p/q/r in R with the right parameter names, including "≥ k" for discrete X
- [ ] handle both geometric conventions
- [ ] transform a variable (linear maps, monotone h) and standardise a normal
- [ ] compute marginals and conditionals from a joint table and test independence
- [ ] simulate a distribution by inversion and by Box–Muller
- [ ] explain why A | K ~ Uniform[a, 2] in the redraw game

## 🔗 Sources
Lecture notes Part 1, chapter 2 (§2.1–2.10) · Exercise sheet Ex03 and `Week4/redraw_game_simulation.Rmd`, `Challenge_redraw_game.pdf` · Previous: [[ST 01 Probability Models, Counting and Bayes]] · Next: [[ST 03 Expectation, Limit Theorems and Monte Carlo]] · R help: [[ST R Cookbook]] · Plan: [[00 Statistics Plan]]
