#!/bin/bash
#SBATCH --job-name=fastp_array
#SBATCH --output=slurm_logs/fastp_array_%A_%a.out
#SBATCH --error=slurm_logs/fastp_array_%A_%a.err
#SBATCH --cpus-per-task=5
#SBATCH --mem=24G
#SBATCH --time=01:00:00
#SBATCH --partition=cpu-dedicated
#SBATCH --account=dedicated-cpu@cirad

# 1. Définition des dossiers
INPUT_DIR="/scratch/projects/DATA/data/fastq2"
OUTPUT_DIR_CLUMPIFY="/scratch/users/USER/fastq-screen-explore/fastp/dedup_fastq"
OUTPUT_DIR_FASTP="/scratch/users/USER/fastq-screen-explore/fastp/clean_fastq"
OUTPUT_DIR_FASTC="/scratch/users/USER/fastq-screen-explore/fastqc_results/fastq2"

SAMPLES=($(ls -1 $INPUT_DIR/*.fastq.gz | grep -v "Tneg" | grep "_R1_"))

# 3. Sélection du fichier correspondant à l'ID de la tâche (Task ID)
# SLURM_ARRAY_TASK_ID est la variable magique qui change pour chaque sous-job (0, 1, 2, etc.)
r1_path=${SAMPLES[$SLURM_ARRAY_TASK_ID]}

# Vérification de sécurité (si l'ID dépasse le nombre de fichiers)
if [ ! -f "$r1_path" ]; then
    echo "Erreur : Fichier introuvable pour l'index $SLURM_ARRAY_TASK_ID"
    exit 1
fi

# 4. Préparation du dossier de sortie spécifique
mkdir -p "$OUTPUT_DIR_CLUMPIFY"
mkdir -p "$OUTPUT_DIR_FASTP"
mkdir -p "$OUTPUT_DIR_FASTC"

echo "Traitement du fichier (Index $SLURM_ARRAY_TASK_ID) : $INPUT_FILE"
echo "$r1_path"
r1_file=$(basename "$r1_path")
r2_file="${r1_file/_R1_/_R2_}"
r2_path="$INPUT_DIR/$r2_file"
sample_id="${r1_file%_R1_*}"

echo "Processing $sample_id ..."

if [ ! -f /media/raphael/RawStorage/M1/stage_M2/scratch/fastqscreen/fastp/run_sbatch.sh ]; then
    pixi run clumpify.sh \
            in1="$r1_path" \
            in2="$r2_path" \
            out1="$OUTPUT_DIR_CLUMPIFY/${sample_id}_R1_dedup.fastq.gz" \
            out2="$OUTPUT_DIR_CLUMPIFY/${sample_id}_R2_dedup.fastq.gz" \
            t="$SLURM_CPUS_PER_TASK" dedupe -Xmx24g
fi

if [ ! -f "$OUTPUT_DIR/${sample_id}_R1_clean.fastq.gz" ]; then
    pixi run fastp \
      --in1 "$OUTPUT_DIR_CLUMPIFY/${sample_id}_R1_dedup.fastq.gz" \
      --in2 "$OUTPUT_DIR_CLUMPIFY/${sample_id}_R2_dedup.fastq.gz" \
      --out1 "$OUTPUT_DIR/${sample_id}_R1_clean.fastq.gz" \
      --out2 "$OUTPUT_DIR/${sample_id}_R2_clean.fastq.gz" \
      --detect_adapter_for_pe \
      --trim_poly_g \
      --trim_poly_x \
      --trim_front1 15 \
      --trim_front2 15 \
      --qualified_quality_phred 20 \
      --length_required 100 \
      --html "$OUTPUT_DIR/${sample_id}_fastp.html" \
      --json "$OUTPUT_DIR/${sample_id}_fastp.json" \
      --thread "$SLURM_CPUS_PER_TASK"
fi

if
pixi run falco "$INPUT_FILE" -o "$OUTPUT_DIR_FASTC"