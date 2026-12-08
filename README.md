# SE375 Project: Statapult Screening and Targeting
CDT Jacob Biron and CDT Chad Haley, Section J2

**Presentation video:** https://usarmywestpoint-my.sharepoint.com/:v:/r/personal/jacob_biron_westpoint_edu/Documents/Recordings/Call%20with%20Haley,%20Chad%20A%20CDT%202028-20261207_220716-Meeting%20Recording.mp4?d=w722718e3eab24b65b3114e134f640426&csf=1&web=1&e=XJFgie&nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJTdHJlYW1XZWJBcHAiLCJyZWZlcnJhbFZpZXciOiJTaGFyZURpYWxvZy1MaW5rIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXcifX0%3D

## 1. Problem
Identify which Statapult settings, and which interactions, significantly affect launch distance, then use the results to hit an assigned target distance of 20.

## 2. Design
2^3 full factorial with 4 replicates per treatment (32 runs).

| Factor | Low | High |
|---|---|---|
| Stop angle | 1 | 4 |
| Tension pin | 1 | 4 |
| Projectile | Smooth | Dimpled |

Held constant: hook position 1, arm angle 4.

Run the analysis from the repository root with `Rscript code/analysis.R`. Data are in `data/`.

## 3. Results

![Boxplot](figures/boxplot.png)

| Term | Effect (high minus low) | F(1,24) | p |
|---|---|---|---|
| Tension | -31.94 | 316.8 | < 0.001 |
| Stop | -24.06 | 179.8 | < 0.001 |
| Stop x Tension | 21.44 | 142.7 | < 0.001 |
| Projectile (Dimpled minus Smooth) | 4.06 | 5.1 | 0.033 |
| Stop x Projectile | 0.44 | 0.06 | 0.810 |
| Tension x Projectile | 1.06 | 0.35 | 0.559 |
| Stop x Tension x Projectile | -2.31 | 1.66 | 0.210 |

<img width="860" height="285" alt="AdobeExpressPhotos_6cad194dd8754986a74162a87fe3fcde_CopyEdited" src="https://github.com/user-attachments/assets/4101da4c-11da-4273-bb6a-62cddd2efadf" />

![Main effects](figures/main_effects.png)
![Interaction](figures/interaction.png)

Stop and tension interact strongly, so their main effects should not be read alone. At tension 1, moving the stop from 1 to 4 reduces mean distance by 45.5. At tension 4, the same change reduces it by only 2.6. Dimpled balls travel about 4 farther on average, a small effect next to the other two.

### Assumptions
![Diagnostics](figures/diagnostics.png)

- Normality: Shapiro-Wilk p = 0.461, no evidence against it.
- Equal variance: Levene (mean-centered) p = 0.065. This is borderline, so the model was repeated on log(distance). The same terms were significant.
- Run-order drift: slope p = 0.125, no significant trend.

<img width="1350" height="354" alt="AdobeExpressPhotos_adfa7741cf2947718c957f0086a2ecea_CopyEdited" src="https://github.com/user-attachments/assets/bfd6b88a-92bc-4af4-a676-3e67812a25d2" />

### Reduced model
`distance ~ Stop * Tension + Projectile`: R-squared 0.961, adjusted 0.955, residual standard error 4.99. Dropping the other three interactions does not significantly worsen the fit (p = 0.567).

<img width="437" height="230" alt="image" src="https://github.com/user-attachments/assets/b3afdf05-faa0-471a-b13c-73f769ba4bb9" />

## 4. Targeting
Settings: stop 4, tension 4, smooth ball, hook position 3, arm angle 4.

| Shot | Distance | Absolute error |
|---|---|---|
| 1 | 18 | 2 |
| 2 | 22 | 2 |
| 3 | 20 | 0 |

Mean 20.0, SD 2.0, mean absolute error 1.33, 95% CI for the mean 15.0 to 25.0.

<img width="705" height="314" alt="AdobeExpressPhotos_fc726ea155f745f5aab4481ed7439882_CopyEdited" src="https://github.com/user-attachments/assets/16670460-f2c0-416b-8025-dde4b563a726" />


The lowest-distance treatment in the screening experiment (stop 4, tension 4, smooth) averaged 28.25, above the target. Hook position was changed from 1 to 3 to shorten the shot based off the judgement that the lower hook position would lower the distance of the shot. Hook position was not varied in the screening experiment, so the model does not predict its effect.

## 5. Conclusions and Recommendations
1. Use tension and stop angle together for coarse range adjustment.
2. Treat projectile type as a fine adjustment.
3. The mean of the targeting shots matched the target, but three shots leave a wide interval. Individual shots can still miss.
4. Next experiment: vary hook position (and arm angle) so that targeting does not rely on an untested factor.

## 6. Limitations
- Hook position and arm angle were held constant, so their effects and interactions are unknown.
- Only two levels per factor were tested, so curvature cannot be assessed.
- Results apply to the one Statapult and crew used.
