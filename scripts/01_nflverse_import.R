library(nflreadr)
library(dplyr)

#Import NFL weekly player stats
weekly_stats <- load_player_stats(
  seasons = 2025,
  summary_level = "week"
)

#Saving to imported_data folder
saveRDS(weekly_stats,
        "final-project-repository/data/imported_data/nflverse_weekly_stats.rds")