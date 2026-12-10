---
title: 'R cookbook for the exam: basics, distributions, simulation, descriptive statistics, ggplot, dplyr, R Markdown'
course: Statistics
type: practice
up: "[[00 Statistics Plan]]"
tags:
  - st
  - practice
  - R
---

# ST R Cookbook

> [!info] How to use this
> - The exam is **in R Markdown on a lab PC**, with "An Introduction to R" and the lecture notes available. This page is the **fast lookup** for everything we used in Parts 1–2, so you do not lose time searching the PDFs.
> - Drill: open a blank Rmd, pick a block, type it **without looking**, run it, compare. Every line you had to look up goes onto your handwritten cheat sheet ([[ST Cheat Sheet Draft]]).
> - Everything here is base R + `ggplot2` + `dplyr`/`tidyr`. Exam template: [[ST Exam Template.Rmd]] (the .Rmd file next to this page).

---

## 1. R basics (Ex01)

| Want                        | Code                                                                                                                             | Note                                                                                   |
| --------------------------- | -------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------- |
| assign, remove              | `a <- 7.5; rm(a); exists("a")`                                                                                                   |                                                                                        |
| integer division, remainder | `7.5 %/% 2` (3), `7.5 %% 2` (1.5)                                                                                                | `x %% 3 == 0` = divisible by 3                                                         |
| vectors                     | `x <- c(10, 20, 30, 40, 50)`, `1:8`, `seq(0, 1, by = 0.1)`, `rep("a", 5)`                                                        |                                                                                        |
| subsetting                  | `x[2:4]`, `x[-1]`, `x[x > 25]`, `p[c("1","2")]` (by name)                                                                        | indices start at **1**                                                                 |
| recycling                   | `c(10,20,30,40,50) + c(1,2)` → 11 22 31 42 51 (with a warning)                                                                   | shorter vector is repeated                                                             |
| logical → number            | `sum(x > 25)` counts, `mean(x > 25)` proportion                                                                                  | TRUE = 1                                                                               |
| factor and table            | `f <- factor(c("m","f","f")); table(f); prop.table(table(f))`                                                                    |                                                                                        |
| matrix                      | `M <- matrix(1:9, nrow = 3, byrow = TRUE)`; `M %*% t(M)`; `colSums(M)`; `rowMeans(M)`; `M[, 2]`; `M[3, 3] <- 0`                  | `*` is element-wise, `%*%` matrix product                                              |
| list, data frame            | `L <- list(x = x, M = M)`; `L$x`; `df <- data.frame(id = 1:5, x = rnorm(5))`; `df$x`; `df[df$x > 0, ]`                           | data frame columns must have equal length                                              |
| apply family                | `sapply(mtcars, mean)`; `apply(M, 1, max)` (rows), `apply(M, 2, max)` (columns); `aggregate(. ~ cyl, data = mtcars, FUN = mean)` |                                                                                        |
| function                    | `z <- function(x) { s <- sd(x); if (s == 0) { warning("sd 0"); return(rep(NA, length(x))) }; (x - mean(x)) / s }`                | ⚠️ `return (x - m) / s` returns `x - m`! Put the whole expression inside `return(...)` |
| reproducibility             | `set.seed(1)`                                                                                                                    | same seed → same random numbers                                                        |
| read / write                | `write.csv(df, "f.csv", row.names = FALSE)`; `read.csv("f.csv")`; `readr::read_csv2()` for `;` files                             |                                                                                        |
| linear model (preview)      | `fit <- lm(y ~ x, data = df); summary(fit); coef(fit); abline(fit)`                                                              | Part 3                                                                                 |

---

## 2. Distributions: d / p / q / r

| Distribution                         | Parameters in R                                    | $P(X = k)$ or $f(x)$     | $P(X \leq x)$        | quantile             | random                        |
| ------------------------------------ | -------------------------------------------------- | ------------------------ | -------------------- | -------------------- | ----------------------------- |
| $\text{Binomial}(n, p)$              | `size, prob`                                       | `dbinom(k, n, p)`        | `pbinom(k, n, p)`    | `qbinom`             | `rbinom(N, n, p)`             |
| $\text{Bernoulli}(p)$                | `size = 1`                                         | `dbinom(k, 1, p)`        |                      |                      | `rbinom(N, 1, p)`             |
| Geometric (failures)                 | `prob`                                             | `dgeom(k, p)`            | `pgeom(k, p)`        | `qgeom`              | `rgeom(N, p)` (+1 for trials) |
| NegBin (failures before $r$ successes)| `size = r, prob`                                   | `dnbinom(k, r, p)`       | `pnbinom`            |                      | `rnbinom`                     |
| $\text{Poisson}(\lambda)$            | `lambda`                                           | `dpois(k, l)`            | `ppois(k, l)`        | `qpois`              | `rpois(N, l)`                 |
| Hypergeometric                       | `m` = # successes, `n` = # failures, `k` = # drawn | `dhyper(x, m, n, k)`     | `phyper`             |                      | `rhyper`                      |
| $\text{Uniform}[L, R]$               | `min, max`                                         | `dunif(x, L, R)`         | `punif`              | `qunif`              | `runif(N, L, R)`              |
| $\text{Exponential}(\lambda)$        | `rate` (= 1/mean)                                  | `dexp(x, l)`             | `pexp(x, l)`         | `qexp`               | `rexp(N, l)`                  |
| $\text{Gamma}(\alpha, \lambda)$      | `shape, rate`                                      | `dgamma(x, a, rate = l)` | `pgamma`             | `qgamma`             | `rgamma`                      |
| $\text{Normal}(\mu, \sigma^2)$       | `mean, sd` (**sd!**)                               | `dnorm(x, m, s)`         | `pnorm(x, m, s)`     | `qnorm(p, m, s)`     | `rnorm(N, m, s)`              |
| $\chi^2$, $t$, $F$                   | `df`; `df1, df2`                                   | `dchisq`, `dt`, `df`     | `pchisq`, `pt`, `pf` | `qchisq`, `qt`, `qf` | `rchisq`, …                   |

**Tail probabilities**
```r
1 - pbinom(49, 200, 0.2)                  # P(X >= 50) = 1 - P(X <= 49)
pbinom(49, 200, 0.2, lower.tail = FALSE)  # the same
pbinom(60, 200, 0.2) - pbinom(39, 200, 0.2)   # P(40 <= X <= 60)
1 - pnorm(1.96); 2 * pnorm(-1.96)         # 0.025, 0.05
pnorm(50, mean = 40, sd = 5.7)            # normal approximation
qnorm(0.975)                              # 1.959964
sum(dbinom(40:60, 200, 0.2))              # sum the pmf = same as the difference of cdfs
```

**Exact counting helpers:** `choose(n, k)`, `factorial(n)`, `prod(365:343) / 365^23`, `combn(x, k)`, `expand.grid(1:6, 1:6)`, `outer(1:6, 1:6, "+")`.

**Numeric maths:** `integrate(function(x) x^2, 0, 1)$value`, `optimize(f, c(0, 1), maximum = TRUE)`, `uniroot(function(a) a^3 + 4*a - 6, c(0, 2))$root` (redraw game cutoff 1.1347).

---

## 3. Simulation patterns

```r
set.seed(1); N <- 1e5
# (a) one experiment as a function + replicate
one <- function() any(duplicated(sample(1:365, 23, replace = TRUE)))
Y <- replicate(N, one())
# (b) vectorised: N experiments as rows of a matrix
dice <- matrix(sample(1:6, 3 * N, replace = TRUE), ncol = 3)
s <- rowSums(dice); mean(s >= 15)
# (c) built-in random generator
X <- rbinom(N, 200, 0.2); mean(X >= 50)
# estimate, SE and 95 % CI
p_hat <- mean(Y); se <- sqrt(p_hat * (1 - p_hat) / N)
c(p_hat = p_hat, lower = p_hat - 1.96 * se, upper = p_hat + 1.96 * se)
# conditional probability P(A | B)
mean(A[B]); mean(A & B) / mean(B)
# pmf from a simulation (all values, also those never hit)
prop.table(table(factor(X, levels = 0:200)))
# running estimate plot
plot(cumsum(Y) / seq_along(Y), type = "l", log = "x", xlab = "N", ylab = "estimate")
abline(h = 0.507297, lty = 2)
# Monte Carlo integral of g on [a, b]
u <- runif(N, a, b); (b - a) * mean(g(u))
# inversion: Exp(λ) and F(x) = x^2
x <- -log(1 - runif(N)) / lambda; y <- sqrt(runif(N))
# sampling with probabilities
sample(c("H", "T"), N, replace = TRUE, prob = c(0.7, 0.3))
```
⚠️ `sample(x, 1)` when x is a **single number** k samples from 1:k. Use `x[sample(length(x), 1)]` when x may have length 1.
⚠️ `ifelse(cond, a, b)` evaluates both a and b fully, so a and b should be vectors of length N (or length 1).

---

## 4. Descriptive statistics

| Want | Code |
|---|---|
| frequencies | `table(x)`, `prop.table(table(x))`, `addmargins(table(x))`, `cumsum(table(x))` |
| two-way table | `table(df$a, df$b)`, `xtabs(~ a + b, df)`, `margin.table(Titanic, c(2, 4))` |
| row / column proportions | `prop.table(tab, margin = 1)` / `margin = 2` |
| grouped classes | `table(cut(x, breaks = seq(1.5, 5.5, 0.5)))` (right-closed by default) |
| centre | `mean(x, na.rm = TRUE)`, `median(x)`, mode: `names(which.max(table(x)))` |
| quantiles | `quantile(x, c(0.25, 0.5, 0.75))` (type 7), `quantile(x, 0.9, type = 1)` (notes' definition) |
| summaries | `summary(x)` (six numbers), `fivenum(x)` (Tukey) |
| spread | `range(x)`, `diff(range(x))`, `IQR(x)`, `var(x)`, `sd(x)` (all n − 1) |
| outliers (1.5 IQR) | `boxplot.stats(x)$out` |
| ECDF | `Fn <- ecdf(x); Fn(70); plot(Fn)` |
| correlation | `cov(x, y)`, `cor(x, y)`, `cor(x, y, method = "spearman")`, `use = "complete.obs"` |
| expected counts, $\chi^2$ | `chisq.test(tab)$expected`, `chisq.test(tab, correct = FALSE)$statistic` |
| odds ratio | `(t[1,1]*t[2,2]) / (t[1,2]*t[2,1])`, `fisher.test(t)$estimate` (conditional MLE) |
| missing values | `is.na(x)`, `sum(is.na(x))`, `colSums(is.na(df))`, `na.omit(df)`, `complete.cases(df)` |

---

## 5. ggplot2 templates

```r
library(ggplot2)
base <- theme_minimal()
ggplot(df, aes(cat)) + geom_bar(fill = "steelblue") + labs(title = "…", x = "…", y = "Count") + base
ggplot(df, aes(x)) + geom_histogram(binwidth = 2, fill = "steelblue", colour = "white") + labs(…) + base
ggplot(df, aes(x)) + geom_histogram(aes(y = after_stat(density)), bins = 30) +
  stat_function(fun = dnorm, args = list(mean = 0, sd = 1), colour = "red")      # histogram + density curve
ggplot(df, aes(x)) + stat_ecdf(geom = "step") + base
ggplot(df, aes(group, y)) + geom_boxplot(fill = "lightgray") + base
ggplot(df, aes(group, y)) + geom_violin(fill = "lightblue") + geom_boxplot(width = 0.1) + base
ggplot(df, aes(x)) + geom_density(fill = "skyblue", alpha = 0.5) + base
ggplot(df, aes(x, y, colour = group)) + geom_point(alpha = 0.6) + geom_smooth(method = "lm", se = FALSE) + base
ggplot(df, aes(date, y)) + geom_line() + base                                    # time series
ggplot(df, aes(group, fill = event)) + geom_bar(position = "fill") +
  scale_y_continuous(labels = scales::percent) + base                            # proportions per group
ggplot(as.data.frame(tab), aes(Var1, Freq, fill = Var2)) + geom_col(position = "dodge")  # from a table
ggplot(df, aes(x)) + geom_histogram() + facet_wrap(~ group)                      # one panel per group
```
Base R in a hurry: `hist(x, breaks = 20, freq = FALSE); curve(dnorm(x), add = TRUE)`, `boxplot(y ~ g, data = df)`, `plot(x, y); abline(lm(y ~ x))`, `barplot(table(x))`, `plot(ecdf(x))`.

Note:
`scale_x_continuous(limits = c(0, 2500)) #scale the range to 0,1'`
`coord_cartesian(xlim = c(0, 2500), ylim = c(0, 1)) #crop the range`
`facet_wrap(~ smoke) #stratified by smoke`

---

## 6. dplyr / tidyr

```r
library(dplyr); library(tidyr)
df %>% filter(cyl == 4, !is.na(mpg)) %>% select(mpg, wt) %>% arrange(desc(mpg))
df %>% mutate(heavy = wt > 3.5, kpl = mpg * 0.425)
df %>% group_by(cyl) %>% summarise(n = n(), mean = mean(mpg), sd = sd(mpg), .groups = "drop")
df %>% count(cyl, gear)                                      # frequency table as a tibble
df %>% slice_max(TXK, n = 1)                                 # row with the largest value
df %>% summarise(across(c(TMK, RSK), ~ mean(.x, na.rm = TRUE)))
df %>% mutate(season = case_when(m %in% c(12, 1, 2) ~ "Winter", m %in% 3:5 ~ "Spring" m %in% 6:8 ~ "Summer", TRUE ~ "Autumn"))
long <- wide %>% pivot_longer(cols = c("1999", "2000"), names_to = "year", values_to = "cases")
wide <- long %>% pivot_wider(names_from = year, values_from = cases)
df %>% separate(rate, into = c("cases", "population"), sep = "/")
x %>% left_join(y, by = "key")
df %>% drop_na(TMK)                                          # drops only the rows where TMK is missing
```

---

## 7. R Markdown

````markdown
---
title: "Exam Statistics"
output: html_document
---
```{r setup, include=FALSE}
knitr::opts_chunk$set(echo = TRUE, message = FALSE, warning = FALSE)
set.seed(123)
library(ggplot2); library(dplyr)
```
## (a) …
```{r}
p_hat <- 338 / 1667
```
The survival proportion is `r round(p_hat, 4)`.     <- inline R in text
````
- Run a chunk: Ctrl+Shift+Enter; run a line: Ctrl+Enter; knit: Ctrl+Shift+K; new chunk: Ctrl+Alt+I.
- The file must **knit from top to bottom**: every object used must be created in an earlier chunk (not only in your console). Knit early, knit often.
- Math in text: `$\hat p = S/N$`, `$$P(X \ge 50)$$`.
- Chunk options: `echo = FALSE` hides code, `eval = FALSE` does not run it, `fig.width = 7`.

## 🔗 Links
[[ST 01 Probability Models, Counting and Bayes]] · [[ST 02 Random Variables and Distributions]] · [[ST 03 Expectation, Limit Theorems and Monte Carlo]] · [[ST 04 Describing One Variable]] · [[ST 05 Two Variables, Contingency Tables and Data Workflow]] · [[ST Timed Tasks]] · [[ST Cheat Sheet Draft]] · [[00 Statistics Plan]]
