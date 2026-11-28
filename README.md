Dana_ProjectAssignment3

Project Overview

This project examines the relationship between impervious surface cover and native versus introduced plant observations across census block groups in the Portland, Maine area.

Research Question: How does the share of native versus introduced plant observations differ between Portland-area block groups with high versus low impervious cover?

Data

The analysis uses classified plant observation records from GBIF/iNaturalist, joined with census block group boundaries and impervious surface cover data.

The modeling dataset contains 139 block groups with at least one classified native or introduced plant observation. Mixed-status, unclassified, unmatched, and unidentified records are excluded from the native-versus-introduced response calculation.

Native observation share is calculated as:

Native observations / (Native observations + Introduced observations)

This represents the share of recorded observations, not actual plant abundance.

Modeling Approach

A grouped quasibinomial logistic regression was used to evaluate the relationship between impervious surface cover (Imp_P) and native plant observation share.

The dataset was randomly divided into:

80% training data (111 block groups)

20% testing data (28 block groups)

A quasibinomial model was selected to account for overdispersion in the grouped observation data.

Model Results

The model identified a statistically significant negative relationship between impervious surface cover and the odds of an observation being native.

Impervious cover coefficient: -0.0306

Dispersion estimate: 7.05

Test RMSE: 0.2377

Test MAE: 0.1657

Baseline RMSE: 0.2761

RMSE improvement over baseline: 13.91%

The model performed better than the baseline prediction, suggesting that impervious surface cover provides useful predictive information about native versus introduced plant observation shares.

Limitations

Prediction errors remain substantial. Because the data were randomly split, spatially neighboring block groups may occur in both the training and testing datasets, potentially overestimating predictive performance.

Plant observation records represent recorded occurrences rather than actual plant abundance. Differences in sampling effort, geographic coverage, and species identification may also influence the results. The observational design identifies an association and does not establish causation.

Repository Contents

06_MODELING_ASSIGNMENT.R – Complete R script for data preparation, modeling, validation, and visualization.

Wk5_Model_Evaluation.csv – Model validation metrics.

Wk5_Test_Predictions.csv – Observed and predicted native plant shares for the test dataset.

Wk5_Predicted_vs_Observed.png – Visualization comparing observed and predicted values.

Wk5_Model_Summary.txt – Model summary output.

How to Run

Open the project in RStudio.

Set the working directory to the project root.

Confirm that the required classified observations CSV is located at Data/Processed/GBIF_PORTLAND_OBSERVATIONS_CLASSIFIED.csv.

Run 06_MODELING_ASSIGNMENT.R.

The script requires the dplyr and ggplot2 R packages.