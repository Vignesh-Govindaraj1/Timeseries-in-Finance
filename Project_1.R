library(tseries)
library(rugarch)
library(ggplot2)
library(tidyverse)
library(lubridate)
library(ggplot2)
library(dplyr)
library(ts)
library(forecast)

#Loading data set
nifty_data = read.csv("cleaned_nifty_data.csv", header = TRUE)
interest_data = read.csv("Interest_rate_data.csv")
inflation_data = read.csv("Inflation_data.csv")
gdp_data = read.csv("GDP_Rate.csv")

#Converting to Date format:

nifty_data$Date = ymd(nifty_data$Date)
interest_data$Date = ymd(interest_data$Date)
inflation_data$Date = ymd(inflation_data$Date)
gdp_data$Date = ymd(gdp_data$Date)

head(interest_data)
head(inflation_data)
head(gdp_data)
head(nifty_data)

# # Add X-axis with years
# nifty_time_series = ts( data = nifty_subset, frequency = 12)
# interest_time_series = ts( data = interest_subset, frequency = 12)
# inflation_time_series = ts( data = inflation_subset, frequency = 12)
# gdp_time_series = ts( data = gdp_subset, frequency = 12)
# plot(nifty_time_series)
# plot(interest_time_series)
# plot(inflation_time_series)
# plot(gdp_time_series)



# Creating time series object for Price and Volume:
nifty_time_series <- ts(nifty_data, start = min(nifty_data$Date), end = max(nifty_data$Date))

# Creating line chart using time series 

#For Open Price
ggplot(nifty_data, aes(x = Date, y = Open)) +
  geom_line() +
  theme_bw() +
  labs(
    title = "Time Series of Daily Open Price",
    x = "Date",
    y = "Price Open"
  )

#For High Price
ggplot(nifty_data, aes(x = Date, y = High)) +
  geom_line() +
  theme_bw() +
  labs(
    title = "Time Series of Daily High Price",
    x = "Date",
    y = "Price High"
  )

#For Close Price
ggplot(nifty_data, aes(x = Date, y = Close)) +
  geom_line() +
  theme_bw() +
  labs(
    title = "Time Series of Daily Close Price",
    x = "Date",
    y = "Price Volume"
  )

#For Volume:
#For Open Price
ggplot(nifty_data, aes(x = Date, y = Volume)) +
  geom_line() +
  theme_bw() +
  labs(
    title = "Time Series of Daily Volume",
    x = "Date",
    y = "Volume"
  )


#Creating time series for interest data:
interest_data$Date <- as.Date(interest_data$Date)
interest_data$Interest <- na.locf(interest_data$Interest, na.rm = FALSE)



# Creating time series object for Price and Volume:
nifty_time_series <- ts(nifty_data[, c("Open", "High", "Close", "Volume")], start = min(nifty_data$Date), end = max(nifty_data$Date))


ggplot(nifty_time_series, aes(x = Date, y = High)) +
  geom_line() +
  theme_bw() +
  labs(
    title = "Time Series of Daily Volume",
    x = "Date",
    y = "High"
  )

# Plot the time series
ggplot(nifty_time_series, aes(x = Date)) +
  geom_line(aes(y = Open),color = 'black') +
  geom_line(aes(y = High), color = "green") +
  geom_line(aes(y = Close), color = "red")  +
  theme_bw() +
  labs(
    title = "Time Series of Nifty Price Indicators",
    x = "Date",
    y = "Price or Volume"
  )




