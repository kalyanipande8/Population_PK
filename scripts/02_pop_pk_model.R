# Script: 02_pop_pk_model.R
# Description: Population PK Modeling (Simulated Workflow)
# Author: GitHub Copilot

# Load Data
data <- read.csv("data/simulated_pk_pd_data.csv")

# ---------------------------------------------------------
# Option A: nlmixeR2 (The Professional Way - Recommended)
# ---------------------------------------------------------
# This section contains the code you would run with nlmixeR2.
# It defines a 1-compartment model with IIV on CL and V.

cat("
### nlmixeR2 Model Definition ###

library(nlmixeR2)
library(rxode2)

one.cmt <- function() {
  ini({
    tcl <- log(5)   # typical value of clearance
    tv  <- log(50)  # typical value of volume
    eta.cl ~ 0.3    # interindividual variability on clearance
    eta.v  ~ 0.2    # interindividual variability on volume
    prop.err <- 0.1 # proportional error
  })
  model({
    cl <- exp(tcl + eta.cl)
    v  <- exp(tv + eta.v)
    linCmt() ~ prop(prop.err)
  })
}

# Fit the model
# fit <- nlmixeR(one.cmt, data, est='saem', control=list(print=0))
# print(fit)
\n")

# ---------------------------------------------------------
# Option B: Simple Non-Linear Least Squares (Demonstration)
# ---------------------------------------------------------
# Since we might not have nlmixeR2 installed in this environment,
# we will fit a naive pooled model using nls() to estimate population means.
# Note: This ignores IIV and correlation structure (naive pooled).

cat("Running Naive Pooled Analysis using nls()...\n")

# Define 1-cmt IV Bolus function
one_cmt_iv <- function(Dose, V, CL, t) {
  (Dose / V) * exp(-(CL / V) * t)
}

# Fit model
tryCatch({
  fit_nls <- nls(Conc ~ one_cmt_iv(Dose, V, CL, Time),
                 data = data,
                 start = list(V = 50, CL = 5))
  
  print(summary(fit_nls))
  
  # Save results
  capture.output(summary(fit_nls), file = "results/04_nls_model_summary.txt")
  cat("Naive pooled model summary saved to results/04_nls_model_summary.txt\n")
  
}, error = function(e) {
  cat("Error in nls fitting:", e$message, "\n")
})

# ---------------------------------------------------------
# Diagnostic Plots (Observed vs Predicted)
# ---------------------------------------------------------
if (exists("fit_nls")) {
  data$Pred <- predict(fit_nls)
  
  if (require("ggplot2")) {
    p4 <- ggplot(data, aes(x = Pred, y = Conc)) +
      geom_point(alpha = 0.3) +
      geom_abline(intercept = 0, slope = 1, color = "red") +
      labs(title = "Observed vs Predicted (Naive Pooled)", x = "Predicted", y = "Observed") +
      theme_minimal()
    
    ggsave("results/05_obs_vs_pred.png", p4)
  }
}
