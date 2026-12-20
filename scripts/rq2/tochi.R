# Current TOCHI analysis only. Run at package root.
source("scripts/rq2/table_iv_v.R")
stopifnot(nrow(d)==1356, !anyDuplicated(d[c("repo_name","bin")]),
          all(table(d$repo_name)==12), all(abs(d$bin)%in%1:6),
          all(d$time==d$bin+7), all(d$time_after==pmax(d$bin,0)),
          all(d$intervention==(d$bin>0)),
          !anyDuplicated(unique(d[c("repo_name","prohibited")])$repo_name),
          all(table(unique(d[c("repo_name","prohibited")])$prohibited)==c(101,12)))
for (v in c(outcomes$var,strsplit(controls," + ",fixed=TRUE)[[1]])) {
  stopifnot(isTRUE(all.equal(d[[v]],log1p(d[[substring(v,5)]]),tolerance=1e-10)))
}
ans <- list()
for (i in seq_len(nrow(outcomes))) {
  for (g in 0:1) {
    fit <- main_models[[2*i-1+g]]
    stopifnot(!isSingular(fit),is.null(fit@optinfo$conv$lme4$messages))
    b <- fixef(fit)
    V <- as.matrix(vcov(fit))
    K <- diag(length(b))
    rownames(K) <- names(b)
    L <- rbind(K["time",],K["intervention",],K["time_after",],K["time",]+K["time_after",])
    E <- drop(L%*%b)
    W <- diag(L%*%V%*%t(L))
    # Independent basis check. Here the post slope is a single coefficient.
    a <- d[d$prohibited==g,]
    a$pre <- pmin(a$bin,0)
    a$post <- pmax(a$bin,0)
    a$y <- a[[outcomes$var[i]]]
    alt <- lme4::lmer(as.formula(paste("y ~ pre + post + intervention +",controls,"+ (1|repo_name)")),data=a,REML=FALSE)
    stopifnot(!isSingular(alt),is.null(alt@optinfo$conv$lme4$messages),
              abs(fixef(alt)["post"]-E[4])<1e-5,
              abs(sqrt(vcov(alt)["post","post"])-sqrt(W[4]))<1e-5,
              abs(fixef(alt)["intervention"]-E[2])<1e-5)
    if (g==0) { perm <- E; variance <- W }
    for (h in g:(2*g)) {
      x <- if(h==2) perm-E else E
      se <- sqrt(if(h==2) variance+W else W)
      ans[[length(ans)+1]] <- data.frame(outcome=outcomes$label[i],
        group=c("P","B","P-B")[h+1],term="post",
        estimate=x[4],se=se[4],lo=x[4]-qnorm(.975)*se[4],hi=x[4]+qnorm(.975)*se[4],
        p=2*pnorm(-abs(x[4]/se[4])),cov_beta_delta=if(h==2)NA else V["time","time_after"])
    }
  }
}
post <- do.call(rbind,ans)
stopifnot(nrow(post)==12,all(table(post$outcome,post$group)==1))
for(o in unique(post$outcome)){
  z <- subset(post,outcome==o)
  v <- setNames(z$estimate,z$group)
  w <- setNames(z$se,z$group)
  stopifnot(abs(v["P-B"]-v["P"]+v["B"])<1e-10,
            abs(w["P-B"]^2-w["P"]^2-w["B"]^2)<1e-10)
}
dest <- "data/rq2/results"

write.csv(post,file.path(dest,"tochi_post.csv"),row.names=FALSE)
write.csv(do.call(rbind,full_tables),file.path(dest,"tochi_tables_4_5.csv"),row.names=FALSE)
print(post[,c("outcome","group","estimate","se","lo","hi","p")],row.names=FALSE)
