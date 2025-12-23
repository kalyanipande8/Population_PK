# Script: 03_exposure_response.R
# Description: Exposure-Response Analysis (Emax Model)
# Author: GitHub Copilot

# Load Data (using the unique patient data with AUC and Response)
data <- read.csv("data/simulated_pk_pd_data.csv")
unique_patients <- data[!duplicated(data$ID), ]

cat("Running Exposure-Response Analysis...\n")

# 1. Visualize the Relationship
if (require("ggplot2")) {
  p5 <- ggplot(unique_patients, aes(x = AUC, y = Response)) +
    geom_point(alpha = 0.5) +
    labs(title = "Exposure-Response Relationship", x = "AUC (mg*h/L)", y = "Tumor Size Reduction (%)") +
    theme_minimal()
  
  ggsave("results/06_exposure_response_plot.png", p5)
}

# 2. Fit Emax Model
# Model: E = Emax * AUC / (EC50 + AUC)
# We need to estimate Emax and EC50

tryCatch({
  fit_emax <- nls(Response ~ (Emax * AUC) / (EC50 + AUC),
                  data = unique_patients,
                  start = list(Emax = 100, EC50 = 20))
  
  print(summary(fit_emax))
  
  # Save results
  capture.output(summary(fit_emax), file = "results/07_emax_model_summary.txt")
  cat("Emax model summary saved to results/07_emax_model_summary.txt\n")
  
  # 3. Plot Model Fit
  if (require("ggplot2")) {
    # Generate predictions for a smooth line
    auc_seq <- seq(min(unique_patients$AUC), max(unique_patients$AUC), length.out = 100)
    preds <- predict(fit_emax, newdata = data.frame(AUC = auc_seq))
    pred_df <- data.frame(AUC = auc_seq, Response = preds)
    
    p6 <- ggplot(unique_patients, aes(x = AUC, y = Response)) +
      geom_point(alpha = 0.3) +
      geom_line(data = pred_df, color = "red", size = 1) +
      labs(title = "Emax Model Fit", x = "AUC (mg*h/L)", y = "Tumor Size Reduction (%)") +
      theme_minimal()
    
    ggsave("results/08_emax_model_fit.png", p6)
  }
  
}, error = function(e) {
  cat("Error in Emax model fitting:", e$message, "\n")
})
