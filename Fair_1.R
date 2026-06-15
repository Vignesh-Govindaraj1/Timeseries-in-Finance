#install.packages('rvest')
library(rvest)
library(quantmod)

#To find stock symbol based on name:

get_stock_symbol = function(stock_name){
  
  stock_info = getSymbols(stock_name, src = "yahoo", auto.assign = FALSE)
  stock_symbol = attr(stock_info, 'symbol')
  return( stock_symbol)
  }

#Scrapping stock prices from yahoo finance 

scrape_yahoo_finance <- function(symbol){
  url = paste0("https://finance.yahoo.com/quote/", toupper(symbol), "/")
  
  page = read_html(url)
  price <- page %>% html_nodes(xpath = '//*[@id="quote-header-info"]/div[3]/div[1]/div/span[1]') %>% html_text() %>% as.numeric()
  
  #all_elements <- page %>% html_elements()
  
  #print(all_elements)
  
  cat("Stock Symbol", symbol, '\n')
  cat("Current Stock Price", price, '\n')
}

#Getting symbol imput from user 
cat("Enter the Stock Name: ")
stock_name <- trimws(readline())
stock_symbol = get_stock_symbol(stock_name)

scrape_yahoo_finance(stock_symbol)