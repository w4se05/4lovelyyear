---
title: Timed exam-style tasks in R (Parts 1 and 2) with checked answers
course: Statistics
type: practice
up: "[[00 Statistics Plan]]"
tags:
  - st
  - practice
  - exam
---

# ST Timed Tasks

> [!info] How to use this
> - These tasks copy the **mock exam style**: a built-in dataset, a model, exact computation, approximation, simulation, and **sentences**. Do them in a copy of [[ST Exam Template.Rmd]] (the .Rmd), with a timer, using only the lecture notes, "Intro to R" and your cheat sheet.
> - Answers are hidden. Every number below was **checked independently** (exact formulas, or the same datasets loaded outside R). Simulation results will differ slightly with your seed.
> - Score yourself: code runs (1), number right (1), sentence right (1). Write every mistake into the [[Error Log]].
> - **Suggested sets:** Set A = T1 + T7 + T9 (45 min). Set B = T2 + T3 + T5 + T8 (45 min). Set C = T4 + T6 + T10 + T11 (45 min).

---

## Part 1: Probability

> [!question]- T1 (15 min). Mock-style: adult **female** Titanic passengers
> (a) Compute $N$, $S$ and $\hat p$ for adult women. (b) $n = 100$ drawn with replacement, $X$ = # survivors: distribution and exact $P(X \geq 80)$. (c) Mean, variance and the CLT approximation of $P(X \geq 80)$, with and without continuity correction. (d) Compare, check $np \geq 10$ and $n(1 - p) \geq 10$, and comment.
> **Answer.**
> ```r
> tab <- Titanic[, "Female", "Adult", ]; N <- sum(tab); S <- sum(tab[, "Yes"]); p <- S / N
> c(N = N, S = S, p = p)                                   # 425, 316, 0.7435
> n <- 100; 1 - pbinom(79, n, p)                           # exact 0.1175
> mu <- n * p; s <- sqrt(n * p * (1 - p)); c(mu, s^2)      # 74.35, 19.07 (sd 4.367)
> 1 - pnorm(80, mu, s); 1 - pnorm(79.5, mu, s)             # 0.0980, 0.1193
> ```
> $X \sim \text{Bin}(100, 0.7435)$. Exact 0.1175 vs. CLT 0.0980 (too small) vs. corrected 0.1193 (close). $np = 74.4 \geq 10$ and $n(1 - p) = 25.6 \geq 10$, so the normal approximation is acceptable; the continuity correction fixes most of the gap caused by approximating a discrete variable by a continuous one.

> [!question]- T2 (8 min). Poisson and exponential
> Emails arrive at 5 per hour (Poisson process). (a) $P(\text{at least 8 emails in an hour})$? (b) $P(\text{waiting more than 20 minutes for the next email})$? (c) Why are (b) and "no email in 20 minutes" the same number?
> **Answer.** (a) `1 - ppois(7, 5)` = **0.1334**. (b) The waiting time is $\text{Exp}(5 \text{ per hour})$, 20 min = $1/3$ h: `pexp(1/3, 5, lower.tail = FALSE)` = $e^{-5/3}$ = **0.1889**. (c) "Wait > 20 min" $\Leftrightarrow$ "0 events in 20 min", and the count in 20 min is $\text{Poisson}(5/3)$: `dpois(0, 5/3)` = 0.1889.

> [!question]- T3 (8 min). Bayes with a simulation check
> 40 % of e-mails are spam. The word "free" appears in 30 % of spam and in 2 % of non-spam e-mails. An e-mail contains "free": $P(\text{spam})$? Check with a simulation of $10^6$ e-mails and give a one-sentence interpretation.
> **Answer.** $P(\text{free}) = 0.4 \cdot 0.3 + 0.6 \cdot 0.02 = 0.132$; $P(\text{spam} \mid \text{free}) = 0.12/0.132 =$ **0.909**.
> ```r
> N <- 1e6; spam <- runif(N) < 0.4; free <- ifelse(spam, runif(N) < 0.3, runif(N) < 0.02)
> mean(spam[free])                    # ≈ 0.909
> ```
> About 91 % of e-mails containing "free" are spam: the word is 15 times more common in spam, which outweighs the lower base rate.

> [!question]- T4 (8 min). Simulation with a confidence interval
> Estimate $P(\text{sum of three dice} \geq 15)$ from $10^5$ simulations, with SE and 95 % CI, and compare with the exact value.
> **Answer.** Exact $20/216 =$ **0.0926**. `s <- rowSums(matrix(sample(1:6, 3e5, TRUE), ncol = 3)); p <- mean(s >= 15); se <- sqrt(p*(1-p)/1e5); p + c(-1, 1) * 1.96 * se`. SE ≈ **0.0009**, so the CI has half-width ≈ 0.0018 and should contain 0.0926 (in about 95 % of runs).

> [!question]- T5 (8 min). CLT for a mean
> $X_1, \dots, X_{50}$ i.i.d. $\text{Uniform}[0, 10]$. Approximate $P(\bar X > 5.5)$ and check by simulation.
> **Answer.** $E = 5$, $\text{Var}(X_i) = 100/12$, $\text{sd}(\bar X) = \sqrt{100/12/50} =$ **0.408**. $P \approx$ `1 - pnorm(5.5, 5, sqrt(100/12/50))` = **0.110**. `mean(replicate(1e5, mean(runif(50, 0, 10))) > 5.5)` ≈ 0.11.

> [!question]- T6 (6 min). Monte Carlo integral
> Approximate $I = \int_0^1 e^{-x^2}\,dx$ with $10^6$ uniforms, give the SE, and compare with `integrate`.
> **Answer.** `u <- runif(1e6); g <- exp(-u^2); c(mean(g), sd(g)/sqrt(1e6))` ≈ **0.7468**, SE ≈ 0.0002. `integrate(function(x) exp(-x^2), 0, 1)` = 0.746824.

---

## Part 2: Descriptive statistics

> [!question]- T7 (15 min). mtcars: fuel economy by transmission
> (a) Six-number summary, IQR and sd of `mpg`. (b) Boxplots of mpg by transmission (`am`: 0 = automatic, 1 = manual) with proper labels. (c) Compare the groups in two sentences. (d) Are there outliers?
> **Answer.** (a) min 10.4, $Q_1$ 15.43, median 19.2, mean 20.09, $Q_3$ 22.8, max 33.9; IQR **7.375**; sd **6.03**.
> (b) `ggplot(mtcars, aes(factor(am, labels = c("automatic", "manual")), mpg)) + geom_boxplot() + labs(title = "Fuel economy by transmission", x = "Transmission", y = "Miles per gallon")`.
> (c) Manual cars ($n = 13$) have a clearly higher median (**22.8** vs. **17.3** mpg) and a much larger spread (IQR **9.4** vs. 4.25) than automatics ($n = 19$). Means: 24.39 vs. 17.15.
> (d) Within the groups none. Over all cars: the upper fence is $22.8 + 1.5 \cdot 7.375 = 33.86$, so **33.9** (Toyota Corolla) is flagged by `quantile`-based rules and by ggplot; base R's `boxplot()` uses Tukey's hinges (15.35, 22.8, fence 33.975) and does **not** flag it. Borderline cases depend on the quartile definition; say which you used.

> [!question]- T8 (10 min). faithful: shape matters
> (a) Histogram of `eruptions` with binwidth 0.2 and 1; describe. (b) $F_n(3)$ and the quartiles. (c) Is the mean a good "typical" value?
> **Answer.** (a) With 0.2 the distribution is clearly **bimodal** (peaks near 2 and 4.5 min); with 1 the dip almost disappears. (b) `ecdf(faithful$eruptions)(3)` = **0.357**; quartiles **2.163, 4.000, 4.454**. (c) No: the mean 3.49 min lies in the gap between the two groups where few eruptions are. Describe the two groups (short ≈ 2 min, long ≈ 4.5 min) separately.

> [!question]- T9 (12 min). Titanic: children vs. adults
> (a) Age × Survived table and survival rates. (b) Expected counts and $\chi^2$. (c) RR and OR of survival for children vs. adults, with interpretation.
> **Answer.**
> ```r
> ta <- margin.table(Titanic, c(3, 4)); ta; prop.table(ta, 1)
> chisq.test(ta)$expected; chisq.test(ta, correct = FALSE)$statistic
> ```
> Child: 57 yes / 52 no (**52.3 %** survived); adult: 654 / 1438 (**31.3 %**). Expected (Yes, No): child 35.2 / 73.8, adult 675.8 / 1416.2. $\chi^2 =$ **20.96** (R's default with Yates: 20.00).
> $\text{RR} = 0.523/0.313 =$ **1.67**; $\text{OR} = (57 \cdot 1438)/(52 \cdot 654) =$ **2.41** (`fisher.test` 2.409). Children were 1.7 times as likely to survive as adults; their odds of survival were about 2.4 times as high. ⚠️ R's table has columns No, Yes and rows Child, Adult: with that orientation the cross-product is the odds ratio of **dying**, $1/2.41 = 0.415$. Always state the orientation.

> [!question]- T10 (8 min). iris: correlation and groups
> (a) Pearson and Spearman correlation of Petal.Length and Petal.Width, with a sentence. (b) Within each species. (c) What about Sepal.Length vs. Sepal.Width?
> **Answer.** (a) $r =$ **0.963**, $\rho =$ **0.938**: a very strong positive, almost linear association. (b) setosa 0.33, versicolor 0.79, virginica 0.32: much of the overall correlation comes from **differences between species**. (c) Overall $r =$ **−0.118** (weakly negative), but positive within each species: Simpson's paradox again. Plot with `colour = Species`.

> [!question]- T11 (10 min). airquality: missing values and groups
> (a) How many NAs per column, how many complete rows? (b) Mean and median Ozone; skew? (c) Mean temperature per month with dplyr. (d) Correlation of Ozone and Temp.
> **Answer.** (a) `colSums(is.na(airquality))`: Ozone **37**, Solar.R **7**, others 0; `sum(complete.cases(airquality))` = **111** of 153. (b) `mean(airquality$Ozone, na.rm = TRUE)` = **42.13**, median **31.5**: mean $>$ median $\Rightarrow$ right-skewed (a few very high days, 7 days above 100 ppb). (c) `airquality %>% group_by(Month) %>% summarise(Temp = mean(Temp))`: May 65.6, Jun 79.1, Jul 83.9, Aug 84.0, Sep 76.9 °F. (d) `cor(airquality$Ozone, airquality$Temp, use = "complete.obs")` = **0.698** (Spearman 0.774): ozone is clearly higher on hot days.

## 🔗 Links
[[ST R Cookbook]] · [[ST Exam Template.Rmd]] · [[ST Cheat Sheet Draft]] · [[ST 03 Expectation, Limit Theorems and Monte Carlo]] · [[ST 05 Two Variables, Contingency Tables and Data Workflow]] · [[00 Statistics Plan]]
