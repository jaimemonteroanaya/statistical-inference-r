# Statistical Inference in R

Two **R** projects from the *Statistical Inference* course: one draws a well-designed sample, the other uses a sample to judge claims about a population.

| | Project | Methods | Data |
|---|---|---|---|
| 1 | [Stratified sampling of university admission grades](#1-stratified-sampling-of-university-admission-grades) | Proportional stratified sampling with replacement, descriptive statistics by stratum | Real, anonymised open data from UAM (2022-23) |
| 2 | [Confidence intervals on salaries](#2-confidence-intervals-on-salaries) | 95% confidence intervals for a mean, a proportion and a difference of means | Synthetic data provided in class |

---

## 1. Stratified sampling of university admission grades

**Question:** how do admission grades vary across the 12 schools (*centros*) of Universidad Autónoma de Madrid?

**What the script does** ([`01_stratified_sampling.R`](src/01_stratified_sampling.R)):
1. Cleans the data: removes records without grade or school, sorts by school and adds a unique ID (6,834 students remain).
2. Gives each school a share of the 150-student sample proportional to its size, with at least one student per school so none is left out.
3. Draws the sample with `strata()` from the `sampling` package (simple random sampling with replacement within each stratum). Rounding plus the one-student minimum gives 151 students in total.
4. Computes mean, standard deviation, minimum and maximum of the admission grade in each school, and plots boxplots, histograms and density curves.

| Stratum | School | n | Mean | SD |
|---|---|---|---|---|
| 5 | Facultad de Medicina | 9 | 12.35 | 2.09 |
| 11 | Escuela Politécnica Superior | 7 | 12.16 | 1.15 |
| 3 | Facultad de Derecho | 23 | 12.04 | 0.88 |
| 8 | Facultad de Psicología | 7 | 11.84 | 1.08 |
| 1 | Facultad de Ciencias | 25 | 11.83 | 1.24 |
| 7 | E.U. de Enfermería Jiménez Díaz | 3 | 11.52 | 0.64 |
| 2 | Facultad de Ciencias Económicas y Empresariales | 21 | 10.89 | 1.34 |
| 12 | Facultad de Formación de Profesorado y Educación | 16 | 10.87 | 1.21 |
| 4 | Facultad de Filosofía y Letras | 25 | 10.23 | 2.24 |
| 10 | E.U. de Enfermería Cruz Roja | 2 | 8.37 | 3.92 |
| 6 | C.S.E.U. La Salle | 12 | 7.66 | 1.75 |
| 9 | E.U. de Fisioterapia de la ONCE | 1 | 5.00 | – |

*Admission grades are on a 0–14 scale. Sample statistics; the stratum number is the one shown in the boxplot below.*

**Key findings**
- Schools with high cut-off grades (Medicine, Engineering, Law, Sciences) average around 12 and, except for Medicine, have low dispersion: the cut-off removes the lower part of the distribution, so admitted students are very similar to each other.
- Humanities (Filosofía y Letras) has a lower mean (10.23) and the widest spread among the large schools (SD 2.24): it admits a much more varied range of students.
- Proportional allocation keeps the large schools well represented, but the smallest ones get only 1 to 3 students, so their figures are very imprecise and should not be over-interpreted.

![Histograms of admission grades by school](images/p1_histograms.svg)
![Boxplots of admission grades by stratum](images/p1_boxplot.svg)

---

## 2. Confidence intervals on salaries

**Question:** are three claims about the salaries of group **G19** (employees with a master's or PhD in the Operations department, n = 600) compatible with the data?

**What the script does** ([`02_confidence_intervals.R`](src/02_confidence_intervals.R)):
1. Converts every salary to its full-time equivalent (40 h/week), so part-time contracts do not distort the comparison, and flags salaries above €2,500.
2. Describes the group and compares men (X, n = 313) with women (Y, n = 287).
3. Builds three 95% confidence intervals: for the mean (`t.test`), for a proportion (Wald method, `DescTools::BinomCI`) and for the difference of means with equal variances (`t.test`).

| Parameter | Sample estimate | 95% CI | Claim | Compatible? |
|---|---|---|---|---|
| Mean salary | €2,925.93 | [€2,880.94, €2,970.93] | €2,900 | ✅ Yes |
| Share earning > €2,500 | 75.67% | [72.23%, 79.10%] | 74% | ✅ Yes |
| Difference men − women | €131.82 | [€42.29, €221.34] | +€80 | ✅ Yes |

**Key findings**
- All three claims fall inside their intervals, so none of them can be ruled out with this sample.
- The whole interval for the gender difference is positive, which suggests that men in this group earn more on average. It is not a causal result, since experience, seniority and other factors are not controlled for.
- Salaries are slightly right-skewed (a few very high salaries), but with n = 600 the sample mean is approximately normal (central limit theorem).

![Histogram of full-time equivalent salaries in G19](images/p2_histogram.svg)
![Boxplot of salaries by gender in G19](images/p2_boxplot.svg)

---

## Project structure

```
├── data/
│   ├── uam_acceso_2022_23.csv      admission grades (project 1)
│   └── empleados_G19.csv           employee salaries (project 2)
├── src/
│   ├── 01_stratified_sampling.R
│   └── 02_confidence_intervals.R
└── images/                         charts shown above
```

## Run it

Requires R and the packages `dplyr`, `sampling`, `ggplot2` and `DescTools`:

```r
install.packages(c("dplyr", "sampling", "ggplot2", "DescTools"))
```

Open the repository folder as the working directory (in RStudio: *Session → Set Working Directory*) and run each script:

```r
source("src/01_stratified_sampling.R")
source("src/02_confidence_intervals.R")
```

## Data

- **Project 1:** `data/uam_acceso_2022_23.csv` holds the three variables used (school code, school name and admission grade) from the *UAM-Acceso 2022-23* anonymised dataset, published by Universidad Autónoma de Madrid through the [UniversiDATA](https://www.universidata.es/) open data portal.
- **Project 2:** `data/empleados_G19.csv` holds the 600 employees of group G19 from a synthetic (simulated, not real) dataset prepared for the course.

---

Built by **Jaime Montero Anaya** as part of the *Statistical Inference* course in the Bachelor in Business Analytics at Universidad Autónoma de Madrid. Code and comments are in Spanish.

[LinkedIn](https://www.linkedin.com/in/jaime-montero-anaya-5b64b12a3) · [More projects](https://github.com/jaimemonteroanaya)
