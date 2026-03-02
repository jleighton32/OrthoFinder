#!/bin/bash
#SBATCH --job-name=FA_orthogroups
#SBATCH --output=/work/pi_nhowlett_uri_edu/jessie/OrthoFinder/Results_FullRun/Results_Feb17/FA_extract_orthogroups.%j.out
#SBATCH --error=/work/pi_nhowlett_uri_edu/jessie/OrthoFinder/Results_FullRun/Results_Feb17/FA_extract_orthogroups.%j.err
#SBATCH --time=02:00:00
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --partition=uri-cpu

echo "Job starting on $(hostname)"
echo "Current directory: $(pwd)"
echo "Listing files:"
ls -lh

# Make output directory if it doesn't exist
mkdir -p /work/pi_nhowlett_uri_edu/jessie/OrthoFinder/Results_FullRun/Results_Feb17/FA_Selected_Orthogroups

# File paths
ID_FILE=/work/pi_nhowlett_uri_edu/jessie/OrthoFinder/Results_FullRun/Results_Feb17/Orthogroups/FA_ENSP_IDs.txt
ORTHOGROUPS_FILE=/work/pi_nhowlett_uri_edu/jessie/OrthoFinder/Results_FullRun/Results_Feb17/Orthogroups/Orthogroups.txt
OUTPUT_DIR=/work/pi_nhowlett_uri_edu/jessie/OrthoFinder/Results_FullRun/Results_Feb17/FA_Selected_Orthogroups

# Extract matching orthogroups
grep -F -f "$ID_FILE" "$ORTHOGROUPS_FILE" > "$OUTPUT_DIR/FA_Orthogroups.txt"

echo "Extraction finished. Files in $OUTPUT_DIR:"
ls -lh "$OUTPUT_DIR"

