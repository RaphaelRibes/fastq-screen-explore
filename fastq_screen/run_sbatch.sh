#!/bin/bash
#SBATCH --job-name=fastq_screen_array
#SBATCH --output=slurm_logs/fastq_screen_%A_%a.out
#SBATCH --error=slurm_logs/fastq_screen_%A_%a.err
#SBATCH --cpus-per-task=10
#SBATCH --mem=16G
#SBATCH --time=48:00:00
#SBATCH --partition=cpu-dedicated
#SBATCH --account=dedicated-cpu@cirad-normal

# 1. Définition des dossiers
DATA_DIR="/scratch/projects/DATA/data/fastq2"
CONFIG="/scratch/users/USER/fastq-screen-explore/FastQ_Screen_Genomes/fastq_screen.conf"
BASE_OUT_DIR="/scratch/users/USER/fastq-screen-explore/results/fastq2"

# 2. Création d'un tableau (array) contenant tous les fichiers .fastq.gz
FILES=($DATA_DIR/*.fastq.gz)

# 3. Sélection du fichier correspondant à l'ID de la tâche (Task ID)
# SLURM_ARRAY_TASK_ID est la variable magique qui change pour chaque sous-job (0, 1, 2, etc.)
INPUT_FILE=${FILES[$SLURM_ARRAY_TASK_ID]}

# Vérification de sécurité (si l'ID dépasse le nombre de fichiers)
if [ ! -f "$INPUT_FILE" ]; then
    echo "Erreur : Fichier introuvable pour l'index $SLURM_ARRAY_TASK_ID"
    exit 1
fi

# 4. Préparation du dossier de sortie spécifique
OUT_DIR="$BASE_OUT_DIR/$(basename "$INPUT_FILE" .fastq.gz)"
mkdir -p "$OUT_DIR"

echo "Traitement du fichier (Index $SLURM_ARRAY_TASK_ID) : $INPUT_FILE"

# 5. Lancement de la commande
pixi run fastq_screen --conf "$CONFIG" "$INPUT_FILE" \
                      --outdir "$OUT_DIR" --threads "$SLURM_CPUS_PER_TASK" \
                      --nohits -force
