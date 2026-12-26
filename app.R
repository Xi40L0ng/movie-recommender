library(shiny)
source("R/display.R",local=TRUE)
source("R/recommender.R",local=TRUE)
workspace <- Sys.getenv("CINEMA_WORKSPACE")
legacy <- nzchar(workspace)
index <- if (legacy) read_legacy(workspace) else read_catalog()
dataset <- if (legacy) "Archive universitaire" else "MovieLens · GroupLens · 2018"
ids <- index$films$id
labels <- index$films$title
dupes <- duplicated(labels) | duplicated(labels,fromLast=TRUE)
labels[dupes] <- paste0(labels[dupes]," · ",ids[dupes])
choices <- setNames(ids,labels)
methods <- c("Corrélation de Pearson"="pearson","Règles d’association"="rules","Popularité globale"="popularity")
ui <- layout_page("cinema","Cinéma  /  Recommandation","Après le générique",
  "Quels autres films ont été notés par le même public ? Explore le catalogue à partir de tes films préférés.",
  tagList(eyebrow("Ta sélection"),
    selectizeInput("films","De 1 à 5 films",choices=NULL,multiple=TRUE,
      options=list(maxItems=5,placeholder="Rechercher un film…",plugins=list("remove_button"))),
    radioButtons("method","Méthode",methods),
    conditionalPanel("input.method !== 'popularity'",
      selectInput("minimum","Public commun minimum",c(1,3,5,10,20,50),selected=3,selectize=FALSE)),
    actionButton("reset","Sélection Jarmusch"),tags$hr(),
    p("Une note indique une interaction, même si elle est mauvaise. Les étoiles ne servent pas au classement.")),
  tagList(uiOutput("results"),uiOutput("explain")),
  paste(dataset,"  · ",fmt(nrow(index$x)),"films  · ",fmt(ncol(index$x)),"utilisateurs  ·  Projet universitaire revisité sous R et Shiny"))
server <- function(input,output,session) {
  reset <- function() updateSelectizeInput(session,"films",choices=choices,
                 selected=lookup(index),server=TRUE)
  reset()
  observeEvent(input$reset,reset())
  output$results <- renderUI({
    validate(need(length(input$films)>0,"Choisis un film pour commencer."))
    method <- req(input$method)
    minimum <- if (method=="popularity") 0 else as.numeric(req(input$minimum))
    rec <- recommend(index,input$films,method,min_common=minimum)
    validate(need(nrow(rec)>0,"Aucun titre à ce seuil. Réduis le public commun minimum ou change ta sélection."))
    size <- sum(Matrix::colSums(index$x[match(input$films,ids),,drop=FALSE]>0)>0)
    label <- switch(method,pearson="Pearson",rules="Lift",popularity="Public total")
    values <- switch(method,pearson=fmt(rec$score,3),rules=paste0(fmt(rec$score,2)," ×"),popularity=fmt(rec$total))
    tagList(summary_row(metric(length(input$films),"Films choisis"),metric(fmt(size),"Utilisateurs de départ"),
                        metric(nrow(rec),"Suggestions")),
      sheet(h2("La prochaine séance"),p("Le public commun a noté le titre proposé et au moins un film de ta sélection."),
        grid_table(c("Film","Public commun","Part du groupe",label),
          lapply(seq_len(nrow(rec)),function(i)
            cell_row(rec$title[i],rec$common[i],pct(rec$confidence[i]),values[i])))))
  })
  output$explain <- renderUI({
    switch(req(input$method),
      pearson=note("Comment lire la corrélation ?","Pour chaque titre, on calcule la moyenne de ses corrélations avec les films choisis. Un score proche de 1 indique des publics très similaires. Quelques utilisateurs suffisent parfois à faire monter un film rare."),
      rules=note("Comment lire le lift ?","Un lift de 2 signifie que le film est deux fois plus fréquent dans le groupe de départ que parmi tous les utilisateurs. Vérifie aussi le nombre de personnes concernées."),
      popularity=note("Un point de comparaison","Les films sont classés par nombre d’utilisateurs dans tout le catalogue, sans seuil de public commun. Seuls les titres déjà sélectionnés sont exclus."))
  })
}
shinyApp(ui,server)
