#!/bin/bash

# Compte le nombre de fichiers fastq.gz
NB_FILES=$(ls /scratch/projects/DATA/data/fastq2/*.fastq.gz | wc -l)

# Lance le job array de 0 à (NB_FILES - 1)
sbatch --array=0-$((NB_FILES - 1))%50 run_sbatch.sh