---
course: Statistics
part: 1 (Probability), chapters 3–4
title: Expectation, Variance, Covariance, Inequalities, Convergence, LLN, CLT, Monte Carlo and Normal Theory
source: WS2627/Statistics/Lect/Statistics_Part_1_Nov_19_2026.pdf, chapters 3 (printed p. 28–31) and 4 (p. 32–40)
sheet: Ex04 (LLN, Chebyshev, CLT, convergence), Mock exam Question 1 (Titanic, Binomial, CLT)
tags: [st, note]
---

# ST 03 — Expectation, Limit Theorems and Monte Carlo

> [!abstract] The big picture
> The **expectation** E[X] is the long-run average of X; the **variance** measures how far X typically is from it. Two limit theorems connect them to data and to simulation:
> - **Law of Large Numbers (LLN):** the sample mean X̄ₙ gets close to μ = E[X]. This is **why simulation works**.
> - **Central Limit Theorem (CLT):** X̄ₙ is approximately **N(μ, σ²/n)**, and a sum Sₙ approximately **N(nμ, nσ²)**, whatever the shape of X. This is **how big the error is**, and why the normal distribution is everywhere.
>
> The mock exam's Question 1 is exactly this chapter: model with a Binomial, compute exactly, approximate with the CLT, compare, then simulate.

> [!info] Exam focus
> - Linearity E[aX + bY] = aE[X] + bE[Y] (always) vs. Var(X + Y) = Var X + Var Y **only if uncorrelated**.
> - CLT approximation of a **sum** or a **Binomial**: mean, sd, `pnorm`, the rule of thumb np ≥ 10 and n(1 − p) ≥ 10, continuity correction.
> - **Why exact ≠ CLT** (discrete vs. continuous, skewness, tails) in one or two sentences.
> - **Monte Carlo**: estimate = `mean(...)`, standard error √(p̂(1 − p̂)/N), 95 % interval p̂ ± 1.96 SE, how many N are needed.
> - Chebyshev bound vs. the true probability (the bound is valid but conservative).

---

## 1. Expectation

> [!definition] Expectation
> - Discrete: **E[X] = Σ x · P(X = x)**. Continuous: **E[X] = ∫ x f(x) dx**. It can be infinite or undefined (heavy tails, e.g. the St. Petersburg game, Ex. 3.1.3).
> - **Function of X** (no need for the distribution of g(X)): E[g(X)] = Σ g(x) p(x) or ∫ g(x) f(x) dx.
> - **Indicator:** E[1_A] = P(A). Every probability is an expectation; this is what `mean(<logical>)` uses.
> - **Linearity (always, no independence needed):** E[aX + bY + c] = aE[X] + bE[Y] + c.
> - **Independence:** X ⊥ Y ⇒ E[XY] = E[X]E[Y]. **Monotonicity:** X ≤ Y ⇒ E[X] ≤ E[Y].

> [!example]- Exercises 3.1.8, 3.1.9, 3.2.3, 3.2.4
> - **3.1.8** X ~ Bernoulli(p), Y ~ Bin(n, q): E[4X + 3Y] = **4p + 3nq**.
> - **3.1.9** two dice: E[sum] = 3.5 + 3.5 = **7**; E[product] = 3.5 · 3.5 = **12.25** (independent dice).
> - **3.2.3** (i) f = C on [5, 9]: C = 1/4, E = **7**. (ii) f = Cx on [1, 6]: C · 35/2 = 1 ⇒ C = **2/35**, E = (2/35)(6³ − 1)/3 = **4.095**. (iii) f = Cx⁴ on [−5, 2]: C(2⁵ + 5⁵)/5 = 1 ⇒ C = **5/3157**, E = C(2⁶ − 5⁶)/6 = **−4.108**.
> - **3.2.4** X ~ U[3, 7], Y ~ Exp(9): E[5X − 6Y] = 5 · 5 − 6/9 = **24.33**.
> ```r
> f <- function(x) x; C <- 1 / integrate(f, 1, 6)$value          # numeric check of (ii)
> C * integrate(function(x) x^2, 1, 6)$value                      # 4.095
> ```

## 2. Variance, covariance, correlation

> [!definition] Variance and standard deviation
> **Var(X) = E[(X − E X)²] = E[X²] − (E X)²**, Sd(X) = √Var(X).
> **Var(aX + b) = a² Var(X)**, Sd(aX + b) = |a| Sd(X) (adding a constant changes nothing).

> [!definition] Covariance and correlation
> **Cov(X, Y) = E[(X − EX)(Y − EY)] = E[XY] − E[X]E[Y]**, **Corr(X, Y) = Cov(X, Y) / (Sd X · Sd Y) ∈ [−1, 1]**.
> - Cov is bilinear: Cov(aX + bY, Z) = a Cov(X, Z) + b Cov(Y, Z); Cov(X, X) = Var X.
> - **Var(X + Y) = Var X + Var Y + 2 Cov(X, Y)**; for independent (or uncorrelated) X, Y: Var X + Var Y.
> - Var(X − Y) = Var X + Var Y − 2 Cov(X, Y) (variances **add** even for a difference!).
> - Independent ⇒ uncorrelated, **not** the other way round (X ~ N(0,1), Y = X²: Cov = E[X³] = 0, but Y is a function of X).
> - **Cauchy–Schwarz:** |Cov(X, Y)| ≤ √(Var X · Var Y), hence |Corr| ≤ 1.

> [!example]- Exercises 3.3.3 – 3.3.5
> - **3.3.3** U[L, R]: E[X²] = (L² + LR + R²)/3, minus ((L + R)/2)² = **(R − L)²/12**.
> - **3.3.4** Bin(n, p) as a sum of n independent Bernoulli(p): Var = n · p(1 − p) (no covariances because the trials are independent).
> - **3.3.5** X = first die, Y = sum: E[X] = 3.5, E[Y] = 7, E[XY] = E[X²] + E[X]E[X₂] = 91/6 + 12.25 = **27.42**, Cov = 27.42 − 24.5 = **2.917 = 35/12** = Var(X) (Cov(X, X + X₂) = Var X + 0).
> ```r
> g <- expand.grid(d1 = 1:6, d2 = 1:6); X <- g$d1; Y <- g$d1 + g$d2
> mean(X * Y) - mean(X) * mean(Y)     # 2.9167 (exact: all 36 outcomes equally likely)
> ```

## 3. Conditional expectation (advanced)

> [!definition] Conditional expectation and the tower rule
> - E[X | Y = y] = Σ x P(X = x | Y = y) or ∫ x f_{X|Y}(x | y) dx. **E[X | Y]** is the random variable that equals E[X | Y = y] when Y = y.
> - **Tower rule (total expectation): E[E[X | Y]] = E[X].** Pull out what is known: E[g(Y) X | Y] = g(Y) E[X | Y].
> - **Total variance:** Var(X) = Var(E[X | Y]) + E[Var(X | Y)].

> [!example]- Exercises 3.4.3 and 3.4.4
> - **3.4.3** X = first die, Z = sum: E[Z | X = 1] = 1 + 3.5 = **4.5**, E[Z | X = 6] = **9.5**, E[X | Z ∈ {2, 4, 6, 7, 11}] = **54/17 ≈ 3.18** (17 outcomes; sum of their first dice = 54).
> - **3.4.4** f ∝ x²y on 0 < x < y < 1 (constant 15). Given Y = y, f_{X|Y} ∝ x² on (0, y), i.e. 3x²/y³, so **E[X | Y] = 3Y/4**. f_Y(y) = 5y⁴ ⇒ E[Y] = 5/6 ⇒ E[E[X | Y]] = 3/4 · 5/6 = **5/8**, which equals E[X] = 15 ∫ x³(1 − x²)/2 dx = 5/8 ✓.

## 4. Inequalities

> [!definition] Markov, Chebyshev, Jensen
> - **Markov:** X ≥ 0, a > 0 ⇒ P(X ≥ a) ≤ E[X]/a.
> - **Chebyshev:** P(|X − μ| ≥ a) ≤ Var(X)/a². For X̄ₙ: P(|X̄ₙ − μ| ≥ ε) ≤ σ²/(nε²).
> - **Jensen:** f convex ⇒ f(E[X]) ≤ E[f(X)] (e.g. (E X)² ≤ E[X²]).
> These bounds are **always valid but usually far from the true value**. They need only a mean / variance, no distribution.

> [!example]- Exercises 3.5.6 – 3.5.8
> - **3.5.6** X ~ Exp(λ): Markov P(X ≥ a) ≤ 1/(λa); exact e^{−λa}. For λ = 1, a = 3: bound 0.333, exact **0.0498**.
> - **3.5.7** Z ~ N(5, 9): Chebyshev P(|Z − 5| ≥ 3) ≤ 9/9 = **1** (useless). Exact: 2Φ(−1) = **0.317**.
> - **3.5.8** E[X⁴] = E[(X²)²] ≥ (E[X²])² by Jensen with f(t) = t²; second way: Var(X²) ≥ 0.

---

## 5. Convergence and the laws of large numbers

> [!definition] Three kinds of convergence
> | Name | Notation | Meaning |
> |---|---|---|
> | almost surely | Xₙ →a.s. Y | P(lim Xₙ = Y) = 1: the path itself converges |
> | in probability | Xₙ →P Y | for every ε > 0: P(\|Xₙ − Y\| > ε) → 0 |
> | in distribution | Xₙ →D Y | F_{Xₙ}(x) → F_Y(x) at every x where F_Y is continuous |
> **a.s. ⇒ in probability ⇒ in distribution.** The reverse implications fail in general.

> [!definition] Laws of large numbers
> - **Weak LLN:** independent, common mean μ, Var ≤ σ² ⇒ **X̄ₙ →P μ**. Proof: E[X̄ₙ] = μ, Var(X̄ₙ) = σ²/n, then Chebyshev: P(|X̄ₙ − μ| > ε) ≤ σ²/(nε²) → 0.
> - **Strong LLN:** i.i.d. with E|X₁| < ∞ ⇒ **X̄ₙ →a.s. μ**.
> - Meaning: the average of many independent repetitions settles at the expectation. A single running average need **not** approach monotonically.

> [!example]- Ex04 ex. 1 and bonus = Exercise 4.2.4 (Uniform[0,1]: P(|X̄ₙ − 1/2| > 0.05)) vs. Chebyshev
> Pen and paper: E[X̄ₙ] = 1/2, Var(X̄ₙ) = (1/12)/n; Chebyshev ⇒ P(|X̄ₙ − 1/2| ≥ 0.05) ≤ (1/12)/(0.0025 n) = 33.3/n → 0, so X̄ₙ →P 1/2.
> | n | 10 | 50 | 100 | 500 | 1000 | 5000 |
> |---|---|---|---|---|---|---|
> | Chebyshev bound | 3.33 (useless) | 0.667 | 0.333 | 0.0667 | 0.0333 | 0.0067 |
> | true value (CLT approx.) | ≈ 0.58 | ≈ 0.22 | ≈ 0.083 | ≈ 0.0001 | ≈ 0 | ≈ 0 |
> The simulated probabilities (Ex04 code) are close to the CLT row. **Lesson:** Chebyshev is valid but very conservative.
> ```r
> N <- 20000; eps <- 0.05; nvec <- c(10, 50, 100, 500, 1000, 5000)
> emp <- sapply(nvec, function(n) mean(abs(rowMeans(matrix(runif(N * n), nrow = N)) - 0.5) > eps))
> data.frame(n = nvec, empirical = emp, chebyshev = (1/12) / (nvec * eps^2))
> ```
> `matrix(runif(N*n), nrow = N)`: each **row** is one sample of size n; `rowMeans` gives N sample means.

> [!example]- Ex04 ex. 4.4.5 and the bonus (types of convergence)
> **Xₙ ~ N(0, 1/n) →D 0:** P(|Xₙ| > ε) = 2Φ(−ε√n) → 0, so Xₙ →P 0, hence also in distribution. The cdfs converge to the step at 0 at every x ≠ 0 (x = 0 is a jump of the limit, so it is excluded; there Fₙ(0) = 1/2 for all n). Histograms get narrower around 0.
> **Bonus: Xₙ independent, P(Xₙ = 1) = 1/n, else 0.** P(|Xₙ| > ε) = 1/n → 0 ⇒ **Xₙ →P 0**. But Σ 1/n = ∞ and the Xₙ are independent, so (Borel–Cantelli) Xₙ = 1 happens **infinitely often** with probability 1 ⇒ **not** a.s. In the simulation every path keeps showing 1s at large indices, although each single P(Xₙ = 1) is tiny.

---

## 6. The Central Limit Theorem

> [!definition] CLT (Theorem 4.4.3)
> X₁, …, Xₙ i.i.d. with mean μ and variance 0 < σ² < ∞. Then **Zₙ = √n (X̄ₙ − μ)/σ →D N(0, 1)**. For large n:
> - **X̄ₙ ≈ N(μ, σ²/n)**, **Sₙ = ΣXᵢ ≈ N(nμ, nσ²)**;
> - **σ/√n is the standard error** of X̄ₙ; with unknown σ use Sₙ/√n;
> - X̄ₙ ± 3σ/√n is a ≈ 99.74 % interval, X̄ₙ ± 1.96σ/√n a ≈ 95 % interval.
> **Binomial as a sum:** X ~ Bin(n, p) is a sum of n Bernoulli(p) ⇒ **X ≈ N(np, np(1 − p))**. Rule of thumb: **np ≥ 10 and n(1 − p) ≥ 10**. Continuity correction: P(X ≥ k) ≈ P(N ≥ k − 0.5).

> [!example]- Ex04 = Exercise 4.4.4: P(Σ_{i=1}^{1600} Yᵢ ≤ 540), Yᵢ ~ Exp(3)
> E[Yᵢ] = 1/3, Var(Yᵢ) = 1/9 ⇒ E[S] = 1600/3 = **533.33**, Sd(S) = √(1600/9) = **13.33**.
> P(S ≤ 540) ≈ Φ((540 − 533.33)/13.33) = Φ(0.5) = **0.6915**.
> Exact check: a sum of 1600 Exp(3) is **Gamma(1600, 3)**: `pgamma(540, shape = 1600, rate = 3)` = **0.6937**. Very close: n is large.
> ```r
> pnorm((540 - 1600/3) / sqrt(1600/9))                    # CLT 0.6915
> mean(replicate(20000, sum(rexp(1600, 3))) <= 540)      # Monte Carlo ≈ 0.69
> ```

> [!example]- Gold example: Mock exam Question 1 (Titanic, adult males), full solution
> **(a) Bernoulli/Binomial setting.**
> ```r
> tab   <- Titanic[, "Male", "Adult", ]   # Class x Survived for adult males (dims: Class, Sex, Age, Survived)
> N     <- sum(tab)                       # 1667 adult male passengers
> S     <- sum(tab[, "Yes"])              # 338 survivors
> p_hat <- S / N                          # 0.2028
> ```
> Each adult male either survived or not, a single yes/no outcome, so his survival is a **Bernoulli(p)** variable with p = probability of survival.
> **(b) Exact.** Sampling **with replacement** makes the 200 draws independent with the same p, so **X ~ Binomial(n = 200, p = p̂ = 0.2028)**.
> ```r
> n <- 200
> 1 - pbinom(49, n, p_hat)                # P(X >= 50) = 0.0604
> ```
> **(c) CLT.** E[X] = np = **40.55**, Var(X) = np(1 − p) = **32.33** (sd 5.686).
> ```r
> mu <- n * p_hat; s <- sqrt(n * p_hat * (1 - p_hat))
> 1 - pnorm(50, mu, s)                    # 0.0483
> 1 - pnorm(49.5, mu, s)                  # with continuity correction: 0.0578
> ```
> **(d) Comparison.** Exact **0.0604** > CLT **0.0483**. Reasons: the Binomial is **discrete** and P(X ≥ 50) includes the whole mass at 50 (the normal integral from 50 misses half of that bar, hence the continuity correction); for p ≈ 0.2 the Binomial is **right-skewed**, while the normal is symmetric, so it **underestimates the upper tail**. Rule of thumb: np = 40.6 ≥ 10, n(1 − p) = 159.4 ≥ 10 ⇒ the approximation is acceptable for the centre, but tail probabilities are its weak point (relative error about 20 % here).
> **(e) Simulation (bonus).**
> ```r
> set.seed(123); B <- 200000
> X  <- rbinom(B, n, p_hat)
> mc <- mean(X >= 60); se <- sqrt(mc * (1 - mc) / B)
> c(mc = mc, se = se, exact = 1 - pbinom(59, n, p_hat), clt = 1 - pnorm(60, mu, s), clt_cc = 1 - pnorm(59.5, mu, s))
> ```
> Exact P(X ≥ 60) = **0.000713**; CLT **0.000313** (with correction 0.000430). The MC estimate is ≈ 0.0007 ± 0.00006: it agrees with the **exact** value, and the CLT is off by a factor of about 2 this far in the tail. Expected number of hits in 200 000 runs is only ≈ 143, so the simulation itself is fairly noisy here.

---

## 7. Monte Carlo approximations

> [!definition] Monte Carlo = estimate an expectation by an average of simulations
> - **Integral:** ∫_a^b g(x) dx = (b − a) E[g(U)] ≈ (b − a) · mean(g(U)), U ~ Uniform[a, b].
> - **Importance sampling:** ∫ g(x) dx = E[g(X)/f(X)] for X with density f > 0 where g ≠ 0.
> - **Probability:** P(A) = E[1_A]. With N **independent repetitions of the whole experiment**: p̂_N = (1/N) Σ Yᵢ, Var(p̂_N) = p(1 − p)/N.
> - **LLN** ⇒ p̂_N → p (consistency). **CLT** ⇒ SE = √(p̂(1 − p̂)/N), approximate **95 % CI: p̂ ± 1.96 · SE** (general: μ̂ ± 1.96 s_N/√N).
> - The error shrinks like **1/√N**: halving the SE needs **4 times** as many simulations.
> - Keep **n** (observations per experiment) and **N** (number of repetitions) apart. A larger N describes the law of the statistic better; it does not change that law or fix a wrong model.

> [!definition] How many simulations? (ε = desired accuracy)
> | Requirement | Formula | ε = 0.03, 95 % |
> |---|---|---|
> | **Chebyshev** guarantee P(\|p̂ − p\| ≥ ε) ≤ α | N ≥ 1/(4αε²) | **N ≥ 5556** |
> | **CLT** 95 % half-width ≤ ε | N ≳ 1.96²/(4ε²) (uses p(1 − p) ≤ 1/4) | **N ≳ 1068** |
> | **Relative** half-width r·p for a rare p | N ≳ 1.96²(1 − p)/(r²p) | p = 10⁻⁴, r = 0.2: **N ≈ 960 304** |
> Chebyshev is a rigorous finite-N bound; the CLT is an asymptotic planning rule. Different requirements, different answers.

> [!example]- Worked example from the notes: hash collisions = birthday problem (Exercises 4.5.4, 4.5.5)
> 23 keys into 365 buckets: p = 1 − ∏_{k=0}^{22}(1 − k/365) = **0.507297**. One table = one Bernoulli trial Y = 1{collision}. N tables are i.i.d. ⇒ strong LLN applies to their mean. For N = 5000: SE = √(p(1 − p)/5000) = **0.00707**, 95 % half-width **0.0139**.
> ```r
> set.seed(42); n <- 23; m <- 365; N <- 5000
> p_exact <- 1 - prod(1 - (0:(n - 1)) / m)
> Y <- replicate(N, anyDuplicated(sample.int(m, n, replace = TRUE)) > 0)
> p_hat <- mean(Y); se <- sd(Y) / sqrt(N)
> c(exact = p_exact, estimate = p_hat, lower = p_hat - 1.96 * se, upper = p_hat + 1.96 * se)
> plot(cumsum(Y) / seq_len(N), type = "l", log = "x", ylab = "running estimate"); abline(h = p_exact, lty = 2)
> ```

> [!example]- Exercises 4.5.1 – 4.5.3, 4.5.6, 4.5.7
> - **4.5.1** ∫₀¹ cos(x²) sin(x⁴) dx = E[g(U)]: `u <- runif(1e6); g <- cos(u^2) * sin(u^4); c(mean(g), sd(g) / sqrt(1e6))` ≈ **0.1396** (exact numeric value 0.139567).
> - **4.5.2** ∫₀^∞ e^{−5x}(1 + 4x²) dx with X ~ Exp(5) (f = 5e^{−5x}): integrand / f = (1 + 4x²)/5 ⇒ `x <- rexp(1e6, 5); mean((1 + 4 * x^2) / 5)` ≈ **0.264** (exact 1/5 + 8/125 = 0.264).
> - **4.5.3** 238 hits in 10 000 runs: p̂ = **0.0238**, SE = √(0.0238 · 0.9762/10 000) = 0.00152, 95 % CI **[0.0208, 0.0268]**. Assumptions: independent, identical repetitions; N large enough for the CLT.
> - **4.5.6** empty buckets X = Σ I_j: q = (1 − 1/m)ⁿ, E[X] = mq, r = (1 − 2/m)ⁿ, Var(X) = mq(1 − q) + m(m − 1)(r − q²) (the I_j are **dependent**, so covariances count). n = m = 500: **E = 183.756, Var = 48.624**. Independent tables are still i.i.d., so the CLT applies to their average.
> - **4.5.7** p = 10⁻⁴, N = 10 000: P(p̂ = 0) = (1 − 10⁻⁴)^{10 000} ≈ **0.368**: a zero estimate is likely although p > 0, and its plug-in interval has width 0. Plan with the relative rule: N ≈ 960 304.

> [!tip] Checklist for a convincing simulation (notes §4.5)
> 1. `set.seed()`; 2. plot the running estimate (log x-axis), do not expect monotone convergence; 3. report the **SE and a CI** with the assumptions; 4. compare with the exact value when it exists; 5. choose N from the precision you need, not "as large as possible".

---

## 8. Normal distribution theory (basis for Part 3)

> [!definition] Sums of normals, χ², t, F
> - Independent Xᵢ ~ N(μᵢ, σᵢ²) ⇒ **Σ aᵢXᵢ + b ~ N(Σ aᵢμᵢ + b, Σ aᵢ²σᵢ²)**. For jointly normal U, V: Cov = 0 ⇔ independent.
> - **χ²ₙ** = Z₁² + … + Zₙ² (Zᵢ i.i.d. N(0,1)): E = n, = Gamma(n/2, 1/2).
> - Normal sample: **X̄ ~ N(μ, σ²/n)**, **(n − 1)S²/σ² ~ χ²_{n−1}**, X̄ and S² independent, E[S²] = σ².
> - **t_ν** = Z / √(V/ν) with V ~ χ²_ν independent of Z; t_ν → N(0, 1) as ν → ∞.
> - **F_{m,n}** = (U/m)/(V/n) for independent χ²_m, χ²_n. 1/F ~ F_{n,m}; T² ~ F_{1,ν} if T ~ t_ν.
> R: `pchisq`, `qt`, `pf` etc. with `df =` parameters.

> [!example]- Exercises 4.6.7 and 4.6.8
> - **4.6.7** X ~ N(3, 5), Y ~ N(7, 2) independent: 4X − Y + 3 ~ N(12 − 7 + 3, 16 · 5 + 2) = **N(8, 82)**; Cov(X, 4X − Y + 3) = 4 Var X = **20**.
> - **4.6.8** (Σ_{1}^{30} Xᵢ²) / (Σ_{31}^{100} Xᵢ²) is a ratio of independent χ²₃₀ and χ²₇₀. Scaled: **(Σ₁³⁰/30) / (Σ₃₁¹⁰⁰/70) ~ F_{30,70}**, i.e. the ratio itself is (30/70) · F_{30,70}.

---

## ✍️ Practice (answers hidden)

> [!question]- 1. X and Y have Var 4 and 9 and Corr 0.5. Var(X + Y)? Var(2X − Y)?
> Cov = 0.5 · 2 · 3 = 3. Var(X + Y) = 4 + 9 + 6 = **19**. Var(2X − Y) = 4 · 4 + 9 − 2 · 2 · 3 = **13**.

> [!question]- 2. Give a pair X, Y with Cov(X, Y) = 0 that are not independent.
> X ~ N(0, 1) (or uniform on {−1, 0, 1}), Y = X². Cov = E[X³] − E[X]E[X²] = 0, but Y is determined by X.

> [!question]- 3. 100 i.i.d. Exp(1) waiting times. Approximate P(total > 110). Exact value in R?
> S ≈ N(100, 100), sd 10: P(S > 110) ≈ 1 − Φ(1) = **0.1587**. Exact: `1 - pgamma(110, shape = 100, rate = 1)` = **0.1583**.

> [!question]- 4. A fair coin is tossed 400 times. Approximate P(at least 220 heads), with and without continuity correction. Exact?
> μ = 200, sd = 10. Without: 1 − Φ(2) = **0.0228**; with: 1 − Φ(1.95) = **0.0256**; exact `1 - pbinom(219, 400, 0.5)` = **0.0255**. The correction is much better.

> [!question]- 5. Your simulation gives p̂ = 0.31 from N = 2000 runs. 95 % CI? How many runs for a half-width of 0.005?
> SE = √(0.31 · 0.69/2000) = 0.01034, CI **[0.290, 0.330]**. N ≈ 1.96² · 0.31 · 0.69 / 0.005² ≈ **32 870**.

> [!question]- 6. Why may the Chebyshev bound be bigger than 1, and is it then wrong?
> It is not wrong, just useless: a probability is always ≤ 1, so a bound ≥ 1 says nothing. It happens when ε is small compared to σ/√n.

> [!question]- 7. State LLN and CLT in one sentence each, and say which one tells you the error size.
> LLN: the sample mean converges to the expectation. CLT: the sample mean is approximately normal around μ with sd σ/√n, which gives the **error size** (standard error).

> [!question]- 8. Which convergence is implied by which? Give an example of convergence in probability without a.s. convergence.
> a.s. ⇒ P ⇒ D. Example: independent Xₙ ~ Bernoulli(1/n).

> [!question]- 9. In the mock question, why must the 200 passengers be drawn with replacement for the Binomial to be exact?
> With replacement the draws are independent with constant p. Without replacement they would be dependent and X would be **hypergeometric** (`phyper`). Since 200 ≪ 1667, the two are close anyway.

> [!question]- 10. Estimate E[max(U₁, U₂, U₃)] for i.i.d. Uniform[0, 1] by simulation and give the exact value.
> `mean(apply(matrix(runif(3e5), ncol = 3), 1, max))` ≈ 0.75. Exact: the max has cdf x³, density 3x², mean ∫ 3x³ dx = **3/4**.

## ✅ Can I…?
- [ ] compute E, Var, Cov, Corr from a pmf, a density or a joint table, and use linearity
- [ ] use Var(aX + b) and Var(X ± Y) with the covariance term
- [ ] apply Markov / Chebyshev and compare with the exact probability
- [ ] state the three kinds of convergence and how they relate
- [ ] state LLN and CLT and use the CLT for sums, means and Binomials (with continuity correction)
- [ ] solve the mock Question 1 in R in under 30 minutes, with interpretation sentences
- [ ] write a Monte Carlo estimate with SE and 95 % CI, and choose N
- [ ] explain why a zero estimate for a rare event is misleading
- [ ] name the χ², t and F distributions and how they arise from normals

## 🔗 Sources
Lecture notes Part 1, chapter 3 (§3.1–3.5) and chapter 4 (§4.1–4.6) · Exercise sheet Ex04 · `MockExam/Question1_Exam_Binomial_CLT_Titanic.Rmd` · Previous: [[ST 02 Random Variables and Distributions]] · Next: [[ST 04 Describing One Variable]] · R help: [[ST R Cookbook]] · Plan: [[00 Statistics Plan]]
