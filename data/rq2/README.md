# RQ2 data dictionary

In `panels/main.csv`, each repository (`repo_name`) contributes 12 thirty-day bins, −6 to −1 and 1 to 6. The stance flag `prohibited` is 0 for permissive (P, 101) and 1 for prohibited (B, 12).

- Outcomes are opened PRs (`new_prs`), closed PRs (`prs_closed`), mean review comments (`review_comments_mean`) and resolution time in hours (`close_latency_h`).
- Models use log(1 + x) for outcomes and controls (`stars_at_adoption`, `pre_authors`, `pre_commits`, `pre_repo_age_days`). Collection-time controls are archived separately.
  The four controls are constant within each repository. `stars_at_adoption` counts cumulative star events through adoption from star history. `pre_authors` counts distinct PR authors before adoption, and `pre_commits` counts commits before adoption. These counts cover the available history beyond the six pre-adoption bins.
  `pre_repo_age_days` is the elapsed time in whole days from `created_at` in `data/rq1/repos_sampled_57331.csv` to `policy_first_date` in `data/rq1/confirmed_repos_615.csv`. The separate `repo_age_days` column uses the 2026-01-01 reference date for descriptive statistics and is excluded from the models.
- `time = bin + 7` gives the pre-adoption slope β. The coefficient of `intervention = I(bin > 0)` is the extrapolated level shift γ at bin zero. The coefficient of `time_after = max(bin, 0)` is the slope change δ.
- `results/tochi_tables_4_5.csv` gives individual coefficients with two-sided Satterthwaite t tests. `table_iv_v.csv` retains the three time-related terms per fit.
- `results/tochi_post.csv` gives β + δ in log units per bin and P minus B. The variance is Var(β) + Var(δ) + 2 Cov(β,δ), using the fitted fixed-effect covariance matrix. Independent group variances add for P minus B. Columns se, lo, hi and p give the standard error, pointwise 95% limits and two-sided normal Wald p-value.
