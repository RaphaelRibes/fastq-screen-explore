#!/bin/bash

# Compte le nombre de fichiers fastq.gz
NB_FILES=$(ls /scratch/projects/DATA/data/fastq2/*.fastq.gz | grep -v "Tneg" | grep "_R1_" | wc -l)

# Lance le job array de 0 à (NB_FILES - 1)
sbatch --array=0-$((NB_FILES - 1))%10 run_sbatch.sh