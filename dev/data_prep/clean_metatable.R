library(data.table)

base <- '/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano/source/Hu_ATAC'
setwd(base)
#rna <- readRDS('scRNA_total.rds')
#metadata <- readRDS('snRNA_total.rds')
# check <- fread('snRNA_meta_check.csv')
# rna_check <- fread('scRNA_meta_check.csv')
check <- metadata@meta.data
rna_check <- rna@meta.data
fwrite(check, 'snRNA_meta_check.csv',row.names = T)
fwrite(rna_check, 'scRNA_meta_check.csv',row.names = T)

overlap <- intersect(check$sample, rna_check$sample)
check <- check[check$sample %in% overlap, ]

