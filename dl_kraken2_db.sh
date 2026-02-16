#!/bin/bash
#SBATCH --job-name=dl_kraken2_db
#SBATCH --output=slurm_logs/dl_kraken2_db_%A_%a.out
#SBATCH --error=slurm_logs/dl_kraken2_db_%A_%a.err
#SBATCH --cpus-per-task=2
#SBATCH --mem=16G
#SBATCH --time=48:00:00
#SBATCH --partition=cpu-dedicated
#SBATCH --account=dedicated-cpu@cirad-normal

mkdir -p kraken2_db
cd kraken2_db || exit 1

wget https://genome-idx.s3.amazonaws.com/kraken/k2_pluspf_20251015.tar.gz
tar -xvzf k2_pluspf_20251015.tar.gz
