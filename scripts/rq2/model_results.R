# Generate MODEL_RESULTS.md: full coefficient tables for the main models.
# Run from the package root: Rscript scripts/rq2/model_results.R
#
# Layout follows Tables IV and V: one row per term, one column per outcome and
# stance, with R2m and R2c at the bottom of each block.

suppressMessages({library(lme4); library(lmerTest)})

root <- '.'
out_file <- file.path(root, 'MODEL_RESULTS.md')

base <- function(p) file.path(root, 'data/rq2/panels', p)

configs <- list(
  Baseline        = list(panel = base('main.csv'),
                         ctrl = 'log_stars_at_adoption + log_pre_authors + log_pre_commits + log_pre_repo_age_days',
                         vars = c('log_new_prs', 'log_prs_closed', 'log_review_comments_mean', 'log_close_latency_h'))
)

labels <- c('Opened PRs', 'Closed PRs', 'Review Comments', 'Time to Resolution')
ctrl_labels <- c('(Intercept)' = 'Intercept', 'time' = 'time (beta)', 'intervention' = 'intervention (gamma)',
                 'time_after' = 'time_after (delta)')

r2 <- function(m) {
  X <- model.matrix(m); b <- fixef(m); vf <- var(as.vector(X %*% b))
  vc <- as.data.frame(VarCorr(m)); vr <- sum(vc$vcov[vc$grp != 'Residual'])
  ve <- attr(VarCorr(m), 'sc')^2
  c(vf / (vf + vr + ve), (vf + vr) / (vf + vr + ve))
}

stars <- function(p) ifelse(p < .001, '***', ifelse(p < .01, '**', ifelse(p < .05, '*', ifelse(p < .1, '.', ''))))

fmt <- function(est, p) sprintf('%+.3f%s', est, stars(p))

fit_block <- function(panel, ctrl, vars, label) {
  d <- read.csv(panel)
  d$repo_name <- factor(d$repo_name)
  row_labels <- c('(Intercept)', 'time', 'intervention', 'time_after')
  disp <- c('Intercept', 'time (beta)', 'intervention (gamma)', 'time_after (delta)')
  # collect coefficients per column (outcome-major, then stance)
  coefs <- list(); r2m <- numeric(0); r2c <- numeric(0)
  for (i in seq_along(vars)) {
    for (g in c(0, 1)) {
      s <- subset(d, prohibited == g); s <- s[!is.na(s[[vars[i]]]), ]
      m <- lmer(as.formula(paste0(vars[i], ' ~ time + intervention + time_after + ', ctrl,
                                  ' + (1|repo_name)')), data = s, REML = FALSE)
      co <- summary(m)$coefficients
      ctrl_terms <- setdiff(rownames(co), c('(Intercept)', 'time', 'intervention', 'time_after'))
      coefs[[length(coefs) + 1]] <- list(co = co, ctrl = ctrl_terms)
      fit <- r2(m); r2m <- c(r2m, fit[1]); r2c <- c(r2c, fit[2])
    }
  }
  cn <- c()
  for (i in seq_along(vars)) cn <- c(cn, paste0(labels[i], ' (Permissive)'), paste0(labels[i], ' (Prohibited)'))
  # control labels by position
  ctrl_names <- c('log(stars)', 'log(contributors)', 'log(commits)', 'log(repo age)')
  hdr <- paste0('| Term | ', paste(cn, collapse = ' | '), ' |')
  sep <- paste0('|', paste(rep('---', length(cn) + 1), collapse = '|'), '|')
  rows <- c()
  # first block: intercept + controls (control sets are identical across models)
  ctrl_order <- coefs[[1]]$ctrl
  term_labels <- c('Intercept', ctrl_names[seq_along(ctrl_order)], 'time (beta)', 'intervention (gamma)', 'time_after (delta)')
  term_keys <- c('(Intercept)', ctrl_order, 'time', 'intervention', 'time_after')
  for (k in seq_along(term_keys)) {
    vals <- c()
    for (j in seq_along(coefs)) {
      co <- coefs[[j]]$co
      key <- term_keys[k]
      if (k > 1 && k <= 1 + length(ctrl_order)) key <- coefs[[j]]$ctrl[k - 1]
      vals <- c(vals, fmt(co[key, 1], co[key, 5]))
    }
    rows <- c(rows, paste0('| ', term_labels[k], ' | ', paste(vals, collapse = ' | '), ' |'))
  }
  # R2 in column order
  r2m_ord <- as.vector(rbind(r2m[seq(1, 8, by = 2)], r2m[seq(2, 8, by = 2)]))
  r2c_ord <- as.vector(rbind(r2c[seq(1, 8, by = 2)], r2c[seq(2, 8, by = 2)]))
  rows <- c(rows,
            paste0('| R2m | ', paste(sprintf('%.3f', r2m_ord), collapse = ' | '), ' |'),
            paste0('| R2c | ', paste(sprintf('%.3f', r2c_ord), collapse = ' | '), ' |'))
  c(paste0('### ', label), '', hdr, sep, rows, '')
}

md <- c('# Model results', '',
        'Individual coefficients (two-sided Satterthwaite t tests) are shown with significance markers:',
        '*** p < .001, ** p < .01, * p < .05, . p < .1. R2m and R2c are the marginal and',
        'conditional R2. The time_after coefficient is the slope change. Each column is a separate model estimated on one stance group.', '')

md <- c(md, fit_block(configs$Baseline$panel, configs$Baseline$ctrl, configs$Baseline$vars,
                      'Tables IV and V: baseline specification'))

post <- read.csv("data/rq2/results/tochi_post.csv")
md <- c(md, "### Post-adoption slopes (beta + delta)", "",
        "P = permissive, B = prohibited. Two-sided normal Wald tests with pointwise 95% intervals.", "",
        "| Outcome | Group | Estimate | SE | Lower | Upper | p |",
        "|---|---|---|---|---|---|---|",
        with(post, sprintf("| %s | %s | %.4f | %.4f | %.4f | %.4f | %.4g |",
                           outcome, group, estimate, se, lo, hi, p)), "")
main <- read.csv(base("main.csv"))
parts <- read.csv(base("split_merged_rejected.csv"))
matched <- subset(merge(main,parts,by=c("repo_name","bin")),bin>0)
bad <- with(matched,sum(merged+rejected != prs_closed))
md <- c(md, "### Closure count diagnostic", "",
        sprintf("Merged and unmerged counts disagree with total closures in %d of %d matched post-adoption bins. The trend cannot be attributed to either component.",bad,nrow(matched)))
writeLines(md, out_file)
