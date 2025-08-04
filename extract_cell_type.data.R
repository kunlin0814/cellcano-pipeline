library(data.table)
library(stringr)
## require column (sample_barcode (can be sample_name+barcode),Barcodes,detail_celltype)
# Load the data.table library
### barcode in ArchR like this : 
# GSM5589362_esophagus_ge_junction_SM-CTD24_rep1#AGCTGGAGTACGGCGACTAACA
base <- '/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano'
setwd(base)
#full_cell_type <- fread("/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano/update_celltype_broad.csv")
target_cell_type <- fread("/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano/update_celltype_reduced.csv")
target_cell_type <- target_cell_type[celltype!='Epithelial',]
#target_epi_cell <- full_cell_type[celltype=='Epithelial',]
#demo <- fread('ref_meta.csv')
meta <- fread('/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano/GSE184462_metadata.tsv.gz')
meta[,new_sample:=sub("_(\\d+)$", "_rep\\1", sample)]
fetal <- meta[`Life stage`=='Fetal',]
bed_file <- readLines('/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano/all_files')
bed_file <- bed_file[!grepl('tbi',bed_file)]
geo_number <- as.vector(sapply(bed_file, function(x){str_split(string = x,pattern = "_",n = 2)[[1]][1]}))
bed_file <- as.vector(sapply(bed_file, function(x){str_split(string = x,pattern = "_",n = 2)[[1]][2]}))
bed_file <- as.vector(sapply(bed_file, function(x){str_split(string = x,pattern = "_fragments.tsv.gz",n = 2)[[1]][1]}))
tissue <- as.vector(sapply(bed_file, function(x){str_split(string = x,pattern = "_",n = 2)[[1]][1]}))
matching_table <- data.table(geo = geo_number, sample=bed_file)
target <- meta[new_sample %in% matching_table$sample,]
target$Barcode <- sapply(target$cellID, function(x){str_split(string = x,pattern = "\\+",n = 2)[[1]][2]})
setdiff(matching_table$sample,target$new_sample)
target <- merge(target,matching_table,by.x ='new_sample',by.y = 'sample',all.x = T )
target$new_cell_id <- paste(paste(target$geo,target$new_sample,sep="_"),target$Barcode,sep="#")
total_tissue <- unique(target$tissue)
extract_tissue <- function(x){
  total_str <- str_split(string = x,pattern = "_",n = 3)[[1]]
  final_tissue <- paste(total_str[1:1],collapse= "")
  return(final_tissue)
}
total_tissue <- as.vector(sapply(total_tissue, extract_tissue))
target <- unique(target[,.(new_cell_id,new_sample,Barcode,`cell type`,`Life stage`,geo)])
colnames(target) <- c("Full_barcode",'sample','Barcode','detail_celltype','life_stage','geo')
target[, BroadType := fcase(
  # Endocrine
  grepl(paste0(
    "enteroendocrine|pancreatic islet|neuroendocrine|endocrine|",
    "cortical cell|chromaffin|sympathoblast|luteal cell|thyroid follicular|Pancreatic beta cells|",
    "Pancreatic Alpha Cell|Pancreatic Delta,Gamma cell|Pancreatic (beta|alpha|delta|gamma) cell(s)?" 
  ), detail_celltype, ignore.case = TRUE),                                 
  "Endocrine",
  # Epithelial
  grepl(paste0(
    "enterocyte|goblet|ductal|acinar|epithelial|hepatocyte|trophoblast|",
    "parietal|chief|mammary|colonic|gastric|pancreatic|airway|cilliated|",
    "keratinocyte|foveolar|tuft|paneth|enterochromaffin|cholangiocyte|",
    "club cell|alveolar type 2|alveolar type 1|basal epidermal"
  ), detail_celltype, ignore.case = TRUE),                                 
  "Epithelial",
  # Endothelial
  grepl("endothelial|mesangial|endocardial", detail_celltype, ignore.case = TRUE), 
  "Endothelial",
  
  # Muscle (smooth, skeletal, cardiac muscle)
  grepl(paste0(
    "smooth muscle|vascular smooth muscle|skeletal muscle|myocyte|",
    "cardiomyocyte|cardiac muscle|ventricular cardiomyocyte|atrial cardiomyocyte"
  ), detail_celltype, ignore.case = TRUE),                              
  "Muscle",
  
  # Stroma (fibroblast, pericyte, mesothelial, stromal, myofibroblast, optional adipocyte)
  grepl(paste0(
    "fibroblast|myofibroblast|mesothelial|pericyte|cardiac pericyte|stromal"
    # ,"adipocyte"  # optional: uncomment if you want adipocyte in Stroma
  ), detail_celltype, ignore.case = TRUE),                              
  "Stroma",
  
  # Neural
  grepl(paste0(
    "neuron|astrocyte|oligodendrocyte|schwann|glia|photoreceptor|",
    "retinal|microglia"
  ), detail_celltype, ignore.case = TRUE),                                 
  "Neural",
  
  # Immune
  grepl(paste0(
    "t lymphocyte|b lymphocyte|t cell|b cell|nk\\b|natural killer|",
    "plasma cell|mast cell|macrophage|monocyte|thymocyte|dendritic|mdc|pdc"
  ), detail_celltype, ignore.case = TRUE),                                 
  "Immune",
  
  # Hematopoietic
  grepl("erythroblast|megakaryocyte|hematopoietic", 
        detail_celltype, ignore.case = TRUE),                              
  "Hematopoietic",
  
  # Other
  default = "Other"
)]

# # (Optional) turn into an ordered factor
# target[, BroadType := factor(BroadType, levels = c(
#   "Adipocyte", "Endocrine", "Epithelial", "Endothelial",
#   "Mesenchymal", "Neural", "Immune", "Hematopoietic", "Other"
# ))]

# Inspect your new bins
target[, .N, by = BroadType][order(-N)]
adi <- unique(target[BroadType=="Adipocyte",.(detail_celltype,BroadType)])
endocr <- unique(target[BroadType=="Endocrine",.(detail_celltype,BroadType)])
other <- unique(target[BroadType=="Other",.(detail_celltype,BroadType)])
epi <- unique(target[BroadType=="Epithelial",.(detail_celltype,BroadType)])
endo <- unique(target[BroadType=="Endothelial",.(detail_celltype,BroadType)])
#mese <- unique(target[BroadType=="Mesenchymal",.(detail_celltype,BroadType)])
neu <- unique(target[BroadType=="Neural",.(detail_celltype,BroadType)])
immune <- unique(target[BroadType=="Immune",.(detail_celltype,BroadType)])
heme <- unique(target[BroadType=="Hematopoietic",.(detail_celltype,BroadType)])
final_out <- unique(target[,.(Full_barcode,sample,BroadType,detail_celltype,Barcode,geo,life_stage)])
final_out[detail_celltype=='Fibroblast (Epithelial)', BroadType:="Other"]
colnames(final_out) <- c("",'sample',"broad_celltype",'celltype',"Barcodes",'geo','life')
not_epi_final_out <- final_out[celltype %in%  target_cell_type$detail_celltype,]
epi_final_out <- final_out[broad_celltype=='Epithelial',]
final_out <- rbind(not_epi_final_out,epi_final_out)
write.csv(final_out, file ="Full_epi_GSE184462_cellcano_meta.csv",row.names = F)
write.csv(final_celltype_meta, file="Celltype_meta.csv", row.names = F)

sykes <- fread('GSE181294_scRNAseq_3groups.ano.csv',
               header = T)
colnames(sykes)
a <- fread('/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano/GSE184462_full_cell_type.csv')
