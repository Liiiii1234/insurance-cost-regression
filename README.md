# Medical Insurance Cost Analysis with Multiple Linear Regression

This R project explores medical insurance charges and models their associations with age, BMI, number of children and smoking status. It combines exploratory data analysis, multiple linear regression with an interaction term, analysis of variance (ANOVA) and residual diagnostics.

The fitted model accounts for **83.87% of the observed variation in charges**. A key finding is that the fitted relationship between BMI and charges differs substantially between smokers and non-smokers.

## Dataset

The analysis uses [Medical Cost Personal Datasets](https://www.kaggle.com/datasets/mirichoi0218/insurance) (version 1), published on Kaggle by Miri Choi. The CSV contains 1,338 rows and seven variables.

| Variable | Description | Role in the model |
| --- | --- | --- |
| `charges` | Medical costs billed by health insurance | Response |
| `age` | Age in years | Predictor |
| `bmi` | Body mass index | Predictor |
| `children` | Number of covered children or dependents | Predictor |
| `smoker` | Smoking status (yes or no) | Predictor and interaction |
| `sex` | Recorded sex | Excluded |
| `region` | Residential region | Excluded |

The script checks for missing values and exact duplicate rows. No missing values were found. Removing one duplicate leaves **1,337 observations** for modeling.

The data are obtained separately from Kaggle and excluded from the Git repository. See the [dataset page](https://www.kaggle.com/datasets/mirichoi0218/insurance) for its terms and attribution.

## Analysis workflow

1. Inspect the data dimensions, variable types and descriptive statistics.
2. Check missingness and remove duplicate records.
3. Visualize distributions of charges, BMI, age and children. Examine numeric-variable correlations and explore relationships with charges by smoking status.
4. Fit an ordinary least squares model with a BMI-by-smoking interaction.
5. Calculate the regression ANOVA table manually from sums of squares and degrees of freedom.
6. Inspect the standard regression diagnostic plots.

### Exploratory data analysis

Medical charges have a right-skewed distribution. The mean exceeds the median, and smokers tend to have higher and more dispersed charges than non-smokers in this sample.

| Distribution of charges | Charges by smoking status |
| --- | --- |
| ![Histogram of charges with mean and median markers](results/charges-distribution.png) | ![Violin plots of charges for non-smokers and smokers](results/charges-by-smoking-status.png) |

The scatter plot motivated including the interaction. Charges tend to rise more sharply with BMI among smokers, while the non-smoker group shows a weaker association.

![Scatter plot of BMI and charges by smoking status](results/bmi-smoking-interaction.png)

## Regression model

The model is fitted with R's `lm()` function.

```r
model <- lm(charges ~ age + bmi + children + smoker + bmi:smoker,
            data = data)
```

Smoking status is represented by an indicator `S`, equal to 1 for smokers and 0 otherwise. The model estimates charges as

$$
\widehat{y} = \beta_0 + \beta_1\,\text{age} + \beta_2\,\text{BMI}
+ \beta_3\,\text{children} + \beta_4 S + \beta_5\,\text{BMI}\times S
$$

### Estimated coefficients

| Term | Estimate | Standard error | p-value |
| --- | ---: | ---: | ---: |
| Intercept | -2,725.775 | 831.784 | 0.00108 |
| Age | 264.883 | 9.564 | < 2e-16 |
| BMI | 5.675 | 24.882 | 0.81962 |
| Children | 508.482 | 110.685 | 4.76e-06 |
| Smoker (yes) | -20,195.200 | 1,655.110 | < 2e-16 |
| BMI × Smoker (yes) | 1,433.776 | 52.842 | < 2e-16 |

The interaction implies two fitted BMI slopes, with age and children held fixed.

- For non-smokers, the estimated slope is 5.68 per BMI unit.
- For smokers, the estimated slope is 5.675 + 1,433.776 = **1,439.45** per BMI unit.

The smoking main effect represents the fitted group difference at BMI = 0, outside the observed range. The meaningful fitted difference varies with BMI according to the interaction. These coefficients describe associations in the data.

### Goodness of fit and ANOVA

| Metric | Value |
| --- | ---: |
| Observations | 1,337 |
| R² | 0.8387 |
| Adjusted R² | 0.8381 |
| Residual standard error | 4,872 |
| Overall F-statistic | 1,384 |
| Overall p-value | < 2.2e-16 |

The ANOVA calculation decomposes the total sum of squares into fitted-model and residual components.

| Source | Degrees of freedom | Sum of squares | Mean square |
| --- | ---: | ---: | ---: |
| Regression | 5 | 164,339,810,792 | 32,867,962,158 |
| Residual | 1,331 | 31,599,032,712 | 23,740,821 |
| Total | 1,336 | 195,938,843,504 | |

The large F-statistic provides evidence against the joint null hypothesis of zero non-intercept coefficients under the usual regression assumptions. The [model summary](results/model-summary.txt) contains the original-format R output from the reproduced analysis. R² describes in-sample fit.

## Regression diagnostics

![Four standard R regression diagnostic plots](results/regression-diagnostics.png)

The residual plots show curvature and changes in variance across fitted values. The normal Q-Q plot shows a substantial upper-tail departure. These patterns suggest limitations in the linearity, constant-variance and normal-error assumptions, so conventional standard errors and p-values should be interpreted with care.


## Run the analysis

### 1. Install dependencies

Install [R](https://www.r-project.org/) and run the following command from a terminal.

```sh
Rscript -e 'install.packages(c("vioplot", "corrplot"), repos="https://cloud.r-project.org")'
```

Alternatively, enter the `install.packages(...)` expression in the R console.

### 2. Download the dataset

From the project root, use Python and KaggleHub to download the CSV and save it under the name required by the original R script.

```sh
python -m pip install kagglehub
python download_data.py
```

If Kaggle requests authentication, see the [KaggleHub instructions](https://github.com/Kaggle/kagglehub#authenticate). For offline setup, download the dataset ZIP in a browser and run the following command with the actual archive path.

```sh
python download_data.py --archive "/path/to/archive.zip"
```

You can also extract `insurance.csv` manually and place it in the project root as `Dataset3_Insurance.csv`. The downloader checks the expected columns and row count and leaves an existing CSV unchanged.

### 3. Run the R script

```sh
Rscript analysis.R
```

Run this command from the project root, where the CSV is located. The script prints data summaries, model estimates and ANOVA calculations. R writes the generated plots to `Rplots.pdf` when run non-interactively. In RStudio, the plots appear in the graphics pane.

The archived figures and summary in `results/` were produced by running the analysis on the Kaggle CSV with R 4.5.2, vioplot 0.5.1 and corrplot 0.95. The coefficients, sums of squares and fit statistics matched the recorded results.

## Project structure

```text
insurance-cost-regression/
├── analysis.R               # EDA, model fitting, ANOVA and diagnostics
├── download_data.py          # Fetch and prepare the CSV
├── Dataset3_Insurance.csv    # Download locally, ignored by Git
├── results/
│   ├── charges-distribution.png
│   ├── charges-by-smoking-status.png
│   ├── bmi-smoking-interaction.png
│   ├── regression-diagnostics.png
│   └── model-summary.txt
├── .gitignore
└── README.md
```
