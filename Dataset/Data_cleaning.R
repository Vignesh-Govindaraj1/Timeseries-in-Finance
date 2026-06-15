# Load necessary library
library(dplyr)

# Specify the file you want to clean
file_to_clean <- "combined_nifty_data.csv"  # Change this to the actual file name


# Read the CSV file, explicitly specifying date format
current_data <- read.csv(file_to_clean, header = TRUE, stringsAsFactors = FALSE)

# Convert 'Date' column to Date format
current_data$Date <- as.Date(current_data$Date, format="%Y-%m-%d")

# Convert 'Open', 'High', 'Low', 'Close', 'Adj.Close' columns to numeric
numeric_columns <- c('Open', 'High', 'Low', 'Close', 'Adj.Close')
current_data[, numeric_columns] <- lapply(current_data[, numeric_columns], as.numeric)

# Convert 'Volume' column to integer
current_data$Volume <- as.integer(current_data$Volume)

# Remove rows with NA values
current_data <- current_data[complete.cases(current_data), ]

# Remove rows where 'Volume' is zero
current_data <- current_data[current_data$Volume != 0, ]

# Print the cleaned data
print(current_data)

# Save the cleaned data to a new CSV file
write.csv(current_data, 'cleaned_nifty_data.csv', row.names = FALSE)

