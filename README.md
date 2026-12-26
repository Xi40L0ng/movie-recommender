# After the credits · Movie recommender

**What should follow a Jim Jarmusch triple bill?** This R and Shiny app compares three ways to rank films using the audiences they share. Start with *Dead Man*, *Ghost Dog* and *Mystery Train*, or search for one to five titles.

[French brief (PDF)](Synthese.pdf) · [Démarrage et corrections](DEMARRAGE.md) · [Evaluation results](results/benchmark.csv)

![Shiny film search and recommendation table for three Jim Jarmusch films](docs/preview.png)

## What the experiment found

Global popularity retrieves at least one hidden title for 101 of the 122 held-out users. Pearson correlation does so for 95 users while suggesting 572 different titles across the test group. This offers a practical choice between recovering familiar titles and exploring a wider catalogue.

| Ranking method | Hit@10 | Precision@10 | Recall@10 | Distinct titles suggested |
|---|---:|---:|---:|---:|
| Global popularity | 82.79% | 39.67% | 5.85% | 12 |
| Mean Pearson correlation | 77.87% | 29.26% | 5.10% | 572 |
| Association lift | 28.69% | 3.93% | 0.42% | 588 |

The [benchmark](scripts/benchmark.R) uses a single reproducible split of the bundled MovieLens sample. It holds out 122 of 610 users entirely, with seed 2026. Each test user provides five random titles also present in training. All remaining interactions for that user form the target, including films with no training audience. Popularity uses the full training catalogue. Pearson and lift require at least three users in common. This compares the app's default strategies including their filters.

Hit@10 is the fraction of users with at least one match. Precision@10 counts matches divided by ten. Recall@10 divides matches by the number of hidden titles. Both are averaged per user. Catalogue breadth counts unique titles across all lists. The exercise measures retrieval of recorded interactions. It cannot tell whether a viewer enjoyed a film. This split ignores chronology and provides no estimate of future satisfaction.

## How recommendations work

- **Pearson** uses a sparse film-by-user matrix. The app computes correlations only against selected films, then averages equally across the selection. This avoids storing a square similarity matrix. Rare films can show high correlations on very small audiences.
- **Association rules** combine all viewers who rated at least one seed into a single group. Confidence is the share of that group who rated a candidate. Lift divides it by that candidate's share among all users. These are pairwise rules with a union event as the antecedent.
- **Popularity** ranks films by total distinct users. The selection only removes titles already chosen. For all methods, film IDs distinguish repeated titles. Pearson and lift break ties by common audience size and then ID. Popularity breaks them by ID alone.

## Two data sources

| Mode | Films with activity | Users | First result for the example |
|---|---:|---:|---|
| Included MovieLens demo | 9,724 | 610 | Bringing Out the Dead (1999) · 0.396 |
| Original classroom matrix | 10,323 | 668 | Stranger Than Paradise (1984) · 0.423 |

For the [demo example](results/demo_pearson.csv), use a minimum overlap of three. The [historical example](results/legacy_pearson.csv) uses the original matrix with no overlap filter. Scores depend on data and settings. The historical matrix uses column positions as local IDs. Four cells had value 2. Pearson keeps the stored counts, while overlap and lift use binary presence. The original saved workspace is excluded.

## Run locally

From the project directory, with R 4.4 or newer, run the following in a terminal. The benchmark is optional.

~~~sh
Rscript scripts/setup.R
Rscript tests/check.R
Rscript scripts/example.R
Rscript scripts/benchmark.R
Rscript -e "shiny::runApp('.')"
~~~

Tested with R 4.5.0, shiny 1.10.0 and Matrix 1.7-3. The included CSV works offline after setup. To rebuild it from the [September 2018 release](https://files.grouplens.org/datasets/movielens/ml-latest-small.zip), extract the source archive outside the project. Verify the release before replacing the CSV because the upstream latest dataset may change.

~~~sh
Rscript scripts/import.R "/path/to/ml-latest-small"
~~~

The course workspace is optional. Only load a trusted local copy, outside the project. Loading the saved similarity matrix can require several GB of RAM. To recreate the two historical exports, use the example script with the path as its only argument. Set the environment variable below in R before launching the app to use that matrix interactively.

~~~sh
Rscript scripts/example.R "/path/to/Projet2.RData"
~~~

~~~r
Sys.setenv(CINEMA_WORKSPACE = "/path/to/Projet2.RData")
shiny::runApp(".")
~~~

## Credits and data conditions

Portfolio reconstruction by Alexandre Szelag from university coursework. The interface, on-demand computation and held-out evaluation are part of this edition.

The included [catalogue](data/catalog.csv) is a transformation of [MovieLens latest-small](https://grouplens.org/datasets/movielens/latest/) generated on September 26, 2018. It groups 100,836 rating events by film, retains pseudonymous user IDs and titles, and omits the stars, timestamps, tags and 18 catalogue titles with no ratings. The transformed data remain under the [original GroupLens conditions](data/GroupLens-README.txt), including research use, acknowledgement, redistribution under the same conditions and prior permission for commercial use. No endorsement is implied.

F. Maxwell Harper and Joseph A. Konstan. 2015. The MovieLens Datasets: History and Context. ACM Transactions on Interactive Intelligent Systems 5(4), Article 19. [DOI](https://doi.org/10.1145/2827872).
