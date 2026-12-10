---
title: Two Variables, Contingency Tables and Data Workflow (explained from zero)
aliases:
  - ST 05 Clueless
course: Statistics
code: ST 05
type: clueless
companion-to: "[[ST 05 Two Variables, Contingency Tables and Data Workflow]]"
assumes: ST 01–04, original and Clueless versions
up: "[[00 Statistics Plan]]"
prev: "[[ST 04 Describing One Variable - Clueless]]"
next:
tags:
  - st
  - clueless
---

# ST 05 — Two Variables, Contingency Tables and Data Workflow, explained from zero

> [!abstract] How to use this note
> **Companion to:** [[ST 05 Two Variables, Contingency Tables and Data Workflow]]
> **Assumes you know:** ST 01–04, especially:
> - ST 04: the datasets, `ggplot`, `dplyr` pipes, NA handling, mean, sd, quantiles;
> - [[ST 03 Expectation, Limit Theorems and Monte Carlo#2. Variance, covariance, correlation|ST 03 §2]]: covariance and correlation for random variables.
>
> 1. Read **[[#0. New tools for this lecture|§0]]** first: new notation (dots in subscripts, ranks, odds), new R table commands, and what the "tidyverse" is.
> 2. Then go section by section; the numbers match the original. (The exercise boxes say "section 10", "section 11", …: those are the **lecture PDF's** section numbers.)
> 3. Unknown word? See the **📖 Mini-dictionary** at the bottom.
>
> Previous: [[ST 04 Describing One Variable - Clueless]] · This is the last Statistics companion.

---

## 0. New tools for this lecture

### 0.1 Two variables at once
- **Bivariate** data: each observation carries **two** values, a pair $(x_i, y_i)$. Example: a car's weight and its fuel economy.
- **Association** (or relationship): knowing one value tells you something about the other.

### 0.2 Notation

| Symbol | Read it as | Meaning |
|---|---|---|
| $s_{xy}$ | "s x y" | the sample covariance of x and y ([[#2. Covariance and correlation\|§2]]) |
| $s_x$, $s_y$ | | the standard deviations of x and of y ([[ST 04 Describing One Variable#5. Measures of variability (spread)\|ST 04 §5]]) |
| $r_{xy}$ | "r" | Pearson's correlation ([[#2. Covariance and correlation\|§2]]) |
| $\rho$ | rho | Spearman's rank correlation ([[#2. Covariance and correlation\|§2]]) |
| $f_{ij}$ | "f i j" | the count in row $i$, column $j$ of a table ([[#3. Contingency tables\|§3]]) |
| $f_{i\cdot}$ | "f i dot" | the **total of row** $i$. A dot means "added up over this position" |
| $f_{\cdot j}$ | "f dot j" | the **total of column** $j$ |
| $f_{\cdot\cdot}$ | "f dot dot" | the grand total, $n$ |
| $e_{ij}$ | | the **expected** count in cell $(i, j)$ ([[#3. Contingency tables\|§3]]) |
| $\chi^2$ | chi-squared | a distance from "no association" ([[#3. Contingency tables\|§3]]) |
| RR, OR | | relative risk, odds ratio ([[#4. Relative risk and odds ratio (2 × 2 tables)\|§4]]) |

### 0.3 Ranks
- The **rank** of a value is its position when the data are sorted: the smallest gets rank 1, the next rank 2, and so on.
- Ties share the average rank: the ranks of (10, 30, 20, 20) are 1, 4, 2.5, 2.5.
- R: `rank(x)`.

### 0.4 Probability vs. odds
- **Probability** (risk) = event / **all**: 2 sick out of 10 → 0.2.
- **Odds** = event : **no event**: 2 sick to 8 healthy → $\frac28 = 0.25$ ("1 to 4").
- The two are close when the event is rare (1 in 100: probability 0.01, odds $\frac{1}{99} \approx 0.0101$), and far apart when it's common (8 in 10: probability 0.8, odds 4).

### 0.5 Monotone
- A relationship is **monotone** if y always goes **up** (or always goes **down**) as x grows, though not necessarily along a straight line.
- $y = x^3$ is monotone; $y = x^2$ on $[-1, 1]$ is not (down, then up).

### 0.6 New R commands

| Command | What it does |
|---|---|
| `geom_point(alpha = 0.6)` | scatterplot points, slightly transparent (overlaps show darker) |
| `cov(x, y)`, `cor(x, y)` | covariance, Pearson correlation |
| `cor(x, y, method = "spearman")` | Spearman's correlation |
| `cor(x, y, use = "complete.obs")` | ignore pairs with a missing value |
| `margin.table(T, c(2, 4))` | from a many-dimensional table, keep only dimensions 2 and 4, adding up over the rest |
| `prop.table(tab, margin = 1)` | shares **within each row** (`margin = 2`: within each column) |
| `addmargins(tab)` | add row and column totals |
| `outer(a, b)` | the table of all products $a_i \cdot b_j$ |
| `chisq.test(tab)` | the $\chi^2$ calculation: `$expected` = the expected counts, `$statistic` = the $\chi^2$ value |
| `fisher.test(tab)$estimate` | an odds ratio computed by Fisher's method ([[#4. Relative risk and odds ratio (2 × 2 tables)\|§4]]) |
| `matrix(c(…), nrow = 2, byrow = TRUE)` | a 2-row table, filled row by row |
| `f[1, 2]`, `f[1, ]` | the cell in row 1, column 2; all of row 1 |
| `as.data.frame(tab)` | a table turned into a dataset with one row per cell and a `Freq` (count) column |
| `geom_col(position = "fill")` | bars of given heights, stacked and stretched to 100 % |
| `unname(x)` | drop the label from a value |

### 0.7 The tidyverse
- The **tidyverse** is a family of R packages that share one style:
  - `dplyr`: manipulating tables;
  - `tidyr`: reshaping tables;
  - `ggplot2`: plots;
  - `readr`: reading files (`read_csv`);
  - `lubridate`: dates.
- [[#6. Tidy data and the tidyverse|§6]] lists the main functions.
- A **tibble** is the tidyverse's version of a data frame (a dataset table).

---

## The opening boxes, decoded
- **Big picture:** with two variables, the question is: **are they related, and how strongly?**
  - Two **numerical** variables → a **scatterplot**, then a number ([[#1. Scatterplots|§1–2]]):
    - **covariance / Pearson's r** for straight-line association;
    - **Spearman's ρ** for monotone association.
  - Two **categorical** variables ([[#3. Contingency tables|§3–4]]):
    - a **contingency table** (counts for every combination) and its **row proportions**;
    - observed vs. **expected** counts ($\chi^2$);
    - for a 2 × 2 table, the **relative risk** and **odds ratio**.
  - Real data must first be **obtained, understood, cleaned and reshaped** ([[#5. The DWD data workflow (Ex05)|§5–6]]). Doing that in code makes it **reproducible**: anyone can rerun the chain obtain → understand → clean → visualise → interpret and get the same result.
- **Exam focus:**
  - scatterplot + r + **one interpretation sentence** (direction, strength, straight or curved, outliers);
  - when to use Pearson vs. Spearman, and the fact that $r = 0$ does **not** mean "no relationship";
  - the table commands, expected counts, `chisq.test()`;
  - RR and OR **the right way round** (which row is the group of interest, which column is the event), with a sentence;
  - data-cleaning traps: missing-value codes, dates, dropping too many rows.

---

## 1. Scatterplots
- Each observation is a pair $(x_i, y_i)$, drawn as a **dot**. Describe five things:
  - **direction**: positive (rising to the right) or negative (falling to the right);
  - **form**: straight (linear) or curved;
  - **strength**: tight around a line or curve, or loose;
  - **clusters**: separate groups of dots;
  - **outliers**: dots far from the rest.
- The example: highway vs. city mileage (`mpg`) is clearly positive and nearly straight. Cars that are economical in the city are economical on the highway too.

**The exercise, decoded** (mtcars: weight vs. mpg; `wt` is in **1000 lbs**, i.e. thousands of pounds, and 1 lb ≈ 0.45 kg):
- **strong negative**, roughly straight, slightly curved: heavier cars travel fewer miles per gallon;
- possible outliers: three very heavy luxury cars (Cadillac, Lincoln, Chrysler Imperial, all above 5000 lb), and two light, very economical cars (Toyota Corolla, Fiat 128) at the top left.

---

## 2. Covariance and correlation
These are the **data versions** of [[ST 03 Expectation, Limit Theorems and Monte Carlo#2. Variance, covariance, correlation|ST 03 §2]]'s covariance and correlation.

### Covariance
$$s_{xy} = \frac{1}{n - 1}\sum (x_i - \bar x)(y_i - \bar y)$$
- For each point, multiply "how far x is from its mean" by "how far y is from its mean".
  - Points up-right or down-left of the centre give **positive** products.
  - Points up-left or down-right give **negative** ones.
  - The (adjusted) average of these products is the covariance.
- Its **sign** gives the direction. Its **size** depends on the units (kilograms instead of pounds change it), so it's hard to interpret on its own. For mtcars it's −5.117, in "1000 lbs × mpg".

### Pearson correlation
$$r_{xy} = \frac{s_{xy}}{s_x\,s_y}$$
- Dividing by both standard deviations removes the units, so $r$ always lies between −1 and +1.
- $r = \pm 1$: all points lie exactly on a straight line (rising or falling).
- $r = 0$: **no straight-line** relationship. A perfect U-shape (a parabola) can have $r = 0$!
- $r$ is unchanged if you convert units (any $a + bx$ with $b > 0$, such as °C → °F); a negative $b$ only flips the sign.
- **Correlation is not causation:** two things moving together doesn't mean one causes the other (both may follow a third).
- $r$ is **sensitive to outliers**: one extreme point can make or break it.
- mtcars: $r = -0.868$, a **strong negative linear** association. The model sentence: "There is a strong negative linear association between weight and fuel economy (r = −0.87): heavier cars tend to have lower mpg."

### Spearman's rank correlation
- $\rho$ is Pearson's $r$ computed on the **ranks** ([[#0.3 Ranks|§0.3]]) instead of the values.
- Use it for:
  - **ordinal** data (grades);
  - **monotone but curved** relationships;
  - data with **extreme outliers**. Ranks tame them: the largest value is just "rank n", however huge it is.
- $\rho = 1$ ⟺ y always increases when x does (perfectly monotone).
- R: `cor(x, y, method = "spearman")` equals `cor(rank(x), rank(y))`. For mtcars it's −0.886.

**The penguin exercise, decoded: Simpson's paradox**
1. Bill length vs. bill depth for the 342 penguins with both values: Pearson −0.235, Spearman −0.222 (questions 1–2). Weakly **negative**: longer bills seem to be shallower.
2. "Correlation detects nonlinear relationships" → **false** (question 3). Pearson sees only straight-line patterns and Spearman only monotone ones; neither catches a U-shape.
3. The ranked scatterplot (question 4) plots ranks instead of values. `na.omit(penguins[, c(…)])` first keeps three columns, then drops the rows with gaps.
4. Pearson ≈ Spearman (question 5), so there are no strong outliers or curvature.

- **The trap:** **within each species**, the correlation is clearly **positive** (0.39, 0.65, 0.64): longer bills **are** deeper.
  - The overall negative value comes from **mixing** the species. Gentoo penguins have long but shallow bills, so pooling them with the others tilts the overall cloud downwards.
  - This reversal is **Simpson's paradox**: a trend in every group can vanish or flip when the groups are combined.
  - The fix: colour the dots by group (`colour = species` inside `aes`), and **always check for a grouping variable**.

---

## 3. Contingency tables
- A **contingency table** counts the observations for **every combination** of two categorical variables. $f_{ij}$ = how many are in category $i$ of variable 1 **and** category $j$ of variable 2.
- **Margins** are the totals written at the edges: row totals $f_{i\cdot}$, column totals $f_{\cdot j}$, and the grand total $f_{\cdot\cdot} = n$ ([[#0.2 Notation|§0.2]]).
- **To compare groups, use row proportions** $f_{ij}/f_{i\cdot}$, not raw counts. There were far more men than women aboard, so raw counts mislead.
- `Titanic` has four dimensions, numbered 1 Class, 2 Sex, 3 Age, 4 Survived. `margin.table(Titanic, c(2, 4))` keeps Sex × Survived and adds up over class and age.

**The Titanic sex table, decoded:**
- Counts: 1364 men died and 367 survived; 126 women died and 344 survived.
- Totals (from `addmargins`): 1731 men and 470 women; 1490 died and 711 survived; 2201 in all.
- Row proportions: $\frac{367}{1731} \approx 21\,\%$ of men survived, against $\frac{344}{470} \approx 73\,\%$ of women ("women and children first").
- The plot:
  - `as.data.frame(tab)` makes one row per cell;
  - `geom_col(position = "fill")` stacks survived/died within each sex and stretches each bar to 100 % (a **filled bar chart**), so the bars compare **shares**.

### Expected counts and $\chi^2$
- **If the two variables were unrelated (independent)**, survival would be the same share in every row. Overall, $\frac{1490}{2201}$ of people died, so you'd expect that share of the 1731 men to die. In general:
$$e_{ij} = \frac{f_{i\cdot} \cdot f_{\cdot j}}{f_{\cdot\cdot}} = \frac{\text{row total} \times \text{column total}}{\text{grand total}}$$
  For men who died, that's $\frac{1731 \times 1490}{2201} \approx 1171.8$ expected, versus **1364** observed.
- **The $\chi^2$ statistic** adds up the squared gaps between observed and expected counts, each scaled by the expected count:
$$\chi^2 = \sum \frac{(f_{ij} - e_{ij})^2}{e_{ij}}$$
  - 0 = exactly as expected under independence; large = strong association.
  - Whether it's "large enough" to rule out chance needs a formal **test** (Part 3).
- **R:**
  - `outer(rowSums(tab), colSums(tab)) / sum(tab)` builds all the expected counts at once (every row total × every column total ÷ the grand total);
  - `chisq.test(tab)$expected` gives the same.
- ⚠️ For **2 × 2** tables, `chisq.test` applies **Yates' continuity correction** by default: it shrinks each gap $\lvert f - e \rvert$ by 0.5 before squaring, like ST 03's continuity correction. That gives 454.50 instead of the plain formula's 456.87. `correct = FALSE` switches it off.

**The class exercise, decoded:**
- Survival by class: 1st 62.5 %, 2nd 41.4 %, 3rd 25.2 %, crew 24.0 %.
- Expected counts under independence: for example, 1st class "Yes" expects $\frac{325 \times 711}{2201} \approx 105.0$, but 203 survived.
- $\chi^2 = 190.40$ with **df** $= (4 - 1)(2 - 1) = 3$.
  - That's (rows − 1) × (columns − 1): the number of cells you can fill freely once the totals are fixed (the degrees of freedom of [[ST 03 Expectation, Limit Theorems and Monte Carlo#8. Normal distribution theory (basis for Part 3)|ST 03 §8]]).
  - There's no Yates correction here, because the table is bigger than 2 × 2.
- Interpretation: first class survived far more often than independence predicts; third class and crew less.

---

## 4. Relative risk and odds ratio (2 × 2 tables)
Put the **group of interest in row 1** and the **event in column 1**:

| | event | no event |
|---|---|---|
| group 1 | $f_{11}$ | $f_{12}$ |
| group 2 | $f_{21}$ | $f_{22}$ |

- **Relative risk** = how many times as **likely** the event is in group 1:
$$\text{RR} = \frac{f_{11}/f_{1\cdot}}{f_{21}/f_{2\cdot}} = \frac{\text{risk in group 1}}{\text{risk in group 2}}$$
- **Odds ratio** = how many times as large the **odds** ([[#0.4 Probability vs. odds|§0.4]]) are in group 1:
$$\text{OR} = \frac{f_{11}/f_{12}}{f_{21}/f_{22}} = \frac{f_{11}\,f_{22}}{f_{12}\,f_{21}}$$
  The second form is the "**cross-product**": multiply the two diagonal cells, then divide by the product of the other two.
- **Reading them:** 1 = no association; above 1 = the event is more likely in group 1; below 1 = less likely ("protective").
- **Orientation matters:**
  - swapping the two rows **or** the two columns turns OR into $\frac{1}{\text{OR}}$; swapping **both** leaves it unchanged;
  - RR changes when you swap the columns: the risk of the event and the risk of the non-event are different questions.
- OR ≈ RR **only when the event is rare** in both groups ([[#0.4 Probability vs. odds|§0.4]]: for rare events, odds ≈ probability).

**The examples, decoded:**
- **The notes' matrix** (34, 66 / 22, 118):
  - OR $= \frac{34 \times 118}{66 \times 22} \approx 2.763$, and RR $= \frac{34/100}{22/140} \approx 2.16$.
  - `fisher.test(mat)$estimate` gives **2.751**. Fisher's function estimates the OR by a different method (a "conditional maximum likelihood" estimate), so it differs slightly from the simple cross-product. Don't be surprised by the mismatch.
- **Titanic** (rows Male, Female; columns No = died, Yes = survived). So the "event" in column 1 is **dying**.
  - OR $= \frac{1364 \times 344}{367 \times 126} \approx 10.15$. The sentence: "**The odds of dying for a man were about 10 times the odds of dying for a woman.**" Equivalently (swapping both rows and columns): a woman's odds of surviving were 10 times a man's.
  - RR of dying, men vs. women $= \frac{0.788}{0.268} \approx 2.94$: men were almost 3 times as likely to die.
  - RR of surviving, women vs. men $= \frac{0.732}{0.212} \approx 3.45$.
  - OR (10.1) is far bigger than RR (2.9) because dying was **not rare** ([[#0.4 Probability vs. odds|§0.4]]).
  - The R code reads the four cells with `f[1,1]` and so on, and applies the formulas. `sum(f[1, ])` is row 1's total.

---

## 5. The DWD data workflow (Ex05)
**DWD** = Deutscher Wetterdienst, Germany's national weather service. It publishes daily measurements from its weather stations; the lab analyses one station (number 1420).

**The five steps, decoded:**
1. **Get the data.**
   - With the `rdwd` package:
     - `selectDWD(id = 1420, res = "daily", var = "kl", per = "recent")` picks the file: station 1420, daily values, "kl" = the standard climate variables, "recent" = the latest period;
     - `dataDWD` downloads it, and `readDWD` reads it into a table.
   - Or download the ZIP by hand and read the text file `produkt_klima_tag_….txt` (German for "climate product, daily") with `read_delim(…, delim = ";")`, because its columns are separated by semicolons.
   - **Write down** where the data came from and which station, or nobody can check or repeat your work.
2. **Understand.**
   - `str(df)` shows each column's type and first values; `head(df)` shows the first rows; `names(df)` lists the columns.
   - Then build a **variable dictionary**: what each column means, with its unit.
3. **Clean.** Remove the `eor` column, handle missing values, and convert the date (see the traps below).
4. **Visualise.** A time series (values over time), histograms, boxplots by month or season, scatterplots.
5. **Summarise and interpret.** Name the variable, unit, time period and any definition in every sentence ("mean daily temperature in °C, May 2024–…").

**The variable dictionary, decoded:** the column names are German abbreviations.

| Column | Meaning |
|---|---|
| MESS_DATUM | "measurement date" |
| QN_3, QN_4 | quality codes |
| TMK, TXK, TNK | mean, maximum and minimum temperature (°C) |
| TGK | minimum temperature 5 cm above the ground |
| RSK | precipitation (rain or snow) in mm; 1 mm = 1 litre of water per square metre |
| RSKF | the form of precipitation, as a code |
| SDK | hours of sunshine |
| FX, FM | strongest gust and mean wind speed, in metres per second |
| NM | cloud cover, in **eighths** of the sky |
| VPM, PM | vapour pressure and air pressure, in **hPa** (hectopascals, the usual unit for air pressure: about 1013 at sea level) |
| UPM | relative humidity (%) |
| SHK_TAG | snow depth (cm) |
| eor | "end of record": a technical marker with no data. **Remove it** |

**The cleaning traps, decoded:**
- **Missing values are coded as −999** in the raw files.
  - If you don't tell R (with `na = "-999"` in `read_delim`), a "−999 °C" day gets averaged in and ruins every mean. (`trim_ws = TRUE` also strips stray spaces.)
  - `readDWD` does this conversion for you.
- **Dates:** a raw date like 20240501 is stored as a plain **number**.
  - `as.Date(20240501)` reads it as "20 240 501 days after 1 January 1970": a date tens of thousands of years in the future.
  - Instead use `lubridate::ymd(MESS_DATUM)` ("year-month-day"), or `as.Date(as.character(MESS_DATUM), format = "%Y%m%d")` (`%Y` = 4-digit year, `%m` = month, `%d` = day).
  - After `readDWD`, the column is already a date-time, so a plain `as.Date()` is fine there.
- **`drop_na()` on all columns** throws away every day on which **any** column is missing. Snow depth is missing on most days, so almost everything disappears. Instead:
  - count the missing values per column first: `colSums(is.na(df))` (`is.na` marks missing values as TRUE, and `colSums` counts them per column);
  - compare `nrow` before and after;
  - drop only for the variables you analyse, with `drop_na(TMK, RSK, SDK)`, or use `na.rm = TRUE`.

**The R code, decoded line by line:**
- `select(-eor)` = keep all columns except `eor`.
- `mutate(MESS_DATUM = as.Date(MESS_DATUM))` = replace the date column by a cleaned version.
- `geom_line()` = connect the dots: a time series.
- `summarise(across(c(TMK, RSK, SDK, FX), list(mean = ~mean(.x, na.rm = TRUE), …)))` = compute the mean, median, sd, min and max of **each** of four columns in one go.
  - `across` = "for each of these columns";
  - `~mean(.x, …)` is a short way to write a small function, where `.x` stands for "the current column".
- `mean(df$RSK > 0, na.rm = TRUE)` = the share of **rainy days**, defined as precipitation above 0 mm (the TRUE/FALSE trick).
- `slice_max(TXK, n = 1)` = the row with the highest maximum temperature.
- `df[which.max(df$FX), c(…)]` = the row with the strongest gust, showing two columns.
- `geom_smooth(method = "lm")` = add the best-fitting straight line (a **linear model**).
- `case_when(… ~ "Winter", …, TRUE ~ "Autumn")` = a chain of if-then rules: months 12, 1, 2 → Winter; 3–5 → Spring; 6–8 → Summer; everything else (`TRUE`) → Autumn.
  - `%in%` = "is one of"; `month()` extracts the month number.
- `factor(season, levels = c("Winter", …))` fixes the order of the seasons (otherwise R sorts them alphabetically).
- `table(df$RSK > 0, df$season) %>% prop.table(margin = 2)` = for each season, the shares of dry and wet days (proportions **within columns**).

**Typical findings, decoded:**
- temperature follows a clear **annual cycle**: up in summer, down in winter;
- precipitation is **right-skewed**: many 0-mm days and a few extreme ones ([[ST 04 Describing One Variable#7. Mean, median, mode and skewness|ST 04 §7]]);
- sunshine can't go below 0, and depends on the season;
- sunshine and temperature correlate positively, but mostly **through the season**: summer brings both. A third variable that drives both like this is a **confounder**.

---

## 6. Tidy data and the tidyverse
- **Tidy data** (rules by **Hadley Wickham**, who created the tidyverse) means all three of these hold:
  1. each **variable** is a **column**;
  2. each **observation** is a **row**;
  3. each kind of observed thing has its **own table**.
- **Messy patterns** that break the rules:
  - one variable spread over several columns, such as years as column names (a column "1999" and a column "2000", both holding case counts);
  - one observation spread over several rows;
  - two variables crammed into one column: "745/19987086" = cases / population.

**The function table, decoded:**

| Function | Plain meaning | The example in words |
|---|---|---|
| `read_csv()` | read a comma-separated file | |
| `read_csv2()` | read a European file (`;` between columns, `,` as the decimal point) | |
| `pivot_longer()` | make a table **longer**: turn columns that are really values into rows | columns "1999" and "2000" become a `year` column and a `cases` column |
| `pivot_wider()` | make it **wider**: the reverse | one new column per `type`, filled from `count` |
| `separate()` | split one column into two | "745/19987086" → `cases` = 745, `population` = 19987086 |
| `filter()` | keep the **rows** that satisfy a condition | 4-cylinder cars with mpg above 25 |
| `select()` | keep **columns** (or drop them, with `-`) | |
| `arrange()` | sort rows; `desc()` = largest first | |
| `mutate()` | add or change a column | `kpl = mpg * 0.425`: km per litre from miles per gallon |
| `group_by()` + `summarise()` | one summary row per group | the mean mpg per number of cylinders |
| `left_join()`, `inner_join()`, `right_join()`, `full_join()` | combine two tables through a shared **key** column | see below |

- **The pipe:** `x %>% f(y)` means `f(x, y)`; read it as "and then". Base R's `|>` does the same.
- **Joins** match up the rows of two tables that share a key (like a country code). (If you've read the DB notes: these are SQL's joins.)
  - `left_join` keeps **every** row of the left table and attaches the matching columns from the right one, with NA where nothing matches;
  - `inner_join` keeps only the rows that match in **both** tables;
  - `right_join` is the mirror image of `left_join`; `full_join` keeps everything from both;
  - ⚠️ if a key appears **twice** in the right table, the matching left row is **duplicated**.

**The mini example, decoded:**
- `tibble(…)` builds a small messy table with the columns `country`, `1999` and `2000`: years as columns. In R, the year names need backticks, because a column name normally can't start with a digit.
- `pivot_longer(cols = c("1999", "2000"), names_to = "year", values_to = "cases")` → one row per country **and** year, with a `year` column and a `cases` column: tidy.
- `group_by(country) %>% summarise(total = sum(cases), mean = mean(cases))` → each country's total and average.
- `pivot_wider(names_from = year, values_from = cases)` turns it back into the wide form.

---

## ✍️ The practice questions, decoded
1. $y = x^2$ with $x$ symmetric around 0 gives $r \approx 0$, yet y is **completely** determined by x. It's a perfect **curved** relationship that Pearson can't see. Look at the scatterplot.
2. °C → °F is $F = 1.8C + 32$. The covariance is multiplied by 1.8 (it has units); $r$ is unchanged (it doesn't).
3. Spearman wins for ordinal data, for monotone-but-curved relationships, and when there are strong outliers ([[#2. Covariance and correlation|§2]]).
4. Smokers: risk $\frac{30}{100} = 0.30$ and odds $\frac{30}{70}$. Non-smokers: risk $\frac{10}{200} = 0.05$ and odds $\frac{10}{190}$.
   - RR $= \frac{0.30}{0.05} = 6$, and OR $= \frac{30/70}{10/190} \approx 8.14$.
   - Smokers were 6 times as likely to have the disease, and their odds were about 8 times as high.
5. The expected count is $\frac{40 \times 25}{100} = 10$.
6. Yates' correction is on by default for 2 × 2 tables ([[#3. Contingency tables|§3]]); `correct = FALSE` gives the plain formula.
7. `margin.table(Titanic, c(1, 4))` = class × survival; `prop.table(…, margin = 1)` = the shares within each class; `100 *` = percentages; `round(…, 1)` = one decimal.
8. Probably a nearly-always-empty column (snow depth) made almost every row "incomplete", so `drop_na()` deleted them. Check `colSums(is.na(df))`, then drop only for the variables you analyse.
9. Take `mpg`, group by vehicle `class`, average the highway mileage, then sort from best to worst (`desc`).

## ✅ The "Can I…?" list, decoded

| Item | Section |
|---|---|
| describe a scatterplot | [[#1. Scatterplots\|§1]] |
| covariance, Pearson, Spearman, when $r$ misleads | [[#2. Covariance and correlation\|§2]] |
| Simpson's paradox | [[#2. Covariance and correlation\|§2]] (penguins) |
| contingency tables with `margin.table`, margins, row proportions | [[#3. Contingency tables\|§3]] |
| expected counts, $\chi^2$, Yates | [[#3. Contingency tables\|§3]] |
| RR and OR, orientation, the sentence | [[#4. Relative risk and odds ratio (2 × 2 tables)\|§4]] |
| the DWD workflow | [[#5. The DWD data workflow (Ex05)\|§5]] |
| tidy data, pivots, `separate`, the dplyr verbs, joins | [[#6. Tidy data and the tidyverse\|§6]] |

---

## 📖 Mini-dictionary

| Term | Plain meaning |
|---|---|
| $f_{ij}$, $f_{i\cdot}$, $f_{\cdot j}$, $f_{\cdot\cdot}$ | cell count; row total; column total; grand total |
| $e_{ij}$ | the expected count if the variables were unrelated |
| $\chi^2$ statistic | the total scaled gap between observed and expected counts |
| Association | knowing one variable tells you about the other |
| Bivariate | two variables per observation |
| Confounder | a third variable that drives both |
| Contingency table | counts for every combination of two categorical variables |
| Correlation is not causation | moving together ≠ one causing the other |
| Covariance $s_{xy}$ | the direction of joint movement (unit-dependent) |
| Cross-product | $f_{11} f_{22} / (f_{12} f_{21})$, the OR |
| df of a table | (rows − 1) × (columns − 1) |
| DWD | Deutscher Wetterdienst, Germany's weather service |
| Filled bar chart | stacked bars stretched to 100 % |
| Fisher's estimate | an OR computed by a slightly different method |
| hPa | hectopascal, the unit of air pressure |
| Join (left/inner/right/full) | combine tables through a key |
| Margins | row and column totals |
| Monotone | always up (or always down) |
| Odds | event : no event |
| Odds ratio (OR) | the ratio of the two groups' odds |
| Pearson's $r$ | straight-line association, from −1 to 1 |
| Rank | position in sorted order |
| Relative risk (RR) | the ratio of the two groups' risks |
| Reproducible | anyone can rerun your steps and get the same result |
| Row proportions | shares within each row |
| Scatterplot | one dot per $(x, y)$ pair |
| Simpson's paradox | a trend inside groups that flips when the groups are pooled |
| Spearman's $\rho$ | Pearson on the ranks: monotone association |
| Tidy data | variable = column, observation = row, one table per kind of thing |
| Tidyverse, tibble | R's package family with one style; its data-frame type |
| Variable dictionary | a list of columns with their meanings and units |
| Yates' correction | R's default 0.5 adjustment for 2 × 2 tables |
| `across`, `~ .x` | apply to several columns; a short function, `.x` = the column |
| `case_when` | a chain of if-then rules |
| `drop_na`, `colSums(is.na(df))` | drop rows with gaps; count the gaps per column |
| `margin.table`, `prop.table(…, margin = 1)` | collapse a table; shares within rows |
| `pivot_longer`, `pivot_wider`, `separate` | reshape long; reshape wide; split a column |
| `ymd`, `as.Date(…, format = "%Y%m%d")` | turn 20240501-style values into dates |

---
➡️ Now open [[ST 05 Two Variables, Contingency Tables and Data Workflow]] and read it from the top. This was the last Statistics companion.
