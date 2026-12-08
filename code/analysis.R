# SE375 DOE Project: Statapult screening experiment and targeting
# Run from the repository root:  Rscript code/analysis.R
# Uses base R only, so no packages need to be installed.

# 1. Load data ---------------------------------------------------------------
screen <- read.csv("data/screening.csv")
target <- read.csv("data/targeting.csv")
dir.create("figures", showWarnings = FALSE)

screen$Stop       <- factor(screen$stop, levels = c(1, 4))
screen$Tension    <- factor(screen$tension, levels = c(1, 4))
screen$Projectile <- factor(screen$projectile, levels = c("Smooth", "Dimpled"))

# 2. Design check: 2^3 full factorial, 4 replicates per cell -----------------
print(xtabs(~ Stop + Tension + Projectile, screen))

# 3. Descriptive statistics for each treatment combination -------------------
cells <- aggregate(distance ~ Stop + Tension + Projectile, screen,
                   function(x) c(mean = mean(x), sd = sd(x),
                                 min = min(x), max = max(x)))
print(do.call(data.frame, cells), digits = 4)

# 4. Full model: all main effects and interactions ---------------------------
full <- aov(distance ~ Stop * Tension * Projectile, data = screen)
print(summary(full))

# Effect sizes in inches/units of distance (high level minus low level)
coded <- transform(screen,
                   S = ifelse(stop == 4, 1, -1),
                   T = ifelse(tension == 4, 1, -1),
                   P = ifelse(projectile == "Dimpled", 1, -1))
fit <- lm(distance ~ S * T * P, data = coded)
print(round(2 * coef(fit)[-1], 3))
print(summary(fit))

# 5. Assumption checks -------------------------------------------------------
print(shapiro.test(residuals(full)))                      # normality
spread <- abs(residuals(full))                            # equal variance
print(anova(lm(spread ~ interaction(screen$Stop, screen$Tension,
                                    screen$Projectile))))  # Levene (mean)

# Sensitivity: repeat on the log scale in case variance grows with distance
print(summary(aov(log(distance) ~ Stop * Tension * Projectile, data = screen)))

# Drift over run order
print(summary(lm(residuals(full) ~ screen$trial))$coefficients)

# 6. Reduced model (terms with p < 0.05) ----------------------------------
reduced <- lm(distance ~ Stop * Tension + Projectile, data = screen)
print(summary(reduced))
print(anova(reduced, fit))   # do the dropped terms matter?
new <- expand.grid(Stop = levels(screen$Stop), Tension = levels(screen$Tension),
                   Projectile = levels(screen$Projectile))
print(cbind(new, predict(reduced, new, interval = "prediction")))

# 7. Targeting shots (target = 20) -------------------------------------------
goal <- 20
cat("Mean:", mean(target$distance), " SD:", sd(target$distance),
    " Mean abs error:", mean(abs(target$distance - goal)), "\n")
print(t.test(target$distance, mu = goal))

# 8. Figures -----------------------------------------------------------------
png("figures/boxplot.png", 1400, 800, res = 150)
par(mar = c(9, 4, 3, 1))
boxplot(distance ~ Stop + Tension + Projectile, data = screen, las = 2,
        xlab = "", ylab = "Distance", sep = " / ",
        main = "Distance by Stop / Tension / Projectile")
invisible(dev.off())

png("figures/interaction.png", 1000, 800, res = 150)
with(screen, interaction.plot(Tension, Stop, distance, type = "b",
     pch = c(16, 17), ylab = "Mean distance",
     main = "Stop x Tension interaction"))
invisible(dev.off())

png("figures/main_effects.png", 1500, 600, res = 150)
par(mfrow = c(1, 3))
for (f in c("Stop", "Tension", "Projectile")) {
  m <- tapply(screen$distance, screen[[f]], mean)
  plot(1:2, m, type = "b", pch = 16, xaxt = "n", xlim = c(0.7, 2.3),
       ylim = c(20, 70), xlab = f, ylab = "Mean distance", main = f)
  axis(1, 1:2, names(m))
}
invisible(dev.off())

png("figures/diagnostics.png", 1200, 1200, res = 150)
par(mfrow = c(2, 2))
plot(full)
invisible(dev.off())
