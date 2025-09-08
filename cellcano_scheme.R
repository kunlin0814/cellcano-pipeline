# install.packages(c("DiagrammeR","DiagrammeRsvg","rsvg")) # if needed
library(DiagrammeR)
library(DiagrammeRsvg)
library(rsvg)

g <- grViz('
digraph cellcano {
  rankdir=LR
  graph [fontsize=12, labelloc=t, fontname="Helvetica", nodesep=0.4, ranksep=0.6,
         label="Cellcano Minimal Workflow"]

  node [shape=box, style=filled, fillcolor="white", color="gray40", fontname="Helvetica"]
  edge [color="gray40", arrowsize=0.9]

  bed     [label="ATAC fragments\\n(BED/TSV)"]
  arrow   [label="Create Arrow files\\nArchR::createArrowFiles()"]
  proj    [label="Create Project\\nArchR::ArchRProject()"]
  gene    [label="Gene Activity / Scores\\nArchR::addGeneScoreMatrix()"]
  train   [label="Training\\nCellcano::train()"]
  model   [label="Trained Model"]
  predict [label="Prediction\\nCellcano::predict()"]

  bed -> arrow -> proj -> gene -> train -> model -> predict
}
')

# View in RStudio/plot window
g

# Optional: save as SVG/PNG
svg_txt <- export_svg(g)
rsvg_svg(charToRaw(svg_txt), file = "cellcano_workflow.svg")
rsvg_png(charToRaw(svg_txt), file = "cellcano_workflow.png", width = 1800, height = 600)