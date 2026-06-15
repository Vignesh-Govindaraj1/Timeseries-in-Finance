library(zoo)
library(forecast)
library(lubridate)
library(tseries)
library(dplyr)



#Reading CSV files

nifty_data = read.csv("cleaned_nifty_data.csv", header = TRUE)
interest_data = read.csv("Interest_rate_data.csv", header = TRUE)
inflation_data = read.csv("Inflation_data.csv", header = TRUE)
gdp_data = read.csv("Gdp_data.csv", header = TRUE)
gdp_data$Date <- format(as.Date(paste0("01-", gdp_data$Date), format = "%d-%b-%y"), "%Y-%m")
head(interest_data)
head(nifty_data)
head(gdp_data)
head(inflation_data)
open_prices = as.numeric(nifty_data$Open)
low_prices = as.numeric(nifty_data$Low)
high_prices = as.numeric(nifty_data$High)
close_prices = as.numeric(nifty_data$Close)
volume = as.numeric(nifty_data$Volume)




#Converting the dataset to monthly dataset
nifty_data$Date = as.Date(nifty_data$Date, format="%d-%m-%Y")
nifty_data$MonthYear = format(nifty_data$Date, "%Y-%m")

#Calculate the mean values for each column except Date column
monthly_means = nifty_data %>%
  group_by(MonthYear) %>%
  summarise_all(mean)

write.csv(monthly_means, "nifty_50_monthly_means_output.csv", row.names = FALSE)
new_data = read.csv("nifty_50_monthly_means_output.csv")
print(new_data$ MonthYear)


# Merging the data set
merged_data_1 = merge(interest_data, inflation_data, by = "Date")
head(merged_data_1)

merged_data = merge(merged_data_1, gdp_data, by ="Date")
head(merged_data)

final_merged_data = merge(merged_data, new_data , by.x = "Date", by.y = "MonthYear")
head(final_merged_data)
write.csv(final_merged_data, "final_merged_file.csv", row.names = FALSE)


#time_series

time_series_data = read.csv("final_merged_file.csv")

head(time_series_data)
lm_data = lm(Close ~ Interest_Rate + Inflation_rate + Volume + Gdp, data = time_series_data)
summary(lm_data)
lm_data_1 = lm(Close ~Inflation_rate + Gdp ,data = time_series_data)
summary(lm_data_1)
lm_data_2 =lm(Close ~ Interest_Rate + Inflation_rate*Gdp+ Volume, data = time_series_data)
summary(lm_data_2)


time_series_data$Date =  as.Date(time_series_data$Date, format = "%Y")

close_time_series = ts(time_series_data$Close, start = 2013, end = 2023, frequency = 12)
interest_time_series = ts(time_series_data$Interest_Rate, start = 2013, end = 2023, frequency = 12)
gdp_time_series = ts(time_series_data$Gdp, start = 2013, end = 2023, frequency = 12)
inflation_time_series = ts(time_series_data$Inflation_rate, start = 2013, end = 2023, frequency = 12)
par(mfrow = c(4, 1))
plot(close_time_series, main = "Close Price Time Series", xlab = "Date", ylab = "Close", type = "l", col = "blue")
grid(col = "lightgray", lty = "dotted", lwd = par("lwd"), equilogs = TRUE)
plot(interest_time_series, main = "Interest Time Series", xlab = "Date", ylab = "Interest Rate", type = "l", col = "red")
grid(col = "lightgray", lty = "dotted", lwd = par("lwd"), equilogs = TRUE)
plot(gdp_time_series, main = "Gdp Time Series", xlab = "Date", ylab = "Gdp Rate", type = "l", col = "black")
grid(col = "lightgray", lty = "dotted", lwd = par("lwd"), equilogs = TRUE)
plot(inflation_time_series, main = "Inflation Time Series", xlab = "Date", ylab = "Inflation Rate", type = "l", col = "green")
grid(col = "lightgray", lty = "dotted", lwd = par("lwd"), equilogs = TRUE)
par(mfrow = c(1, 1))

#Ploting acf
acf(close_time_series, main ="close Price Time Series")
acf(interest_time_series, main = "Interest rate Time Series")

acf(gdp_time_series, main = "GDP rate Time Series")
acf(inflation_time_series, main = "Inflation rate Time Series")



#Adf Test

adf_close = adf.test(close_time_series)
adf_interest = adf.test(interest_time_series)
adf_gdp = adf.test(gdp_time_series)
adf_inflation = adf.test(inflation_time_series)

#Print the ADF test results
print(adf_close)
print(adf_interest)
print(adf_gdp)
print(adf_inflation)


#Decomposing Time_Series

close_diff = diff(close_time_series)
interest_diff = diff(interest_time_series)
gdp_diff = diff(gdp_time_series)
inflation_diff = diff(inflation_time_series)

#Decomposing the difference time series using stl

close_decomp = stl(close_diff , s.window = "periodic")
interest_decomp = stl(interest_diff, s.window = "periodic")
gdp_decomp = stl(gdp_diff , s.window = "periodic")
inflation_decomp = stl(inflation_diff , s.window = "periodic")

#Ploting original and decomposed time series

par(mfrow = c(2, 1))
plot(close_decomp, main = "Nifty Price Time Series Decomposition")
plot(interest_decomp, main = "Interest rate Time Series Decompositon ")
plot(gdp_decomp,main = "GDP Time Series Decompositon ")
plot(inflation_decomp,main = "Inflation rate Time Series Decompositon ")



time_series_data$Date =  as.Date(time_series_data$Date, format = "%Y")
last_date = max(time_series_data$Date)

# Convert 'last_date' to Date format
last_date = as.Date(last_date, format = "%Y-%m-%d")

# Generate forecast dates
forecast_dates = seq(from = last_date + 1, by = "months", length.out = 12)


#Fit SARIMA model
sarima_model = auto.arima(time_series_data$Close, xreg = cbind(time_series_data$Inflation_rate, time_series_data$Interest_Rate, time_series_data$Gdp), seasonal = TRUE)
forecast_dates = seq(from = max(time_series_data$Date) + 1, length.out = 12, by = "months")

#Forecast using SARIMA model
sarima_forecast = forecast(sarima_model, xreg = cbind(rep(mean(time_series_data$Inflation_rate), 12), rep(mean(time_series_data$Interest_Rate), 12), rep(mean(time_series_data$Gdp), 12)))


#Ploting the forecast 
plot(sarima_forecast, main = "SARIMA Forecast", col = 'red')  
grid(col = "lightgray", lty = "dotted", lwd = par("lwd"), equilogs = TRUE)
legend("topleft", legend = c("Original Data", "SARIMA Forecast"), col = c("red", "blue"), lty = 1, cex = 0.8)


## Residual Analysis


residuals = sarima_model$residuals

#ACF plot
acf(residuals)

#Histogram
hist(residuals)

#Q-Q plot for normality
qqnorm(residuals)
qqline(residuals, col = 2, lwd = 2)

#Box-Ljung test for autocorrelation
Box.test(residuals, lag = 1, type = "Ljung-Box")





