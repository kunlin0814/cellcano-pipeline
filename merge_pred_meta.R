library(data.table)
library(stringr)

args <- commandArgs(trailingOnly = TRUE)
pred_results <- args[1] # 'full_epi_curated_human_atlas_predictcelltypes.csv'
cell_meta_file <- args[2] #'Full_epi_GSE184462_cellcano_meta.csv'
merge_out <- args[3] #'curated_human_atlas_predictcelltypes_with_meta.csv'
pred <- fread(pred_results) 
cell_meta <- fread(cell_meta_file,header = T) 
cell_meta <- unique(cell_meta[,.(broad_celltype,celltype)])
pred <- merge(pred, cell_meta, by.x ='pred_celltype',by.y='celltype', all.x = T)
colnames(pred) <- c("detail_celltype","barcode","firstround_pred_celltype","entropy","pred_celltype")
pred[,Sample:=sapply(str_split(barcode, "#"), function(x) x[[1]][1])]
pred[grepl(pattern = "B",Sample),group:="B"]
pred[grepl(pattern = "W",Sample),group:="W"]

fwrite(pred, file = merge_out, row.names = F,
       col.names = T, eol = "\n")
