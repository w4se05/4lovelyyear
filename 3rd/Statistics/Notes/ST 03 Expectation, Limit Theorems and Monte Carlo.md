---
title: Expectation, Variance, Covariance, Inequalities, Convergence, LLN, CLT, Monte Carlo and Normal Theory
aliases:
  - ST 03
course: Statistics
code: ST 03
type: note
part: 1 (Probability), chapters 3–4
source: WS2627/Statistics/Lect/Statistics_Part_1_Nov_19_2026.pdf, chapters 3 (printed p. 28–31) and 4 (p. 32–40)
sheet: Ex04 (LLN, Chebyshev, CLT, convergence), Mock exam Question 1 (Titanic, Binomial, CLT)
status:
up: "[[00 Statistics Plan]]"
prev: "[[ST 02 Random Variables and Distributions]]"
next: "[[ST 04 Describing One Variable]]"
clueless: "[[ST 03 Expectation, Limit Theorems and Monte Carlo - Clueless]]"
cards:
  - "[[ST-P1 Probability]]"
tags:
  - st
  - note
---

# ST 03 — Expectation, Limit Theorems and Monte Carlo

> [!nav] ↑ [[00 Statistics Plan|Plan]] · ← [[ST 02 Random Variables and Distributions|ST 02]] · → [[ST 04 Describing One Variable|ST 04]] · 🐣 [[ST 03 Expectation, Limit Theorems and Monte Carlo - Clueless|Clueless version]] · 🃏 [[ST-P1 Probability|Cards ST-P1]]

> [!abstract] The big picture
> The **expectation** $E[X]$ is the long-run average of $X$; the **variance** measures how far $X$ typically is from it. Two limit theorems connect them to data and to simulation:
> - **Law of Large Numbers (LLN):** the sample mean $\bar X_n$ gets close to $\mu = E[X]$. This is **why simulation works**.
> - **Central Limit Theorem (CLT):** $\bar X_n$ is approximately **$N(\mu, \sigma^2/n)$**, and a sum $S_n$ approximately **$N(n\mu, n\sigma^2)$**, whatever the shape of $X$. This is **how big the error is**, and why the normal distribution is everywhere.
>
> The mock exam's Question 1 is exactly this chapter: model with a Binomial, compute exactly, approximate with the CLT, compare, then simulate.

> [!info] Exam focus
> - Linearity $E[aX + bY] = aE[X] + bE[Y]$ (always) vs. $\text{Var}(X + Y) = \text{Var}\,X + \text{Var}\,Y$ ==only if uncorrelated==.
> - CLT approximation of a ==sum== or a ==Binomial==: mean, sd, `pnorm`, the rule of thumb $np \geq 10$ and $n(1 - p) \geq 10$, continuity correction.
> - **Why exact $\neq$ CLT** (discrete vs. continuous, skewness, tails) in one or two sentences.
> - ==Monte Carlo==: estimate = `mean(...)`, standard error $\sqrt{\hat p(1 - \hat p)/N}$, 95 % interval $\hat p \pm 1.96\,\text{SE}$, how many $N$ are needed.
> - Chebyshev bound vs. the true probability (the bound is valid but conservative).

---

## 1. Expectation

> [!definition] Expectation
> - Discrete: **$E[X] = \sum x \cdot P(X = x)$**. Continuous: **$E[X] = \int x f(x)\,dx$**. It can be infinite or undefined (heavy tails, e.g. the St. Petersburg game, Ex. 3.1.3).
> - **Function of $X$** (no need for the distribution of $g(X)$): $E[g(X)] = \sum g(x)\,p(x)$ or $\int g(x) f(x)\,dx$.
> - **Indicator:** $E[\mathbb{1}_A] = P(A)$. Every probability is an expectation; this is what `mean(<logical>)` uses.
> - **Linearity (always, no independence needed):** $E[aX + bY + c] = aE[X] + bE[Y] + c$.
> - **Independence:** $X \perp Y \Rightarrow E[XY] = E[X]E[Y]$. **Monotonicity:** $X \leq Y \Rightarrow E[X] \leq E[Y]$.

^def-expectation

> [!example]- Exercises 3.1.8, 3.1.9, 3.2.3, 3.2.4
> - **3.1.8** $X \sim \text{Bernoulli}(p)$, $Y \sim \text{Bin}(n, q)$: $E[4X + 3Y] =$ **$4p + 3nq$**.
> - **3.1.9** two dice: $E[\text{sum}] = 3.5 + 3.5 =$ **7**; $E[\text{product}] = 3.5 \cdot 3.5 =$ **12.25** (independent dice).
> - **3.2.3** (i) $f = C$ on $[5, 9]$: $C = 1/4$, $E =$ **7**. (ii) $f = Cx$ on $[1, 6]$: $C \cdot 35/2 = 1 \Rightarrow C =$ **$2/35$**, $E = (2/35)(6^3 - 1)/3 =$ **4.095**. (iii) $f = Cx^4$ on $[-5, 2]$: $C(2^5 + 5^5)/5 = 1 \Rightarrow C =$ **$5/3157$**, $E = C(2^6 - 5^6)/6 =$ **−4.108**.
> - **3.2.4** $X \sim U[3, 7]$, $Y \sim \text{Exp}(9)$: $E[5X - 6Y] = 5 \cdot 5 - 6/9 =$ **24.33**.
> ```r
> f <- function(x) x; C <- 1 / integrate(f, 1, 6)$value          # numeric check of (ii)
> C * integrate(function(x) x^2, 1, 6)$value                      # 4.095
> ```

## 2. Variance, covariance, correlation

> [!definition] Variance and standard deviation
> **$\text{Var}(X) = E[(X - E X)^2] = E[X^2] - (E X)^2$**, $\text{Sd}(X) = \sqrt{\text{Var}(X)}$.
> **$\text{Var}(aX + b) = a^2\,\text{Var}(X)$**, $\text{Sd}(aX + b) = \lvert a \rvert\,\text{Sd}(X)$ (adding a constant changes nothing).

^def-variance-and-standard-deviation

> [!definition] Covariance and correlation
> **$\text{Cov}(X, Y) = E[(X - EX)(Y - EY)] = E[XY] - E[X]E[Y]$**, **$\text{Corr}(X, Y) = \dfrac{\text{Cov}(X, Y)}{\text{Sd}\,X \cdot \text{Sd}\,Y} \in [-1, 1]$**.
> - Cov is bilinear: $\text{Cov}(aX + bY, Z) = a\,\text{Cov}(X, Z) + b\,\text{Cov}(Y, Z)$; $\text{Cov}(X, X) = \text{Var}\,X$.
> - **$\text{Var}(X + Y) = \text{Var}\,X + \text{Var}\,Y + 2\,\text{Cov}(X, Y)$**; for independent (or uncorrelated) $X, Y$: $\text{Var}\,X + \text{Var}\,Y$.
> - $\text{Var}(X - Y) = \text{Var}\,X + \text{Var}\,Y - 2\,\text{Cov}(X, Y)$ (variances **add** even for a difference!).
> - Independent $\Rightarrow$ uncorrelated, **not** the other way round ($X \sim N(0,1)$, $Y = X^2$: $\text{Cov} = E[X^3] = 0$, but $Y$ is a function of $X$).
> - **Cauchy–Schwarz:** $\lvert \text{Cov}(X, Y) \rvert \leq \sqrt{\text{Var}\,X \cdot \text{Var}\,Y}$, hence $\lvert \text{Corr} \rvert \leq 1$.

^def-covariance-and-correlation

> [!example]- Exercises 3.3.3 – 3.3.5
> - **3.3.3** $U[L, R]$: $E[X^2] = (L^2 + LR + R^2)/3$, minus $((L + R)/2)^2$ = **$(R - L)^2/12$**.
> - **3.3.4** $\text{Bin}(n, p)$ as a sum of $n$ independent $\text{Bernoulli}(p)$: $\text{Var} = n \cdot p(1 - p)$ (no covariances because the trials are independent).
> - **3.3.5** $X$ = first die, $Y$ = sum: $E[X] = 3.5$, $E[Y] = 7$, $E[XY] = E[X^2] + E[X]E[X_2] = 91/6 + 12.25 =$ **27.42**, $\text{Cov} = 27.42 - 24.5 =$ **$2.917 = 35/12$** $= \text{Var}(X)$ ($\text{Cov}(X, X + X_2) = \text{Var}\,X + 0$).
> ```r
> g <- expand.grid(d1 = 1:6, d2 = 1:6); X <- g$d1; Y <- g$d1 + g$d2
> mean(X * Y) - mean(X) * mean(Y)     # 2.9167 (exact: all 36 outcomes equally likely)
> ```

## 3. Conditional expectation (advanced)

> [!definition] Conditional expectation and the tower rule
> - $E[X \mid Y = y] = \sum x\,P(X = x \mid Y = y)$ or $\int x\,f_{X \mid Y}(x \mid y)\,dx$. **$E[X \mid Y]$** is the random variable that equals $E[X \mid Y = y]$ when $Y = y$.
> - **Tower rule (total expectation): $E[E[X \mid Y]] = E[X]$.** Pull out what is known: $E[g(Y) X \mid Y] = g(Y)\,E[X \mid Y]$.
> - **Total variance:** $\text{Var}(X) = \text{Var}(E[X \mid Y]) + E[\text{Var}(X \mid Y)]$.

^def-conditional-expectation-and-the-tower-ru

> [!example]- Exercises 3.4.3 and 3.4.4
> - **3.4.3** $X$ = first die, $Z$ = sum: $E[Z \mid X = 1] = 1 + 3.5 =$ **4.5**, $E[Z \mid X = 6] =$ **9.5**, $E[X \mid Z \in \{2, 4, 6, 7, 11\}] =$ **$54/17 \approx 3.18$** (17 outcomes; sum of their first dice = 54).
> - **3.4.4** $f \propto x^2 y$ on $0 < x < y < 1$ (constant 15). Given $Y = y$, $f_{X \mid Y} \propto x^2$ on $(0, y)$, i.e. $3x^2/y^3$, so **$E[X \mid Y] = 3Y/4$**. $f_Y(y) = 5y^4 \Rightarrow E[Y] = 5/6 \Rightarrow E[E[X \mid Y]] = 3/4 \cdot 5/6 =$ **$5/8$**, which equals $E[X] = 15 \int x^3(1 - x^2)/2\,dx = 5/8$ ✓.

## 4. Inequalities

> [!definition] Markov, Chebyshev, Jensen
> - **Markov:** $X \geq 0$, $a > 0 \Rightarrow P(X \geq a) \leq E[X]/a$.
> - **Chebyshev:** $P(\lvert X - \mu \rvert \geq a) \leq \text{Var}(X)/a^2$. For $\bar X_n$: $P(\lvert \bar X_n - \mu \rvert \geq \varepsilon) \leq \sigma^2/(n\varepsilon^2)$.
> - **Jensen:** $f$ convex $\Rightarrow f(E[X]) \leq E[f(X)]$ (e.g. $(E X)^2 \leq E[X^2]$).
> These bounds are **always valid but usually far from the true value**. They need only a mean / variance, no distribution.

^def-markov-chebyshev-jensen

> [!example]- Exercises 3.5.6 – 3.5.8
> - **3.5.6** $X \sim \text{Exp}(\lambda)$: Markov $P(X \geq a) \leq 1/(\lambda a)$; exact $e^{-\lambda a}$. For $\lambda = 1$, $a = 3$: bound 0.333, exact **0.0498**.
> - **3.5.7** $Z \sim N(5, 9)$: Chebyshev $P(\lvert Z - 5 \rvert \geq 3) \leq 9/9 =$ **1** (useless). Exact: $2\Phi(-1) =$ **0.317**.
> - **3.5.8** $E[X^4] = E[(X^2)^2] \geq (E[X^2])^2$ by Jensen with $f(t) = t^2$; second way: $\text{Var}(X^2) \geq 0$.

---

## 5. Convergence and the laws of large numbers

> [!definition] Three kinds of convergence
> | Name | Notation | Meaning |
> |---|---|---|
> | almost surely | $X_n \xrightarrow{\text{a.s.}} Y$ | $P(\lim X_n = Y) = 1$: the path itself converges |
> | in probability | $X_n \xrightarrow{P} Y$ | for every $\varepsilon > 0$: $P(\lvert X_n - Y \rvert > \varepsilon) \to 0$ |
> | in distribution | $X_n \xrightarrow{D} Y$ | $F_{X_n}(x) \to F_Y(x)$ at every $x$ where $F_Y$ is continuous |
>
> **a.s. $\Rightarrow$ in probability $\Rightarrow$ in distribution.** The reverse implications fail in general.

^def-three-kinds-of-convergence

> [!definition] Laws of large numbers
> - **Weak LLN:** independent, common mean $\mu$, $\text{Var} \leq \sigma^2 \Rightarrow$ **$\bar X_n \xrightarrow{P} \mu$**. Proof: $E[\bar X_n] = \mu$, $\text{Var}(\bar X_n) = \sigma^2/n$, then Chebyshev: $P(\lvert \bar X_n - \mu \rvert > \varepsilon) \leq \sigma^2/(n\varepsilon^2) \to 0$.
> - **Strong LLN:** i.i.d. with $E\lvert X_1 \rvert < \infty \Rightarrow$ **$\bar X_n \xrightarrow{\text{a.s.}} \mu$**.
> - Meaning: the average of many independent repetitions settles at the expectation. A single running average need **not** approach monotonically.

^def-laws-of-large-numbers

> [!example]- Ex04 ex. 1 and bonus = Exercise 4.2.4 (Uniform[0,1]: $P(\lvert \bar X_n - 1/2 \rvert > 0.05)$) vs. Chebyshev
> Pen and paper: $E[\bar X_n] = 1/2$, $\text{Var}(\bar X_n) = (1/12)/n$; Chebyshev $\Rightarrow P(\lvert \bar X_n - 1/2 \rvert \geq 0.05) \leq \dfrac{1/12}{0.0025\,n} = 33.3/n \to 0$, so $\bar X_n \xrightarrow{P} 1/2$.
>
> | n | 10 | 50 | 100 | 500 | 1000 | 5000 |
> |---|---|---|---|---|---|---|
> | Chebyshev bound | 3.33 (useless) | 0.667 | 0.333 | 0.0667 | 0.0333 | 0.0067 |
> | true value (CLT approx.) | ≈ 0.58 | ≈ 0.22 | ≈ 0.083 | ≈ 0.0001 | ≈ 0 | ≈ 0 |
>
> The simulated probabilities (Ex04 code) are close to the CLT row. **Lesson:** Chebyshev is valid but very conservative.
> ```r
> N <- 20000; eps <- 0.05; nvec <- c(10, 50, 100, 500, 1000, 5000)
> emp <- sapply(nvec, function(n) mean(abs(rowMeans(matrix(runif(N * n), nrow = N)) - 0.5) > eps))
> data.frame(n = nvec, empirical = emp, chebyshev = (1/12) / (nvec * eps^2))
> ```
> `matrix(runif(N*n), nrow = N)`: each **row** is one sample of size $n$; `rowMeans` gives $N$ sample means.

> [!example]- Ex04 ex. 4.4.5 and the bonus (types of convergence)
> **$X_n \sim N(0, 1/n) \xrightarrow{D} 0$:** $P(\lvert X_n \rvert > \varepsilon) = 2\Phi(-\varepsilon\sqrt{n}) \to 0$, so $X_n \xrightarrow{P} 0$, hence also in distribution. The cdfs converge to the step at 0 at every $x \neq 0$ ($x = 0$ is a jump of the limit, so it is excluded; there $F_n(0) = 1/2$ for all $n$). Histograms get narrower around 0.
> **Bonus: $X_n$ independent, $P(X_n = 1) = 1/n$, else 0.** $P(\lvert X_n \rvert > \varepsilon) = 1/n \to 0 \Rightarrow$ **$X_n \xrightarrow{P} 0$**. But $\sum 1/n = \infty$ and the $X_n$ are independent, so (Borel–Cantelli) $X_n = 1$ happens **infinitely often** with probability 1 $\Rightarrow$ **not** a.s. In the simulation every path keeps showing 1s at large indices, although each single $P(X_n = 1)$ is tiny.

---

## 6. The Central Limit Theorem

> [!definition] CLT (Theorem 4.4.3)
> $X_1, \dots, X_n$ i.i.d. with mean $\mu$ and variance $0 < \sigma^2 < \infty$. Then **$Z_n = \sqrt{n}\,(\bar X_n - \mu)/\sigma \xrightarrow{D} N(0, 1)$**. For large $n$:
> - **$\bar X_n \approx N(\mu, \sigma^2/n)$**, **$S_n = \sum X_i \approx N(n\mu, n\sigma^2)$**;
> - **$\sigma/\sqrt{n}$ is the standard error** of $\bar X_n$; with unknown $\sigma$ use $S_n/\sqrt{n}$;
> - $\bar X_n \pm 3\sigma/\sqrt{n}$ is a ≈ 99.74 % interval, $\bar X_n \pm 1.96\sigma/\sqrt{n}$ a ≈ 95 % interval.
> **Binomial as a sum:** $X \sim \text{Bin}(n, p)$ is a sum of $n$ $\text{Bernoulli}(p)$ $\Rightarrow$ **$X \approx N(np, np(1 - p))$**. Rule of thumb: **$np \geq 10$ and $n(1 - p) \geq 10$**. Continuity correction: $P(X \geq k) \approx P(N \geq k - 0.5)$.

^def-clt-theorem-4-4-3

> [!example]- Ex04 = Exercise 4.4.4: $P(\sum_{i=1}^{1600} Y_i \leq 540)$, $Y_i \sim \text{Exp}(3)$
> $E[Y_i] = 1/3$, $\text{Var}(Y_i) = 1/9 \Rightarrow E[S] = 1600/3 =$ **533.33**, $\text{Sd}(S) = \sqrt{1600/9} =$ **13.33**.
> $P(S \leq 540) \approx \Phi\big((540 - 533.33)/13.33\big) = \Phi(0.5) =$ **0.6915**.
> Exact check: a sum of 1600 $\text{Exp}(3)$ is **$\text{Gamma}(1600, 3)$**: `pgamma(540, shape = 1600, rate = 3)` = **0.6937**. Very close: $n$ is large.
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
> Each adult male either survived or not, a single yes/no outcome, so his survival is a **$\text{Bernoulli}(p)$** variable with $p$ = probability of survival.
> **(b) Exact.** Sampling **with replacement** makes the 200 draws independent with the same $p$, so **$X \sim \text{Binomial}(n = 200,\ p = \hat p = 0.2028)$**.
> ```r
> n <- 200
> 1 - pbinom(49, n, p_hat)                # P(X >= 50) = 0.0604
> ```
> **(c) CLT.** $E[X] = np =$ **40.55**, $\text{Var}(X) = np(1 - p) =$ **32.33** (sd 5.686).
> ```r
> mu <- n * p_hat; s <- sqrt(n * p_hat * (1 - p_hat))
> 1 - pnorm(50, mu, s)                    # 0.0483
> 1 - pnorm(49.5, mu, s)                  # with continuity correction: 0.0578
> ```
> **(d) Comparison.** Exact **0.0604** > CLT **0.0483**. Reasons: the Binomial is **discrete** and $P(X \geq 50)$ includes the whole mass at 50 (the normal integral from 50 misses half of that bar, hence the continuity correction); for $p \approx 0.2$ the Binomial is **right-skewed**, while the normal is symmetric, so it **underestimates the upper tail**. Rule of thumb: $np = 40.6 \geq 10$, $n(1 - p) = 159.4 \geq 10 \Rightarrow$ the approximation is acceptable for the centre, but tail probabilities are its weak point (relative error about 20 % here).
> **(e) Simulation (bonus).**
> ```r
> set.seed(123); B <- 200000
> X  <- rbinom(B, n, p_hat)
> mc <- mean(X >= 60); se <- sqrt(mc * (1 - mc) / B)
> c(mc = mc, se = se, exact = 1 - pbinom(59, n, p_hat), clt = 1 - pnorm(60, mu, s), clt_cc = 1 - pnorm(59.5, mu, s))
> ```
> Exact $P(X \geq 60)$ = **0.000713**; CLT **0.000313** (with correction 0.000430). The MC estimate is ≈ 0.0007 ± 0.00006: it agrees with the **exact** value, and the CLT is off by a factor of about 2 this far in the tail. Expected number of hits in 200 000 runs is only ≈ 143, so the simulation itself is fairly noisy here.

---

## 7. Monte Carlo approximations

> [!definition] Monte Carlo = estimate an expectation by an average of simulations
> - **Integral:** $\int_a^b g(x)\,dx = (b - a)\,E[g(U)] \approx (b - a) \cdot \text{mean}(g(U))$, $U \sim \text{Uniform}[a, b]$.
> - **Importance sampling:** $\int g(x)\,dx = E[g(X)/f(X)]$ for $X$ with density $f > 0$ where $g \neq 0$.
> - **Probability:** $P(A) = E[\mathbb{1}_A]$. With $N$ **independent repetitions of the whole experiment**: $\hat p_N = \frac{1}{N} \sum Y_i$, $\text{Var}(\hat p_N) = p(1 - p)/N$.
> - **LLN** $\Rightarrow \hat p_N \to p$ (consistency). **CLT** $\Rightarrow \text{SE} = \sqrt{\hat p(1 - \hat p)/N}$, approximate **95 % CI: $\hat p \pm 1.96 \cdot \text{SE}$** (general: $\hat\mu \pm 1.96\,s_N/\sqrt{N}$).
> - The error shrinks like **$1/\sqrt{N}$**: halving the SE needs **4 times** as many simulations.
> - Keep **n** (observations per experiment) and **N** (number of repetitions) apart. A larger N describes the law of the statistic better; it does not change that law or fix a wrong model.

^def-monte-carlo-estimate-an-expectation-by-a

> [!definition] How many simulations? ($\varepsilon$ = desired accuracy)
> | Requirement | Formula | $\varepsilon = 0.03$, 95 % |
> |---|---|---|
> | **Chebyshev** guarantee $P(\lvert \hat p - p \rvert \geq \varepsilon) \leq \alpha$ | $N \geq 1/(4\alpha\varepsilon^2)$ | **$N \geq 5556$** |
> | **CLT** 95 % half-width $\leq \varepsilon$ | $N \gtrsim 1.96^2/(4\varepsilon^2)$ (uses $p(1 - p) \leq 1/4$) | **$N \gtrsim 1068$** |
> | **Relative** half-width $r \cdot p$ for a rare $p$ | $N \gtrsim 1.96^2(1 - p)/(r^2 p)$ | $p = 10^{-4}$, $r = 0.2$: **$N \approx 960\,304$** |
>
> Chebyshev is a rigorous finite-N bound; the CLT is an asymptotic planning rule. Different requirements, different answers.

^def-how-many-simulations-varepsilon-desired

> [!example]- Worked example from the notes: hash collisions = birthday problem (Exercises 4.5.4, 4.5.5)
> 23 keys into 365 buckets: $p = 1 - \prod_{k=0}^{22}(1 - k/365) =$ **0.507297**. One table = one Bernoulli trial $Y = \mathbb{1}\{\text{collision}\}$. $N$ tables are i.i.d. $\Rightarrow$ strong LLN applies to their mean. For $N = 5000$: $\text{SE} = \sqrt{p(1 - p)/5000} =$ **0.00707**, 95 % half-width **0.0139**.
> ```r
> set.seed(42); n <- 23; m <- 365; N <- 5000
> p_exact <- 1 - prod(1 - (0:(n - 1)) / m)
> Y <- replicate(N, anyDuplicated(sample.int(m, n, replace = TRUE)) > 0)
> p_hat <- mean(Y); se <- sd(Y) / sqrt(N)
> c(exact = p_exact, estimate = p_hat, lower = p_hat - 1.96 * se, upper = p_hat + 1.96 * se)
> plot(cumsum(Y) / seq_len(N), type = "l", log = "x", ylab = "running estimate"); abline(h = p_exact, lty = 2)
> ```

> [!example]- Exercises 4.5.1 – 4.5.3, 4.5.6, 4.5.7
> - **4.5.1** $\int_0^1 \cos(x^2) \sin(x^4)\,dx = E[g(U)]$: `u <- runif(1e6); g <- cos(u^2) * sin(u^4); c(mean(g), sd(g) / sqrt(1e6))` ≈ **0.1396** (exact numeric value 0.139567).
> - **4.5.2** $\int_0^\infty e^{-5x}(1 + 4x^2)\,dx$ with $X \sim \text{Exp}(5)$ ($f = 5e^{-5x}$): integrand / $f = (1 + 4x^2)/5 \Rightarrow$ `x <- rexp(1e6, 5); mean((1 + 4 * x^2) / 5)` ≈ **0.264** (exact $1/5 + 8/125 = 0.264$).
> - **4.5.3** 238 hits in 10 000 runs: $\hat p =$ **0.0238**, $\text{SE} = \sqrt{0.0238 \cdot 0.9762/10\,000} = 0.00152$, 95 % CI **[0.0208, 0.0268]**. Assumptions: independent, identical repetitions; $N$ large enough for the CLT.
> - **4.5.6** empty buckets $X = \sum I_j$: $q = (1 - 1/m)^n$, $E[X] = mq$, $r = (1 - 2/m)^n$, $\text{Var}(X) = mq(1 - q) + m(m - 1)(r - q^2)$ (the $I_j$ are **dependent**, so covariances count). $n = m = 500$: **$E = 183.756$, $\text{Var} = 48.624$**. Independent tables are still i.i.d., so the CLT applies to their average.
> - **4.5.7** $p = 10^{-4}$, $N = 10\,000$: $P(\hat p = 0) = (1 - 10^{-4})^{10\,000} \approx$ **0.368**: a zero estimate is likely although $p > 0$, and its plug-in interval has width 0. Plan with the relative rule: $N \approx 960\,304$.

> [!tip] Checklist for a convincing simulation (notes §4.5)
> 1. `set.seed()`; 2. plot the running estimate (log x-axis), do not expect monotone convergence; 3. report the **SE and a CI** with the assumptions; 4. compare with the exact value when it exists; 5. choose N from the precision you need, not "as large as possible".

---

## 8. Normal distribution theory (basis for Part 3)

> [!definition] Sums of normals, $\chi^2$, $t$, $F$
> - Independent $X_i \sim N(\mu_i, \sigma_i^2) \Rightarrow$ **$\sum a_i X_i + b \sim N(\sum a_i\mu_i + b, \sum a_i^2\sigma_i^2)$**. For jointly normal $U, V$: $\text{Cov} = 0 \Leftrightarrow$ independent.
> - **$\chi^2_n$** $= Z_1^2 + \dots + Z_n^2$ ($Z_i$ i.i.d. $N(0,1)$): $E = n$, $= \text{Gamma}(n/2, 1/2)$.
> - Normal sample: **$\bar X \sim N(\mu, \sigma^2/n)$**, **$(n - 1)S^2/\sigma^2 \sim \chi^2_{n-1}$**, $\bar X$ and $S^2$ independent, $E[S^2] = \sigma^2$.
> - **$t_\nu$** $= Z / \sqrt{V/\nu}$ with $V \sim \chi^2_\nu$ independent of $Z$; $t_\nu \to N(0, 1)$ as $\nu \to \infty$.
> - **$F_{m,n}$** $= (U/m)/(V/n)$ for independent $\chi^2_m$, $\chi^2_n$. $1/F \sim F_{n,m}$; $T^2 \sim F_{1,\nu}$ if $T \sim t_\nu$.
> R: `pchisq`, `qt`, `pf` etc. with `df =` parameters.

^def-sums-of-normals-chi-2-t-f

> [!example]- Exercises 4.6.7 and 4.6.8
> - **4.6.7** $X \sim N(3, 5)$, $Y \sim N(7, 2)$ independent: $4X - Y + 3 \sim N(12 - 7 + 3,\ 16 \cdot 5 + 2) =$ **$N(8, 82)$**; $\text{Cov}(X, 4X - Y + 3) = 4\,\text{Var}\,X =$ **20**.
> - **4.6.8** $\left(\sum_{1}^{30} X_i^2\right) / \left(\sum_{31}^{100} X_i^2\right)$ is a ratio of independent $\chi^2_{30}$ and $\chi^2_{70}$. Scaled: **$\left(\sum_1^{30}/30\right) / \left(\sum_{31}^{100}/70\right) \sim F_{30,70}$**, i.e. the ratio itself is $(30/70) \cdot F_{30,70}$.

---

## ✍️ Practice (answers hidden)

> [!question]- 1. $X$ and $Y$ have Var 4 and 9 and Corr 0.5. $\text{Var}(X + Y)$? $\text{Var}(2X - Y)$?
> $\text{Cov} = 0.5 \cdot 2 \cdot 3 = 3$. $\text{Var}(X + Y) = 4 + 9 + 6 =$ **19**. $\text{Var}(2X - Y) = 4 \cdot 4 + 9 - 2 \cdot 2 \cdot 3 =$ **13**.

> [!question]- 2. Give a pair $X, Y$ with $\text{Cov}(X, Y) = 0$ that are not independent.
> $X \sim N(0, 1)$ (or uniform on $\{-1, 0, 1\}$), $Y = X^2$. $\text{Cov} = E[X^3] - E[X]E[X^2] = 0$, but $Y$ is determined by $X$.

> [!question]- 3. 100 i.i.d. Exp(1) waiting times. Approximate P(total > 110). Exact value in R?
> $S \approx N(100, 100)$, sd 10: $P(S > 110) \approx 1 - \Phi(1) =$ **0.1587**. Exact: `1 - pgamma(110, shape = 100, rate = 1)` = **0.1583**.

> [!question]- 4. A fair coin is tossed 400 times. Approximate $P(\text{at least 220 heads})$, with and without continuity correction. Exact?
> $\mu = 200$, $\text{sd} = 10$. Without: $1 - \Phi(2) =$ **0.0228**; with: $1 - \Phi(1.95) =$ **0.0256**; exact `1 - pbinom(219, 400, 0.5)` = **0.0255**. The correction is much better.

> [!question]- 5. Your simulation gives $\hat p = 0.31$ from $N = 2000$ runs. 95 % CI? How many runs for a half-width of 0.005?
> $\text{SE} = \sqrt{0.31 \cdot 0.69/2000} = 0.01034$, CI **[0.290, 0.330]**. $N \approx 1.96^2 \cdot 0.31 \cdot 0.69 / 0.005^2 \approx$ **32 870**.

> [!question]- 6. Why may the Chebyshev bound be bigger than 1, and is it then wrong?
> It is not wrong, just useless: a probability is always $\leq 1$, so a bound $\geq 1$ says nothing. It happens when $\varepsilon$ is small compared to $\sigma/\sqrt{n}$.

> [!question]- 7. State LLN and CLT in one sentence each, and say which one tells you the error size.
> LLN: the sample mean converges to the expectation. CLT: the sample mean is approximately normal around $\mu$ with sd $\sigma/\sqrt{n}$, which gives the **error size** (standard error).

> [!question]- 8. Which convergence is implied by which? Give an example of convergence in probability without a.s. convergence.
> a.s. $\Rightarrow$ P $\Rightarrow$ D. Example: independent $X_n \sim \text{Bernoulli}(1/n)$.

> [!question]- 9. In the mock question, why must the 200 passengers be drawn with replacement for the Binomial to be exact?
> With replacement the draws are independent with constant p. Without replacement they would be dependent and X would be **hypergeometric** (`phyper`). Since 200 ≪ 1667, the two are close anyway.

> [!question]- 10. Estimate $E[\max(U_1, U_2, U_3)]$ for i.i.d. Uniform[0, 1] by simulation and give the exact value.
> `mean(apply(matrix(runif(3e5), ncol = 3), 1, max))` ≈ 0.75. Exact: the max has cdf $x^3$, density $3x^2$, mean $\int 3x^3\,dx =$ **$3/4$**.

## ✅ Can I…?
- [ ] compute E, Var, Cov, Corr from a pmf, a density or a joint table, and use linearity
- [ ] use $\text{Var}(aX + b)$ and $\text{Var}(X \pm Y)$ with the covariance term
- [ ] apply Markov / Chebyshev and compare with the exact probability
- [ ] state the three kinds of convergence and how they relate
- [ ] state LLN and CLT and use the CLT for sums, means and Binomials (with continuity correction)
- [ ] solve the mock Question 1 in R in under 30 minutes, with interpretation sentences
- [ ] write a Monte Carlo estimate with SE and 95 % CI, and choose N
- [ ] explain why a zero estimate for a rare event is misleading
- [ ] name the $\chi^2$, $t$ and $F$ distributions and how they arise from normals

## 🔗 Sources
Lecture notes Part 1, chapter 3 (§3.1–3.5) and chapter 4 (§4.1–4.6) · Exercise sheet Ex04 · [Question1_Exam_Binomial_CLT_Titanic.Rmd](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Statistics/Ex/MockExam/Question1_Exam_Binomial_CLT_Titanic.Rmd) · Previous: [[ST 02 Random Variables and Distributions]] · Next: [[ST 04 Describing One Variable]] · R help: [[ST R Cookbook]] · Plan: [[00 Statistics Plan]]
