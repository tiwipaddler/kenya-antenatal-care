# Who misses out on antenatal care in Kenya?

More than a quarter of women who gave birth in Kenya in the last two years had fewer than four antenatal visits. I wanted to know who they are, and who a programme should go to first if it can't reach everyone.

The data is the 2025-26 Kenya Mini Demographic and Health Survey, and the analysis is in R. This page goes through the files in the order they are used, then [what I found](#what-i-found).

## What each file is for

**Before the analysis**

1. [`analysis_plan.md`](analysis_plan.md) is where I wrote down the question, the method and how I would pick priority groups, before running anything on the real data. It stops me from choosing a method because I like its answer.
2. [`data/README.md`](data/README.md) says where the survey file goes. The file itself isn't here because I'm not allowed to share it. `.gitignore` keeps it off GitHub.
3. [`R/practice_data.R`](R/practice_data.R) makes up a small dataset with the same column names, so anyone can run the code without the real survey.

**The analysis**

4. [`run.R`](run.R) runs the main analysis. It calls the ones below in order.
5. [`R/read_women.R`](R/read_women.R) opens the survey file.
6. [`R/prepare_women.R`](R/prepare_women.R) keeps women who gave birth in the last two years, deals with "don't know" answers and creates the groups I compare. It also sets up the weights and clusters. The survey visited clusters of homes, not people picked at random across the country, and ignoring that would make the results look more certain than they are.
7. [`R/compare_with_report.R`](R/compare_with_report.R) works out the national figure and compares it with the official report. If they are more than one point apart, everything stops.
8. [`R/describe_groups.R`](R/describe_groups.R) gives the plain percentages for each group and county.
9. [`R/model_visits.R`](R/model_visits.R) runs the logistic regression, which compares women who are alike in other ways. It then repeats it with different choices to see if the answer changes.
10. [`R/save_figure.R`](R/save_figure.R) draws the chart below.

**Can we tell early who will miss out?**

11. [`prediction_plan.md`](prediction_plan.md) sets out how I would test this, and what would count as good enough. I put it on GitHub before running it on the real data.
12. [`predict.R`](predict.R) runs the test, using the functions in [`R/predict_visits.R`](R/predict_visits.R). It compares a machine learning model with a simple one.

**Checking and results**

13. [`tests/`](tests/) checks the definitions, for example that code 98 is read as "don't know" and not as 98 visits.
14. [`output/`](output/) holds the tables and the chart. They are totals for groups, never individual women.

## What I found

![Chart of women with fewer than four antenatal visits, by education, wealth and home](output/adjusted_percentages.png)

The chart compares women who are alike in other ways, such as wealth, age and number of children. Women who never went to school come out worst: 42% had fewer than four visits, against 18% of women with higher education.

Rural women look badly off too, until you account for schooling and money. Before that, 33% of them miss out, against 20% in towns. After it, the figures are 28% and 26%, and I wouldn't read anything into a gap that small.

Women without a husband or partner also miss out more, 37% against 25%. I ran the model four different ways and that never went away.

### So who comes first?

My first answer was women with no education, because they are the worst off. Then I asked where a programme would get the most for its money, and that is a different question.

| | Had fewer than four visits | Share of all women who miss out |
|---|---|---|
| No education | 48% | 15% |
| Poorest fifth | 42% | 32% |
| No husband or partner | 36% | 26% |

(These are higher than in the chart for the first two groups because nothing is adjusted here. A nurse meets a whole person, not one characteristic at a time.)

The poorest fifth are nearly as likely to miss out, and there are twice as many of them among the women who do. On these numbers I would start there.

But I wouldn't spend the money yet. I'd need to know what it costs to find and follow up each woman, and how many of them would then make it to four visits. If the problem is bus fare or clinic fees, sending reminders won't help. A survey can't tell me that. A small trial could.

### Could a nurse spot them at the first visit?

I gave two models what a nurse could ask on the first day: age, births, schooling, wealth, home, county and whether there is a partner. One was a random forest, which is machine learning. The other was ordinary logistic regression. Each was tested on areas it had never seen.

If a programme could follow up one woman in five:

| Who it follows up | Share of the women who miss out that it would reach |
|---|---|
| Anyone, at random | 20% |
| The poorest fifth | 32% |
| Women picked by the random forest | 35% |
| Women picked by logistic regression | 35% |

Machine learning was no better, so I would use the simpler model, because you can explain it to the nurse using it. And neither is far ahead of simply going to the poorest fifth. (That group is 21% of women, so it is a very slightly bigger group to follow up.)

There is a bigger problem. The model would reach 46% of the rural women who miss out, but only 10% of those in towns. Women in towns are almost a third of everyone who misses out, so using it alone would leave most of them behind. I would want a separate way of finding them before anyone relied on this.

### Why I trust the numbers

Before looking at any of this, I checked that I could get the same national figure as the official report. They have 72.4% of women with four or more visits and I have 72.1%. I compared 14 smaller groups as well, and the furthest out was 0.7 points. Mine are nearly all a touch lower. It may be because I count 17 women with no answer recorded as not having four visits.

Some things to keep in mind. Women were remembering their visits, sometimes from two years back. Wealth and marriage were recorded on the day of the interview, not during the pregnancy. And none of this proves that schooling causes more visits, only that the two go together.

I used four visits because that is what most reports use. The WHO now recommends eight contacts.

## Running it

Install R, then its packages:

```r
install.packages(c("haven", "dplyr", "survey", "ggplot2", "ranger", "testthat"))
```

To try it with made-up data:

```bash
Rscript run.R practice
Rscript predict.R practice
Rscript tests/testthat.R
```

For the real thing, ask the [DHS Program](https://dhsprogram.com) for the Kenya 2025 Interim DHS, put `KEIR91FL.DTA` in `data/dhs/` and run:

```bash
Rscript run.R dhs
Rscript predict.R dhs
```

I built this with Claude, which wrote most of the code. The questions and the recommendation are mine.
