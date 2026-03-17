library(data.table)
base <- '/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano'
setwd(base)

### barcode like this : GSM5589362_esophagus_ge_junction_SM-CTD24_rep1#AGCTGGAGTACGGCGACTAACA
demo <- fread('ref_meta.csv')
file <- fread('/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano/ArchR_genescore_barcodes.tsv',
              sep="\t")
meta <- fread('/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano/GSE184462_metadata.tsv.gz')
meta[,new_sample:=sub("_(\\d+)$", "_rep\\1", sample)]

bed_file <- readLines('/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano/all_files')
bed_file <- bed_file[!grepl('tbi',bed_file)]
geo_number <- as.vector(sapply(bed_file, function(x){str_split(string = x,pattern = "_",n = 2)[[1]][1]}))
bed_file <- as.vector(sapply(bed_file, function(x){str_split(string = x,pattern = "_",n = 2)[[1]][2]}))
bed_file <- as.vector(sapply(bed_file, function(x){str_split(string = x,pattern = "_fragments.tsv.gz",n = 2)[[1]][1]}))
matching_table <- data.table(geo = geo_number, sample=bed_file)
target <- meta[new_sample %in% matching_table$sample,]
target$Barcode <- sapply(target$cellID, function(x){str_split(string = x,pattern = "\\+",n = 2)[[1]][2]})
setdiff(matching_table$sample,target$new_sample)
target <- merge(target,matching_table,by.x ='new_sample',by.y = 'sample',all.x = T )
target$new_cell_id <- paste(paste(target$geo,target$new_sample,sep="_"),target$Barcode,sep="#")
target <- unique(target[,.(new_cell_id,new_sample,Barcode,`cell type`)])




