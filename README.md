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
This project was developed using R 4.6.1. To rebuild the dataset, install R and Quarto along with the R packages used in `import_data.qmd` and `cleaned_data.qmd`. Open the repository in RStudio, or run the following commands from the repository root.

quarto render scripts/import_data.qmd
quarto render scripts/cleaned_data.qmd


1. import_data.qmd collects the source data and saves it as CSV files in data/imported_data/. This step requires an internet connection.
2. cleaned_data.qmd reads the saved CSVs, prepares the source tables, joins them, and calculates the week-to-week fields. It saves the cleaned tables in data/cleaned_data/ and the final dataset in outputs/.
3. _quarto.yml sets Quarto to run from the repository root so both documents use the same relative file paths.

## How to interpret the weekly fields

On a Week 5 row, the ownership change is the Week 5 ownership percentage minus the Week 4 percentage. For example, a rise from 20% to 25% is a change of 5 percentage points. The next-week PPR value on that same row comes from Week 6.

Weekly changes require records from consecutive weeks. If the preceding week’s ownership is unavailable, the ownership change is `NA`. If the following week’s score is unavailable, next-week PPR points are `NA`. A recorded zero remains `0`.

## Kaggle Link
