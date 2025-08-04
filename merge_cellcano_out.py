import pandas as pd
import scipy.io
import scipy.sparse as sp
import gzip
import shutil
import os
import subprocess

slurm_id = os.environ.get("SLURM_JOB_ID")
run_dir = os.path.join('/lscratch',slurm_id)
os.chdir('/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/preproc_batches')
# list your batch directories here
batches = ["batch_00", "batch_01", "batch_02", "batch_03"]
gene_lists = {}
for b in batches:
    path = f"{b}/out_{b}/ArchR_genescore_genes.tsv"
    df = pd.read_csv(path, header=None)
    genes = df.squeeze("columns").tolist()
    gene_lists[b] = genes
# pick the first as reference
ref = gene_lists[batches[0]]
for b, genes in gene_lists.items():
    if genes != ref:
        sys.exit(
            f"ERROR: gene list in batch {b} "
            f"({len(genes)} entries) does not match "
            f"reference batch {batches[0]} ({len(ref)} entries)."
        )

print("All gene lists are identical — safe to merge.")
# load mats & barcodes
mats = []
barcodes = []
for b in batches:
    # matrix load unchanged
    mats.append(scipy.io.mmread(gzip.open(f"{b}/out_{b}/ArchR_genescore.mtx.gz", "rt")))

    # barcode load updated to avoid squeeze warning:
    bc_df = pd.read_csv(f"{b}/out_{b}/ArchR_genescore_barcodes.tsv",
                        header=None, dtype=str)
    barcodes.append(bc_df.squeeze("columns"))         
# if memory is tight, merge two at a time:
# combined = sp.hstack([mats[0], mats[1]], format="csr")
# combined = sp.hstack([combined, mats[2]], format="csr")
# else:
combined = sp.hstack(mats, format="csr")
os.chdir(run_dir)
import subprocess
from scipy.io import mmwrite

# 1) Write the uncompressed Matrix Market file
mmwrite("ArchR_genescore.mtx", combined)
# 2) Compress with pigz using 8 threads
#    -k keeps the original .mtx if you want it; omit -k to delete it
subprocess.run(["pigz", "-p", "12", "-k", "ArchR_genescore.mtx"], check=True)
# combine and write barcodes
pd.concat(barcodes, ignore_index=True).to_csv(
    "ArchR_genescore_barcodes.tsv",
    index=False, header=False
)
# copy genes (only once per gene order)
shutil.copy(
    f"{batches[0]/batches[0]}/ArchR_genescore_genes.tsv",
    "ArchR_genescore_genes.tsv"
)
dest_dir    = "/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/preproc_batches/merged"
# If dest_dir doesn’t exist yet:
os.makedirs(dest_dir, exist_ok=True)
shutil.copytree(
    run_dir,
    dest_dir,
    dirs_exist_ok=True  # on Python ≥3.8, merges into existing dest_dir
)