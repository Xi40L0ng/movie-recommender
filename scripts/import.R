# Optional rebuild using unzipped GroupLens ml-latest-small CSV files.
args <- commandArgs(trailingOnly=TRUE)
stopifnot(length(args)==1)
movies <- read.csv(file.path(args[1],"movies.csv"),fileEncoding="UTF-8")
ratings <- read.csv(file.path(args[1],"ratings.csv"))
users <- split(ratings$userId, ratings$movieId)
ids <- sort(as.integer(names(users)))
out <- data.frame(id=ids, title=movies$title[match(ids,movies$movieId)],
                  users=unname(vapply(users[as.character(ids)],function(x)
                    paste(sort(x),collapse=" "),character(1))))
stopifnot(!anyNA(out))
write.csv(out, "data/catalog.csv",row.names=FALSE,fileEncoding="UTF-8")
