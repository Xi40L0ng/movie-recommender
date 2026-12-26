# A row is one film. Non-zero cells count interactions, not star values.
read_catalog <- function(path = "data/catalog.csv") {
  catalog <- read.csv(path, fileEncoding = "UTF-8", stringsAsFactors = FALSE,
                      colClasses = c("character", "character", "character"))
  stopifnot(identical(names(catalog), c("id","title","users")),
            !anyDuplicated(catalog$id), !anyNA(catalog), all(nzchar(catalog$users)))
  groups <- strsplit(catalog$users, " ", fixed = TRUE)
  who <- unlist(groups, use.names = FALSE)
  x <- Matrix::sparseMatrix(i = rep(seq_len(nrow(catalog)), lengths(groups)),
                            j = match(who, unique(who)), x = 1)
  list(films = catalog[c("id","title")], x = x)
}

read_legacy <- function(file) {
  # Only load a trusted, locally supplied copy of the classroom workspace.
  env <- new.env(parent = baseenv())
  load(file, envir = env)
  m <- as.matrix(env$matrice_sans_userId)
  titles <- as.character(env$noms_films)
  stopifnot(ncol(m)==length(titles), all(is.finite(m)), all(m>=0),
            identical(titles, colnames(env$similarite_films)))
  list(films = data.frame(id = as.character(seq_along(titles)), title = titles),
       x = Matrix::Matrix(t(m), sparse = TRUE))
}

sample_titles <- c("Dead Man (1995)", "Ghost Dog: The Way of the Samurai (1999)",
                   "Mystery Train (1989)")
lookup <- function(index, titles = sample_titles) {
  pos <- match(titles, index$films$title)
  stopifnot(!anyNA(pos))
  index$films$id[pos]
}

recommend <- function(index, seeds, method = "pearson", min_common = 3,
                      n = 8, min_confidence = 0) {
  method <- match.arg(method, c("pearson","rules","popularity"))
  ids <- match(unique(seeds), index$films$id)
  stopifnot(length(ids)>0, !anyNA(ids), length(n)==1, n>0, min_common>=0,
            min_confidence>=0, min_confidence<=1)
  x <- index$x
  binary <- x > 0
  people <- ncol(x)
  selected <- Matrix::colSums(binary[ids,,drop=FALSE]) > 0
  overlap <- as.numeric(binary %*% as.numeric(selected))
  reach <- Matrix::rowSums(binary)
  confidence <- overlap / max(1,sum(selected))
  lift <- confidence / (reach / people)
  # Compute selected columns of the Pearson correlation matrix on demand.
  if (method == "pearson") {
    sums <- Matrix::rowSums(x)
    norms <- sqrt(pmax(0, Matrix::rowSums(x*x) - sums^2/people))
    common <- as.matrix(x %*% Matrix::t(x[ids,,drop=FALSE]))
    corr <- (common - outer(sums, sums[ids])/people)/outer(norms, norms[ids])
    score <- rowMeans(corr)
  } else if (method == "rules") {
    # Two-item rules. The left side is a single event: any seed was rated.
    score <- lift
  } else {
    score <- reach
  }
  keep <- which(is.finite(score) & overlap >= min_common &
                reach > 0 & confidence >= min_confidence)
  keep <- setdiff(keep, ids)
  # Popularity breaks ties independently of the seed audience.
  secondary <- if (method == "popularity") rep(0,length(keep)) else -overlap[keep]
  keep <- head(keep[order(-score[keep], secondary, index$films$id[keep])], n)
  data.frame(index$films[keep,,drop=FALSE], score=score[keep],
             common=overlap[keep], total=reach[keep], support=overlap[keep]/people,
             confidence=confidence[keep], lift=lift[keep], row.names=NULL)
}
