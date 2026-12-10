# DSC 210 Final Project
# Script 1: Sleeper API
# Purpose: Retrieve NFL player information

library(httr2)
library(jsonlite)
library(dplyr)
library(purrr)
library(stringr)

research_weeks <- list()

for (week in 1:18) {
  
  research_url <- paste0(
    "https://api.sleeper.com/players/nfl/research/regular/2025/",
    week
  )
  
  research_response <- request(research_url) |>
    req_perform()
  
  research_data <- research_response |>
    resp_body_json()
  
  week_df <- tibble(
    player_id = names(research_data),
    week = week,
    owned = map_dbl(research_data, pluck, "owned", .default = NA_real_),
    started = map_dbl(research_data, pluck, "started", .default = NA_real_)
  )
  
  research_weeks[[week]] <- week_df
}

# Combine all 18 weeks
research_2025 <- bind_rows(research_weeks)

#Saving to imported_data folder
saveRDS(
  research_2025,
  'final-project-repository/data/imported_data/research_2025.rds'
)

# Get player information
url <- "https://api.sleeper.app/v1/players/nfl"

response <- request(url) |>
  req_perform()

player_data <- response |>
  resp_body_json()

# Organize player information
players_df <- tibble(
  player_id = names(player_data),
  gsis_id = map_chr(player_data, pluck, "gsis_id", .default = NA_character_),
  first_name = map_chr(player_data, pluck, "first_name", .default = NA_character_),
  last_name = map_chr(player_data, pluck, "last_name", .default = NA_character_),
  position = map_chr(player_data, pluck, "position", .default = NA_character_),
  team = map_chr(player_data, pluck, "team", .default = NA_character_)
)