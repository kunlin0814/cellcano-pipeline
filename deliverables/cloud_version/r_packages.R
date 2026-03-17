# r_packages.R
# Install R packages via renv lock file when available,
# falling back to direct CRAN/Bioconductor installs for anything not yet captured.
#
# To update the lock file after installing new packages in your R session:
#   renv::snapshot(type = "explicit")

# ── Bootstrap renv from lock file ────────────────────────────────────────────
script_dir <- dirname(sys.frame(1)$ofile)
lockfile   <- file.path(script_dir, "renv.lock")

if (!requireNamespace("renv", quietly = TRUE)) {
  install.packages("renv", repos = "https://cloud.r-project.org", quiet = TRUE)
}

if (file.exists(lockfile)) {
  message("Restoring R packages from renv.lock...")
  renv::restore(lockfile = lockfile, prompt = FALSE)
} else {
  message("No renv.lock found, skipping restore.")
}

# ── Packages not yet in the lock file ────────────────────────────────────────
# Once you run renv::snapshot() after installing these, move them into the lock
# and remove the manual installs below.

installed <- rownames(installed.packages())

if (!"BiocManager" %in% installed) {
  install.packages("BiocManager", repos = "https://cloud.r-project.org", quiet = TRUE)
}

if (!"rhdf5" %in% installed) {
  BiocManager::install("rhdf5", ask = FALSE, update = FALSE)
}

# BSgenome.Hsapiens.UCSC.hg38 is installed on demand by ArchR at first run.

message("R package installation complete.")
