#!/bin/bash
#SBATCH --job-name=orthofinder_run
#SBATCH --output=orthofinder.%j.out
#SBATCH --error=orthofinder.%j.err
#SBATCH --time=168:00:00           # Adjust as needed
#SBATCH --cpus-per-task=16
#SBATCH --mem=200G
#SBATCH --partition=cpu            # Modify for your cluster

# Load conda module (modify for your environment)
module load conda/latest

# Initialize conda
source ~/.bashrc
conda activate orthofinder

# Define input and output directories (EDIT THESE)
INPUT_DIR=/path/to/proteomes
OUTPUT_DIR=/path/to/output

echo "$(date) : Running OrthoFinder..."
orthofinder -f "$INPUT_DIR" -o "$OUTPUT_DIR" -t 16 -a 16 -og

echo "$(date) : Job finished."
