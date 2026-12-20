# Model results

Individual coefficients (two-sided Satterthwaite t tests) are shown with significance markers:
*** p < .001, ** p < .01, * p < .05, . p < .1. R2m and R2c are the marginal and
conditional R2. The time_after coefficient is the slope change. Each column is a separate model estimated on one stance group.

### Tables IV and V: baseline specification

| Term | Opened PRs (Permissive) | Opened PRs (Prohibited) | Closed PRs (Permissive) | Closed PRs (Prohibited) | Review Comments (Permissive) | Review Comments (Prohibited) | Time to Resolution (Permissive) | Time to Resolution (Prohibited) |
|---|---|---|---|---|---|---|---|---|
| Intercept | +1.864* | +3.012 | +2.004* | +3.029 | +0.987. | +0.787 | +3.348*** | +2.513 |
| log(stars) | -0.018 | +0.129 | -0.016 | +0.139 | -0.063* | -0.150 | -0.112* | -0.289* |
| log(contributors) | +0.434*** | +0.153 | +0.420*** | +0.191 | +0.206*** | +0.132 | +0.536*** | +1.209*** |
| log(commits) | +0.331*** | +0.362. | +0.317*** | +0.346. | -0.007 | -0.066 | -0.199* | -0.696** |
| log(repo age) | -0.387** | -0.637 | -0.395*** | -0.630 | -0.075 | +0.166 | +0.211 | +0.622 |
| time (beta) | +0.030* | +0.122* | +0.051** | +0.098. | +0.005 | -0.008 | +0.020 | +0.269*** |
| intervention (gamma) | -0.047 | +0.172 | +0.023 | +0.207 | +0.090* | +0.112 | -0.111 | -0.515 |
| time_after (delta) | -0.037* | -0.145. | -0.139*** | -0.156* | -0.025* | -0.042 | -0.044 | -0.400*** |
| R2m | 0.477 | 0.518 | 0.403 | 0.593 | 0.104 | 0.335 | 0.135 | 0.424 |
| R2c | 0.784 | 0.629 | 0.670 | 0.709 | 0.687 | 0.719 | 0.410 | 0.509 |

### Post-adoption slopes (beta + delta)

P = permissive, B = prohibited. Two-sided normal Wald tests with pointwise 95% intervals.

| Outcome | Group | Estimate | SE | Lower | Upper | p |
|---|---|---|---|---|---|---|
| Opened PRs | P | -0.0069 | 0.0126 | -0.0315 | 0.0178 | 0.5846 |
| Opened PRs | B | -0.0237 | 0.0608 | -0.1429 | 0.0955 | 0.6965 |
| Opened PRs | P-B | 0.0169 | 0.0621 | -0.1049 | 0.1386 | 0.7861 |
| Closed PRs | P | -0.0880 | 0.0165 | -0.1204 | -0.0556 | 1.006e-07 |
| Closed PRs | B | -0.0586 | 0.0516 | -0.1598 | 0.0426 | 0.2563 |
| Closed PRs | P-B | -0.0294 | 0.0542 | -0.1357 | 0.0768 | 0.5873 |
| Review Comments | P | -0.0198 | 0.0073 | -0.0342 | -0.0054 | 0.00692 |
| Review Comments | B | -0.0505 | 0.0199 | -0.0895 | -0.0115 | 0.01112 |
| Review Comments | P-B | 0.0307 | 0.0212 | -0.0109 | 0.0723 | 0.1478 |
| Time to Resolution | P | -0.0234 | 0.0238 | -0.0701 | 0.0232 | 0.3252 |
| Time to Resolution | B | -0.1310 | 0.0703 | -0.2688 | 0.0067 | 0.06223 |
| Time to Resolution | P-B | 0.1076 | 0.0742 | -0.0378 | 0.2531 | 0.1469 |

### Closure count diagnostic

Merged and unmerged counts disagree with total closures in 635 of 668 matched post-adoption bins. The trend cannot be attributed to either component.
