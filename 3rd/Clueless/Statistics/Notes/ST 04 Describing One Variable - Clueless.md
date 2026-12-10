---
title: Describing One Variable (explained from zero)
aliases:
  - ST 04 Clueless
course: Statistics
code: ST 04
type: clueless
companion-to: "[[ST 04 Describing One Variable]]"
assumes: 'ST 01–03, original and Clueless versions (only lightly: Part 2 starts a new topic)'
up: "[[00 Statistics Plan]]"
prev: "[[ST 03 Expectation, Limit Theorems and Monte Carlo - Clueless]]"
next: "[[ST 05 Two Variables, Contingency Tables and Data Workflow - Clueless]]"
tags:
  - st
  - clueless
---

# ST 04 — Describing One Variable, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[ST 04 Describing One Variable]]
> **Assumes you know:** ST 01–03. This lecture starts **Part 2** (describing data), so it leans on them only lightly: the cdf ([[ST 02 Random Variables and Distributions#2. pmf, density and cdf|ST 02 §2]]), mean and variance ([[ST 03 Expectation, Limit Theorems and Monte Carlo#1. Expectation|ST 03 §1–2]]), and R basics (ST 01 [[#0.4 R columns, packages, missing values|§0.4]]).
>
> 1. Read **[[#0. New tools for this lecture|§0]]** first: data vocabulary, the kinds of variables, the course's practice datasets, and how to read `ggplot` and `dplyr` code.
> 2. Then go section by section; the numbers match the original. (The exercise boxes say "section 2", "section 3", …: those are the **lecture PDF's** section numbers, one higher than this note's.)
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[ST 03 Expectation, Limit Theorems and Monte Carlo - Clueless]] · Next: [[ST 05 Two Variables, Contingency Tables and Data Workflow - Clueless]]

---

## 0. New tools for this lecture

### 0.1 Data vocabulary
- A **dataset** is a table:
  - each **row** is one **observation** (one flower, one car, one penguin);
  - each **column** is one **variable** (a property measured on every observation: length, price, species).
- $n$ = the number of observations; $x_1, \dots, x_n$ = the observed values of one variable.
- Sorted values get **brackets** in the subscript: $x_{(1)}$ = the smallest, $x_{(2)}$ = the second smallest, $x_{(n)}$ = the largest. (These are the **order statistics** of [[ST 02 Random Variables and Distributions#5. Joint distributions, conditioning, independence|ST 02 §5]], now for data.)
- $\#\{i : x_i = a\}$ = "the **number** of observations equal to $a$" ($\#$ = "how many").
- $\inf\{\dots\}$ (**infimum**) = "the smallest value in this set". (Strictly, it's the greatest lower bound; for data, that's simply the smallest value.)
- An **outlier** is a value far away from the rest of the data.

### 0.2 Kinds of variables

| Kind | Meaning | Examples | Typical plot |
|---|---|---|---|
| categorical, **nominal** | categories **without** an order | species, colour, country | bar chart |
| categorical, **ordinal** | categories **with** an order | grades, "small/medium/large" | bar chart (in order) |
| numerical, **discrete** | counts: whole numbers | cylinders, children | bar chart or histogram |
| numerical, **continuous** | measurements: any value in a range | length, time, price | histogram, ECDF, boxplot |

### 0.3 Logarithms and roots (only for §2's bin rules)
- $\log_{10} n$ = the power of 10 that gives $n$: $\log_{10} 1000 = 3$, because $10^3 = 1000$.
- $\log_2 n$ = how many doublings take 1 to $n$: $\log_2 256 = 8$.
- $\sqrt[3]{n}$ = the **cube root**: the number that, multiplied by itself three times, gives $n$. For example, $\sqrt[3]{27} = 3$.

### 0.4 R: columns, packages, missing values

| You see | Meaning |
|---|---|
| `iris$Species` | the column `Species` of the dataset `iris` |
| `library(ggplot2)` | load an **add-on package** (install it once with `install.packages("ggplot2")`) |
| `NA` | "Not Available": a **missing** value |
| `na.rm = TRUE` | "remove NAs". Without it, `mean` and friends return `NA` as soon as one value is missing |
| `na.omit(x)` | x with the missing values dropped |
| `factor` | R's type for **categories** |
| `round(x, 3)` | round to 3 decimals |
| `names(df)` | the column names of a dataset |
| `unique(x)` | the distinct values of x |

### 0.5 The practice datasets

| Name | Package | What it is |
|---|---|---|
| `iris` | base R | 150 iris flowers, 3 species (50 each). Lengths and widths of **petals** and **sepals** (the green, leaf-like parts under the petals), in cm |
| `mtcars` | base R | 32 car models from the 1970s. `mpg` = **miles per gallon** (fuel economy: higher = more economical), `cyl` = engine cylinders, `hp` = horsepower |
| `faithful` | base R | 272 eruptions of the **Old Faithful** geyser (USA). `eruptions` = duration in minutes, `waiting` = minutes until the next eruption |
| `Titanic` | base R | the ship's passengers and crew ([[ST 03 Expectation, Limit Theorems and Monte Carlo#6. The Central Limit Theorem\|ST 03 §6]]) |
| `mpg` | ggplot2 | 234 cars. `cty` / `hwy` = miles per gallon in the **city** / on the **highway** (motorway) |
| `diamonds` | ggplot2 | about 54 000 diamonds, with `price` (US dollars) and quality features |
| `penguins` | palmerpenguins (or base R ≥ 4.5) | 344 penguins of 3 species (Adelie, Chinstrap, Gentoo). `bill_length_mm` = beak length in mm. It has missing values! |

⚠️ The base-R version of `penguins` (R 4.5 and newer) uses short column names (`bill_len`, `bill_dep`); the package version uses long ones (`bill_length_mm`). Check which you have with `names(penguins)`.

### 0.6 Reading `ggplot` code
A `ggplot` is built in **layers** joined by `+`:
```r
ggplot(data, aes(x = column)) +           # which data; which column goes on which axis
  geom_bar() +                            # the kind of drawing
  labs(title = "…", x = "…", y = "…") +   # the labels
  theme_minimal()                         # a clean background
```
- `aes()` = "**aesthetics**": the link between columns and visual properties (x-axis, y-axis, colour).
- `geom_…` = the kind of mark:
  - `geom_bar` (bars), `geom_histogram`, `geom_boxplot`, `geom_density`, `geom_violin`;
  - `stat_ecdf` draws an ECDF.
- Settings inside a `geom`:
  - `fill` = inside colour, `colour` = outline;
  - `alpha` = transparency (0 = invisible, 1 = solid);
  - `binwidth` = histogram bar width, `width` = box width;
  - colour names like `"steelblue"` are R's built-in colours.
- `expression(F[n](x))` writes $F_n(x)$, with a real subscript, as the axis label.

### 0.7 Reading `dplyr` pipes
`%>%` reads "**and then**":
```r
penguins %>% group_by(species) %>% summarise(med = median(bill_length_mm, na.rm = TRUE))
```
This says: "take `penguins`, **and then** split it into groups by species, **and then** compute one summary row per group". `arrange(col)` sorts the result by a column.

---

## The opening boxes, decoded
- **Big picture:**
  - Part 1 (ST 01–03) was **probability**: models of randomness.
  - Part 2 is **descriptive statistics**: summarising data you **already have**, with no probability claims yet.
  - For one variable, always:
    1. **look** at the distribution: a table (for categories), or a histogram / ECDF / boxplot (for numbers);
    2. **locate the centre**: mean, median, mode;
    3. **measure the spread**: range, IQR, variance, standard deviation;
    4. then **interpret**:
       - the **shape**: symmetric; **skewed** = lopsided, with a long tail on one side; **bimodal** = two peaks;
       - the **outliers**;
       - which summaries to trust. With outliers or skew, use the **robust** ones (those not thrown off by a few extreme values).
  - **The link to Part 1:** the data's mean estimates $E[X]$, $s^2$ estimates $\text{Var}(X)$ (ST 03), and the ECDF estimates the cdf (ST 02).
- **Exam focus:**
  - the right plot for the variable type, **labelled** (title, axis names, units);
  - `na.rm = TRUE` when data have missing values (penguins!);
  - robust (median, IQR) vs. non-robust (mean, sd), and what one outlier does to each;
  - reading a boxplot and an ECDF, and the skew direction from mean vs. median;
  - the notes' "True or false" questions, answered with a reason or a **counterexample** (one example that breaks a general claim).
- **The dataset warning:** which package holds which dataset ([[#0.5 The practice datasets|§0.5]]).

---

## 1. Categorical and discrete data: frequency tables
- **Absolute frequency** $f(a)$ = how many observations have value $a$.
- **Relative frequency** $r(a) = f(a)/n$ = their **share**. The shares add up to 1.
- **Scales:** nominal, ordinal, numerical ([[#0.2 Kinds of variables|§0.2]]).
- **The R lines:**
  - `table(x)` counts each value;
  - `prop.table(table(x))` turns counts into shares;
  - `round(…, 3)` keeps 3 decimals;
  - `addmargins(table(x))` adds a "Sum" entry (the total: 32 for mtcars).
- **Bar chart vs. pie chart:**
  - A **bar chart** compares **lengths**, which eyes judge well. It works for nominal and ordinal data: the **default**.
  - A **pie chart** shows shares as **angles and areas**, which eyes judge badly. Use it only with **few** categories and **large** differences.
  - `factor(cyl)`: cylinders are stored as numbers (4, 6, 8). Wrapping them in `factor` makes ggplot treat them as three **categories**: three bars, with no empty gaps at 5 and 7.

**The exercises, decoded:**
1. Counting mtcars by cylinders gives 11, 7 and 14 cars.
2. In the bar chart you see at once that 8-cylinder cars are the most common and 6-cylinder cars the rarest, and by how much. In the pie, 34 % vs. 44 % is hard to judge.
3. "Pie charts are always appropriate for discrete variables" → **false**. They're bad with many categories, with small differences, or when the order matters (ordinal data: a circle has no "first").
4. c(1, 1, 2, 3, 3, 3, 4) has $n = 7$: counts 2, 1, 3, 1 and shares $\frac27, \frac17, \frac37, \frac17$.

---

## 2. Continuous data: histograms
- For measurements, almost every value is different, so counting single values is useless. A **histogram** instead:
  1. chops the number line into **bins** (intervals);
  2. counts the observations in each bin;
  3. draws touching bars.
- **Bar height** $h_j = f_j/d_j$ (count ÷ bin width) is a **density**, so that each bar's **area** equals its count.
  - Why: with unequal widths, a wide bin would otherwise look important just for being wide.
  - With **equal** widths, you can simply plot the counts.
- **Bin width matters:** too narrow gives spiky noise; too wide makes real structure (like two peaks) disappear. Try 2–3 widths.
- **Rules of thumb** for the number of bins $k$ ([[#0.3 Logarithms and roots (only for §2's bin rules)|§0.3]] explains the logs):
  - basic: $\sqrt{n}$ up to 1000 observations, else $10 \log_{10} n$;
  - **Sturges**: $1 + \log_2 n$;
  - **Rice**: $2\sqrt[3]{n}$.
  - For faithful ($n = 272$): $\sqrt{272} \approx 16.5$; $1 + \log_2 272 \approx 9.1$; $2\sqrt[3]{272} \approx 13.0$. Round to a whole number of bins.
- **R:**
  - `geom_histogram(binwidth = 0.2)` in ggplot;
  - `hist(x, breaks = "Sturges")` in base R. `"Scott"` and `"FD"` (Freedman–Diaconis) are two more automatic rules, and a number asks for about that many bins.

**The exercises, decoded:**
1. `faithful$waiting` with widths of 1, 3 and 10 minutes:
   - width 1 is spiky;
   - width 3 shows **two clear peaks**, around 55 and around 80 minutes;
   - width 10 blurs them.
   - So the data are **bimodal**: there are two types of eruptions.
2. "The height of a bar always equals the relative frequency" → **false**. With unequal widths, or with `freq = FALSE` (a histogram scaled so its total area is 1), the height is a density $\frac{f_j}{n\,d_j}$. It's the **area** that equals the relative frequency.
3. The grouped table of `faithful$eruptions`, width 0.5:
   - $(a, b]$ means "more than $a$, up to and including $b$" (**right-closed**: the round bracket excludes, the square one includes). So each value lands in exactly one bin;
   - `seq(1.5, 5.5, by = 0.5)` = 1.5, 2.0, …, 5.5 are the bin edges; `cut(…)` assigns each value its bin; `table` counts. The counts add up to 272.

---

## 3. The empirical cdf (ECDF)
$$F_n(x) = \frac{1}{n}\,\#\{i : x_i \leq x\} = \text{the share of observations that are} \leq x$$
- It's a **staircase**:
  - it jumps by $\frac1n$ at each observation (by $\frac kn$ if a value occurs $k$ times);
  - it's **flat** in between;
  - it's 0 below the smallest value, and 1 from the largest value on.
- **Reading it:** $F_n(50) = 0.65$ means "65 % of the observations are at most 50". The **median** is where the staircase first reaches 0.5.
- It's the **data version** of the cdf $F(x) = P(X \leq x)$ ([[ST 02 Random Variables and Distributions#2. pmf, density and cdf|ST 02 §2]]).
- **R:**
  - `Fn <- ecdf(x)` creates a **function**, and `Fn(70)` evaluates it at 70. For faithful's waiting times that's 0.393: 39.3 % of the waits are at most 70 minutes;
  - `stat_ecdf(geom = "step")` draws it in ggplot, `plot(Fn)` in base R.

**The exercises, decoded:**
1. `plot(ecdf(mpg$hwy))` draws the ECDF of highway fuel economy (234 cars).
2. To read the median off the graph: go up the y-axis to 0.5, across to the staircase, then down to the x-axis. That gives 24 mpg.
3. "The ECDF is always strictly increasing" → **false**: it's flat between observations.
4. In (1, 2, 2, 3, 10, 10), four of the six values are ≤ 4, so $F_n(4) = \frac46 \approx 0.667$.

---

## 4. Measures of central tendency (the "centre")
- **Mean** $\bar x = \frac1n \sum x_i$: add everything up, then divide by how many there are.
  - **Grouped data:** if you only have counts per interval, pretend every value sits at its interval's **midpoint** $a_j$: $\bar x_g = \frac{\sum a_j n_j}{\sum n_j}$. This is an approximation.
- **Median** $\tilde x$ ("x tilde"): sort the data and take the **middle** value; if $n$ is even, take the average of the two middle ones.
  - Example: (2, 4, 4, 5, 7, 9, 10, 15) → $\frac{5 + 7}{2} = 6$.
  - At least half the data lie on each side of it.
- **Mode:** the most frequent value. Useful for categories; for continuous data it's often useless, because all values differ.

### Quantiles
- The **$p$-quantile** $\tilde x_p$ = the smallest $x$ where the ECDF reaches $p$. At least a share $p$ of the data is ≤ it.
- **Quartiles** cut the sorted data into four quarters: $Q_1 = \tilde x_{0.25}$, the median $= \tilde x_{0.5}$, and $Q_3 = \tilde x_{0.75}$.
- ⚠️ **Type 1 vs. type 7.**
  - The notes' definition (**type 1**) always picks an actual data value.
  - R's default (**type 7**) **interpolates**: it may land partway between two neighbouring values.
  - Example, $Q_3$ of (1, 2, 2, 3, 10, 10):
    - type 7: position $1 + 0.75 \cdot (6 - 1) = 4.75$ in the sorted list, i.e. 75 % of the way from the 4th value (3) to the 5th (10): $3 + 0.75 \cdot 7 = 8.25$;
    - type 1: the ECDF is $\frac46 \approx 0.667$ at 3 (not yet 0.75) and 1 at 10, so $Q_3 = 10$. In R: `quantile(x, type = 1)`.
  - On large datasets the difference is negligible. Use R's default unless asked, and say which one you used.
- **Six-number summary** = min, $Q_1$, median, **mean**, $Q_3$, max. That's exactly what `summary(x)` prints.

**The R lines, decoded:**
- `mode_fun` finds the mode in four steps:
  1. `unique(x)` lists the distinct values;
  2. `match(x, ux)` replaces each value by its position in that list;
  3. `tabulate` counts how often each position occurs;
  4. `which.max` picks the most frequent.
  - With a tie, the first one wins. That's why iris (three species with 50 flowers each) returns "setosa".
- `quantile(x, probs = c(0.25, 0.5, 0.75))` gives the three quartiles.

**The exercises, decoded:**
1. Penguin bill lengths have 2 missing values, so use `mean(…, na.rm = TRUE)`; the mode needs `mode_fun(na.omit(…))`.
2. The quartiles come from `quantile(…, na.rm = TRUE)`: 39.2 and 48.5 mm.
3. "In right-skewed data the mean is always larger than the median" → **false**. It's a rule of thumb ([[#7. Mean, median, mode and skewness|§7]]) that can fail for discrete or multi-peaked data.
4. `summary(mpg$cty)` gives the six numbers.

---

## 5. Measures of variability (spread)
- **Range** = max − min.
  - It depends only on the two most extreme values, so a single outlier changes it enormously.
  - ⚠️ R's `range()` returns **two** numbers (min and max); `diff(range(x))` gives their difference.
- **IQR** (interquartile range) $= Q_3 - Q_1$: the width of the **middle half** of the data. It's **robust**.
- **Sample variance:**
$$s^2 = \frac{1}{n - 1}\sum (x_i - \bar x)^2$$
  - It's the average squared distance from the mean, except that it divides by $n - 1$ instead of $n$ (practice question 6 explains why). R's `var` and `sd` do this.
  - The second form in the original is just a computing shortcut.
- **Standard deviation** $s = \sqrt{s^2}$, in the data's own units.
- **Robust:** median, IQR. **Not robust:** mean, variance, sd, range.

**The exercises, decoded:**
1. Highway mpg: range $44 - 12 = 32$; IQR $27 - 18 = 9$; variance 35.46; sd $\sqrt{35.46} \approx 5.95$.
2. Adding one value of 100 to (1, 2, 3, 4, 5):
   - the mean jumps from 3 to $\frac{115}{6} \approx 19.17$;
   - the sd jumps from 1.58 to 39.6, and the range from 4 to 99;
   - but the median only moves to 3.5, and the IQR to 2.5.
   - That is **robustness**.
3. "The sd is always ≥ the IQR" → **false**. Counterexample (0, 0, 1, 1): the mean is 0.5 and every squared distance is 0.25, so $s^2 = \frac{4 \times 0.25}{3} \approx 0.333$ and $s \approx 0.577$. The IQR is $1 - 0 = 1$.

---

## 6. Boxplots
- **How it's drawn:**
  - a **box** from $Q_1$ to $Q_3$ (its height is the IQR), with a thick line at the **median**;
  - **whiskers** (lines) out to the most extreme observations that are still within $1.5 \cdot \text{IQR}$ of the box;
  - anything beyond the **fences** $Q_1 - 1.5 \cdot \text{IQR}$ and $Q_3 + 1.5 \cdot \text{IQR}$ is drawn as a separate dot: an **outlier**.
- **Reading it:**
  - a long upper whisker, or a median near the **bottom** of the box, means **right skew**;
  - compare groups by their medians (where they sit) and their box heights (how spread out they are).
- **R:** `geom_boxplot()` draws it; `boxplot.stats(x)$out` lists the outliers. For highway mpg the upper fence is $27 + 1.5 \times 9 = 40.5$, so 41, 44 and 44 are outliers.

**The penguin exercise, decoded** (bill length by species):
- The table gives each species' quartiles. Chinstrap has the **largest IQR** (4.73 mm): its middle half is the most spread out.
- There is only one outlier: a Gentoo bill of 59.6 mm.
- The `dplyr` pipeline (§0.7): take penguins, split them by species, then compute $Q_1$, median, $Q_3$ and IQR per species, ignoring missing values.

---

## 7. Mean, median, mode and skewness
- **Right-skewed** data (a long tail to the right: prices, incomes, rainfall): mode < median < mean. The few huge values **pull the mean** towards the tail, while the median hardly notices them.
- **Left-skewed:** mean < median < mode. **Symmetric:** all about equal.
- Exceptions exist (discrete or multi-peaked data), so **always look at a histogram or ECDF first**.

**The diamonds exercise, decoded:**
1. The price histogram peaks at low prices and has a long tail to the right: right-skewed.
2. Mean 3932.8 \$ > median 2401 \$. The expensive stones pull the mean up, which confirms the right skew.
3. "The median is always closer to the bulk of the data in skewed distributions" → true **in spirit** (it's robust), but "always" is too strong. For **bimodal** data such as faithful's eruption times (mean 3.49, median 4.0), there is no single "bulk" for either to describe.

---

## 8. More plots for numerical data
- **Density plot** (`geom_density`): a **smoothed histogram**. Technically it's a **kernel density estimate**: put a small, smooth bump on every data point and add the bumps up. Good for comparing the shapes of groups.
- **Violin plot** (`geom_violin`): the density drawn vertically and **mirrored**, one per group.
  - It shows shape and **bimodality** that a boxplot hides.
  - It's often combined with a thin boxplot inside (`geom_boxplot(width = 0.1)`).
- Exercise 9.2: violins show the **whole shape** (several peaks, where values concentrate); a boxplot shows only five numbers and the outliers.

**The "Which plot when?" table, decoded:**

| Data | Plot | Why |
|---|---|---|
| one categorical | bar chart | lengths are easy to compare |
| one numerical, many values | histogram (2–3 bin widths), density | shows the shape |
| one numerical, reading off shares or quantiles | ECDF | shares can be read straight off the y-axis |
| numerical by groups | side-by-side boxplots, violins | compares centres and spreads at a glance |
| two numerical | scatterplot (ST 05) | one dot per observation |
| two categorical | contingency table, stacked/filled bar chart (ST 05) | counts for every combination |

---

## ✍️ The practice questions, decoded
1. **Incomes** are right-skewed with extreme values, so report the robust **median** and **IQR**. The mean would be pulled up by a few very high incomes.
2. **By hand:**
   - sum $2 + 4 + 4 + 5 + 7 + 9 + 10 + 15 = 56$, so the mean is $56/8 = 7$;
   - median $\frac{5 + 7}{2} = 6$; range $15 - 2 = 13$;
   - squared distances from 7: $25, 9, 9, 4, 0, 4, 9, 64$, total 124. So $s^2 = \frac{124}{8 - 1} \approx 17.71$ and $s \approx 4.21$.
3. **Fences:** IQR $= 30 - 20 = 10$, and $1.5 \times 10 = 15$. Outliers are below $20 - 15 = 5$ or above $30 + 15 = 45$.
4. **Two peaks** → probably two groups. The mean and median both fall **between** the peaks, where few observations are, so describe the groups separately.
5. `ecdf(x)(10)` = the share ≤ 10 ([[#3. The empirical cdf (ECDF)|§3]]). The share **above** 10 is `1 - ecdf(x)(10)`, or directly `mean(x > 10)` (the TRUE/FALSE trick of ST 01).
6. **Why $n - 1$:** the data's own mean $\bar x$ sits closer to the data than the true $\mu$ does, so squared distances from $\bar x$ come out slightly too small. Dividing by $n - 1$ instead of $n$ corrects this exactly, making $E[S^2] = \sigma^2$ (**unbiased**, [[ST 03 Expectation, Limit Theorems and Monte Carlo#8. Normal distribution theory (basis for Part 3)|ST 03 §8]]). Using up $\bar x$ costs one "**degree of freedom**".
7. **The pipeline:** take mtcars, group by cylinders, compute the mean and sd of mpg per group, then sort by the mean (`arrange`).
8. The same mean and sd **don't** mean the same shape: a one-peak and a two-peak dataset can share both. **Anscombe's quartet** is the famous set of datasets with identical summaries but completely different plots. Always plot.

## ✅ The "Can I…?" list, decoded

| Item | Section |
|---|---|
| frequency tables | [[#1. Categorical and discrete data frequency tables\|§1]] |
| bar vs. pie | [[#1. Categorical and discrete data frequency tables\|§1]] |
| histograms, bin rules | [[#2. Continuous data histograms\|§2]] |
| ECDF, $F_n$ at a point, median from the graph | [[#3. The empirical cdf (ECDF)\|§3]] |
| mean, median, mode, quartiles (type 1 vs. 7), six-number summary | [[#4. Measures of central tendency (the "centre")\|§4]] |
| range, IQR, variance, sd, robustness | [[#5. Measures of variability (spread)\|§5]] |
| boxplots, the $1.5 \cdot \text{IQR}$ rule | [[#6. Boxplots\|§6]] |
| skewness rules and their limits | [[#7. Mean, median, mode and skewness\|§7]] |
| labelling plots | §0.6 (`labs`) |

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| $\#\{\dots\}$ | the number of … |
| $x_{(i)}$ | the $i$-th smallest value |
| $\bar x$, $\tilde x$ | mean, median |
| $F_n$, ECDF | the share of observations ≤ x |
| Absolute / relative frequency | count / share |
| Bimodal | two peaks |
| Bin, binwidth | an interval of a histogram; its width |
| Boxplot, whisker, fence | box from $Q_1$ to $Q_3$; lines to the furthest non-outliers; the outlier limits |
| Counterexample | one example that proves a general claim false |
| Dataset, observation, variable | a table; a row; a column |
| Density plot, kernel density estimate | a smoothed histogram |
| Descriptive statistics | summarising data you already have |
| Grouped mean | a mean computed from interval midpoints |
| IQR | $Q_3 - Q_1$, the spread of the middle half |
| Nominal, ordinal, discrete, continuous | unordered categories, ordered categories, counts, measurements |
| Mode | the most frequent value |
| Outlier | a value far from the rest |
| Quantile, quartile | a value with a given share below it; the 25/50/75 % ones |
| Right-closed bin $(a, b]$ | excludes $a$, includes $b$ |
| Robust | hardly affected by a few extreme values |
| Sample variance $s^2$, sd $s$ | squared spread (divided by $n - 1$); its square root |
| Six-number summary | min, $Q_1$, median, mean, $Q_3$, max |
| Skewed (right/left) | lopsided, with a long tail to the right/left |
| Sturges, Rice | rules for the number of histogram bins |
| Type 1 / type 7 quantile | always a data value / interpolated (R's default) |
| Unbiased | right on average |
| Violin plot | a mirrored density per group |
| `%>%`, `group_by`, `summarise`, `arrange` | "and then"; split into groups; one row per group; sort |
| `aes`, `geom_…`, `labs`, `theme_minimal` | column-to-axis links; kind of drawing; labels; clean style |
| `cut`, `table`, `prop.table`, `addmargins` | assign to bins; counts; shares; add the total |
| `ecdf`, `quantile`, `summary`, `IQR` | the ECDF function; quantiles; the six numbers; the IQR |
| `NA`, `na.rm = TRUE`, `na.omit` | a missing value; ignore them; drop them |
| `range`, `diff(range(x))` | min and max; their difference |

---
➡️ Now open [[ST 04 Describing One Variable]] and read it from the top. Next companion: [[ST 05 Two Variables, Contingency Tables and Data Workflow - Clueless]]
