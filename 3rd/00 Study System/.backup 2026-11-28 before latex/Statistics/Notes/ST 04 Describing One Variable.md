---
course: Statistics
part: 2 (Descriptive statistics), sections 1–9
title: Frequency Tables, Bar and Pie Charts, Histograms, ECDF, Location, Quantiles, Spread, Boxplots, Skewness, Density and Violin Plots
source: WS2627/Statistics/Lect/Statistics_Part_2_Nov_19_2026.pdf, sections 2–9 (printed p. 5–15)
sheet: exercises at the end of each section of Notes Part 2; datasets iris, mtcars, faithful, mpg, penguins, diamonds
tags: [st, note]
---

# ST 04 — Describing One Variable

> [!abstract] The big picture
> Descriptive statistics **summarises observed data** x₁, …, xₙ; it makes no probability claims yet. For one variable you always do three things:
> 1. **Look at the distribution**: a table (categorical) or a histogram / ECDF / boxplot (numerical).
> 2. **Locate the centre**: mean, median, mode.
> 3. **Measure the spread**: range, IQR, variance, standard deviation.
> Then **interpret**: shape (symmetric, skewed, bimodal), outliers, and which summaries are trustworthy (robust ones when there are outliers or skew).
> The link to Part 1: the sample mean estimates E[X], s² estimates Var(X), and the **ECDF estimates the cdf**.

> [!info] Exam focus
> - Choose the right plot for the variable type and **label it** (title, axis names, units).
> - Compute summaries in R **with `na.rm = TRUE`** where data have NA (penguins!).
> - Know **robust vs. non-robust** (median / IQR vs. mean / sd) and what an outlier does to each.
> - Read a boxplot and an ECDF; state the skew direction with mean vs. median.
> - Answer the "True or false" questions of the notes with a reason or a counterexample.

> [!warning] Datasets in R
> `iris`, `mtcars`, `faithful`, `Titanic` are in base R. `mpg` and `diamonds` come with **`library(ggplot2)`**. The notes' `penguins$bill_length_mm` is from **`library(palmerpenguins)`** (in R ≥ 4.5 there is also a base `penguins` with the short names `bill_len`, `bill_dep`, …). Check with `names(penguins)`.

---

## 1. Categorical and discrete data: frequency tables

> [!definition] Absolute and relative frequencies
> For each category or value a: **absolute frequency f(a) = #{i : xᵢ = a}**, **relative frequency r(a) = f(a)/n**. Relative frequencies sum to 1.
> Scales: **nominal** (no order: species), **ordinal** (ordered: grades), **numerical** (discrete counts or continuous measurements).

```r
table(iris$Species)                  # 50 50 50
prop.table(table(iris$Species))      # 1/3 each
table(mtcars$cyl)                    # 4: 11, 6: 7, 8: 14   (n = 32)
round(prop.table(table(mtcars$cyl)), 3)   # 0.344 0.219 0.438
addmargins(table(mtcars$cyl))        # adds the total 32
```

> [!definition] Bar chart and pie chart
> - **Bar chart**: bar heights = frequencies. Works for nominal and ordinal data. **Default choice.**
> - **Pie chart**: angles = relative frequencies. Humans compare angles and areas badly, so use only with **few categories and large differences**.
> ```r
> library(ggplot2)
> ggplot(mtcars, aes(factor(cyl))) + geom_bar(fill = "steelblue") +
>   labs(title = "Cars by number of cylinders", x = "Cylinders", y = "Count") + theme_minimal()
> pie(table(mtcars$cyl), labels = c("4 cyl", "6 cyl", "8 cyl"))
> ```
> `factor(cyl)`: cylinders is a number in mtcars; as a factor ggplot treats it as a category (one bar per level, no gaps).

> [!example]- Notes exercises for section 2
> 1. mtcars by cylinders: **4: 11, 6: 7, 8: 14**.
> 2. Bar vs. pie: the bar chart shows at once that 8 > 4 > 6 and by how much; in the pie, the 34 % vs. 44 % difference is hard to judge.
> 3. "Pie charts are always appropriate for discrete variables": **false** (bad for many categories, small differences, or ordinal data where order matters).
> 4. c(1,1,2,3,3,3,4): absolute 1: **2**, 2: **1**, 3: **3**, 4: **1**; relative 2/7 = 0.286, 1/7 = 0.143, 3/7 = 0.429, 1/7 = 0.143. R: `table(x); prop.table(table(x))`.

---

## 2. Continuous data: histograms

> [!definition] Histogram
> Divide the axis into bins (class intervals); with fⱼ observations in bin j of width dⱼ the bar height is **hⱼ = fⱼ / dⱼ** (a density), so that the **area** shows the frequency. With **equal widths** you may plot counts directly.
> **Bin width matters:** too small = noisy, too large = hides structure (e.g. bimodality).
> Rules of thumb for the number of bins k (n observations):
> | Rule | k |
> |---|---|
> | basic | √n if n ≤ 1000, 10·log₁₀ n if n > 1000 |
> | Sturges | 1 + log₂ n |
> | Rice | 2·∛n |
> faithful (n = 272): √n ≈ 16.5, Sturges ≈ 9.1, Rice ≈ 13.0.

```r
ggplot(faithful, aes(eruptions)) + geom_histogram(binwidth = 0.2, fill = "steelblue", colour = "white") +
  labs(title = "Old Faithful eruption durations", x = "Duration (min)", y = "Count") + theme_minimal()
hist(faithful$waiting, breaks = "Sturges")          # base R; also "Scott", "FD" or a number
```

> [!example]- Notes exercises for section 3
> 1. faithful$waiting with binwidth 1, 3, 10: width 1 is spiky (noise), width 3 shows **two clear peaks** (≈ 55 and ≈ 80 min), width 10 blurs them into a lumpy shape. **The data are bimodal**: two types of eruptions.
> 2. "The height of a histogram bar always equals the relative frequency": **false**. With unequal widths (or `freq = FALSE`) the height is a **density** fⱼ/(n dⱼ); the **area** equals the relative frequency.
> 3. Grouped distribution of faithful$eruptions, width 0.5 (right-closed bins (a, b]):
>    | (1.5,2] | (2,2.5] | (2.5,3] | (3,3.5] | (3.5,4] | (4,4.5] | (4.5,5] | (5,5.5] |
>    |---|---|---|---|---|---|---|---|
>    | 55 | 37 | 5 | 9 | 34 | **75** | 54 | 3 |
>    R: `table(cut(faithful$eruptions, breaks = seq(1.5, 5.5, by = 0.5)))` (sum 272).

---

## 3. The empirical cdf (ECDF)

> [!definition] ECDF
> **Fₙ(x) = (1/n) · #{i : xᵢ ≤ x}** = proportion of observations ≤ x.
> - a **step function**, jumping by 1/n at each observation (by k/n if a value occurs k times);
> - non-decreasing, **not** strictly increasing (flat between observations);
> - Fₙ(x) = 0 below the minimum, 1 from the maximum on.
> Reading: **Fₙ(50) = 0.65** means 65 % of the observations are ≤ 50. Median = the x where Fₙ first reaches 0.5.
> It is the data version of the cdf F(x) = P(X ≤ x) from [[ST 02 Random Variables and Distributions]].

```r
Fn <- ecdf(faithful$waiting)
Fn(70)                                   # 0.393: 39.3 % of waits are at most 70 min
ggplot(faithful, aes(waiting)) + stat_ecdf(geom = "step") +
  labs(title = "ECDF of waiting time", x = "Waiting time (min)", y = expression(F[n](x))) + theme_minimal()
plot(Fn)                                 # base R
```

> [!example]- Notes exercises for section 4
> 1. `plot(ecdf(mpg$hwy))` (ggplot2's mpg, n = 234).
> 2. Median from the graph: go up to 0.5 on the y-axis, across to the step: **24 mpg** (`median(mpg$hwy)` = 24).
> 3. "The ECDF is always strictly increasing": **false**, it is flat between observations and jumps at them.
> 4. Sample (1, 2, 2, 3, 10, 10): values ≤ 4 are 1, 2, 2, 3 ⇒ **Fₙ(4) = 4/6 = 0.667**.

---

## 4. Measures of central tendency

> [!definition] Mean, median, mode
> - **Mean** x̄ = (1/n) Σ xᵢ. Grouped data with class midpoints aⱼ and counts nⱼ: x̄_g = Σ aⱼnⱼ / Σ nⱼ (an approximation).
> - **Median** x̃: sort the data; n odd: x₍(n+1)/2₎; n even: (x₍n/2₎ + x₍n/2+1₎)/2. At least half the data are ≤ x̃ and at least half ≥ x̃.
> - **Mode**: most frequent value. Useful for categorical data; for continuous data often not unique or meaningless (all values different).

> [!definition] Quantiles and the six-number summary
> - The notes define **x̃ₚ = inf{x : Fₙ(x) ≥ p}** (the smallest x where the ECDF reaches p). Q₁ = x̃₀.₂₅, median = x̃₀.₅, Q₃ = x̃₀.₇₅.
> - ⚠️ R's default `quantile()` is **type 7** (linear interpolation), the notes' definition is **type 1**. They can differ on small samples: for (1, 2, 2, 3, 10, 10), type 7 gives Q₁ = 2, median 2.5, Q₃ = **8.25**; type 1 gives 2, 2, **10** (`quantile(x, type = 1)`). On large data the difference is negligible. Use R's default unless asked, and say so.
> - **Six-number summary:** (min, Q₁, median, **mean**, Q₃, max) = what `summary(x)` prints.

```r
mean(mtcars$hp)                          # 146.69
median(iris$Sepal.Length)                # 5.8
mode_fun <- function(x) { ux <- unique(x); ux[which.max(tabulate(match(x, ux)))] }
mode_fun(iris$Species)                   # setosa (all tied at 50: the first one wins)
quantile(faithful$waiting, probs = c(0.25, 0.5, 0.75))   # 58 76 82
summary(mpg$cty)                         # 9 14 17 16.86 19 35
```

> [!example]- Notes exercises for section 5 (palmerpenguins, mpg)
> 1. penguins$bill_length_mm (2 NAs, use `na.rm = TRUE`): mean **43.92 mm**, median **44.45 mm**, mode **41.1 mm** (7 times). `mean(penguins$bill_length_mm, na.rm = TRUE)`; for the mode use `mode_fun(na.omit(...))`.
> 2. ECDF and quartiles: Q₁ = **39.2**, Q₃ = **48.5** mm (`quantile(…, na.rm = TRUE)`).
> 3. "The mean is always larger than the median in right-skewed data": **false**, only a rule of thumb; it can fail for discrete or multimodal data.
> 4. Six-number summary of mpg$cty: **min 9, Q₁ 14, median 17, mean 16.86, Q₃ 19, max 35**.

---

## 5. Measures of variability (spread)

> [!definition] Range, IQR, variance, standard deviation
> - **Range** = x₍ₙ₎ − x₍₁₎ (extremely sensitive to outliers).
> - **IQR** = Q₃ − Q₁: spread of the middle 50 %, **robust**.
> - **Sample variance s² = (1/(n − 1)) Σ (xᵢ − x̄)²** = (1/(n − 1))(Σ xᵢ² − n x̄²). R's `var` and `sd` divide by **n − 1**.
> - **Standard deviation s = √s²**, in the units of the data.
> **Robust:** median, IQR (insensitive to a few extreme values). **Non-robust:** mean, variance, sd, range.

```r
range(faithful$eruptions)                # 1.6 5.1 (two numbers: min and max!)
diff(range(faithful$eruptions))          # 3.5 = the range as one number
IQR(iris$Sepal.Length)                   # 1.3
sd(mtcars$mpg)                           # 6.027
```

> [!example]- Notes exercises for section 6
> 1. mpg$hwy: range 12 to 44 (**32**), IQR 27 − 18 = **9**, variance **35.46**, sd **5.95**.
> 2. c(1,2,3,4,5) vs. c(1,2,3,4,5,100):
>    | | mean | median | sd | IQR | range |
>    |---|---|---|---|---|---|
>    | without | 3 | 3 | 1.58 | 2 | 4 |
>    | with 100 | **19.17** | 3.5 | **39.6** | 2.5 | **99** |
>    The mean, sd and range explode; median and IQR barely move. **That is robustness.**
> 3. "The standard deviation is always ≥ the IQR": **false**. Counterexample (0, 0, 1, 1): sd = 0.577, IQR = 1.

---

## 6. Boxplots

> [!definition] Boxplot
> - **Box** from Q₁ to Q₃ (height = IQR), thick line at the **median**.
> - **Whiskers** to the most extreme observations **within 1.5·IQR** of the box.
> - **Outliers**: points beyond Q₁ − 1.5·IQR or Q₃ + 1.5·IQR, drawn individually.
> Reading: long upper whisker / median near the bottom of the box ⇒ **right skew**; compare groups by medians (location) and box heights (spread).

```r
ggplot(iris, aes(Species, Sepal.Length)) + geom_boxplot(fill = "lightgray") +
  labs(title = "Sepal length by species", x = "Species", y = "Sepal length (cm)") + theme_minimal()
boxplot.stats(mpg$hwy)$out               # the outliers: 44 44 41 (beyond 27 + 1.5*9 = 40.5)
```

> [!example]- Notes exercises for section 7 (penguins bill length by species)
> `ggplot(na.omit(penguins), aes(species, bill_length_mm)) + geom_boxplot()` (or keep NAs; ggplot drops them with a warning).
> | Species | n | Q₁ | median | Q₃ | IQR |
> |---|---|---|---|---|---|
> | Adelie | 151 | 36.75 | 38.8 | 40.75 | 4.00 |
> | Chinstrap | 68 | 46.35 | 49.55 | 51.08 | **4.73** |
> | Gentoo | 123 | 45.30 | 47.3 | 49.55 | 4.25 |
> Outliers (1.5·IQR rule, type-7 quartiles): one Gentoo at **59.6 mm**. **Largest IQR: Chinstrap.**
> ```r
> library(dplyr)
> penguins %>% group_by(species) %>%
>   summarise(Q1 = quantile(bill_length_mm, .25, na.rm = TRUE), med = median(bill_length_mm, na.rm = TRUE),
>             Q3 = quantile(bill_length_mm, .75, na.rm = TRUE), IQR = IQR(bill_length_mm, na.rm = TRUE))
> ```

---

## 7. Mean, median, mode and skewness

> [!definition] Skewness rules of thumb
> - **Right-skewed** (long tail to the right, e.g. prices, incomes, rainfall): **mode < median < mean**.
> - **Left-skewed**: mean < median < mode. **Symmetric**: all about equal.
> - Exceptions exist (discrete, multimodal data), so **always look at the histogram or ECDF first**.

> [!example]- Notes exercises for section 8 (diamonds$price)
> 1. The histogram (`ggplot(diamonds, aes(price)) + geom_histogram(binwidth = 500)`) has a peak at low prices and a long tail to the right: **right-skewed**.
> 2. mean = **3932.8 $**, median = **2401 $**: mean > median confirms the right skew (the expensive stones pull the mean up).
> 3. "The median is always closer to the bulk of the data in skewed distributions": as a rule **true in spirit** (it is robust), but "always" is too strong; for bimodal data (faithful$eruptions: mean 3.49, median 4.0) neither summary describes a "bulk".

---

## 8. More plots for numerical data

> [!definition] Density and violin plots
> - **Density plot** (`geom_density`): a smoothed histogram (kernel density estimate). Good for comparing shapes of groups.
> - **Violin plot** (`geom_violin`): a mirrored density per group; shows **bimodality** and shape that a boxplot hides. Often combined: violin + a thin boxplot inside.
> ```r
> ggplot(iris, aes(Sepal.Length)) + geom_density(fill = "skyblue", alpha = 0.5) + theme_minimal()
> ggplot(penguins, aes(species, bill_depth_mm)) + geom_violin(fill = "lightblue") +
>   geom_boxplot(width = 0.1) + theme_minimal()
> ```
> Notes exercise 9.2: violins show the **whole shape** (several peaks, where values concentrate); the boxplot shows only five numbers and outliers.

> [!tip] Which plot when?
> | Data | Plot |
> |---|---|
> | one categorical | bar chart (pie only with few, very different categories) |
> | one numerical, large n | histogram (try 2–3 bin widths), density |
> | one numerical, read off proportions / quantiles | ECDF |
> | numerical by groups | side-by-side boxplots, violins |
> | two numerical | scatterplot → [[ST 05 Two Variables, Contingency Tables and Data Workflow]] |
> | two categorical | contingency table, stacked / filled bar chart |

---

## ✍️ Practice (answers hidden)

> [!question]- 1. Which measure of centre and spread would you report for monthly incomes in a city, and why?
> Median and IQR: incomes are right-skewed with extreme values, and both are robust. The mean would be pulled up by a few very high incomes.

> [!question]- 2. Data: 2, 4, 4, 5, 7, 9, 10, 15. Compute mean, median, range and the sample variance by hand.
> Mean 56/8 = **7**; median (5 + 7)/2 = **6**; range **13**; Σ(x − 7)² = 25 + 9 + 9 + 4 + 0 + 4 + 9 + 64 = 124 ⇒ s² = 124/7 = **17.71**, s = 4.21.

> [!question]- 3. Q₁ = 20, Q₃ = 30. Which values count as outliers in a boxplot?
> IQR = 10. Below 20 − 15 = **5** or above 30 + 15 = **45**.

> [!question]- 4. A histogram of waiting times has two peaks. What does that suggest, and which summary misleads?
> Two groups (two regimes). The mean and median both fall between the peaks, where few observations are. Report the groups separately.

> [!question]- 5. What does `ecdf(x)(10)` return, and how do you get the proportion of values **greater** than 10?
> The proportion of observations ≤ 10. Greater than 10: `1 - ecdf(x)(10)` or `mean(x > 10)`.

> [!question]- 6. Why does R's `sd()` divide by n − 1?
> So that s² is an **unbiased** estimator of the population variance (E[S²] = σ², see the normal theory in [[ST 03 Expectation, Limit Theorems and Monte Carlo]]). x̄ is fitted to the data, which uses up one degree of freedom.

> [!question]- 7. Write one dplyr pipeline: mean and sd of mpg per number of cylinders in mtcars, sorted by the mean.
> `mtcars %>% group_by(cyl) %>% summarise(mean_mpg = mean(mpg), sd_mpg = sd(mpg)) %>% arrange(mean_mpg)` (means: 8 cyl 15.1, 6 cyl 19.74, 4 cyl 26.66).

> [!question]- 8. True or false: "If two datasets have the same mean and sd, their histograms look alike."
> False. E.g. a bimodal and a unimodal set can share mean and sd (Anscombe-type examples). Always plot.

## ✅ Can I…?
- [ ] make and interpret frequency tables (`table`, `prop.table`, `addmargins`)
- [ ] choose bar vs. pie chart and justify it
- [ ] draw histograms with different bin widths and name the three bin rules
- [ ] compute and read the ECDF, including Fₙ at a point and the median from the graph
- [ ] compute mean, median, mode, quartiles (and explain type 1 vs. type 7), the six-number summary
- [ ] compute range, IQR, variance, sd and explain robustness with an outlier example
- [ ] read a boxplot (1.5·IQR rule) and compare groups
- [ ] state the skewness rules and their limits
- [ ] label every plot with title, axes and units

## 🔗 Sources
Lecture notes Part 2, sections 2–9 (frequency tables §2, histograms §3, ECDF §4, centre §5, spread §6, boxplots §7, skewness §8, density / violin §9) · Previous: [[ST 03 Expectation, Limit Theorems and Monte Carlo]] · Next: [[ST 05 Two Variables, Contingency Tables and Data Workflow]] · R help: [[ST R Cookbook]] · Plan: [[00 Statistics Plan]]
