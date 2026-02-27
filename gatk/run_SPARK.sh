#!/bin/bash
#SBATCH --job-name=SPARK
#SBATCH --cpus-per-task=6
#SBATCH --mem=32G
#SBATCH --time=48:00:00
#SBATCH --partition=cpu-dedicated
#SBATCH --account=dedicated-cpu@cirad-normal

pixi run apptainer run --pwd $PWD --bind $PWD gatk_latest.sif gatk --java-options "-Xmx30G" \
    PathSeqFilterSpark \
    -I E269_unmapped.bam \
    --paired-output E269_filtered.bam \
    --unpaired-output E269_filtered_unpaired.bam \
    --kmer-file combined_genomes.hss \
    --filter-bwa-image combined_genomes.img \
    --filter-duplicates true \
    --spark-master "local[6]"