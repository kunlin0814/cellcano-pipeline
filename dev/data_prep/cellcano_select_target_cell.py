#!/usr/bin/env python
# coding: utf-8
# ---
# jupyter:
#   jupytext:
#     cell_metadata_filter: -all
#     formats: ipynb,py:percent
#     text_representation:
#       extension: .py
#       format_name: percent
#       format_version: '1.3'
#       jupytext_version: 1.17.1
# ---

# %%

import os
import shutil
import subprocess
import numpy as np
import pandas as pd
import scipy.sparse as sp
from scipy.io import mmread, mmwrite

# %%
def create_cellcano_training(
	meta_df: pd.DataFrame,
	matrix: sp.spmatrix,
	wkdir: str,
	run_in_dir: str,
	run_out_dir: str,
	dest_dir: str,
	output_prefix: str,
	final_meta_filename: str,
	barcode_filename: str = "ArchR_genescore_barcodes.tsv",
	genes_filename: str   = "ArchR_genescore_genes.tsv",
	thread_num: int = 32
	):
	"""
	Prepare Cellcano dataset:
		- Intersect metadata and matrix barcodes
		- Subset metadata and sparse matrix
		- Write barcodes, genes, metadata, and compressed matrix
		- Copy outputs to dest_dir
	"""
	# Ensure directories exist
	for d in (run_in_dir, run_out_dir, dest_dir):
		os.makedirs(d, exist_ok=True)

	# Change to staging directory
	os.chdir(run_in_dir)

	# Rename the first column of meta to 'V1'
	cols = list(meta_df.columns)
	cols[0] = "V1"
	meta_df.columns = cols

	# Load full barcode list
	all_bcs = pd.read_csv(
		os.path.join(run_in_dir, barcode_filename),
		header=None, dtype=str, squeeze=True
	)

	# Compute common barcodes
	common = sorted(set(meta_df['V1']) & set(all_bcs))
	if not common:
		raise ValueError("No overlapping barcodes!")
	print(f"✔ Found {len(common)} common barcodes")

	# Determine positions for subsetting
	mask     = all_bcs.isin(common).to_numpy()
	keep_idx = np.nonzero(mask)[0]
	keep_bcs = all_bcs.iloc[keep_idx].reset_index(drop=True)

	# Reorder metadata to match common
	meta_order = (
		meta_df
		.set_index('V1', drop=False)
		.reindex(common)
		.reset_index(drop=True)
	)
	assert meta_order['V1'].tolist() == common

	# Subset matrix
	mat_sub = matrix[:, keep_idx]

	# Write barcodes
	bc_file = os.path.join(run_out_dir, f"{output_prefix}_barcodes.tsv")
	keep_bcs.to_csv(bc_file, index=False, header=False)

	# Copy genes file
	shutil.copy2(
		os.path.join(wkdir, genes_filename),
		os.path.join(run_out_dir, f"{output_prefix}_genes.tsv")
	)

	# Write metadata (blank first column header)
	meta_out = meta_order.rename(columns={'V1': ''})
	meta_out.to_csv(
		os.path.join(run_out_dir, final_meta_filename),
		index=False
	)

	# Write and compress matrix
	mtx_file    = os.path.join(run_out_dir, f"{output_prefix}.mtx")
	mmwrite(mtx_file, mat_sub)
	subprocess.run(
		["pigz", "-p", str(thread_num), "-f", mtx_file],
		check=True
	)

	# Copy final outputs to dest_dir
	outputs = [
		f"{output_prefix}_barcodes.tsv",
		f"{output_prefix}_genes.tsv",
		final_meta_filename,
		os.path.basename(mtx_file) + ".gz"
	]
	for fname in outputs:
		shutil.copy2(
			os.path.join(run_out_dir, fname),
			os.path.join(dest_dir, fname)
		)
		print(f" - Copied {fname} to {dest_dir}")
# %%
# Base directories
base     = '/data/hok3/spatial_atac/cellcano/train_source/human_genome_atlas/preproc_batches'
wkdir    = os.path.join(base, 'merged')
slurm_id = os.environ.get("SLURM_JOB_ID")
run_in   = os.path.join('/lscratch', slurm_id)
run_out  = os.path.join(run_in, 'temp')
dest     = os.path.join(base, 'full_epi_curated_human_atlas')
# %%
# Filenames and prefixes
meta_file        = 'Full_epi_GSE184462_cellcano_meta.csv'
final_meta_file  = 'overlap_full_epi_cellcano_train_meta.csv'
barcode_file     = 'ArchR_genescore_barcodes.tsv'
genes_file       = 'ArchR_genescore_genes.tsv'
matrix_gz_file   = 'ArchR_genescore.mtx.gz'
output_prefix    = 'overlap_full_epi_cellcano'
# %%
# Prepare directories
np.random.seed(42)
for d in (run_in, run_out, dest):
	os.makedirs(d, exist_ok=True)

# Copy inputs to staging
for fn in [matrix_gz_file, barcode_file, genes_file, meta_file]:
	shutil.copy2(os.path.join(wkdir, fn), run_in)
print(f"Copied inputs to {run_in}")
# %%
# Decompress and load matrix
os.chdir(run_in)
with open("ArchR_genescore.mtx", "wb") as out_f:
	subprocess.run(
		["pigz", "-p", "32", "-dc", matrix_gz_file],
		stdout=out_f, check=True
	)
matrix = mmread("ArchR_genescore.mtx").tocsr()
# %%
# Load metadata
meta_df = pd.read_csv(os.path.join(run_in, meta_file), dtype=str)
# # stratified sampling: for each celltype, keep 85 %
# sampled_meta=(
#     meta
#     .groupby("broad_celltype", group_keys=False)               # split by cell type
#     .apply(lambda df: df.sample(frac=0.85, random_state=42))  # sample 85 % reproducibly
#     .reset_index(drop=True)
# )

# rest_meta = meta.loc[~meta.V1.isin(sampled_meta.V1)].reset_index(drop=True)

# %%
# Create training dataset
create_cellcano_training(
	meta_df            = meta_df,
	matrix             = matrix,
	wkdir              = wkdir,
	run_in_dir         = run_in,
	run_out_dir        = run_out,
	dest_dir           = dest,
	output_prefix      = output_prefix,
	final_meta_filename= final_meta_file,
	barcode_filename   = barcode_file,
	genes_filename     = genes_file,
	thread_num         = 32
)
