# ============================================================
# PROJECT GENESIS
# WEEK 5 COURSE PROJECT: MODELING ASSIGNMENT
# Research question:
# How does native versus introduced plant observation share
# vary with impervious surface cover across Portland-area
# census block groups?
#
# Model: Grouped quasibinomial logistic regression
# Validation: 80/20 train-test split, RMSE, MAE, baseline RMSE
# ============================================================


# 1. LOAD REQUIRED PACKAGES -----------------------------------

library(dplyr)
library(ggplot2)


# 2. LOAD CLASSIFIED OBSERVATION DATA --------------------------

observations_classified <- read.csv(
  "Data/Processed/GBIF_PORTLAND_OBSERVATIONS_CLASSIFIED.csv"
)


# 3. CREATE BLOCK-GROUP SUMMARY --------------------------------
# This reproduces the aggregation procedure from Week 4.
# Mixed, unclassified, unmatched, and unidentified records
# are not included in the native/introduced model response.

blockgroup_summary <- observations_classified %>%
  group_by(bgrp) %>%
  summarise(
    total_observations = n(),
    
    native_observations =
      sum(status == "native", na.rm = TRUE),
    
    introduced_observations =
      sum(status == "introduced", na.rm = TRUE),
    
    mixed_observations =
      sum(status == "mixed_status", na.rm = TRUE),
    
    unclassified_observations =
      sum(status == "unclassified", na.rm = TRUE),
    
    unmatched_observations =
      sum(is.na(status) & !is.na(species)),
    
    unidentified_observations =
      sum(is.na(species)),
    
    Imp_P = first(Imp_P),
    
    .groups = "drop"
  ) %>%
  mutate(
    classified_native_introduced =
      native_observations + introduced_observations,
    
    native_share = if_else(
      classified_native_introduced > 0,
      native_observations / classified_native_introduced,
      NA_real_
    ),
    
    introduced_share = if_else(
      classified_native_introduced > 0,
      introduced_observations / classified_native_introduced,
      NA_real_
    )
  )


# 4. PREPARE MODELING DATA -------------------------------------

model_data <- blockgroup_summary %>%
  select(
    bgrp,
    Imp_P,
    native_observations,
    introduced_observations
  ) %>%
  filter(
    !is.na(Imp_P),
    !is.na(native_observations),
    !is.na(introduced_observations),
    (native_observations + introduced_observations) > 0
  ) %>%
  mutate(
    native_share = native_observations /
      (native_observations + introduced_observations)
  )

cat("Number of block groups:", nrow(model_data), "\n")


# 5. SPLIT DATA INTO TRAINING AND TESTING SETS -----------------

set.seed(2026)

train_rows <- sample(
  seq_len(nrow(model_data)),
  size = floor(0.80 * nrow(model_data))
)

train_data <- model_data[train_rows, ]
test_data <- model_data[-train_rows, ]

cat("Training block groups:", nrow(train_data), "\n")
cat("Testing block groups:", nrow(test_data), "\n")


# 6. FIT GROUPED QUASIBINOMIAL LOGISTIC REGRESSION -------------

native_model <- glm(
  cbind(native_observations, introduced_observations) ~ Imp_P,
  data = train_data,
  family = quasibinomial(link = "logit")
)

cat("\nMODEL SUMMARY\n")
print(summary(native_model))


# 7. GENERATE TEST DATA PREDICTIONS ----------------------------

test_data$predicted_native_share <- predict(
  native_model,
  newdata = test_data,
  type = "response"
)


# 8. CALCULATE VALIDATION METRICS ------------------------------

rmse <- sqrt(
  mean(
    (test_data$native_share -
       test_data$predicted_native_share)^2
  )
)

mae <- mean(
  abs(
    test_data$native_share -
      test_data$predicted_native_share
  )
)

baseline_prediction <- weighted.mean(
  train_data$native_share,
  train_data$native_observations +
    train_data$introduced_observations
)

baseline_rmse <- sqrt(
  mean(
    (test_data$native_share -
       baseline_prediction)^2
  )
)

rmse_improvement <- (
  (baseline_rmse - rmse) / baseline_rmse
) * 100

cat("\nMODEL VALIDATION RESULTS\n")
cat("Test RMSE:", round(rmse, 4), "\n")
cat("Test MAE:", round(mae, 4), "\n")
cat("Baseline RMSE:", round(baseline_rmse, 4), "\n")
cat("RMSE improvement (%):", round(rmse_improvement, 2), "\n")


# 9. SAVE MODEL EVALUATION RESULTS -----------------------------

model_metrics <- data.frame(
  Metric = c(
    "Test RMSE",
    "Test MAE",
    "Baseline RMSE",
    "RMSE Improvement (%)"
  ),
  Value = c(
    rmse,
    mae,
    baseline_rmse,
    rmse_improvement
  )
)

write.csv(
  model_metrics,
  "Wk5_Model_Evaluation.csv",
  row.names = FALSE
)


# 10. SAVE TEST PREDICTIONS ------------------------------------

write.csv(
  test_data,
  "Wk5_Test_Predictions.csv",
  row.names = FALSE
)


# 11. CREATE PREDICTED-VERSUS-OBSERVED VISUALIZATION ------------

prediction_plot <- ggplot(
  test_data,
  aes(
    x = native_share,
    y = predicted_native_share
  )
) +
  geom_point(size = 2.5, alpha = 0.8) +
  geom_abline(
    slope = 1,
    intercept = 0,
    linetype = "dashed"
  ) +
  labs(
    title = "Observed vs. Predicted Native Plant Share",
    subtitle = "Grouped quasibinomial logistic regression",
    x = "Observed Native Observation Share",
    y = "Predicted Native Observation Share"
  ) +
  theme_minimal()

print(prediction_plot)

ggsave(
  "Wk5_Predicted_vs_Observed.png",
  plot = prediction_plot,
  width = 8,
  height = 6,
  dpi = 300
)


# 12. SAVE MODEL INFORMATION -----------------------------------

capture.output(
  summary(native_model),
  file = "Wk5_Model_Summary.txt"
)

cat("\nANALYSIS COMPLETE. OUTPUT FILES SAVED.\n")