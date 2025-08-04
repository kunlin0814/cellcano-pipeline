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

base_dir        <- "/data/hok3/spatial_atac/ArchR/proj"
output_dir <- '/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/preproc_batches/filtered'
position_dir    <- "/data/hok3/spatial_atac/raw_data/Raw_Data"
frag_dir <- "/data/hok3/spatial_atac/FragmentFiles"
spatial_folder  <- list.dirs('/data/hok3/spatial_atac/raw_data/Raw_Data',recursive = F)
genome          <- "hg38"
meta_table_file <- "/data/hok3/spatial_atac/ArchR/source/new_full_spatial_atac_meta.csv"
slurm_id <- Sys.getenv("SLURM_JOB_ID")
num_threads     <- 32
harmony_apply   <- TRUE
tissue_filtering  <- TRUE
sample_prefix <- 'full_ten'
tile_size  <- as.integer(5000)      # 5 kb sliding windows for TileMatrix
minTSS    <-as.integer(2)         # TSS enrichment ≥ 2
minFrags  <- as.integer(0)         # Fragments ≥ 0 (i.e. no minimum)
#"ArchRProject_new_six")
lsi_iterations    <- as.integer(2) # 2 
lsi_resolution <- as.numeric(0.2) #  0.2
lsi_varfeatures   <-as.integer(25000)  # 25000
clust_resolutions <- as.numeric(0.5)# c(0.1,0.5,0.7) # latch use 0.7
min_cells_cluster <- as.integer(100)# c(20,100,200) latch use 20
max_clusters      <- as.integer(25) #25
umap_mindist     <- as.numeric(0) # 0
umap_nneighbors  <- as.numeric(30) # 30 # defulat is 40
create_project <- as.logical(F) # TRUE or FALSE

tile_dir <- file.path(base_dir, paste0("tile_size", tile_size))
# master_dir            <- file.path(tile_dir,
#                                    paste(sample_prefix, tile_size, minTSS, minFrags, sep = "_"))
#### 2. Initialize ArchR & load project ####
setDTthreads(threads = num_threads)
addArchRGenome(genome)
addArchRThreads(threads = num_threads)
# Sample barcodes for each project
# old_six <- sort(c(
#   "D01729B","D01732B","D01740B","D01737W","D01738W","D01739W"
# ))
full_ten <- sort(c(
  "D01729B",
  "D01732B",
  "D01737W",
  "D01738W",
  "D01739W",
  "D01740B",
  "D01921B",
  "D01922W",
  "D01923W",
  "D01940B"
)) 

run_ids <- copy(full_ten)
# new_six <- old_six <- sort(c(
#   "D01921B","D01740B","D01737W","D01738W","D01739W",
#   "D01729B"
# ))
## project created in script2
file_prefix <- paste(
  "script2",
  sample_prefix,
  lsi_resolution,
  lsi_varfeatures,
  umap_mindist,
  harmony_apply,
  min_cells_cluster,
  umap_nneighbors,
  clust_resolutions,
  sep = "_"
)

plot_dir <- file.path('/data/hok3/spatial_atac/ArchR/plot_results',
                      paste0("tile_size", tile_size),file_prefix)

# Define the output directory within the tile directory
script2_out_dir <- file.path(tile_dir, file_prefix)

# Define a local‐scratch run directory for this job
# Remove any existing run_dir on local scratch to start fresh
run_dir <- file.path("/lscratch", slurm_id, file_prefix)
if (dir.exists(run_dir)) {
  unlink(run_dir, recursive = TRUE)
}
dir.create(run_dir, recursive = TRUE)
script2_out_dir_files <- list.files(
  script2_out_dir,
  all.files = TRUE,
  no..      = TRUE
)
file.copy(
  from      = file.path(script2_out_dir,script2_out_dir_files),
  to        = run_dir,
  recursive = TRUE
)
# Now load the project from run_dir (not master_dir)
proj <- loadArchRProject(run_dir, showLogo = FALSE)

# clustering resolutions must match those in Script 2
meta_table <- fread(meta_table_file)
meta_table[is.na(cluster), cluster:="No_info"]

#### 4. Extract & impute gene‐score matrix ####
# proj <- addImputeWeights(proj, reducedDims = "IterativeLSI")
rd_name <- ifelse(harmony_apply,'Harmony','IterativeLSI')
proj <- addImputeWeights(
  ArchRProj   = proj,
  reducedDims = rd_name
)

# saveArchRProject(proj, project_dir, load = FALSE)
gene_mat <- getMatrixFromProject(proj, useMatrix = "GeneScoreMatrix")
imps <- getImputeWeights(proj)
counts     <- assay(gene_mat)
gene_counts <- imputeMatrix(mat = counts, imputeWeights = imps,
                            threads = num_threads)
gene_names <- gene_mat@elementMetadata$name

table <- as.data.table(gene_counts)
table[,gene:=gene_names]

setcolorder(table, c("gene", setdiff(names(table), "gene")))
colnames(table)[1] <- ""
## final output should be gene * cells and first column name is empty
# 7. Write fast CSV
fwrite(table, file = "full_ten_cellcano_input.csv",quote = FALSE)
file.copy(
  from      = file.path(getwd(),'full_ten_cellcano_input.csv'),
  to        = file.path(output_dir,'full_ten_cellcano_input.csv'),
  recursive = FALSE
)

