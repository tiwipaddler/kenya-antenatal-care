# Prediction plan: can we tell early who will miss out?

Written on 22 December 2026, before running any prediction on the real data. I had already seen the results of the [first analysis](analysis_plan.md), so I knew which groups miss out more often.

## Question

At a woman's first antenatal visit, could a programme predict whether she will have fewer than four, and is machine learning any better at it than a simple model or a simple rule?

## Who is included

The same 4,262 women as the first analysis: a live birth in the last two years and a known number of visits.

## What the models can use

Only things a nurse could ask at a first visit: age, number of births, education, household wealth, urban or rural home, county, and whether she lives with a partner. Both models get the same information.

## What I will compare

1. **Random forest**, the machine learning model. 500 trees, with at least 20 women at the end of each branch. These settings are fixed here and will not be tuned.
2. **Logistic regression**, the simple model.
3. **The poorest fifth**, the simple rule from the first analysis. No model needed.

## How they are tested

The survey areas are split into ten parts. Each model learns from nine and predicts the tenth, until every woman has a prediction from a model that never saw her area.

Survey weights are used throughout. The intervals come from resampling survey areas 500 times.

## What counts as good

- **Main measure:** if a programme could follow up the 20% of women at highest risk, what share of all the women who miss out would it reach? Choosing at random would reach 20%.
- **Second measure:** the area under the curve. 0.5 is guessing and 1 is perfect.

I will prefer the random forest only if it reaches at least 3 percentage points more than logistic regression **and** the 95% interval for that difference is above zero. Otherwise the simpler model is the better choice, because it is easier to explain.

## Is it fair?

For the preferred model I will check, by education, wealth, home and age:

- of the women who miss out, what share would be followed up
- whether predicted risk matches what happened

A group that is reached much less often than others will be reported.

## Limits known in advance

- Wealth and partner were recorded at the interview, not at the first visit.
- Women who never went to antenatal care are included, although a clinic would never meet them.
- Nobody has used this model. It would need a trial before it guided any decision about a woman's care.
