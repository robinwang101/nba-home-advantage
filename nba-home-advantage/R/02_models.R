# Bradley-Terry models of home advantage, by season and by attendance level.
# Run after 01_prepare_data.R:  Rscript R/02_models.R

g <- read.csv("data/games.csv", stringsAsFactors = FALSE)
seasons <- sort(unique(g$Season))
teams   <- sort(unique(g$Team))

# Design matrix: +1 for the home team, -1 for the visitor.
# Washington (WAS) is dropped, so it is the baseline with strength 0.
X <- matrix(0, nrow(g), length(teams), dimnames = list(NULL, teams))
X[cbind(seq_len(nrow(g)), match(g$Team, teams))] <- 1
X[cbind(seq_len(nrow(g)), match(g$Opp,  teams))] <- -1
stopifnot(all(rowSums(X) == 0))
X <- X[, teams != "WAS"]

# --- 1. One model per season; the intercept is the home advantage ---------
fits <- lapply(seasons, function(s) {
  d <- data.frame(HomeWin = g$HomeWin, X)[g$Season == s, ]
  glm(HomeWin ~ ., data = d, family = binomial)
})
names(fits) <- seasons
strength <- sapply(fits, coef)
rownames(strength)[1] <- "HomeAdvantage"
write.csv(round(strength, 3), "results/team_strength_by_season.csv")

home <- data.frame(
  Season   = seasons,
  Estimate = sapply(fits, function(m) coef(m)[1]),
  SE       = sapply(fits, function(m) summary(m)$coefficients[1, 2]))
home$HomeWinProb <- plogis(home$Estimate)  # two equally strong teams
write.csv(data.frame(Season = home$Season, round(home[-1], 3)),
          "results/home_advantage.csv", row.names = FALSE)

# --- 2. Use each season's model to predict the next season ----------------
acc <- data.frame(Season = seasons[-1], Accuracy = NA, AlwaysPickHome = NA)
for (i in seq_along(seasons)[-1]) {
  now <- g$Season == seasons[i]
  p <- predict(fits[[i - 1]], data.frame(X)[now, ], type = "response")
  acc$Accuracy[i - 1]       <- mean((p > 0.5) == g$HomeWin[now])
  acc$AlwaysPickHome[i - 1] <- mean(g$HomeWin[now])
}
write.csv(data.frame(Season = acc$Season, round(acc[-1], 3)),
          "results/next_season_accuracy.csv", row.names = FALSE)

# --- 3. Add attendance level, 2018-19 to 2021-22 --------------------------
r <- g$Season >= "18-19"
d <- data.frame(HomeWin = g$HomeWin, X, AttdLevel = factor(g$AttdLevel))[r, ]
m0 <- glm(HomeWin ~ . - AttdLevel, data = d, family = binomial)
m1 <- glm(HomeWin ~ ., data = d, family = binomial)
eff <- summary(m1)$coefficients[c("AttdLevelFull", "AttdLevelPartial"), ]
write.csv(signif(eff, 4), "results/attendance_effect.csv")

print(home, row.names = FALSE); print(acc); print(eff)
print(anova(m0, m1, test = "Chisq"))

# --- Figures ---------------------------------------------------------------
png("figures/home_advantage.png", 1500, 950, res = 180)
par(mar = c(4.5, 4.5, 3, 1))
i <- seq_along(seasons); lo <- home$Estimate - 1.96 * home$SE
hi <- home$Estimate + 1.96 * home$SE
plot(i, home$Estimate, type = "b", pch = 16, lwd = 2, col = "#1f5fa8",
     ylim = c(0, max(hi)), xaxt = "n", xlab = "Season",
     ylab = "Home advantage (log-odds)", las = 1,
     main = "Home advantage by season (95% interval)")
arrows(i, lo, i, hi, angle = 90, code = 3, length = 0.05, col = "#1f5fa8")
axis(1, i, paste0("20", seasons)); invisible(dev.off())

png("figures/home_win_rate_2020_21.png", 1200, 950, res = 180)
par(mar = c(4.5, 4.5, 3, 1))
c21 <- g[g$Season == "20-21", ]
w <- tapply(c21$HomeWin, c21$AttdLevel, mean); n <- table(c21$AttdLevel)
b <- barplot(100 * w, ylim = c(0, 70), las = 1, col = c("#b9c4d0", "#1f5fa8"),
             border = NA, ylab = "Home win rate (%)",
             names.arg = paste0(names(w), "\n(", n, " games)"),
             main = "2020-21 season: empty vs partly filled arenas")
text(b, 100 * w + 3, sprintf("%.1f%%", 100 * w)); invisible(dev.off())
