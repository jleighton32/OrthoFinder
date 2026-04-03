library(data.table)

# Read file with real header
setwd("~/Downloads")
df <- fread("FA_presence_absence_fixed.tsv")

# Remove Total column
df$Total <- NULL

# Set orthogroups as rownames
rownames(df) <- df$Orthogroup
df$Orthogroup <- NULL

# Optional: convert counts >0 to 1 (true presence/absence)
df[df > 0] <- 1

# Look at the first few column names
colnames(df)

# -------------------------------
# 1️⃣ Load packages
# -------------------------------
if (!requireNamespace("rotl", quietly = TRUE)) install.packages("rotl")
if (!requireNamespace("ape", quietly = TRUE)) install.packages("ape")
if (!requireNamespace("dplyr", quietly = TRUE)) install.packages("dplyr")

library(rotl)
library(ape)
library(dplyr)

# Vector of species names
species <- c(
  "Anopheles gambiae", "Apis mellifera", "Acropora millepora",
  "Brugia malayi", "Bombyx mori", "Caenorhabditis briggsae",
  "Caenorhabditis elegans", "Drosophila melanogaster", "Danio rerio",
  "Oryzias latipes", "Takifugu rubripes", "Lethrinops oculatus",
  "Homo sapiens", "Mus musculus", "Macaca mulatta",
  "Rattus norvegicus", "Nematostella vectensis", "Pristionchus pacificus",
  "Hydra vulgaris"
)

# Get OTT IDs automatically
ott_ids <- tnrs_match_names(species)$ott_id

# Generate tree based on OTT IDs
tree <- tol_induced_subtree(ott_ids = ott_ids)

# Clean up tip labels for plotting (remove OTT numbers and underscores)
tree$tip.label <- gsub("_ott[0-9]+", "", tree$tip.label)
tree$tip.label <- gsub("_", " ", tree$tip.label)
# Remove parentheses and contents from existing tree tips
tree$tip.label <- gsub("\\s*\\(.*?\\)", "", tree$tip.label)

# View tree structure
plot(tree, cex = 0.8)

# Install phytools from CRAN
install.packages("phytools")

library(tidyverse)
library(ape)

# Load presence/absence file
fa_df <- read_tsv("FA_presence_absence_fixed.tsv")

# -------- FANC LOOKUP TABLE --------
fanc_lookup <- tribble(
  ~FANC, ~ENSEMBL_ID,
  "FANCA", "ENSP00000373952.3",
  "FANCB", "ENSP00000498215.1",
  "FANCC", "ENSP00000289081.3",
  "FANCE", "ENSP00000229769.2",
  "FANCF", "ENSP00000330875.3",
  "FANCG", "ENSP00000367910.4",
  "FAAP100/FANCY", "ENSP00000333283.8",
  "FANCL", "ENSP00000233741.5",
  "FANCM", "ENSP00000267430.5",
  "UBE2T/FANCT", "ENSP00000494957.1",
  "FANCD2", "ENSP00000502379.1",
  "FANCI", "ENSP00000310842.8",
  "BRCA2/FANCD1", "ENSP00000369497.3",
  "BRIP1/FANCJ", "ENSP00000259008.2",
  "PALB2/FANCN", "ENSP00000261584.4",
  "RAD51C/FANCO", "ENSP00000336701.4",
  "SLX4/FANCP", "ENSP00000294008.3",
  "ERCC4/FANCQ", "ENSP00000310520.7",
  "RAD51/FANCR", "ENSP00000267868.3",
  "BRCA1/FANCS", "ENSP00000350283.3",
  "XRCC2/FANCU", "ENSP00000352271.1",
  "MAD2L2/FANCV", "ENSP00000365882.4",
  "RFWD3/FANCW", "ENSP00000354361.4"
)

# -------- SPECIES NAME MAPPING --------
name_map <- c(
  "Mmusculus" = "Mus musculus",
  "Rnorvegicus" = "Rattus norvegicus",
  "Mmulatta" = "Macaca mulatta",
  "Hsapiens" = "Homo sapiens",
  "Drerio" = "Danio rerio",
  "Loculatus" = "Lethrinops oculatus",
  "Olatipes" = "Oryzias latipes",
  "Trubripes" = "Takifugu rubripes",
  "Bmori" = "Bombyx mori",
  "Dmelanogaster" = "Drosophila melanogaster",
  "Agambi" = "Anopheles gambiae",
  "Amellifera" = "Apis mellifera",
  "Bmalayi" = "Brugia malayi",
  "Cbriggsae" = "Caenorhabditis briggsae",
  "Celegans" = "Caenorhabditis elegans",
  "Ppacificus" = "Pristionchus pacificus",
  "Amillepora" = "Acropora millepora",
  "Nvectensis" = "Nematostella vectensis",
  "Hvulgaris" = "Hydra vulgaris"
)

# -------------------------------
# Preview first protein before export
# -------------------------------
protein <- fanc_lookup$FANC[1]
ensembl <- fanc_lookup$ENSEMBL_ID[1]

pa_row <- fa_df %>%
  filter(`ENSEMBL ID` == ensembl)

species_data <- pa_row[, !(colnames(pa_row) %in% c("Orthogroup", "ENSEMBL ID", "Total"))]

species_vector <- as.numeric(species_data)
names(species_vector) <- colnames(species_data)
names(species_vector) <- name_map[names(species_vector)]

species_vector <- species_vector[tree$tip.label]

tip_colors <- ifelse(species_vector == 1, "#1F4ED8", "#f16623")

par(mar = c(5, 4, 7, 2))

plot(tree,
     tip.color = tip_colors,
     cex = 1,
     edge.width = 1.5,
     main = paste0(protein, " (Preview)"))


# -------- LOOP THROUGH PROTEINS --------
for(i in 1:nrow(fanc_lookup)) {
  
  protein <- fanc_lookup$FANC[i]
  ensembl <- fanc_lookup$ENSEMBL_ID[i]
  
  pa_row <- fa_df %>%
    filter(`ENSEMBL ID` == ensembl)
  
  species_data <- pa_row[, !(colnames(pa_row) %in% c("Orthogroup", "ENSEMBL ID", "Total"))]
  
  species_vector <- as.numeric(species_data)
  names(species_vector) <- colnames(species_data)
  names(species_vector) <- name_map[names(species_vector)]
  
  species_vector <- species_vector[tree$tip.label]
  
  # Darker blue + orange
  tip_colors <- ifelse(species_vector == 1, "#1F4ED8", "#f16623")
  
  # Clean file name
  safe_name <- gsub("/", "_", protein)
  safe_name <- gsub(" ", "_", safe_name)
  
  # Export TIFF
  tiff(filename = paste0(safe_name, ".tif"),
       width = 6, height = 8, units = "in",
       res = 300)
  
  # Give extra space at the top
  par(mar = c(5, 4, 7, 2))  # bigger top margin
  
  plot(tree,
       tip.color = tip_colors,
       cex = 1,
       edge.width = 1.5,
       main = protein)
  
  
  dev.off()
}

