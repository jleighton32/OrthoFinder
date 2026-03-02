#!/bin/bash
#SBATCH --job-name=FA_trees
#SBATCH --output=/work/pi_nhowlett_uri_edu/jessie/OrthoFinder/Results_FullRun/Results_Feb17/FA_build_trees.%j.out
#SBATCH --error=/work/pi_nhowlett_uri_edu/jessie/OrthoFinder/Results_FullRun/Results_Feb17/FA_build_trees.%j.err
#SBATCH --time=04:00:00
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --partition=uri-cpu

set -euo pipefail

echo "Job starting on $(hostname)"
echo "Current directory: $(pwd)"
ls -lh

# Load required software
module purge
module load mafft/7.505
module load mpich/4.2.1
module load iq-tree/2.3.1

echo "Software loaded:"
which mafft
which iqtree2-mpi

# Directories
INPUT_DIR=/work/pi_nhowlett_uri_edu/jessie/OrthoFinder/Results_FullRun/Results_Feb17/FA_Selected_Orthogroups/FASTA
OUTPUT_DIR=/work/pi_nhowlett_uri_edu/jessie/OrthoFinder/Results_FullRun/Results_Feb17/FA_Selected_Orthogroups/Trees

mkdir -p "$OUTPUT_DIR"

echo "Starting tree pipeline..."

for fasta in "$INPUT_DIR"/*.fa; do
    og=$(basename "$fasta" .fa)
    echo "Processing $og"
    
    # Align sequences with MAFFT
    mafft --auto "$fasta" > "$OUTPUT_DIR/${og}_aligned.fa"
    
    # Build tree with IQ-TREE
    iqtree2-mpi -s "$OUTPUT_DIR/${og}_aligned.fa" -bb 1000 -nt 8 -pre "$OUTPUT_DIR/${og}"
done

echo "Tree building complete!"
