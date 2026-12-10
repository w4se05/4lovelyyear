---
title: Scatterplots, Covariance, Pearson and Spearman Correlation, Contingency Tables, Expected Counts, Chi-Square, Relative Risk, Odds Ratio, the DWD Workflow and Tidyverse Data Preparation
aliases:
  - ST 05
course: Statistics
code: ST 05
type: note
part: 2 (Descriptive statistics), sections 10–15
source: WS2627/Statistics/Lect/Statistics_Part_2_Nov_19_2026.pdf, sections 10–15 (printed p. 16–30)
sheet: exercises of sections 10–13 in Notes Part 2; Ex05 DWD data lab (Week 6)
status:
up: "[[00 Statistics Plan]]"
prev: "[[ST 04 Describing One Variable]]"
next:
clueless: "[[ST 05 Two Variables, Contingency Tables and Data Workflow - Clueless]]"
cards:
  - "[[ST-P2 Descriptive]]"
tags:
  - st
  - note
---

# ST 05 — Two Variables, Contingency Tables and Data Workflow

> [!nav] ↑ [[00 Statistics Plan|Plan]] · ← [[ST 04 Describing One Variable|ST 04]] · 🐣 [[ST 05 Two Variables, Contingency Tables and Data Workflow - Clueless|Clueless version]] · 🃏 [[ST-P2 Descriptive|Cards ST-P2]]

> [!abstract] The big picture
> With **two variables** the question becomes: **are they related, and how strongly?**
> - Two **numerical** variables: look at a **scatterplot**, then measure the linear association with **covariance / Pearson's r**, or the monotone association with **Spearman's $\rho$**.
> - Two **categorical** variables: build a **contingency table**, compare **row proportions**, compare observed with **expected counts** ($\chi^2$), and for a $2 \times 2$ table summarise with the **relative risk** and **odds ratio**.
> - Real data first have to be **obtained, understood, cleaned and reshaped** (DWD lab, tidyverse). The notes call this the reproducible chain: obtain → understand → clean → visualise → interpret.

> [!info] Exam focus
> - Scatterplot + r + ==one interpretation sentence== (direction, strength, linear or not, outliers).
> - Pearson vs. Spearman: when each is appropriate; $r = 0$ does not mean "no relation".
> - `margin.table`, `prop.table(…, margin = 1)`, expected counts $e_{ij} = f_{i\cdot}\, f_{\cdot j} / f_{\cdot\cdot}$, `chisq.test()`.
> - RR and OR ==with the right orientation== (which row is "exposed", which column is the "event") and a sentence: "The odds of … are … times the odds of …".
> - Data cleaning traps: NA codes, dates, dropping too many rows.

---

## 1. Scatterplots

> [!definition] Bivariate data and what to look for
> Each observation is a pair $(x_i, y_i)$, drawn as a point. Describe: **direction** (positive / negative), **form** (linear / curved), **strength** (tight / loose), **clusters**, **outliers**.
> ```r
> library(ggplot2)
> ggplot(mpg, aes(cty, hwy)) + geom_point(alpha = 0.6) +
>   labs(title = "Highway vs. city mileage", x = "City (mpg)", y = "Highway (mpg)") + theme_minimal()
> ```
> Clearly positive and nearly linear: cars that are economical in the city are also economical on the highway.

^def-bivariate-data-and-what-to-look-for

> [!example]- Notes exercises for section 10 (mtcars wt vs. mpg)
> `ggplot(mtcars, aes(wt, mpg)) + geom_point()` (wt in 1000 lbs).
> **Strong negative**, roughly linear, slightly curved: heavier cars use more fuel (lower mpg). Possible outliers: the very heavy cars at $\text{wt} > 5$ (Cadillac, Lincoln, Chrysler Imperial) and the light high-mpg Toyota Corolla / Fiat 128 at the top left.

---

## 2. Covariance and correlation

> [!definition] Sample covariance and Pearson correlation
> - **$s_{xy} = \dfrac{1}{n - 1} \sum (x_i - \bar x)(y_i - \bar y)$**. Sign = direction. Its size **depends on the units**, so it is hard to interpret.
> - **$r_{xy} = \dfrac{s_{xy}}{s_x s_y}$**, unit-free, with
>   - $-1 \leq r \leq 1$; $r = \pm 1 \Leftrightarrow$ all points on a straight line;
>   - $r = 0 \Leftrightarrow$ **no linear** relationship (a perfect parabola can have $r = 0$!);
>   - unchanged by linear transformations of $x$ or $y$ with positive slope (a negative slope flips the sign only).
> - **Correlation is not causation**, and $r$ is sensitive to outliers.

^def-sample-covariance-and-pearson-correlatio

> [!definition] Spearman's rank correlation
> **$\rho$ = Pearson's $r$ computed on the ranks** of $x$ and of $y$. Use it when the variables are **ordinal**, the relationship is **monotone but not linear**, or there are **extreme outliers**. $\rho = 1 \Leftrightarrow y$ is a perfectly increasing function of $x$.

^def-spearman-s-rank-correlation

```r
cov(mtcars$wt, mtcars$mpg)                          # -5.117 (units: 1000 lbs * mpg)
cor(mtcars$wt, mtcars$mpg)                          # -0.868 (Pearson)
cor(mtcars$wt, mtcars$mpg, method = "spearman")     # -0.886
cor(rank(mtcars$wt), rank(mtcars$mpg))              # the same as Spearman
cor(x, y, use = "complete.obs")                     # with missing values
```
Interpretation sentence: "There is a **strong negative linear** association between weight and fuel economy (r = −0.87): heavier cars tend to have lower mpg."

> [!example]- Notes exercises for section 11 (penguins bill length vs. depth): Simpson's paradox
> 1–2. All 342 penguins with both values: **Pearson $r = -0.235$**, **Spearman $\rho = -0.222$**: weakly **negative**.
> 3. "Correlation detects nonlinear relationships": **false**. Pearson measures only **linear** association; Spearman catches monotone ones, neither catches e.g. a U shape.
> 4. Ranked scatterplot: `ggplot(pp, aes(rank(bill_length_mm), rank(bill_depth_mm))) + geom_point()` with `pp <- na.omit(penguins[, c("species", "bill_length_mm", "bill_depth_mm")])`.
> 5. Pearson $\approx$ Spearman here, so no strong outliers or curvature.
> **The trap:** within each species the correlation is clearly **positive** (Adelie 0.39, Chinstrap 0.65, Gentoo 0.64). The overall negative $r$ comes from mixing groups (Gentoo have long but shallow bills). Colour by group: `ggplot(pp, aes(bill_length_mm, bill_depth_mm, colour = species)) + geom_point()`. **Always check for a grouping variable.**

---

## 3. Contingency tables

> [!definition] Contingency table, margins, conditional proportions
> Counts $f_{ij}$ of observations with category $i$ of variable 1 and $j$ of variable 2. **Row sums $f_{i\cdot}$**, **column sums $f_{\cdot j}$**, total **$f_{\cdot\cdot} = n$**.
> To compare groups, look at **conditional (row) proportions** $f_{ij} / f_{i\cdot}$, not at raw counts.
> `Titanic` is a 4-dimensional table with dimensions **1 Class, 2 Sex, 3 Age, 4 Survived**; `margin.table` sums out the others.

^def-contingency-table-margins-conditional-pr

```r
tab <- margin.table(Titanic, c(2, 4))      # Sex x Survived
tab
#         Survived
# Sex        No  Yes
#   Male   1364  367
#   Female  126  344
prop.table(tab, margin = 1)                # row proportions: Male 0.788 / 0.212, Female 0.268 / 0.732
addmargins(tab)                            # with totals: 1731, 470, 1490, 711, 2201
ggplot(as.data.frame(tab), aes(Sex, Freq, fill = Survived)) +
  geom_col(position = "fill") + labs(y = "Proportion") + theme_minimal()   # filled bar chart
```
Interpretation: 73 % of the women but only 21 % of the men survived ("women and children first").

> [!definition] Expected counts and the $\chi^2$ statistic
> If the two variables were **independent**, we would expect **$e_{ij} = f_{i\cdot} \cdot f_{\cdot j} / f_{\cdot\cdot}$** in cell $(i, j)$ (row total × column total / grand total).
> **$\chi^2 = \sum \dfrac{(f_{ij} - e_{ij})^2}{e_{ij}}$** measures the distance from independence: 0 = exactly as expected; large = strong association. (A formal test with p-values is Part 3.)
> ```r
> outer(rowSums(tab), colSums(tab)) / sum(tab)     # expected counts by hand
> chisq.test(tab)$expected                         # the same
> chisq.test(tab, correct = FALSE)$statistic       # 456.87 (plain formula)
> chisq.test(tab)$statistic                        # 454.50: for 2x2 tables R applies Yates' correction by default
> ```
> Sex × Survived expected: Male 1171.8 / 559.2, Female 318.2 / 151.8. Observed men who died (1364) far exceed the expected 1172.

^def-expected-counts-and-the-chi-2-statistic

> [!example]- Notes exercises for section 12 (Titanic class vs. survival)
> ```r
> tc <- margin.table(Titanic, c(1, 4)); tc; prop.table(tc, 1)
> chisq.test(tc)$expected; chisq.test(tc)
> ```
>
> | Class | No | Yes | survival rate | expected No | expected Yes |
> |---|---|---|---|---|---|
> | 1st | 122 | 203 | **62.5 %** | 220.0 | 105.0 |
> | 2nd | 167 | 118 | 41.4 % | 192.9 | 92.1 |
> | 3rd | 528 | 178 | 25.2 % | 477.9 | 228.1 |
> | Crew | 673 | 212 | 24.0 % | 599.1 | 285.9 |
>
> **$\chi^2 = 190.40$** with $\text{df} = (4 - 1)(2 - 1) = 3$ (no Yates correction for tables larger than $2 \times 2$). First class survived far more often than expected under independence, third class and crew less.

---

## 4. Relative risk and odds ratio (2×2 tables)

> [!definition] RR and OR
> Arrange the table with the **group of interest in row 1** and the **event in column 1**:
>
> | | event | no event |
> |---|---|---|
> | group 1 | $f_{11}$ | $f_{12}$ |
> | group 2 | $f_{21}$ | $f_{22}$ |
> - **Relative risk $\text{RR} = \dfrac{f_{11}/f_{1\cdot}}{f_{21}/f_{2\cdot}}$**: ratio of the event **proportions** (risks).
> - **Odds ratio $\text{OR} = \dfrac{f_{11}/f_{12}}{f_{21}/f_{22}} = \dfrac{f_{11} f_{22}}{f_{12} f_{21}}$**: ratio of the **odds** (event : no event).
> - $\text{OR} = 1$ ($\text{RR} = 1$): no association. **$\text{OR} > 1$: the event is more likely in group 1** (positive association, risk increases). **$\text{OR} < 1$: less likely** (protective).
> - Swapping the two rows (or the two columns) turns OR into $1/\text{OR}$. Swapping **both** leaves OR unchanged. RR does change when you swap the columns (risk of the event vs. risk of the non-event).
> - $\text{OR} \approx \text{RR}$ only when the event is **rare** in both groups.

^def-rr-and-or

> [!example]- Notes example 13.1 and exercises 13.3 (Titanic sex and survival)
> **Notes' matrix** `mat <- matrix(c(34, 66, 22, 118), nrow = 2, byrow = TRUE)`: sample $\text{OR} = 34 \cdot 118 / (66 \cdot 22) =$ **2.763**; `fisher.test(mat)$estimate` gives **2.751**: Fisher's function reports the *conditional maximum likelihood* estimate, which is slightly different from the plain cross-product ratio. $\text{RR} = (34/100)/(22/140) =$ **2.16**.
> **Titanic** in R's order (rows Male, Female; columns No, Yes):
> - $\text{OR} = 1364 \cdot 344 / (367 \cdot 126) =$ **10.15** (`fisher.test(tab)$estimate` = 10.13). Interpretation: **the odds of dying for a man were about 10 times the odds of dying for a woman** (equivalently, a woman's odds of surviving were 10 times a man's).
> - RR of dying, men vs. women $= (1364/1731)/(126/470) = 0.788/0.268 =$ **2.94**: men were almost 3 times as likely to die.
> - RR of surviving, women vs. men $= 0.732/0.212 =$ **3.45**.
> - OR (10.1) is much larger than RR (2.9) because dying was **not rare**.
> ```r
> f <- tab                                     # Male/Female x No/Yes
> OR <- (f[1,1] * f[2,2]) / (f[1,2] * f[2,1])  # 10.15
> RR <- (f[1,1] / sum(f[1, ])) / (f[2,1] / sum(f[2, ]))   # 2.94
> c(OR = OR, RR = RR, fisher = unname(fisher.test(f)$estimate))
> ```

---

## 5. The DWD data workflow (Ex05)

> [!definition] Steps of the lab
> 1. **Get the data.** `library(rdwd)`; `meta <- selectDWD(id = 1420, res = "daily", var = "kl", per = "recent")`; `file <- dataDWD(meta, read = FALSE)`; `df <- readDWD(file)`. Or download the ZIP manually and read the `produkt_klima_tag_….txt` with `read_delim(…, delim = ";")`. **Document the source and station.**
> 2. **Understand.** `str(df)`, `head(df)`, `names(df)`; build a **variable dictionary** with units.
> 3. **Clean.** Remove `eor`, handle missing values, convert the date.
> 4. **Visualise.** Time series, histograms, boxplots by month / season, scatterplots.
> 5. **Summarise and interpret** with variable, unit, period and definition in every sentence.

^def-steps-of-the-lab

> [!definition] Variable dictionary (daily KL product)
> | Field | Meaning (unit) | Field | Meaning (unit) |
> |---|---|---|---|
> | STATIONS_ID | station id | NM | cloud cover (eighths) |
> | MESS_DATUM | date | VPM | vapour pressure (hPa) |
> | QN_3, QN_4 | quality codes | PM | air pressure (hPa) |
> | FX | max wind gust (m/s) | TMK | mean temperature (°C) |
> | FM | mean wind speed (m/s) | UPM | relative humidity (%) |
> | RSK | precipitation (mm) | TXK / TNK | daily max / min temperature (°C) |
> | RSKF | precipitation form (0 none, 6 rain, …) | TGK | min temperature at 5 cm above ground (°C) |
> | SDK | sunshine duration (h) | SHK_TAG | snow depth (cm) |
> | eor | end-of-record marker: **remove** | | |

^def-variable-dictionary-daily-kl-product

> [!warning] Cleaning traps
> - **Missing values are coded −999** in the raw DWD files. `readDWD` converts them to NA; with a manual import use `read_delim(file, delim = ";", na = "-999", trim_ws = TRUE)`. Otherwise a −999 °C "temperature" ruins every mean.
> - **Dates:** a raw MESS_DATUM like 20240501 is a number. `as.Date(20240501)` is **wrong** (it counts days since 1970). Use `lubridate::ymd(MESS_DATUM)` or `as.Date(as.character(MESS_DATUM), format = "%Y%m%d")`. (`readDWD` already returns a date-time, so `as.Date()` is fine there.)
> - **`drop_na()` on all columns** removes a whole day if *any* field is missing (e.g. snow depth, often empty). Record how many rows remain (`nrow` before / after, `colSums(is.na(df))`) and prefer `drop_na(TMK, RSK, SDK)` for the variables you analyse, or `na.rm = TRUE`.

```r
library(dplyr); library(tidyr); library(ggplot2); library(lubridate)
df <- df %>% select(-eor)
colSums(is.na(df))                                   # where are the gaps?
df <- df %>% mutate(MESS_DATUM = as.Date(MESS_DATUM))
# 04 (a) time series with labels and units
ggplot(df, aes(MESS_DATUM, TMK)) + geom_line() +
  labs(title = "Daily mean temperature, station 1420", x = "Date", y = "Mean temperature (°C)")
# 05 summaries and a rainy-day definition (RSK > 0 mm)
df %>% summarise(across(c(TMK, RSK, SDK, FX),
                        list(mean = ~mean(.x, na.rm = TRUE), median = ~median(.x, na.rm = TRUE),
                             sd = ~sd(.x, na.rm = TRUE), min = ~min(.x, na.rm = TRUE), max = ~max(.x, na.rm = TRUE))))
mean(df$RSK > 0, na.rm = TRUE)                       # share of rainy days
# 06 go further: hottest and windiest day
df %>% slice_max(TXK, n = 1) %>% select(MESS_DATUM, TXK)
df[which.max(df$FX), c("MESS_DATUM", "FX")]
ggplot(df, aes(SDK, TMK)) + geom_point(alpha = 0.4) + geom_smooth(method = "lm")
cor(df$SDK, df$TMK, use = "complete.obs")
# seasons for boxplots (lecture script)
df <- df %>% mutate(season = case_when(month(MESS_DATUM) %in% c(12, 1, 2) ~ "Winter",
                                       month(MESS_DATUM) %in% 3:5 ~ "Spring",
                                       month(MESS_DATUM) %in% 6:8 ~ "Summer", TRUE ~ "Autumn"),
                    season = factor(season, levels = c("Winter", "Spring", "Summer", "Autumn")))
table(df$RSK > 0, df$season) %>% prop.table(margin = 2)   # wet vs. dry by season
```
Typical findings to write: temperature follows a clear **annual cycle**; precipitation is **right-skewed** with many 0-mm days and a few extremes; sunshine is bounded below by 0 and depends on the season; sunshine and temperature correlate positively (mostly through the season, a confounder).

---

## 6. Tidy data and the tidyverse

> [!definition] Tidy data (Wickham)
> A dataset is **tidy** iff (1) each **variable** is a **column**, (2) each **observation** is a **row**, (3) each type of observational unit is a **table**.
> Messy patterns: one variable spread across several columns (years as column names), one observation over several rows, several variables in one column ("745/19987086").

^def-tidy-data-wickham

| Task | Function | Example |
|---|---|---|
| read CSV (`,` separated) | `read_csv()` | `read_csv("data.csv")` |
| read European CSV (`;` separator, `,` decimal) | `read_csv2()` | `read_csv2("data.csv")` |
| columns that are values → rows | `pivot_longer()` | `pivot_longer(cols = c("1999", "2000"), names_to = "year", values_to = "cases")` |
| key/value rows → columns | `pivot_wider()` | `pivot_wider(names_from = type, values_from = count)` |
| one column holds two variables | `separate()` | `separate(rate, into = c("cases", "population"), sep = "/")` |
| pick rows | `filter()` | `filter(cyl == 4, mpg > 25)` |
| pick columns | `select()` | `select(mpg, wt)`, `select(-eor)` |
| sort | `arrange()` | `arrange(desc(mpg))` |
| new / changed variable | `mutate()` | `mutate(kpl = mpg * 0.425)` |
| aggregate | `group_by()` + `summarise()` | `group_by(cyl) %>% summarise(m = mean(mpg))` |
| combine tables | `left_join()`, `inner_join()`, `right_join()`, `full_join()` | `left_join(y, by = "key")` |

The pipe `x %>% f(y)` means `f(x, y)`: read it as "then". Base R has `|>` with the same idea.
Joins work like SQL joins: a `left_join` keeps all rows of the left table (NA where there is no match); a key that is not unique in the right table **duplicates** rows.

> [!example]- Mini example: from messy to tidy to summary
> ```r
> library(tidyr); library(dplyr)
> table1 <- tibble(country = c("A", "B"), `1999` = c(745, 37737), `2000` = c(2666, 80488))
> long <- table1 %>% pivot_longer(cols = c("1999", "2000"), names_to = "year", values_to = "cases")
> long %>% group_by(country) %>% summarise(total = sum(cases), mean = mean(cases))
> long %>% pivot_wider(names_from = year, values_from = cases)        # back to the wide form
> ```

---

## ✍️ Practice (answers hidden)

> [!question]- 1. $r = 0.02$ for $x$ and $y = x^2$ with $x$ symmetric around 0. Is there "no relationship"?
> No. There is a perfect **nonlinear** relationship; Pearson only measures **linear** association. Always look at the scatterplot.

> [!question]- 2. You convert temperatures from °C to °F. What happens to the covariance with ice-cream sales, and to r?
> $F = 1.8C + 32$: covariance is multiplied by **1.8**, $r$ is **unchanged**.

> [!question]- 3. When is Spearman preferable to Pearson? Give two situations.
> Ordinal data (ranks, grades); monotone but curved relationships; strong outliers.

> [!question]- 4. Table: smokers 30 with disease, 70 without; non-smokers 10 with, 190 without. Compute RR and OR of disease for smokers and interpret.
> Risks 0.30 and 0.05 $\Rightarrow$ **$\text{RR} = 6$**. Odds $30/70 = 0.4286$ and $10/190 = 0.0526 \Rightarrow$ **$\text{OR} = 8.14$**. Smokers were 6 times as likely to have the disease; their odds were about 8 times as high.

> [!question]- 5. Expected count for the cell (row total 40, column total 25, $n = 100$)?
> $40 \cdot 25 / 100 =$ **10**.

> [!question]- 6. Why does `chisq.test()` give a slightly different statistic than your hand formula for a $2 \times 2$ table?
> R applies **Yates' continuity correction** for $2 \times 2$ tables by default. Use `correct = FALSE` for the plain formula.

> [!question]- 7. In R, give the code for the survival proportion by passenger class, as percentages rounded to 1 decimal.
> `round(100 * prop.table(margin.table(Titanic, c(1, 4)), margin = 1), 1)` (1st 62.5, 2nd 41.4, 3rd 25.2, Crew 24.0 % "Yes").

> [!question]- 8. After `drop_na()` your DWD data has 40 rows instead of 550. What probably happened and what do you do?
> A column that is almost always empty (e.g. snow depth SHK_TAG) made every row "incomplete". Check `colSums(is.na(df))`, then drop NAs only in the variables you analyse (`drop_na(TMK, RSK)`) or use `na.rm = TRUE`.

> [!question]- 9. Write a pipeline that gives, for mpg, the mean highway mileage per class, sorted from best to worst.
> `mpg %>% group_by(class) %>% summarise(hwy = mean(hwy)) %>% arrange(desc(hwy))`.

## ✅ Can I…?
- [ ] describe a scatterplot (direction, form, strength, outliers, groups)
- [ ] compute and interpret covariance, Pearson $r$ and Spearman $\rho$, and know when $r$ misleads
- [ ] spot Simpson's paradox by colouring by a group
- [ ] build a contingency table from `Titanic` with `margin.table`, add margins and row proportions
- [ ] compute expected counts and $\chi^2$, and explain R's Yates correction
- [ ] compute RR and OR with the right orientation and write the interpretation sentence
- [ ] run the DWD workflow: import, dictionary, cleaning (−999, dates, NAs), plots, summaries
- [ ] explain tidy data and use pivot_longer / pivot_wider / separate and the dplyr verbs and joins

## 🔗 Sources
Lecture notes Part 2, sections 10–15 (scatterplots §10, correlation §11, contingency tables §12, RR / OR §13, DWD example workflow §14, tidyverse §15) · Ex05 [Ex05_DWD_Data.pdf](file:///C:/Users/hongp/OneDrive/Desktop/WS2627/Statistics/Ex/Week6/Ex05_DWD_Data.pdf) · Previous: [[ST 04 Describing One Variable]] · R help: [[ST R Cookbook]] · Exam practice: [[ST Timed Tasks]] · Plan: [[00 Statistics Plan]]
