# Build one row per NBA game (2015-16 to 2021-22) from the raw
# Basketball Reference exports. See data/README.md for the folder layout.
# Run from the repository root:  Rscript R/01_prepare_data.R

team_codes <- c(
  "Atlanta Hawks" = "ATL", "Boston Celtics" = "BOS", "Brooklyn Nets" = "BRK",
  "Charlotte Hornets" = "CHO", "Chicago Bulls" = "CHI",
  "Cleveland Cavaliers" = "CLE", "Dallas Mavericks" = "DAL",
  "Denver Nuggets" = "DEN", "Detroit Pistons" = "DET",
  "Golden State Warriors" = "GSW", "Houston Rockets" = "HOU",
  "Indiana Pacers" = "IND", "Los Angeles Clippers" = "LAC",
  "Los Angeles Lakers" = "LAL", "Memphis Grizzlies" = "MEM",
  "Miami Heat" = "MIA", "Milwaukee Bucks" = "MIL",
  "Minnesota Timberwolves" = "MIN", "New Orleans Pelicans" = "NOP",
  "New York Knicks" = "NYK", "Oklahoma City Thunder" = "OKC",
  "Orlando Magic" = "ORL", "Philadelphia 76ers" = "PHI",
  "Phoenix Suns" = "PHO", "Portland Trail Blazers" = "POR",
  "Sacramento Kings" = "SAC", "San Antonio Spurs" = "SAS",
  "Toronto Raptors" = "TOR", "Utah Jazz" = "UTA",
  "Washington Wizards" = "WAS")

FULL <- 25000  # placeholder for a (nearly) full arena, not a real count

# --- Team game logs: 30 teams x 7 seasons ---------------------------------
files <- dir("data/raw/Team Stats", full.names = TRUE, recursive = TRUE,
             pattern = "csv$")
if (length(files) == 0) stop("No raw data found. See data/README.md")

read_log <- function(f) {
  x <- read.csv(f, skip = 1, stringsAsFactors = FALSE)
  x <- x[x$X == "", ]               # keep home games, so each game appears once
  data.frame(
    Date     = format(as.Date(x$Date, "%Y/%m/%d"), "%Y/%m/%d"),
    Season   = sub(".*CSVs/([0-9-]+) .*", "\\1", f),
    TeamName = sub(".*Team Stats/(.*)/CSVs.*", "\\1", f),
    Opp      = x$Opp,
    HomeWin  = as.integer(x$W.L == "W"),
    Score    = x$Tm,
    OppScore = x$Opp.1,
    FGP      = x$FG.)
}
games <- do.call(rbind, lapply(files, read_log))

# --- Attendance: 2020-21 season -------------------------------------------
att_files <- dir("data/raw/Attendance", full.names = TRUE, recursive = TRUE,
                 pattern = "csv$")
att <- do.call(rbind, lapply(att_files, read.csv, stringsAsFactors = FALSE))
home_col <- grep("^Home", names(att), value = TRUE)[1]
att_col  <- grep("^Attend", names(att), value = TRUE)[1]
att <- data.frame(
  Date       = format(as.Date(att$Date, "%a, %b %d, %Y"), "%Y/%m/%d"),
  TeamName   = att[[home_col]],
  Attendance = as.numeric(gsub(",", "", att[[att_col]])))
att$Attendance[is.na(att$Attendance)] <- 0  # 7 unrecorded games had no audience

games <- merge(games, att, by = c("Date", "TeamName"), all.x = TRUE)

# Orlando "bubble" games (neutral site, no audience)
bubble <- games$Date >= "2020/07/31" & games$Date <= "2020/08/14"
games$Attendance[bubble] <- 0
games$Site <- ifelse(bubble, "Neutral", "Home")

# All other games are assumed to be full
games$Attendance[is.na(games$Attendance)] <- FULL
games$AttdLevel <- ifelse(games$Attendance == 0, "Empty",
                   ifelse(games$Attendance < FULL, "Partial", "Full"))

games$Team <- unname(team_codes[games$TeamName])
games$TeamName <- NULL
games <- games[order(games$Date, games$Team), ]

stopifnot(!anyNA(games$Team), !anyDuplicated(games[c("Date", "Team")]))
write.csv(games, "data/games.csv", row.names = FALSE)
cat(nrow(games), "games written to data/games.csv\n")
print(table(games$AttdLevel, games$Season))
