# Run from this project's root directory:
# source("render_questionnaire.R")
# RStudio's Knit button also works without this script.

if (!file.exists("questionnaire_analysis.Rmd")) {
  stop("Open dd2413-project-data-analysis.Rproj first, then run this script.")
}
q_packages <- c("rmarkdown", "knitr", "dplyr", "tidyr", "ggplot2")
q_missing_packages <- q_packages[!vapply(q_packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(q_missing_packages)) {
  stop("Install these R packages first: ", paste(q_missing_packages, collapse = ", "))
}

# RStudio supplies Pandoc automatically. This fallback also lets Rscript use
# the Pandoc bundled with RStudio on a Mac; it does not install anything.
if (!rmarkdown::pandoc_available()) {
  q_pandoc_candidates <- c(
    "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/tools/aarch64",
    "/Applications/RStudio.app/Contents/Resources/app/quarto/bin/tools/x86_64",
    "/Applications/RStudio.app/Contents/MacOS/pandoc"
  )
  q_pandoc_candidates <- q_pandoc_candidates[file.exists(file.path(q_pandoc_candidates, "pandoc"))]
  if (length(q_pandoc_candidates)) Sys.setenv(RSTUDIO_PANDOC = q_pandoc_candidates[1])
  rmarkdown::find_pandoc(cache = FALSE)
}
if (!rmarkdown::pandoc_available()) stop("Open RStudio and use Knit, or install Pandoc.")

q_report <- rmarkdown::render("questionnaire_analysis.Rmd", envir = new.env(), clean = TRUE)
message("Report ready: ", q_report)
if (interactive()) browseURL(q_report)
