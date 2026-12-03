

# Create a player information dataframe by extracting player IDs,
# GSIS IDs, names, positions, and teams from Sleeper's player database
players_df <- tibble(
  player_id = names(player_data),
  gsis_id = map_chr(player_data, pluck, "gsis_id", .default = NA_character_),
  first_name = map_chr(player_data, pluck, "first_name", .default = NA_character_),
  last_name = map_chr(player_data, pluck, "last_name", .default = NA_character_),
  position = map_chr(player_data, pluck, "position", .default = NA_character_),
  team = map_chr(player_data, pluck, "team", .default = NA_character_)
)

# Add player information to the historical ownership data
# Remove defenses, create full player names, and calculate weekly
# changes in ownership and starting percentages for each player
ownership_2025 <- research_2025 |>
  left_join(
    players_df |>
      select(player_id, gsis_id, first_name, last_name, position, team),
    by = "player_id"
  ) |>
  filter(position != "DEF") |>
  mutate(
    player_name = paste(first_name, last_name)
  ) |>
  arrange(player_id, week) |>
  group_by(player_id) |>
  mutate(
    ownership_change = owned - lag(owned),
    starting_change = started - lag(started)
  ) |>
  ungroup()

ownership_2025 <- ownership_2025 |>
  arrange(player_id, week) |>
  group_by(player_id) |>
  mutate(
    ownership_change = if_else(
      week - lag(week) == 1,
      owned - lag(owned),
      NA_real_
    ),
    starting_change = if_else(
      week - lag(week) == 1,
      started - lag(started),
      NA_real_
    )
  ) |>
  ungroup()

# Check for duplicate records by counting how many times
# each player appears in each week
ownership_2025 |>
  count(player_id, week) |>
  filter(n > 1)

# Rebuild the ownership dataset with player information
# joined to each player's weekly ownership records
ownership_2025 <- research_2025 |>
  left_join(
    players_df |>
      select(player_id, gsis_id, first_name, last_name, position, team),
    by = "player_id"
  )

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