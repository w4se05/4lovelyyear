---
title: Draft for the double-sided handwritten cheat sheet (Parts 1–2; leave space for Part 3)
course: Statistics
type: summary
up: "[[00 Statistics Plan]]"
tags:
  - st
  - summary
  - cheatsheet
---

# ST Cheat Sheet Draft

> [!info] How to use this
> - The exam allows **one double-sided handwritten sheet**. Writing it yourself is part of the learning, so this is a **draft to copy by hand**, not to print.
> - Only put on it what the notes PDF does not give you fast: **R syntax you forget, decisions, and sentence templates**. Formulas are in the notes.
> - Leave about **one third of side B free for Part 3** (regression, estimation, confidence intervals, tests).
> - Every time a drill in [[ST Timed Tasks]] makes you look something up, add it here.

---

## Side A — R syntax

**d/p/q/r** · `binom(k, size, prob)` · `geom(k, prob)` = failures (trials: +1) · `nbinom(k, size = r, prob)` · `pois(k, lambda)` · `hyper(x, m = #succ, n = #fail, k = #drawn)` · `unif(x, min, max)` · `exp(x, rate = 1/mean)` · `gamma(x, shape, rate)` · `norm(x, mean, sd = σ!)` · `chisq / t (df)`, `f (df1, df2)`

**Tails** · $P(X \geq k)$ = `1 - pbinom(k-1, n, p)` = `pbinom(k-1, n, p, lower.tail = FALSE)` · $P(a \leq X \leq b)$ = `pbinom(b,…) - pbinom(a-1,…)` · continuous: `1 - pnorm(x, m, s)` · cc: `1 - pnorm(k - 0.5, np, sqrt(np(1-p)))` · `qnorm(.975)` = 1.96, `qnorm(.95)` = 1.645, `qnorm(.995)` = 2.576

**Counting** · `choose(n,k)` · `factorial(n)` · `prod(1 - (0:(C-1))/365)` · `expand.grid(1:6,1:6)` · `outer(1:6,1:6,"+")` · `combn(x,k)`

**Simulation** · `set.seed(1)` · `sample(1:6, N, replace = TRUE, prob = …)` · `replicate(N, f())` · `matrix(sample(…, k*N, TRUE), ncol = k)` + `rowSums` · `mean(cond)` · $P(A \mid B)$ = `mean(A[B])` · SE `sqrt(p*(1-p)/N)` · CI `p + c(-1,1)*1.96*se` · `any(duplicated(v))` · `table(factor(x, levels = …))` · ⚠️ `sample(k, 1)` samples 1:k

**Numeric** · `integrate(f, a, b)$value` · `optimize(f, c(a,b), maximum = TRUE)` · `uniroot(f, c(a,b))$root`

**Descriptive** · `table`, `prop.table(t, margin = 1)`, `addmargins` · `cut(x, breaks)` · `summary` · `quantile(x, p)` (type 7; notes = type 1) · `IQR`, `var`, `sd` ($n-1$), `diff(range(x))` · `ecdf(x)(a)` · `boxplot.stats(x)$out` · `cor(x, y, method = "spearman", use = "complete.obs")` · `margin.table(Titanic, c(2,4))` (1 Class 2 Sex 3 Age 4 Survived) · `chisq.test(t)$expected` ($2 \times 2$: Yates! `correct = FALSE`) · OR `t[1,1]*t[2,2]/(t[1,2]*t[2,1])` · `fisher.test(t)$estimate` · `na.rm = TRUE`, `colSums(is.na(df))`

**ggplot** · `ggplot(df, aes(x)) + geom_histogram(binwidth =)` / `geom_bar()` / `stat_ecdf(geom = "step")` / `geom_density()` · `aes(g, y) + geom_boxplot()` / `geom_violin()` · `aes(x, y, colour = g) + geom_point() + geom_smooth(method = "lm")` · `geom_bar(position = "fill")` · `labs(title, x, y)` · `factor(cyl)` · `facet_wrap(~ g)`

**dplyr / tidyr** · `filter`, `select(-eor)`, `arrange(desc())`, `mutate`, `group_by %>% summarise(n = n(), m = mean())`, `count`, `slice_max(x, n = 1)`, `case_when(… ~ "", TRUE ~ "")`, `drop_na(cols)`, `pivot_longer(cols, names_to, values_to)`, `pivot_wider(names_from, values_from)`, `separate(col, into, sep)`, `left_join(y, by = "key")`, `read_csv2` (; and ,)

**DWD** · `selectDWD(id = 1420, res = "daily", var = "kl", per = "recent")` → `dataDWD(meta, read = FALSE)` → `readDWD(file)` · −999 = NA · `ymd(MESS_DATUM)` · TMK mean temp, TXK/TNK max/min, RSK rain mm, SDK sun h, FX gust m/s

**Rmd** · chunk Ctrl+Alt+I · run chunk Ctrl+Shift+Enter · knit Ctrl+Shift+K · inline `` `r x` `` · knit top to bottom!

---

## Side B — decisions and sentences

**Which distribution?** yes/no once → Bernoulli · # successes in n independent trials → Binomial · without replacement → Hypergeometric · failures until 1st success → Geometric · rare events per interval → Poisson · waiting time → Exponential · sum of $\alpha$ waits → Gamma · sums / means → Normal (CLT)

**Which plot?** 1 categorical → bar · 1 numerical → histogram (2–3 widths) / ECDF · by group → boxplots / violins · 2 numerical → scatter · 2 categorical → table + filled bars

**Robust?** median, IQR yes · mean, sd, range no · right skew: mode $<$ median $<$ mean

**Pearson or Spearman?** linear + no outliers → Pearson · ordinal / monotone curve / outliers → Spearman · check groups (Simpson)

**Exact vs. CLT vs. simulation** · exact when a formula exists · CLT: $np \geq 10$ and $n(1 - p) \geq 10$, use cc, weak in the tails · simulation: $\text{SE} \propto 1/\sqrt{N}$, useless for very rare events

**Sentence templates**
- Model: "Each … is a yes/no outcome with the same probability $p$, independent because we sample with replacement, so $X \sim \text{Bin}(n, p)$."
- Comparison: "The exact probability is …, the CLT gives …; the normal approximation underestimates the upper tail because the binomial is discrete and right-skewed for p = …"
- Simulation: "The Monte Carlo estimate … (SE …) agrees with the exact value within 2 SE."
- Bayes: "Only …% of positives are …, because the base rate is low."
- Descriptive: "The distribution of … is right-skewed with median … (IQR …) …; the mean … is pulled up by …"
- Correlation: "There is a strong / weak positive / negative linear association between … and … ($r = \dots$)."
- Odds ratio: "The odds of … for … are … times the odds for …" · RR: "… were … times as likely to … as …"

**Page index (printed page numbers)** · Part 1: ch. 1 models p. 5 · ch. 2 distributions p. 19 (named laws p. 20–22, cdf p. 23, simulation p. 26) · ch. 3 expectation p. 28 (inequalities p. 31) · ch. 4 limits p. 32 (CLT p. 33, Monte Carlo p. 34–39, normal theory p. 39) · Part 2: tables p. 5 · histograms p. 7 · ECDF p. 8 · centre p. 10 · spread p. 12 · boxplot p. 13 · skew p. 14 · density / violin p. 15 · scatter p. 16 · correlation p. 17 · contingency p. 19 · RR / OR p. 20 · DWD p. 21 · tidyverse p. 27
⚠️ Check these against the PDF viewer once (the viewer's page number may be one higher than the printed one).

**Part 3 (to fill in):** least squares · $R^2$ · residual plots · bias / MSE / MLE · confidence intervals · tests: $H_0$, $H_1$, p-value, errors · which test when · $\chi^2$ test · Wilcoxon

## 🔗 Links
[[ST R Cookbook]] · [[ST Timed Tasks]] · [[00 Statistics Plan]]
