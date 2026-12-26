source("R/recommender.R")
args <- commandArgs(trailingOnly = TRUE)
index <- if (length(args)) read_legacy(args[1]) else read_catalog()
message(nrow(index$x), " films / ", ncol(index$x), " viewers")
for (method in c("pearson","rules")) {
  result <- recommend(index, lookup(index), method, min_common=if(length(args)) 0 else 3)
  print(result[c("title","score","common")])
  label <- if (length(args)) "legacy" else "demo"
  write.csv(result, sprintf("results/%s_%s.csv", label, method),row.names=FALSE)
}
