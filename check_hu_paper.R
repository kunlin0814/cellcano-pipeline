library(data.table)
setDTthreads(32)
base <- '/gpfs/gsfs12/users/hok3/Hu_prostate'
setwd(base)
a <- fread("ATAC/aggr.csv")
snRNA <- readRDS("snRNA_total.rds")
scRNA <- readRDS("scRNA_total.rds")
snRNA_target_data <- snRNA@meta.data
scRNA_target_data <- scRNA@meta.data

snRNA_target_data$barcode <- row.names(snRNA_target_data)
scRNA_target_data$barcode <- row.names(scRNA_target_data)

setDT(snRNA_target_data)
setDT(scRNA_target_data)
write.csv(snRNA_target_data, "snRNA_meta.csv", row.names = FALSE)
write.csv(scRNA_target_data, "scRNA_meta.csv", row.names = FALSE)

check = snRNA_target_data[barcode=='AAACATGCAGCAAGTG-1']

#sum(grepl('CTTGAACAGTTTGAGC',snRNA_target_data$barcode))
#sum(grepl('GAAACCCGTTGGCGTG-4',scRNA_target_data$barcode))
