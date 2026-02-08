# Measuring Subjective Financial Well-Being with Factor Analysis

This repository contains a research project on the measurement of **Subjective Financial Well-Being (SFWB)** using factor analysis. The project reviews existing scale-development methodologies and proposes an extension that allows one to empirically assess whether theorized components meaningfully contribute to SFWB.

The work was completed as part of an academic research project and is intended to demonstrate conceptual understanding of latent variable modeling, factor analysis, and simulation-based statistical reasoning.

---

## Project Overview

Financial well-being is a latent and multidimensional construct that cannot be observed directly. Existing studies often develop scales for *components* of financial well-being (e.g., preparedness, indebtedness) using factor analysis and then assess their validity through internal consistency and associations with observable outcomes.

This project:
- reviews two existing scale-development studies,
- formalizes the relationship between SFWB, its components, and observable variables,
- proposes an extension to standard factor-analytic validation by incorporating **SFWB-specific items** into the model,
- illustrates the proposed approach using a Monte Carlo simulation.

The key idea is that if SFWB-specific items load weakly on a factor corresponding to a theorized component, then that component may carry little information about subjective financial well-being.

---

## Methodology

The simulation study is based on a latent factor model with:
- four latent factors representing theorized components,
- three additional latent components underlying SFWB-specific items,
- a jointly specified covariance structure between factors and components.

The workflow is as follows:
1. Simulate Likert-scale item responses from a latent factor model.
2. Estimate a confirmatory factor model using `lavaan`.
3. Repeat estimation across many Monte Carlo replications.
4. Examine the empirical distribution of factor loadings for SFWB-specific items.
5. Construct simulation-based (empirical) uncertainty intervals for loadings.

Factor loadings are interpreted as evidence of the extent to which variation in a theorized component relates to subjective financial well-being under the assumed data-generating process.

---

## Code Structure

The main script contains three core components:

### Data Generation
- `gen_data()` simulates Likert-scale item responses for both component-specific items and SFWB-specific items based on a latent factor model.

### Monte Carlo Estimation
- `load_rec_dist()` repeatedly estimates a confirmatory factor model and collects the standardized factor loadings across replications.

### Uncertainty Quantification
- `compute_lambda_ui()` constructs empirical (percentile-based) uncertainty intervals for factor loadings using their Monte Carlo sampling distribution.

The simulation is implemented in **R** and relies primarily on the `lavaan`, `psych`, and `MASS` packages.

---

## Key Assumptions and Limitations

- The factor model captures only **linear relationships** between latent variables and observed items.
- Interpretation of SFWB-specific loadings relies on the assumption that these items capture broad evaluative aspects of subjective financial well-being.
- Simulation-based uncertainty intervals summarize variability under the assumed data-generating process and should not be interpreted as asymptotic confidence intervals.

The proposed method is intended to **complement**, not replace, standard assessments of construct validity such as convergent, discriminant, and criterion validity.

---

## Files

- `Scale_Validity_FWB.pdf` — Full written report describing the theoretical framework, literature review, methodology, simulation, and discussion.
- `SemProFinal.R` — R script implementing the Monte Carlo simulation and factor model estimation.

---

## Skills Demonstrated

- Factor analysis (EFA/CFA)
- Latent variable modeling
- Monte Carlo simulation
- Statistical inference via empirical distributions
- R programming (`lavaan`, `psych`, `tidyverse`)
- Technical writing and methodological reasoning

---

## Notes

This project is not intended as a publishable contribution, but as a demonstration of statistical reasoning, modeling choices, and interpretation of latent variable methods in applied research settings.
