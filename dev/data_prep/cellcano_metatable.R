# 02_dimensionality_clustering_umap.R
library(ArchR)
library(Seurat)
library(dplyr)
library(data.table)
library(ggpubr) 
library(matrixStats)

source("/data/hok3/spatial_atac/scripts/Spatial/ATAC/ArchR/archr.R")
source("/data/hok3/spatial_atac/scripts/Spatial/ATAC/ArchR/seurat.R")
source("/data/hok3/spatial_atac/scripts/Spatial/ATAC/ArchR/utils.R")
#### 1. Parameters (hard-coded) ####
args <- commandArgs(trailingOnly = TRUE)

base_dir = '/data/hok3/spatial_atac/cellcano/results/old'
# Now load the project from run_dir (not master_dir)
proj <- loadArchRProject(base_dir, showLogo = FALSE)
cell_meta <- as.data.frame(getCellColData(proj))
# write.csv(cell_meta, file="/data/hok3/spatial_atac/cellcano/results/cellcano_10_samples_meta.table.csv",
#           row.names = F)

summary(cell_meta$nFrags)



