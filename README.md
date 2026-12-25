# NBA attendance and home advantage

Did home advantage shrink when NBA arenas were empty? This project fits
Bradley-Terry models to 8,289 regular-season games (2015-16 to 2021-22) and uses
the 2020-21 season, when some arenas were empty and others partly filled, to
compare home teams with and without fans.

![Home advantage by season](nba-home-advantage/figures/home_advantage.png)

## Results

- **Home advantage fell.** Between two equally strong teams, the home side was
  expected to win about 60% of games from 2015-16 to 2018-19 (59.5% to 61.4%),
  but 55.1% in 2020-21.
- **Home teams did better with fans in the building.** In 2020-21 they won 58.6%
  of games with a partial crowd and 50.6% of games with no crowd.
- **The difference holds after adjusting for team strength.** Compared with empty
  arenas, the home team's log-odds of winning were 0.25 higher in full arenas
  (p = 0.005) and 0.39 higher in partly filled ones (p = 0.002). Those two
  effects are not clearly different from each other.
- **The 2020-21 season was harder to predict.** Using the previous season's team
  strengths, the model picked 61% to 64% of winners in other seasons but 54.7% in
  2020-21.

![2020-21 home win rate](nba-home-advantage/figures/home_win_rate_2020_21.png)

## Method

1. Merge 210 team game logs (30 teams, 7 seasons) with 2020-21 attendance, and
   keep each game once.
2. Label each game Empty, Partial or Full.
3. Fit a Bradley-Terry model for each season: a logistic regression with +1 for
   the home team and -1 for the visitor. The coefficients are team strengths
   relative to Washington, and the intercept is the home advantage.
4. Add attendance level to a pooled model of 2018-19 to 2021-22.

## Limits

- Home advantage was still low in 2021-22 (55.2%), when we treated arenas as full.
  Empty seats may therefore not explain the whole drop.
- Attendance was collected only for 2020-21. Other games are assumed to be full,
  except the 86 played without fans at the neutral site in Orlando.
- The pooled model gives each team one strength across four seasons, although
  rosters changed.
- Which arenas let fans in was not random, so these are associations, not proof
  that crowds cause wins.

## Run it

Needs R (no extra packages) and the raw data described in
[data/README.md](nba-home-advantage/data/README.md).

```
cd nba-home-advantage
Rscript R/01_prepare_data.R
Rscript R/02_models.R
```

Tables are saved in `results/` and charts in `figures/`.

## Credits

Group research project by Robin (Chenzhao) Wang, Tommy Bi, Nathan Zhang and
Jeffery Feng in the 2022 CIS summer program, taught by Professor Jay Emerson. The scripts here are
a cleaned-up version of the group's R code and reproduce its model results.

Data: [Basketball Reference](https://www.basketball-reference.com/leagues/).
