# Script: 00_data_simulation.R
# Description: Generates synthetic Population PK/PD data for 850 oncology patients
# Author: GitHub Copilot

set.seed(123)

# 1. Define Population Parameters
n_patients <- 850
# PK Parameters (1-Compartment Model)
TVCL <- 5.0  # Typical Value of Clearance (L/h)
TVV  <- 50.0 # Typical Value of Volume (L)
omega_CL <- 0.3 # IIV for CL (CV%)
omega_V  <- 0.2 # IIV for V (CV%)
sigma_prop <- 0.1 # Proportional residual error

# 2. Generate Demographics
ids <- 1:n_patients
wt <- rnorm(n_patients, mean = 70, sd = 15) # Weight (kg)
age <- rnorm(n_patients, mean = 60, sd = 10) # Age (years)
sex <- sample(c("M", "F"), n_patients, replace = TRUE)
crcl <- rnorm(n_patients, mean = 90, sd = 20) # Creatinine Clearance (mL/min)

# 3. Simulate Individual PK Parameters
# CL = TVCL * (WT/70)^0.75 * (AGE/60)^-0.5 * exp(eta_CL)
eta_CL <- rnorm(n_patients, mean = 0, sd = omega_CL)
eta_V  <- rnorm(n_patients, mean = 0, sd = omega_V)

CL_i <- TVCL * (wt/70)^0.75 * (age/60)^-0.5 * exp(eta_CL)
V_i  <- TVV * (wt/70)^1.0 * exp(eta_V)

# 4. Simulate Dosing and Concentration-Time Profiles
# Regimen: 100 mg IV bolus every 24 hours for 5 doses
dose_amt <- 100
tau <- 24
n_doses <- 5
times <- c(0.5, 1, 2, 4, 8, 12, 24) # Sampling times post-dose (rich sampling for demo)

pk_data <- data.frame()

for (i in 1:n_patients) {
  # Steady state approximation for simplicity or single dose kinetics
  # Let's simulate single dose kinetics for the first dose
  
  t <- times
  # 1-cmt IV Bolus: C = (Dose/V) * exp(-(CL/V)*t)
  conc <- (dose_amt / V_i[i]) * exp(-(CL_i[i] / V_i[i]) * t)
  
  # Add residual error
  conc_obs <- conc * (1 + rnorm(length(t), 0, sigma_prop))
  conc_obs[conc_obs < 0] <- 0 # Clamp negative values
  
  # Calculate Exposure (AUC)
  # AUC_inf = Dose / CL
  auc_i <- dose_amt / CL_i[i]
  
  # Simulate Response (Tumor Size Reduction %)
  # Emax model: E = Emax * AUC / (EC50 + AUC)
  Emax <- 80 # Max reduction %
  EC50 <- 20 # AUC for half-max effect
  
  effect <- (Emax * auc_i) / (EC50 + auc_i) + rnorm(1, 0, 5) # Add random noise
  effect <- pmin(pmax(effect, 0), 100) # Clamp between 0 and 100
  
  # Append to dataframe
  patient_df <- data.frame(
    ID = i,
    Time = t,
    Dose = dose_amt,
    Conc = conc_obs,
    WT = wt[i],
    AGE = age[i],
    SEX = sex[i],
    CRCL = crcl[i],
    CL_true = CL_i[i],
    V_true = V_i[i],
    AUC = auc_i,
    Response = effect
  )
  
  pk_data <- rbind(pk_data, patient_df)
}

# 5. Save Data
write.csv(pk_data, "data/simulated_pk_pd_data.csv", row.names = FALSE)
cat("Data simulation complete. Saved to data/simulated_pk_pd_data.csv\n")
