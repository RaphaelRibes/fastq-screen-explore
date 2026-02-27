#!/bin/bash
#SBATCH --job-name=fastq2bam
#SBATCH --cpus-per-task=6
#SBATCH --mem=32G
#SBATCH --time=48:00:00
#SBATCH --partition=cpu-dedicated
#SBATCH --account=dedicated-cpu@cirad-normal

pixi run apptainer run --pwd $PWD --bind /scratch/projects/DATA/data gatk_latest.sif gatk --java-options "-Xmx30G" \
                        FastqToSam \
                            -F1 /scratch/projects/DATA/data/fastq2/E269_R1_001.fastq.gz \
                            -F2 /scratch/projects/DATA/data/fastq2/E269_R2_001.fastq.gz \
                            -O E269_unmapped.bam \
                            -SM E269 \
                            -RG fastq2
