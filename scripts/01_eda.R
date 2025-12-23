# Script: 01_eda.R
# Description: Exploratory Data Analysis of PK/PD data
# Author: GitHub Copilot

# Load libraries (checking if installed, otherwise using base R plotting)
if (!require("ggplot2")) {
  message("ggplot2 not found. Using base R graphics.")
  use_ggplot <- FALSE
} else {
  use_ggplot <- TRUE
}

# Load Data
data <- read.csv("data/simulated_pk_pd_data.csv")

# Create results directory if it doesn't exist
if (!dir.exists("results")) dir.create("results")

# 1. Demographics Summary
summary(data[, c("WT", "AGE", "CRCL", "SEX")])

# 2. Concentration-Time Plot (Spaghetti Plot)
if (use_ggplot) {
  p1 <- ggplot(data, aes(x = Time, y = Conc, group = ID)) +
    geom_line(alpha = 0.1, color = "blue") +
    geom_point(alpha = 0.1, size = 0.5) +
    scale_y_log10() +
    labs(title = "Concentration vs Time (Semi-log)", x = "Time (h)", y = "Concentration (mg/L)") +
    theme_minimal()
  
  ggsave("results/01_spaghetti_plot.png", p1)
} else {
  png("results/01_spaghetti_plot.png")
  plot(data$Time, data$Conc, log="y", type="n", main="Concentration vs Time", xlab="Time", ylab="Conc")
  for(i in unique(data$ID)) {
    sub <- subset(data, ID == i)
    lines(sub$Time, sub$Conc, col=rgb(0,0,1,0.1))
  }
  dev.off()
}

# 3. Covariate Relationships
# WT vs CL (using true CL for EDA check, in reality we use NCA derived CL)
# Let's approximate NCA CL = Dose / AUC (using trapezoidal rule or just use the simulated AUC for this demo)
# We will use the 'AUC' column which is the true exposure in this simulation
unique_patients <- data[!duplicated(data$ID), ]

if (use_ggplot) {
  p2 <- ggplot(unique_patients, aes(x = WT, y = AUC)) +
    geom_point() +
    geom_smooth(method = "lm") +
    labs(title = "Exposure (AUC) vs Weight", x = "Weight (kg)", y = "AUC (mg*h/L)") +
    theme_minimal()
  
  ggsave("results/02_auc_vs_wt.png", p2)
}

# 4. Response Distribution
if (use_ggplot) {
  p3 <- ggplot(unique_patients, aes(x = Response)) +
    geom_histogram(binwidth = 5, fill = "skyblue", color = "black") +
    labs(title = "Distribution of Tumor Size Reduction", x = "Response (%)", y = "Count") +
    theme_minimal()
  
  ggsave("results/03_response_dist.png", p3)
}

cat("EDA complete. Plots saved to results/ directory.\n")
