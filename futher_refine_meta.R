library(data.table)
base <- '/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano'
setwd(base)
target_cell_type <- fread("/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano/update_celltype_reduced.csv")
overlap_meta <- fread('/Users/kun-linho/Library/CloudStorage/Box-Box/HJF_Project_folder/Bea/Spatial_atac/cellcano/overlap_GSE184462_cellcano_meta.csv'
           ,header = T)
overlap_meta[, BroadType := fcase(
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
overlap_meta[detail_celltype=='Fibroblast (Epithelial)', BroadType:="Other"]
overlap_meta[,celltype:=NULL]
overlap_meta <- overlap_meta[detail_celltype %in%  target_cell_type$detail_celltype,]
colnames(overlap_meta) <- c("","sample","detail_celltype","clean_barcode","celltype")
final_celltype_meta <- unique(overlap_meta[,.(detail_celltype,celltype)])[order(celltype)]

overall_num <- data.table(table(overlap_meta$detail_celltype))
overall_num <- overall_num[V1 %in%  target_cell_type$detail_celltype,]
write.csv(overlap_meta,file="Curated_GSE184462_cellcano_meta.csv",row.names = F)
#write.csv(final_celltype_meta, file="update.csv",row.names = F)
