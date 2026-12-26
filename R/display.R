# Presentation helpers shared by the standalone Shiny views.
fmt <- function(x, digits=0) formatC(x, format="f",digits=digits,big.mark=" ",decimal.mark=",")
pct <- function(x, digits=1) paste0(fmt(100*x,digits)," %")
metric <- function(value, label) div(class="metric",strong(value),span(label))
eyebrow <- function(x) div(class="eyebrow",x)
sheet <- function(...) div(class="sheet",...)
summary_row <- function(...) div(class="summary",...)
note <- function(title,...) div(class="note",strong(title),p(...))
layout_page <- function(theme,tag,title,sub,controls,content,foot) {
  fluidPage(lang="fr",
    tags$head(tags$title(title),tags$link(rel="stylesheet",href="style.css")),
    div(class=paste("canvas",theme),tags$main(
      tags$header(div(class="mark",span(),span(),span()),eyebrow(tag),
                  span(class="author","Alexandre Szelag")),
      h1(title),p(class="lead",sub),
      div(class="layout",tags$aside(controls),div(class="maincol",content)),
      tags$footer(foot)
    )))
}
grid_table <- function(headings,rows) {
  div(class="scroll",tags$table(
    tags$thead(tags$tr(lapply(headings,tags$th))),tags$tbody(rows)))
}
cell_row <- function(...) tags$tr(lapply(list(...),tags$td))
