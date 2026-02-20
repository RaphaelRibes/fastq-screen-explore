#!/bin/bash
#SBATCH --job-name=BwaMemIndexImageCreator
#SBATCH --output=slurm_logs/BwaMemIndexImageCreator_%A_%a.out
#SBATCH --error=slurm_logs/BwaMemIndexImageCreator_%A_%a.err
#SBATCH --cpus-per-task=6
#SBATCH --mem=32G
#SBATCH --time=48:00:00
#SBATCH --partition=cpu-dedicated
#SBATCH --account=dedicated-cpu@cirad-normal

pixi run apptainer run gatk_latest.sif gatk --java-options "-Xmx30G" \
                        BwaMemIndexImageCreator \
                            -I combined_genomes.fasta \
                            -O combined_genomes.img
