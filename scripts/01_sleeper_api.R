library(httr2)
library(jsonlite)
library(dplyr)

#Sleeper API Request
url <- "https://api.sleeper.app/v1/players/nfl"

response <- request(url) |>
  req_perform()

players <- response |>
  resp_body_json()


#Player Add API Request
add_url <- "https://api.sleeper.app/v1/players/nfl/trending/add?lookback_hours=24&limit=25"

add_response <- request(add_url) |>
  req_perform()

adds <- add_response |>
  resp_body_json()

adds_df <- bind_rows(adds)

head(adds_df)


#Player Drop API Request
drop_url <- "https://api.sleeper.app/v1/players/nfl/trending/drop?lookback_hours=24&limit=25"

drop_response <- request(drop_url) |>
  req_perform()

drops <- drop_response |>
  resp_body_json()

drops_df <- bind_rows(drops)