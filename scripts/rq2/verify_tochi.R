# Run after tochi.R. Refit all models and check the exported results.
d <- "data/rq2/results"
getcsv <- function(f) read.csv(file.path(d,paste0(f,".csv")))
a <- getcsv("tochi_post")
b <- getcsv("tochi_tables_4_5")
check <- function(x,y,keys,cols) {
  m <- merge(x,y,by=keys)
  stopifnot(nrow(m)==nrow(x), nrow(m)==nrow(y),!anyDuplicated(m[keys]))
  for (v in cols) stopifnot(max(abs(m[[paste0(v,".x")]]-m[[paste0(v,".y")]]))<1e-6)
}
keys <- c("outcome","group","term")
stopifnot(nrow(b)==64,nrow(a)==12,all(table(a$outcome,a$group)==1))
suppressMessages(library(lmerTest))
panel <- read.csv("data/rq2/panels/main.csv")
ys <- c("log_new_prs","log_prs_closed","log_review_comments_mean","log_close_latency_h")
labels <- c("Opened PRs","Closed PRs","Review Comments","Time to Resolution")
for(i in 1:4) {
  for(g in 0:1) {
    s <- subset(panel, prohibited==g)
    s$y <- s[[ys[i]]]
    fit <- lmer(y ~ time + intervention + time_after + log_stars_at_adoption +
                log_pre_authors + log_pre_commits + log_pre_repo_age_days +
                (1|repo_name), data=s, REML=FALSE)
    co <- coef(summary(fit))
    group_id <- c("P","B")[g+1]
    ref <- data.frame(outcome=labels[i], group=group_id, term=rownames(co),
                      estimate=co[,1], se=co[,2], df=co[,3], t=co[,4], p=co[,5])
    check(subset(b,outcome==labels[i] & group==group_id),ref,keys,
          c("estimate","se","df","t","p"))
    V <- vcov(fit)
    x <- sum(co[c("time","time_after"),1])
    v <- V["time","time"] + V["time_after","time_after"] + 2*V["time","time_after"]
    if(g==0) { xp <- x; vp <- v }
  }
  z <- c(xp,x,xp-x)
  se <- sqrt(c(vp,v,vp+v))
  ref <- data.frame(outcome=labels[i],group=c("P","B","P-B"),term="post",
                    estimate=z,se,lo=z-qnorm(.975)*se,hi=z+qnorm(.975)*se,
                    p=2*pnorm(-abs(z/se)))
  check(subset(a,outcome==labels[i]),ref,keys,c("estimate","se","lo","hi","p"))
}
message("Verified 64 coefficients and 12 Wald results.")
