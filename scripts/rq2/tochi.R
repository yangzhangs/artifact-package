# Current TOCHI analysis only. Run at package root.
source("scripts/rq2/table_iv_v.R")
stopifnot(!anyNA(d[c("repo_name","bin","prohibited")]), !anyDuplicated(d[c("repo_name","bin")]),
          all(table(d$repo_name)==12), all(abs(d$bin)%in%1:6),
          all(d$time==d$bin+7), all(d$time_after==pmax(d$bin,0)),
          all(d$intervention==(d$bin>0)),
          !anyDuplicated(unique(d[c("repo_name","prohibited")])$repo_name),
          setequal(d$prohibited,0:1))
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
dest <- "data/rq2/results"

write.csv(post,file.path(dest,"tochi_post.csv"),row.names=FALSE)
write.csv(do.call(rbind,full_tables),file.path(dest,"tochi_tables_4_5.csv"),row.names=FALSE)
print(post[,c("outcome","group","estimate","se","lo","hi","p")],row.names=FALSE)
