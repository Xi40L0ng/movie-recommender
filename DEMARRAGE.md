# Ouvrir le projet

1. Décompresse l’archive dans un dossier accessible en écriture.
2. Ouvre **movie-recommender.Rproj** dans RStudio avec R 4.4 ou plus récent.
3. Dans la console R, lance les lignes suivantes. La première installe uniquement les bibliothèques manquantes depuis le CRAN. Une connexion peut donc être nécessaire au premier lancement.

~~~r
source("scripts/setup.R")
source("tests/check.R")
shiny::runApp(".")
~~~

Une fois les bibliothèques installées, l’application fonctionne en local avec les données incluses. Dans RStudio, le bouton **Stop** arrête le serveur. Le fichier [README.md](README.md) présente la méthode, les résultats et les commandes de reproduction en anglais.

## Ce qui a changé

- La version livrée s’ouvre sur un extrait préparé à partir de MovieLens, édition de septembre 2018. Elle exploite 100 836 interactions entre 610 utilisateurs et 9 724 films notés. Le catalogue source compte aussi 18 films sans note.
- Le fichier universitaire d’origine porte sur **668 utilisateurs et 10 323 films**. Il mélange plusieurs travaux et reste hors de l’archive. Les résultats obtenus sur cette matrice figurent dans les deux fichiers de résultats dont le nom commence par « legacy ». Le README montre comment reconnecter ton exemplaire en local.
- Le classement utilise la présence d’une note. Un spectateur qui attribue une mauvaise note fait lui aussi partie du public d’un film.
- Le calcul des corrélations se fait à la demande. Les suggestions excluent les films sélectionnés et le seuil de public commun est réglable.
- La comparaison sur 122 utilisateurs mesure la capacité à retrouver des titres déjà notés. Elle ne permet pas de conclure que les utilisateurs apprécieraient davantage les propositions.

## Exemple à essayer

La sélection initiale réunit trois films de Jim Jarmusch. Avec la démo et au moins trois utilisateurs en commun, **Bringing Out the Dead** arrive en tête. Dans la matrice universitaire sans seuil, c’est **Stranger Than Paradise**. Les deux résultats correspondent à des sources et des réglages différents.

Passe ensuite à **Popularité globale**, puis à **Règles d’association**. Observe le public commun et le score. Un lift élevé reposant sur trois personnes reste un indice fragile.
