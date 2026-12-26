# From the project root, run once in a recent R installation.
if (getRversion() < "4.4.0") stop("Use R 4.4 or newer.")
needed <- c("shiny", "Matrix")
missing <- needed[!vapply(needed, requireNamespace, logical(1), quietly=TRUE)]
if (length(missing)) install.packages(missing, repos="https://cloud.r-project.org")
for (package in needed) {
  if (!requireNamespace(package, quietly=TRUE)) stop("Install failed for ",package)
  message(package, " ", packageVersion(package))
}
