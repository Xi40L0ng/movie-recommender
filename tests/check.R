source("R/recommender.R")
ix <- read_catalog()
stopifnot(all(dim(ix$x)==c(9724,610)),sum(ix$x)==100836, max(ix$x)==1)
seeds <- lookup(ix)
a <- recommend(ix,seeds)
b <- recommend(ix,c(seeds,seeds[1]))
stopifnot(identical(a,b), nrow(a)==8, !any(a$id %in% seeds),all(a$common>=3),
          nrow(recommend(ix,seeds,min_common=611))==0,
          inherits(try(recommend(ix,"bad-id"),silent=TRUE),"try-error"))
# Independently verify the sparse scores on a tiny dense slice.
pos <- match(c(seeds,a$id),ix$films$id)
dense <- as.matrix(ix$x[pos,,drop=FALSE])
ref <- cor(t(dense))
stopifnot(max(abs(rowMeans(ref[4:11,1:3])-a$score))<1e-10)
r <- recommend(ix,seeds,"rules")
stopifnot(all(abs(r$confidence/(r$total/ncol(ix$x))-r$lift)<1e-10),
          all(r$common==round(r$support*610)),all(diff(r$score)<=1e-10),
          !any(r$id %in% seeds))
p <- recommend(ix,seeds,"popularity",min_common=0)
stopifnot(max(Matrix::rowSums(ix$x))==p$score[1])
cat("PASS | catalog, ID matching, correlation, lift, baseline and exclusions\n")
