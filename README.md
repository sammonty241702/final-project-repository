# Fantasy Football Player Ownership and Performance
Do players whose fantasy ownership rises score more PPR points the following week? This project brings together weekly Sleeper ownership and starting data, nflverse player statistics, and preseason average draft position (ADP) to make that comparison possible.

## Final dataset

The final CSV is [`outputs/ownership_and_fantasy_performance.csv`](outputs/ownership_and_fantasy_performance.csv). Each row represents one player in one week of the 2025 NFL regular season. The dataset covers quarterbacks, running backs, wide receivers, and tight ends. 

The dataset combines three measures that are collected separately by the original sources:

- **Fantasy roster activity** includes the reported Sleeper ownership and starting percentages and their changes from the previous week.
- **Player performance** includes the player’s PPR points for the current week and the following week.
- **Preseason draft expectations** are represented by ADP from 12-team PPR drafts. A lower ADP means the player was typically selected earlier.

## Data sources


1. [Sleeper weekly research data](https://api.sleeper.com/players/nfl/research/regular/2025/1): Ownership and starting values for Weeks 1–18. Used API requests by       week.
2. [Sleeper NFL player metadata](https://api.sleeper.app/v1/players/nfl): Player IDs, names, and positions used to prepare the ownership data. Used API request.
3. [nflverse data](https://github.com/nflverse/nflverse-data):  Weekly player records, teams, positions, and PPR points. File import through `nflreadr`.
4. [Fantasy Football Calculator](https://fantasyfootballcalculator.com/adp/ppr/12-team/all/2025): 2025 ADP for 12-team PPR drafts. Used HTML table scraping with `rvest`. 

## How to rebuild the dataset
