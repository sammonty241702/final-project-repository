library(rvest)
library(dplyr)
library(tibble)

adp_page <- read_html(
  'https://fantasyfootballcalculator.com/adp/ppr/12-team/all/2025'
)

# Identify tables on the webpage
adp_tables <- adp_page |>
  html_elements('table')

length(adp_tables)

# Extract the ADP table
adp_df <- adp_tables[[1]] |>
  html_table()

# Inspect the data
glimpse(adp_df)
View(adp_df)