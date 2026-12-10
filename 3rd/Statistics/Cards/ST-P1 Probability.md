---
title: Probability (flashcards)
aliases:
  - ST-P1 cards
course: Statistics
type: cards
source: "[[ST 01 Probability Models, Counting and Bayes]] · [[ST 02 Random Variables and Distributions]] · [[ST 03 Expectation, Limit Theorems and Monte Carlo]]"
up: "[[00 Statistics Plan]]"
tags:
  - st
  - cards
---

#flashcards/stats/p1-probability

# ST-P1 Probability — Cards (Lecture Notes Part I)

> [!info] How to use
> In the exam you have the lecture notes on the PC, so these cards train what the notes can't give you under time pressure: recognizing the right model, R syntax, and interpretation. Fill the ✍️ answers in R/on paper first. Notes: [[ST 01 Probability Models, Counting and Bayes]] · [[ST 02 Random Variables and Distributions]] · [[ST 03 Expectation, Limit Theorems and Monte Carlo]]. Plan: [[00 Statistics Plan]]

## Probability models

Three parts of a probability model?::Sample space $\Omega$, a $\sigma$-algebra $\mathcal{F}$ of events, a probability measure $P$ on $\mathcal{F}$.

Inclusion–exclusion for two events?::$P(A \cup B) = P(A) + P(B) - P(A \cap B)$.

Complement and monotonicity?::$P(A^c) = 1 - P(A)$; if $B \subseteq A$ then $P(B) \leq P(A)$ and $P(A \cap B^c) = P(A) - P(B)$.

Uniform probability on a finite sample space?::$P(A) = \lvert A \rvert / \lvert \Omega \rvert$ (count favorable outcomes / all outcomes).

Conditional probability?::$P(A \mid B) = P(A \cap B) / P(B)$, for $P(B) > 0$.

Law of total probability?::$P(A) = \sum P(A \mid B_i) \cdot P(B_i)$ for a partition $B_1, B_2, \dots$ of $\Omega$.

Bayes' theorem?::$P(B_j \mid A) = \dfrac{P(A \mid B_j) \cdot P(B_j)}{\sum P(A \mid B_i) \cdot P(B_i)}$.

Independence of $A$ and $B$?::$P(A \cap B) = P(A) \cdot P(B)$ (equivalently $P(A \mid B) = P(A)$).

## Random variables and distributions

What is a random variable?::A function $X: \Omega \to \mathbb{R}$.
<!--SR:!2026-11-29,3,250-->

pmf vs. density vs. cdf?::pmf: $p(x) = P(X = x)$ (discrete). Density $f$: $P(a < X \leq b) = \int_a^b f$ (absolutely continuous). cdf: $F(x) = P(X \leq x)$ (always).

Properties of every cdf?::$0 \leq F \leq 1$, nondecreasing, $F \to 0$ for $x \to -\infty$, $F \to 1$ for $x \to \infty$, right-continuous.

$\text{Binomial}(n, p)$: model, mean, variance?::Number of successes in $n$ independent $\text{Bernoulli}(p)$ trials. $E = np$, $\text{Var} = np(1 - p)$.

$\text{Geometric}(\theta)$ as in the notes (and in R)?::Number of failures before the first success: $P(X = k) = \theta(1 - \theta)^k$, $k = 0, 1, \dots$ ; mean $(1 - \theta)/\theta$.

$\text{Poisson}(\lambda)$: use, mean, variance?::Count of rare events in a fixed interval; $E = \text{Var} = \lambda$.

$\text{Exponential}(\lambda)$: density, mean, variance, special property?::$f(x) = \lambda e^{-\lambda x}$ for $x \geq 0$; $E = 1/\lambda$; $\text{Var} = 1/\lambda^2$; memoryless.

Normal: standardization?::$Z = (X - \mu)/\sigma \sim N(0, 1)$.

Marginal from a joint density?::$f_X(x) = \int f_{X,Y}(x, y)\,dy$ (sum over $y$ in the discrete case).

## Expectation and dependence

Linearity of expectation?::$E[aX + bY] = a \cdot E[X] + b \cdot E[Y]$ — always, independence not needed.
<!--SR:!2026-11-29,3,250-->

Variance: shortcut and effect of $aX + b$?::$\text{Var}(X) = E[X^2] - (E[X])^2$; $\text{Var}(aX + b) = a^2 \cdot \text{Var}(X)$; $\text{Sd}(aX + b) = \lvert a \rvert \cdot \text{Sd}(X)$.

$\text{Var}(X + Y)$?::$\text{Var}(X) + \text{Var}(Y) + 2 \cdot \text{Cov}(X, Y)$; if $X, Y$ are independent: $\text{Var}(X) + \text{Var}(Y)$.

Covariance and correlation?::$\text{Cov}(X, Y) = E[XY] - E[X]E[Y]$; $\text{Corr} = \text{Cov} / (\text{Sd}(X) \cdot \text{Sd}(Y))$, between $-1$ and 1.

Independent $\Rightarrow$ uncorrelated? And the converse?::Independent $\Rightarrow \text{Cov} = 0$. But $\text{Cov} = 0$ does not imply independence.

Markov and Chebyshev inequalities?::Markov: $P(X \geq a) \leq E[X]/a$ for $X \geq 0$. Chebyshev: $P(\lvert X - \mu \rvert \geq a) \leq \text{Var}(X)/a^2$.

## Limits and simulation

Weak law of large numbers?::The sample mean converges in probability to $\mu$ as $n \to \infty$.

Central Limit Theorem?::For i.i.d. $X_i$ with mean $\mu$ and variance $\sigma^2$: $\dfrac{\bar X_n - \mu}{\sigma/\sqrt{n}} \to N(0, 1)$ in distribution; a sum of $n$ is approximately $N(n\mu, n\sigma^2)$.

Rule of thumb for the normal approximation of $\text{Binomial}(n, p)$?::$np \geq 10$ and $n(1 - p) \geq 10$.

Order of the convergence types?::Almost sure $\Rightarrow$ in probability $\Rightarrow$ in distribution (the converses are false in general).
<!--SR:!2026-11-27,0,210-->

Inversion method?::If $U \sim \text{Uniform}[0, 1]$ then $F^{-1}(U)$ has cdf $F$. $\text{Exponential}(\lambda)$: $-\ln(1 - U)/\lambda$.

Monte Carlo estimate of a probability?::Simulate many independent repetitions and use the fraction of runs in which the event happened.

$\chi^2$ and $t$ distribution from normals?::$\chi^2(n)$ = sum of $n$ squared i.i.d. $N(0,1)$. $t(\nu) = Z / \sqrt{V/\nu}$ with $Z \sim N(0,1)$, $V \sim \chi^2(\nu)$ independent.

## R reflexes

R: the four functions for a distribution (Binomial example)?::`dbinom(k, n, p)` $= P(X = k)$; `pbinom(k, n, p)` $= P(X \leq k)$; `qbinom(q, n, p)` = quantile; `rbinom(m, n, p)` = $m$ random values.

R: $P(X \geq 50)$ for $X \sim \text{Binomial}(200, p)$?::1 - pbinom(49, 200, p)  — or pbinom(49, 200, p, lower.tail = FALSE). Off-by-one: $\geq 50$ means $1 - P(X \leq 49)$.

R: $P(X > 2)$ for $X \sim N(\text{mean } 1, \text{variance } 9)$?::1 - pnorm(2, mean = 1, sd = 3) — R wants the standard deviation, not the variance.
<!--SR:!2026-11-29,3,250-->

R: random values from an exponential distribution with mean 4?::rexp(n, rate = 1/4) — R uses the rate $\lambda = 1/\text{mean}$.
<!--SR:!2026-11-29,3,250-->

R: Monte Carlo estimate of $P(\text{sum of two dice} = 7)$?::mean(replicate(1e5, sum(sample(1:6, 2, replace = TRUE))) == 7)

R: make a simulation reproducible?::set.seed(123) before simulating.

## Understanding — write your own answers ✍️

✍️ Test: prevalence 1 %, sensitivity 99 %, false-positive rate 5 %. $P(\text{sick} \mid \text{positive})$? Solve with Bayes, then check by simulation in R, and interpret.
?
✍️ your answer — then check [[ST 01 Probability Models, Counting and Bayes#3. Conditional probability, total probability and Bayes|ST 01 §3]] (medical test)

✍️ Mock exam Q1: $P(X \geq 50)$ exactly, via CLT, and by simulation. Why do the three numbers differ?
?
✍️ your answer — then check [[ST 03 Expectation, Limit Theorems and Monte Carlo#6. The Central Limit Theorem|ST 03 §6]] (mock Q1) and the mock exam Rmd

✍️ Poisson vs. Binomial vs. Geometric vs. Exponential: when do you use which? One CS example each.
?
✍️ your answer — then check [[ST 02 Random Variables and Distributions#3.1 Which distribution when?|ST 02 §3.1]] (which distribution when)

✍️ Explain the CLT in 3 sentences to a friend, and why it matters for statistics.
?
✍️ your answer — then check Lecture Notes Part I, section 4.4

✍️ Write the 5-line Monte Carlo recipe in R for any probability (as in the R cookbook, §3).
?
✍️ your answer — then check [[ST R Cookbook#3. Simulation patterns|ST R Cookbook §3]] and [[ST 01 Probability Models, Counting and Bayes#5. Probabilities by simulation the recipe|ST 01 §5]]
