# r_packages.R
# Install R packages not already provided by conda.
# ArchR, r-devtools, r-cairo, and bioconductor-rhdf5 are installed via conda
# in 00_install_cellcano.sh; this script handles any remaining packages.

installed <- rownames(installed.packages())

if (!"BiocManager" %in% installed) {
  install.packages("BiocManager", repos = "https://cloud.r-project.org", quiet = TRUE)
}

# rhdf5 is installed via conda (bioconductor-rhdf5), but install as a fallback
# in case the conda package did not land in the R library path.
if (!"rhdf5" %in% installed) {
  BiocManager::install("rhdf5", ask = FALSE, update = FALSE)
}

# BSgenome.Hsapiens.UCSC.hg38 is installed on demand by ArchR at first run.

message("R package installation complete.")
