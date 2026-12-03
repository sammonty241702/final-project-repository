library(dplyr)
library(stringr)


# Attach player metadata using Sleeper's player ID. Each weekly record should
# match at most one metadata row so the join cannot multiply player-week rows.
ownership_2025 <- research_2025 |>
  left_join(players_df, by = "player_id") |>
  filter(position != "DEF") |>
  mutate(
    player_name = paste(first_name, last_name),
    player_name_original = player_name,
    player_name_clean = stringr::str_remove(
      player_name, " (I|II|III|IV|V)$"
    )
  ) |>
  # Only calculate changes between consecutive weeks
  arrange(player_id, week) |>
  group_by(player_id) |>
  mutate(
    ownership_change = if_else(
      week - lag(week) == 1, owned - lag(owned), NA_real_
    ),
    starting_change = if_else(
      week - lag(week) == 1, started - lag(started), NA_real_
    )
  ) |>
  ungroup()

# Select the NFL performance variables needed for the project
# from the full weekly statistics dataset
weekly_stats_clean <- weekly_stats |>
  select(
    player_id,
    week,
    fantasy_points,
    fantasy_points_ppr,
    passing_yards,
    passing_tds,
    rushing_yards,
    rushing_tds,
    receptions,
    receiving_yards,
    receiving_tds
  )



weekly_stats_combined <- weekly_stats |>
  filter(
    season_type == "REG",
    position %in% c("QB", "RB", "WR", "TE")
  ) |>
  select(
    player_id,
    player_display_name,
    position,
    week,
    team,
    passing_yards,
    rushing_yards,
    receiving_yards,
    receptions,
    passing_tds,
    rushing_tds,
    receiving_tds,
    fantasy_points_ppr
  ) |>
  left_join(
    ownership_2025,
    by = c(
      "player_display_name" = "player_name_clean",
      "week"
    )
  )

weekly_stats_combined <- weekly_stats_combined |>
  rename(
    player_id = player_id.x,
    position = position.x,
    team = team.x
  ) |>
  select(-player_id.y, -position.y,-first_name, -last_name, -gsis_id, -team.y, -player_name, -player_name_original)

weekly_stats_combined |>
  count(player_id, week) |>
  filter(n > 1)

# Count how many player-weeks have a reported ownership value and how many
# have enough consecutive-week data to calculate an ownership change.
weekly_stats_combined |>
  summarise(
    rows = n(),
    rows_with_ownership = sum(!is.na(owned)),
    rows_with_weekly_change = sum(!is.na(ownership_change))
  )
# Preserve the original names, then remove Roman numeral suffixes.
ownership_2025 <- ownership_2025 |>
  mutate(
    player_name_original = player_name,
    player_name_clean = str_replace_all(
      player_name, ' (I|II|III|IV|V)$', ''
    )
  )

ownership_and_stats <- weekly_stats_combined |>
  left_join(
    adp_df |>
      select(Name, Overall),
    by = join_by(player_display_name == Name),
    relationship = 'many-to-one'
  ) |>
  rename(adp = Overall) |>
  mutate(drafted = !is.na(adp))

ownership_and_stats |>
  filter(drafted == FALSE) |>
  distinct(player_display_name) |>
  arrange(player_display_name) |>
  View()

# Sort each player's records so lead() looks at their next recorded week.
# Use the next score only when it comes from the following calendar week.
# Leave NA for bye weeks, gaps in the data, and the end of the season.
ownership_and_stats <- ownership_and_stats |>
  arrange(player_id, week) |>
  group_by(player_id) |>
  mutate(
    next_week_points = if_else(
      lead(week) == week + 1,
      lead(fantasy_points_ppr),
      NA_real_
    )
  ) |>
  ungroup()


adp_df |>
  summarise(total_players = n_distinct(Name))

adp_df |>
  anti_join(
    ownership_and_stats,
    by = join_by(Name == player_display_name)
  ) |>
  View()

# Remove unnamed column
adp_df <- adp_df[, names(adp_df) != '']

# Select and rename relevant columns
adp_clean <- adp_df |>
  select(
    player_name = Name,
    position = Pos,
    adp = Overall,
    times_drafted = TimesDrafted
  )

glimpse(adp_clean)

# Identify ADP players missing from the combined dataset
unmatched_adp <- adp_clean |>
  anti_join(
    ownership_and_stats,
    by = join_by(player_name == player_display_name)
  ) |>
  arrange(adp)

View(unmatched_adp)

adp_clean <- adp_clean |>
  mutate(
    name_key = str_remove(player_name, ' (Jr\\.?|Sr\\.?|II|III|IV)$'),
    name_key = str_to_lower(name_key)
  )

ownership_and_stats <- ownership_and_stats |>
  mutate(
    name_key = str_remove(player_display_name, ' (Jr\\.?|Sr\\.?|II|III|IV)$'),
    name_key = str_to_lower(name_key)
  )

adp_clean |>
  count(name_key) |>
  filter(n > 1)

ownership_and_fantasy_performance <- ownership_and_stats |>
  select(
    player_display_name,
    position,
    week,
    team,
    fantasy_points_ppr,
    owned,
    started,
    ownership_change,
    starting_change,
    adp,
    next_week_points)|>
  arrange(desc(ownership_change))