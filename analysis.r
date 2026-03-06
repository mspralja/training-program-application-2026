# ---------------------------------------------------------

# Melbourne Bioinformatics Training Program

# This exercise to assess your familiarity with R and git. Please follow
# the instructions on the README page and link to your repo in your application.
# If you do not link to your repo, your application will be automatically denied.

# Leave all code you used in this R script with comments as appropriate.
# Let us know if you have any questions!


# You can use the resources available on our training website for help:
# Intro to R: https://mbite.org/intro-to-r
# Version Control with Git: https://mbite.org/intro-to-git/

# ----------------------------------------------------------

# Load libraries -------------------
# You may use base R or tidyverse for this exercise

# ex. library(tidyverse)

# Load data here ----------------------
# Load each file with a meaningful variable name.

library(tidyverse)

metadata <- read.csv("data/GSE60450_filtered_metadata.csv")
gene_levels <- read.csv("data/GSE60450_GeneLevel_Normalized(CPM.and.TMM)_data.csv")

# Inspect the data -------------------------

# What are the dimensions of each data set? (How many rows/columns in each?)
# Keep the code here for each file.

## Expression data
dim(gene_levels) #23735 rows, 14 columns

## Metadata
dim(metadata) #12 rows, 4 columns

# Prepare/combine the data for plotting ------------------------
# How can you combine this data into one data.frame?

#Rename the first column of the metadata as it's currently empty
colnames(metadata)[1] <- "sample_id"
head(metadata) #Sanity check

#Do the same for the gene counts file
colnames(gene_levels)[1] <- "gene_id"
head(gene_levels)

#Convert to long form 
gene_levels_long <- pivot_longer(gene_levels, cols = -c("gene_id", "gene_symbol"),
                                 names_to = "Sample_id", values_to = "Gene_Count")

head(gene_levels_long) #Sanity check

#Join the metadata and count tables
seq_and_metadata <- full_join(gene_levels_long, metadata, by = join_by(Sample_id == sample_id))

print(seq_and_metadata, width = Inf) #Sanity check

# Plot the data --------------------------
## Plot the expression by cell type
## Can use boxplot() or geom_boxplot() in ggplot2

#Separate the characteristics column
seq_and_metadata <- separate(seq_and_metadata, characteristics, into = c("Tissue", "Cell_type", "Group"),
                             sep = ",\\s*")

head(seq_and_metadata) #Sanity check

#Plot expression levels by Cell type
p <- ggplot(seq_and_metadata, aes(x = Cell_type, y = log2(Gene_Count + 1),fill = Cell_type)) + 
  geom_boxplot() + theme_classic(base_size = 25) +
  labs(title = "Distribution of Gene Expression by Cell Type",
       x = "Cell Type", y = "log2(Gene Count + 1)",
       fill = "Cell Type")

p #Check the plot before saving

## Save the plot
### Show code for saving the plot with ggsave() or a similar function

ggsave("results/GSE60450_Cell_Gene_Expression.png", plot = p)