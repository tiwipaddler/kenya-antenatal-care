# Analysis plan: who misses out on four antenatal visits in Kenya?

Draft written on 22 December 2026, before opening the dataset. Published results were already known, as described under "Changes to this plan". Any later change is recorded at the end, with the reason.

## The decision this should inform

A maternal health programme can only follow up some women closely. Which groups should it reach first to help more women complete at least four antenatal visits?

## Questions

1. What share of women had four or more visits, and how does it differ between groups?
2. Which characteristics are associated with having fewer than four visits, after accounting for the others?
3. Which groups contain the most women who miss out?

A group can have low coverage but few women in it, so questions 2 and 3 can point to different priorities.

## Data

Kenya Mini Demographic and Health Survey 2025-26, women's file (individual recode), from the [DHS Program](https://dhsprogram.com), which lists it as the Kenya 2025 Interim DHS. The Kenya National Bureau of Statistics also [publishes it](https://statistics.knbs.or.ke/nada/index.php/catalog/187). The survey selected 1,000 clusters, then 30 households in each, and interviewed 21,231 women between November 2025 and February 2026.

The data cannot be shared. The repo holds code and summary tables only, and `data/` is in `.gitignore`.

**Who is included:** women aged 15 to 49 whose most recent live birth was in the two years before the interview. A short window limits errors of memory.

**Who is excluded:** women whose number of visits is missing or "don't know". I will report how many.

## Variables

These are standard DHS names. Each must be checked against the codebook for this survey before use.

| Variable | DHS name | How it will be used |
|---|---|---|
| Antenatal visits, most recent birth | `m14_1` | **Outcome:** 1 if fewer than four, 0 if four or more. No visits counts as fewer than four |
| Education | `v106` | None, primary, secondary, higher |
| Household wealth | `v190` | Five groups, poorest to richest |
| Home | `v025` | Urban, rural |
| Age at the birth | `v011`, `b3_01` | Under 20, 20 to 34, 35 and over |
| Birth order | `bord_01` | First, second or third, fourth or later |
| Marital status | `v501` | Married or living together, not in a union |
| County | `v024` | Descriptive table only |
| Months since the birth | `b19_01` | Selecting women in the two-year window |
| Weight | `v005` | Divided by 1,000,000 |
| Cluster and stratum | `v021`, `v023` | Survey design. Confirm which variable holds the strata |

I chose these because they existed before the antenatal visits. Place of delivery is left out because it comes afterwards.

## Checks before any modelling

1. **Reproduce a published figure.** Table 9.2 of the final report gives 72.4% with four or more visits, among women whose most recent live birth was in the last two years. "Don't know" stays in the total there, so I will do the same for this check. If my figure differs by more than one percentage point, I stop and find out why. I will also compare education, wealth, home and age groups.
2. **Confirm every variable is there.** This was a shorter survey than the full one in 2022. I will check that each variable above was collected from all women in the sample. Any that is missing will be dropped and noted under "Changes to this plan".
3. **Look at missing answers and small groups.** Estimates for groups with fewer than 50 women are left blank.

## Analysis

All estimates use the survey weights, clusters and strata.

**Step 1. Describe.** The share of women with fewer than four visits in each group, with 95% confidence intervals.

**Step 2. Model.** Logistic regression of fewer than four visits on education, wealth, home, age, birth order and marital status, all entered together. No variable is added or dropped because of its p-value. I will show each variable alone beside the full model.

**Step 3. Turn the model into percentages.** Missing out is common here, so odds ratios can make differences look larger than they are. The main result will be the adjusted percentage for each group, with odds ratios in a second table.

**Step 4. Count who misses out.** For each group, its share of all women with fewer than four visits.

**One planned interaction:** whether the education gap differs between urban and rural women. Any other comparison will be labelled exploratory.

```r
design <- svydesign(
  ids = ~v021, strata = ~v023, weights = ~weight,
  data = women, nest = TRUE
)

model <- svyglm(
  under_four_visits ~ education + wealth + home + age_at_birth + birth_order + in_union,
  design = subset(design, included),
  family = quasibinomial()
)
```

The design is set up on all women and then narrowed with `subset()`. Deleting rows first can give wrong standard errors.

## Does the answer hold up?

The full model will be repeated with:

1. "Don't know" counted as fewer than four visits
2. a three-year window, if visits were recorded for those births
3. county added, to see whether differences between places explain the results

If a main finding changes, the summary will say so.

## Tables and figures

1. **Table 1:** the women included, by group
2. **Table 2:** share with fewer than four visits, and each group's share of all who miss out
3. **Table 3:** odds ratios, each variable alone and all together
4. **Figure 1:** adjusted percentage missing out, by education, wealth and home

## How the recommendation will be chosen

A group is a priority if it meets both tests:

- its adjusted percentage missing out is at least 10 points higher than the best-off group for the same characteristic
- it contains at least 15% of all women who miss out

These cut-offs are my judgement, set in advance so the results do not choose them. If no group meets both, I will say so.

## Limits

- The survey shows associations. It cannot show that changing education or income would change the number of visits.
- Women report visits from memory.
- Wealth and home are recorded at the interview, not during the pregnancy.
- This was a smaller survey than the one in 2022, so estimates for small groups are less precise.
- Distance to a clinic, cost and quality of care may matter and are not in the model.
- The WHO has recommended eight contacts since 2016. Four visits is used here because it is widely reported and can be compared with earlier surveys.

## Changes to this plan

- **22 December 2026, before opening the data:** changed from the 2022 survey to the 2025-26 survey, because it is newer and covers antenatal care. The published figure to reproduce changed from 66% to 72%.
- **22 December 2026, before opening the data:** while checking the definition in Table 9.2, I also saw its results by education, wealth, home, age and birth order. The variables, the model and the cut-offs for choosing priorities were already set and did not change. The comparison of excluded women was dropped, because only about 0.2% did not know their number of visits.
