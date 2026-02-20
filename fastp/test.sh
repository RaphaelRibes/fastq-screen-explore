#!/bin/bash

# --- CONFIGURATION: CHANGE THESE PATHS ---
INPUT_DIR="/scratch/projects/DATA/data/fastq2"
OUTPUT_DIR="/scratch/users/USER/fastq-screen-explore/fastp/clean_fastq"

SAMPLES=$(ls -1 $INPUT_DIR/*.fastq.gz | grep -v "Tneg" | grep "_R1_" | grep "269")
# ---------------------

mkdir -p "$OUTPUT_DIR"

echo "Starting processing with ${TRIM_HEAD}bp head trimming..."

for r1_path in $SAMPLES; do
    r1_file=$(basename "$r1_path")
    r2_file="${r1_file/_R1_/_R2_}"
    r2_path="$INPUT_DIR/$r2_file"
    sample_id="${r1_file%_R1_*}"

    echo "Processing $sample_id ..."

    fastp \
      --in1 "$r1_path" \
      --in2 "$r2_path" \
      --out1 "$OUTPUT_DIR/${sample_id}_R1_clean.fastq.gz" \
      --out2 "$OUTPUT_DIR/${sample_id}_R2_clean.fastq.gz" \
      --dedup \
      --detect_adapter_for_pe \
      --trim_poly_g \
      --trim_poly_x \
      --trim_front1 15 \
      --trim_front2 15 \
      --qualified_quality_phred 20 \
      --length_required 100 \
      --html "$OUTPUT_DIR/${sample_id}_fastp.html" \
      --json "$OUTPUT_DIR/${sample_id}_fastp.json" \
      --thread 6

done
