# Population PK Model for Cancer Therapy Exposure-Response

## Project Overview
This project involves the development of a Population Pharmacokinetics (PopPK) model to characterize the relationship between drug exposure and efficacy for oncology patients. The analysis simulates a dataset of 850+ patients and utilizes R for data preparation, exploratory analysis, and modeling.

## Objectives
- **Characterize Pharmacokinetics:** Estimate population PK parameters (Clearance, Volume of Distribution) and inter-individual variability.
- **Exposure-Response Analysis:** Investigate the relationship between drug exposure (e.g., AUC, Cmin) and clinical efficacy (e.g., tumor size reduction).
- **Covariate Analysis:** Identify patient characteristics (e.g., age, weight, renal function) that explain variability in PK parameters.

## Tools & Technologies
- **R:** Data manipulation, visualization, and modeling.
- **NONMEM/nlmixeR2:** (Simulated workflow) Population PK modeling.
- **Phoenix WinNonlin:** (Reference) Standard NCA analysis workflow.

## Project Structure
- `data/`: Contains simulated patient datasets.
- `scripts/`: R scripts for the analysis workflow.
  - `00_data_simulation.R`: Generates synthetic PK and PD data for 850 patients.
  - `01_eda.R`: Exploratory Data Analysis (EDA) of demographics and concentration-time profiles.
  - `02_pop_pk_model.R`: Setup for Population PK modeling (using `nlmixeR2` syntax as an R-based alternative to NONMEM).
  - `03_exposure_response.R`: Analysis of Exposure-Response relationships (Logistic regression / Emax models).
- `results/`: Output directory for plots and model summaries.

## How to Run
1. Open the project in RStudio or VS Code with the R extension.
2. Run `scripts/00_data_simulation.R` to generate the dataset.
3. Execute subsequent scripts in order to perform the analysis.
