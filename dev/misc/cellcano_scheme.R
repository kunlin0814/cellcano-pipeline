# install.packages(c("DiagrammeR","DiagrammeRsvg","rsvg")) # if needed
library(DiagrammeR)
library(DiagrammeRsvg)
library(rsvg)

graph <- grViz('
digraph cellcano {
  rankdir=TB
  graph [fontsize=50, labelloc=t, fontname="Helvetica", nodesep=0.3, ranksep=0.4,
         label="Cellcano Cell Types Prediction Workflow"]

  node [shape=box, style=filled, fillcolor=LightSteelBlue,
        fontname=Helvetica, fontsize=26, width=3];
  edge [fontsize=22];
  
subgraph cluster_cellcano_pipeline {
  label="Cellcano prediction pipline";
  style=rounded; fontsize=30; labelloc="t"; labeljust="c"

  bed     [label="ATAC fragments\n(BED)"]
  arrow   [label="Create Arrow files"]
  proj    [label="Create ArchR Project"]
  gene    [label="Convert Gene Activity Scores"]
  train   [label="Model Training"]
  model   [label="Trained Model"]
  predict [label="Cell Types Prediction"]

  bed -> arrow -> proj -> gene -> train -> model -> predict
  }
}
')

# View in RStudio/plot window
graph

# 2. Export the graph to an SVG string (no changes here)
svg_txt <- DiagrammeRsvg::export_svg(graph)

# (Optional) Save the SVG file
# cat(svg_txt, file = "/Users/kun-linho/Desktop/spatial_atac_pipeline.svg")

# 3. Define dimensions and DPI for a LANDSCAPE letter page
letter_width_in <- 11
letter_height_in <- 8.5
dpi <- 50

# 4. Convert inches to pixels
width_px <- letter_width_in * dpi
height_px <- letter_height_in * dpi

# 5. Generate the letter-sized PDF from the SVG string
rsvg::rsvg_pdf(
  svg = charToRaw(svg_txt),
  file = "/Users/kun-linho/Desktop/cell_cano_pipeline.pdf",
  width = width_px,
  height = height_px
)