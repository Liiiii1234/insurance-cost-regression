library(vioplot)
library(corrplot)

cat("-------Exploratory Data Analysis-------\n")

# S1: Data overview
cat("\n-------Step 1: Data overview-------\n")
data <- read.csv("Dataset3_Insurance.csv")

cat("Dataset shape:", nrow(data), "rows,", ncol(data), "columns\n\n")

cat("Columns names:", colnames(data), "\n\n")

cat("Data structure--------\n")
str(data)

cat("\nFirst 5 rows of dataset--------\n")
print(head(data, 5))


# S2: Descriptive statistics
cat("\n-------Step 2: Descriptive statistics-------\n")
print(summary(data))

cat("\nStandard deviation for numeric columns--------\n")
numeric_data <- data[, sapply(data, is.numeric)]
print(sapply(numeric_data, sd))


# S3: Data Cleaning
cat("\n-------Step 3: Data cleaning-------\n")

# Check missing values
cat("\nCheck missing value:\n")
print(colSums(is.na(data)))  #

# Check duplicates
cat("\nCheck duplicate value:\n")

cat("Number of duplicate:", sum(duplicated(data)), "\n")  

duplicates <- data[duplicated(data) | duplicated(data, fromLast = TRUE), ]

# Remove duplicates
if (nrow(duplicates) > 0) {
  cat("Duplicate rows:\n")
  print(duplicates)
  data <- data[!duplicated(data), ]
  cat("\nDuplicate rows are deleted successfully.\n")
} 


# S4: Univariate analysis

# Plot charges histogram
charges_h <- hist(data$charges, 
                  col = "steelblue", border = "white", breaks = 30, 
                  main = "Distribution of Medical Charges", 
                  xlab = "Charges")

# Add horizontal grid lines
abline(h = axTicks(2), col = "gray", lty = 3)

# Add vertical line for mean value
lines(x = c(mean(data$charges), mean(data$charges)), 
      y = c(0, max(charges_h$counts)),                
      col = "navyblue", lwd = 2, lty = 2) 
text(x = mean(data$charges), 
     y = max(charges_h$counts) * 0.7, 
     labels = "Mean", 
     col = "navyblue",  
     font = 2, 
     pos = 4)

# Add vertical line for median value
lines(x = c(median(data$charges), median(data$charges)), 
      y = c(0, max(charges_h$counts)), 
      col = "darkorange", lwd = 2, lty = 1)  
text(x = median(data$charges), 
     y = max(charges_h$counts) * 0.7,   
     labels = "Median", 
     col = "darkorange", 
     font = 2, 
     pos = 2)

# Add legend
legend("topright",  
       c(paste("Mean =", round(mean(data$charges), 2)),
         paste("Median =", round(median(data$charges), 2))),
       col = c("navyblue", "darkorange"),  
       lwd = 2,
       lty = c(2, 1),
       bty = "n")



# Plot BMI histogram
bmi_h <- hist(data$bmi, 
     col = "coral", border = "white", breaks = 30, 
     main = "Distribution of BMI", 
     xlab = "BMI")

# Add horizontal grid lines
abline(h = axTicks(2), col = "gray", lty = 3)

# Add vertical lines for mean value and median value
lines(x = c(mean(data$bmi), mean(data$bmi)),   
      y = c(0, max(bmi_h$counts)),                
      col = "darkred", lwd = 2, lty = 2)
text(x = mean(data$bmi),     
     y = max(bmi_h$counts)*0.95,  
     labels = "Mean",       
     col = "darkred", 
     font = 2,             
     pos = 4)   

lines(x = c(median(data$bmi), median(data$bmi)), 
      y = c(0, max(bmi_h$counts)), 
      col = "navy", lwd = 2, lty = 1)
text(x = median(data$bmi), y = max(bmi_h$counts)*0.7,
     labels = "Median", col = "navy", font = 2, pos = 2)

# Add legend
legend("topright",
       c(paste("Mean =", round(mean(data$bmi), 2)),
         paste("Median =", round(median(data$bmi), 2))),
       col = c("darkred", "navy"),
       lwd = 2,
       lty = c(2, 1),
       bty = "n") 



# Plot age histogram
age_h <- hist(data$age, 
              col = "skyblue1",    
              breaks = 20,         
              main = "Distribution of Age", 
              xlab = "Age")

# Add horizontal grid lines
abline(h = axTicks(2), col = "gray", lty = 3)

# Add vertical lines for mean value and median value
lines(x = c(mean(data$age), mean(data$age)),
      y = c(0, max(age_h$counts)),
      col = "darkgreen", lwd = 2, lty = 2)
text(x = mean(data$age),
     y = max(age_h$counts)*0.95,
     labels = "Mean",
     col = "darkgreen",
     font = 2,
     pos = 4)

lines(x = c(median(data$age), median(data$age)),
      y = c(0, max(age_h$counts)),
      col = "darkviolet", lwd = 2, lty = 1)
text(x = median(data$age),
     y = max(age_h$counts)*0.7,
     labels = "Median",
     col = "darkviolet",
     font = 2, pos = 2)

# Add legend
legend("topright",
       c(paste("Mean =", round(mean(data$age), 2)),
         paste("Median =", round(median(data$age), 2))),
       col = c("darkgreen", "darkviolet"),
       lwd = 2,
       lty = c(2, 1),
       bty = "n")



# Plot children bar chart
counts <- table(data$children)
bp <- barplot(counts, 
              col = "goldenrod", border = "white",
              main = "Number of Children", 
              xlab = "Children", ylab = "Count",
              ylim = c(0, max(counts) * 1.2))

# Add horizontal grid lines
abline(h = axTicks(2), col = "gray", lty = 3)

# Add count labels above each bar
text(x = bp,
     y = counts + 15,
     labels = counts,
     font = 1, cex = 1.2)



#  Variable Relationship Visualization

# Correlation analysis
numeric_data <- data[, sapply(data, is.numeric)]

cor_matrix <- cor(numeric_data)

# Plot correlation matrix heatmap
corrplot(cor_matrix,
         method = "color",
         type = "full",
         addCoef.col = "black",
         tl.col = "black",
         tl.srt = 45,
         diag = FALSE,
         title = "Correlation Matrix (Numeric Variables Only)",
         mar = c(0,0,2,0))


# Plot violin plot of charges by smoking status
vioplot(charges ~ smoker, data = data, 
        col = c("lightpink", "lightblue"), 
        main = "Charges by Smoking Status", ylab = "Charges")



# Multivariate interaction analysis

# Plot scatter plot of age vs charges by smoking status
plot(data$age, data$charges, 
     col = ifelse(data$smoker == "yes", "firebrick", "royalblue"), 
     pch = 16,        
     cex = 0.8,       
     main = "Age vs Charges by Smoker Status",
     xlab = "Age", ylab = "Charges")

legend("topleft", legend = c("Smoker: Yes", "Smoker: No"), 
       col = c("firebrick", "royalblue"), pch = 16)

# Plot scatter plot of BMI vs charges by smoking status
plot(data$bmi, data$charges, 
     col = ifelse(data$smoker == "yes", "firebrick", "royalblue"), 
     pch = 16, cex = 0.8, 
     main = "BMI vs Charges by Smoker Status",
     xlab = "BMI", ylab = "Charges")

legend("topleft", legend = c("Smoker: Yes", "Smoker: No"), 
       col = c("firebrick", "royalblue"), pch = 16, lwd = 2)


# Plot jittered scatter plot of charges by number of children and smoking status
set.seed(0)

plot(jitter(data$children, factor = 1.5), data$charges, 
     col = ifelse(data$smoker == "yes", "firebrick", "royalblue"), 
     pch = 16, cex = 0.8, 
     main = "Charges by Children (Jittered) and Smoker Status",
     xlab = "Number of Children", ylab = "Charges",
     xaxt = "n") 

axis(1, at = 0:5) 

legend("topleft", legend = c("Smoker: Yes", "Smoker: No"), 
       col = c("firebrick", "royalblue"), pch = 16)


cat("\n-------Multiple Linear Regression-------\n")
data$smoker <- as.factor(data$smoker)

# Fit the model
model <- lm(charges ~ age + bmi + children + smoker + bmi:smoker, 
            data = data)

print(summary(model))



cat("\n-------ANOVA Table for the Regression Model-------\n")

# Get sample size and number of estimators 
n <- nrow(data)
p <- length(coef(model)) 

# Get basic components
y <- data$charges            
y_hat <- fitted(model)        
y_bar <- mean(y)            

# Calculate sum of squares
SSTO <- sum((y - y_bar)^2)    
SSR <- sum((y_hat - y_bar)^2) 
SSE <- sum(resid(model)^2)    

# Calculate degrees of freedom
df_reg <- p - 1                   
df_error <- n - p        
df_total <- n - 1    

# Calculate mean squares 
MSR <- SSR / df_reg          
MSE <- SSE / df_error         

# Calculate F-statistic and p-value
F_stat <- MSR / MSE
p_value <- pf(F_stat, df_reg, df_error, lower.tail = FALSE)
# Format p-value representation
p_value_formatted <- ifelse(p_value < 2.2e-16, "< 2.2e-16", formatC(p_value, format = "e", digits = 4))

# print the ANOVA table
anova_table <- data.frame(
  Source = c("Regression", "Error", "Total"),
  DF = c(df_reg, df_error, df_total),
  Sum_Sq = c(SSR, SSE, SSTO),
  Mean_Sq = c(MSR, MSE, NA),
  F_value = c(round(F_stat), NA, NA),
  P_value = c(formatC(p_value_formatted, format = "e", digits = 4), NA, NA)
)

print(anova_table)


cat("\n-------Diagnostics-------\n")

# Set plotting panel to 2 rows and 2 columns
par(mfrow = c(2, 2))

# Generate 4 regression diagnostic plots
plot(model)

# Reset plotting panel
par(mfrow = c(1, 1))

