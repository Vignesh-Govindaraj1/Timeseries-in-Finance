
# Load required libraries
library(dplyr)
library(tidyr)

data = read.csv("cleaned_nifty_data.csv", header = TRUE)
# Convert the 'Date' column to Date format
data$Date <- as.Date(data$Date, format="%d-%m-%Y")

# Create a new column 'MonthYear' to store the monthly values
data$MonthYear <- format(data$Date, "%Y-%m")

# Calculate the mean values for each column except 'Date' and 'MonthYear' grouping by 'MonthYear'
monthly_means <- data %>%
  group_by(MonthYear) %>%
  summarise_all(mean)

# Write the result to a new CSV file
write.csv(monthly_means, "monthly_means_output.csv", row.names = FALSE)




