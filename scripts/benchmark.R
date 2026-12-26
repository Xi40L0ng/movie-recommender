# Cold-user evaluation. Nothing contributed by test users enters the index.
source("R/recommender.R")
set.seed(2026)
index <- read_catalog()
held <- sample.int(ncol(index$x), 122L)
train <- list(films=index$films,x=index$x[,-held,drop=FALSE])
ids <- index$films$id
methods <- c("pearson","rules","popularity")
rows <- list()
catalogued <- setNames(vector("list",length(methods)),methods)
for (u in held) {
  items <- which(index$x[,u] > 0)
  known <- items[Matrix::rowSums(train$x[items,,drop=FALSE])>0]
  stopifnot(length(known)>=5L)
  seeds <- ids[sample(known,5L)]
  target <- setdiff(ids[items],seeds)
  for (m in methods) {
    ranked <- recommend(train,seeds,m,min_common=if (m=="popularity") 0 else 3,n=10)
    hits <- sum(ranked$id %in% target)
    catalogued[[m]] <- union(catalogued[[m]],ranked$id)
    rows[[length(rows)+1L]] <- data.frame(method=m,hit10=as.integer(hits>0),
      precision10=hits/10, recall10=hits/length(target),returned=nrow(ranked))
  }
}
report <- aggregate(. ~ method,do.call(rbind,rows),mean)
report$distinct_titles <- lengths(catalogued)[report$method]
write.csv(report,"results/benchmark.csv",row.names=FALSE)
print(report)
