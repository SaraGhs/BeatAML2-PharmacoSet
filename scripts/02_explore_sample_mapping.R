# ==============================================================================
# Project: BeatAML2-PharmacoSet
# Script: 02_explore_sample_mapping.R
# Author: Sara Gharouni
#
# Purpose:
#   Explore the BeatAML2 sample identifier mapping dataset, characterize
#   identifier relationships, assess molecular data coverage, investigate
#   missingness, and establish preliminary data integration decisions.
#
# Data source:
#   BeatAML2 v3.0
#   DOI: 10.5281/zenodo.10654808
#
# Input:
#   beataml_waves1to4_sample_mapping.xlsx
#
# Prerequisite:
#   scripts/01_download_data.R
#
# Note:
#   This script performs exploratory analysis and structural validation.
#   It does not modify the original data or construct a PharmacoSet.
# ==============================================================================


# ==============================================================================
# 1. Load dependencies
# ==============================================================================

library(readxl)
library(dplyr)


# ==============================================================================
# 2. Locate and validate the source file
# ==============================================================================

mapping_path <- list.files(
  path = "data/raw",
  pattern = "^beataml_waves1to4_sample_mapping\\.xlsx$",
  recursive = TRUE,
  full.names = TRUE
)

# Verify that exactly one matching file exists

stopifnot(length(mapping_path) == 1L)

print(mapping_path)

# Identify available Excel worksheets

mapping_sheets <- excel_sheets(mapping_path)

print(mapping_sheets)

# Verify that the expected worksheet exists

stopifnot("sample_map" %in% mapping_sheets)


# ==============================================================================
# 3. Import the sample mapping dataset
# ==============================================================================

sample_mapping <- read_excel(
  path = mapping_path,
  sheet = "sample_map"
)

message("Sample mapping dataset successfully imported.")


# ==============================================================================
# 4. Investigate dataset structure and data types
# ==============================================================================

# Object class

class(sample_mapping)

# Dataset dimensions

dim(sample_mapping)

# Column names

names(sample_mapping)

# Preview the first records

head(sample_mapping)

# Investigate variable types and example values

glimpse(sample_mapping)


# ==============================================================================
# 5. Assess missing values
# ==============================================================================

missing_summary <- data.frame(
  variable = names(sample_mapping),
  
  missing_count = colSums(
    is.na(sample_mapping)
  ),
  
  non_missing_count = colSums(
    !is.na(sample_mapping)
  ),
  
  missing_percent = round(
    colMeans(is.na(sample_mapping)) * 100,
    2
  ),
  
  row.names = NULL
)

print(missing_summary)


# ==============================================================================
# 6. Assess completely duplicated records
# ==============================================================================

# Count completely duplicated rows

n_duplicate_records <- sum(
  duplicated(sample_mapping)
)

print(n_duplicate_records)

# Retrieve all records involved in complete duplication

duplicate_records <- sample_mapping[
  duplicated(sample_mapping) |
    duplicated(sample_mapping, fromLast = TRUE),
]

print(duplicate_records)


# ==============================================================================
# 7. Investigate identifier uniqueness
# ==============================================================================

identifier_summary <- sample_mapping %>%
  summarise(
    total_records = n(),
    
    unique_patientId =
      n_distinct(patientId, na.rm = TRUE),
    
    unique_dbgap_subject_id =
      n_distinct(dbgap_subject_id, na.rm = TRUE),
    
    unique_labId =
      n_distinct(labId, na.rm = TRUE),
    
    unique_rna_samples =
      n_distinct(dbgap_rnaseq_sample, na.rm = TRUE),
    
    unique_rna_seq_id =
      n_distinct(rna_seq_id, na.rm = TRUE),
    
    unique_dna_samples =
      n_distinct(dbgap_dnaseq_sample, na.rm = TRUE),
    
    unique_dna_seq_id =
      n_distinct(dna_seq_id, na.rm = TRUE)
  )

# Display identifier summary vertically

print(t(identifier_summary))

# Check for duplicated laboratory specimen identifiers

labId_duplicate_index <- anyDuplicated(
  sample_mapping$labId
)

print(labId_duplicate_index)

# Identify laboratory identifiers associated with multiple records

duplicate_labIds <- sample_mapping %>%
  count(labId, name = "n_records") %>%
  filter(n_records > 1) %>%
  arrange(desc(n_records))

print(duplicate_labIds)


# ==============================================================================
# 8. Characterize healthy controls
# ==============================================================================

# 8.1. Investigate patientId = 0
# ------------------------------------------------------------------------------

zero_patient_summary <- sample_mapping %>%
  summarise(
    zero_patient_records = sum(patientId == 0),
    
    nonzero_patient_records = sum(patientId != 0)
  )

print(zero_patient_summary)


# 8.2. Investigate control classifications for patientId = 0
# ------------------------------------------------------------------------------

zero_patient_controls <- sample_mapping %>%
  filter(patientId == 0) %>%
  count(rna_control, sort = TRUE)

print(zero_patient_controls)


# 8.3. Investigate all RNA control classifications
# ------------------------------------------------------------------------------

rna_control_summary <- sample_mapping %>%
  count(rna_control, sort = TRUE)

print(rna_control_summary)


# 8.4. Define explicitly annotated healthy control categories
# ------------------------------------------------------------------------------

healthy_control_categories <- c(
  "Healthy Individual BM MNC",
  "Healthy pooled CD34+",
  "Healthy Individual CD34+"
)

# Create a separate annotated object to preserve the original mapping table

mapping_annotated <- sample_mapping %>%
  mutate(
    is_healthy_control =
      rna_control %in% healthy_control_categories
  )

# TRUE indicates an explicitly annotated healthy RNA control.
# FALSE indicates a record not explicitly classified as a healthy RNA control.
# FALSE does not independently establish an AML diagnosis.


# 8.5. Compare healthy control and non-control records
# ------------------------------------------------------------------------------

control_summary <- mapping_annotated %>%
  group_by(is_healthy_control) %>%
  summarise(
    n_records = n(),
    
    n_patient_ids = n_distinct(patientId),
    
    n_nonzero_patient_ids = n_distinct(
      patientId[patientId != 0]
    ),
    
    .groups = "drop"
  )

print(control_summary)


# 8.6. Investigate control status and drug analysis annotations
# ------------------------------------------------------------------------------

control_drug_summary <- mapping_annotated %>%
  count(is_healthy_control, analysisDrug)

print(control_drug_summary)


# ==============================================================================
# 9. Investigate analysis inclusion flags and DNA capture types
# ==============================================================================

# 9.1. RNA analysis inclusion
# ------------------------------------------------------------------------------

rna_inclusion_summary <- sample_mapping %>%
  count(rna_include_in_analysis, sort = TRUE)

print(rna_inclusion_summary)


# 9.2. DNA analysis inclusion
# ------------------------------------------------------------------------------

dna_inclusion_summary <- sample_mapping %>%
  count(dna_include_in_analysis, sort = TRUE)

print(dna_inclusion_summary)


# 9.3. DNA sequencing capture methodologies
# ------------------------------------------------------------------------------

dna_capture_summary <- sample_mapping %>%
  count(dna_capture_type, sort = TRUE)

print(dna_capture_summary)


# 9.4. Drug analysis annotations
# ------------------------------------------------------------------------------

drug_analysis_summary <- sample_mapping %>%
  count(analysisDrug, sort = TRUE)

print(drug_analysis_summary)


# ==============================================================================
# 10. Assess molecular modality coverage
# ==============================================================================

# 10.1. Calculate RNA and DNA identifier availability
# ------------------------------------------------------------------------------

molecular_availability <- sample_mapping %>%
  summarise(
    total_records = n(),
    
    rna_available = sum(!is.na(dbgap_rnaseq_sample)),
    
    rna_missing = sum(is.na(dbgap_rnaseq_sample)),
    
    dna_available = sum(!is.na(dbgap_dnaseq_sample)),
    
    dna_missing = sum(is.na(dbgap_dnaseq_sample))
  )

print(t(molecular_availability))


# 10.2. Investigate RNA and DNA identifier overlap
# ------------------------------------------------------------------------------

molecular_coverage <- sample_mapping %>%
  mutate(
    has_rna = !is.na(dbgap_rnaseq_sample),
    
    has_dna = !is.na(dbgap_dnaseq_sample)
  ) %>%
  count(has_rna, has_dna) %>%
  mutate(
    percentage = round(n / sum(n) * 100, 2)
  )

print(molecular_coverage)

# Identifier availability does not independently establish that the
# corresponding measurements are present in the distributed molecular files.


# ==============================================================================
# 11. Evaluate identifier relationships
# ==============================================================================

# 11.1. Investigate patient-to-specimen relationships
# ------------------------------------------------------------------------------

# Exclude patientId = 0 from this specific calculation because it represents
# pooled healthy control observations rather than an individual patient.

patient_specimen_counts <- sample_mapping %>%
  filter(patientId != 0) %>%
  group_by(patientId) %>%
  summarise(
    n_specimens = n_distinct(labId),
    
    .groups = "drop"
  )

# Summarize the distribution of specimens per nonzero patient identifier

patient_specimen_distribution <- patient_specimen_counts %>%
  count(n_specimens, name = "n_patients") %>%
  arrange(n_specimens)

print(patient_specimen_distribution)


# 11.2. Validate patientId -> dbGaP subject ID relationships
# ------------------------------------------------------------------------------

patient_to_dbgap_conflicts <- sample_mapping %>%
  group_by(patientId) %>%
  summarise(
    n_subject_ids = n_distinct(dbgap_subject_id),
    
    .groups = "drop"
  ) %>%
  filter(n_subject_ids > 1)

print(patient_to_dbgap_conflicts)


# 11.3. Validate dbGaP subject ID -> patientId relationships
# ------------------------------------------------------------------------------

dbgap_to_patient_conflicts <- sample_mapping %>%
  group_by(dbgap_subject_id) %>%
  summarise(
    n_patient_ids = n_distinct(patientId),
    
    .groups = "drop"
  ) %>%
  filter(n_patient_ids > 1)

print(dbgap_to_patient_conflicts)


# 11.4. Compare laboratory and internal RNA sequencing identifiers
# ------------------------------------------------------------------------------

rna_identifier_comparison <- sample_mapping %>%
  filter(!is.na(rna_seq_id)) %>%
  summarise(
    total_rna_records = n(),
    
    matching_ids = sum(labId == rna_seq_id),
    
    different_ids = sum(labId != rna_seq_id),
    
    matching_percent = round(
      matching_ids / total_rna_records * 100,
      2
    ),
    
    different_percent = round(
      different_ids / total_rna_records * 100,
      2
    )
  )

print(t(rna_identifier_comparison))


# 11.5. Compare laboratory and internal DNA sequencing identifiers
# ------------------------------------------------------------------------------

dna_identifier_comparison <- sample_mapping %>%
  filter(!is.na(dna_seq_id)) %>%
  summarise(
    total_dna_records = n(),
    
    matching_ids = sum(labId == dna_seq_id),
    
    different_ids = sum(labId != dna_seq_id),
    
    matching_percent = round(
      matching_ids / total_dna_records * 100,
      2
    ),
    
    different_percent = round(
      different_ids / total_dna_records * 100,
      2
    )
  )

print(t(dna_identifier_comparison))


# ==============================================================================
# 12. Validate missingness consistency
# ==============================================================================

# 12.1. RNA-related missingness
# ------------------------------------------------------------------------------

rna_missingness_checks <- sample_mapping %>%
  summarise(
    rna_id_missingness_agrees = all(
      is.na(dbgap_rnaseq_sample) ==
        is.na(rna_seq_id)
    ),
    
    rna_flag_missingness_agrees = all(
      is.na(dbgap_rnaseq_sample) ==
        is.na(rna_include_in_analysis)
    ),
    
    rna_control_missingness_agrees = all(
      is.na(dbgap_rnaseq_sample) ==
        is.na(rna_control)
    )
  )

print(t(rna_missingness_checks))


# 12.2. DNA-related missingness
# ------------------------------------------------------------------------------

dna_missingness_checks <- sample_mapping %>%
  summarise(
    dna_id_missingness_agrees = all(
      is.na(dbgap_dnaseq_sample) ==
        is.na(dna_seq_id)
    ),
    
    dna_flag_missingness_agrees = all(
      is.na(dbgap_dnaseq_sample) ==
        is.na(dna_include_in_analysis)
    ),
    
    dna_capture_missingness_agrees = all(
      is.na(dbgap_dnaseq_sample) ==
        is.na(dna_capture_type)
    )
  )

print(t(dna_missingness_checks))


# ==============================================================================
# 13. Summarize key findings and perform structural validation
# ==============================================================================

# 13.1. Validate expected column names
# ------------------------------------------------------------------------------

expected_columns <- c(
  "patientId",
  "dbgap_subject_id",
  "labId",
  "dbgap_rnaseq_sample",
  "rna_seq_id",
  "rna_control",
  "rna_include_in_analysis",
  "dbgap_dnaseq_sample",
  "dna_seq_id",
  "dna_capture_type",
  "dna_include_in_analysis",
  "analysisDrug"
)

stopifnot(
  identical(names(sample_mapping), expected_columns)
)


# 13.2. Validate expected BeatAML2 v3.0 dataset structure
# ------------------------------------------------------------------------------

stopifnot(
  nrow(sample_mapping) == 979L,
  
  ncol(sample_mapping) == 12L,
  
  !anyNA(sample_mapping$patientId),
  
  !anyNA(sample_mapping$dbgap_subject_id),
  
  !anyNA(sample_mapping$labId),
  
  anyDuplicated(sample_mapping$labId) == 0L,
  
  n_duplicate_records == 0L
)


# 13.3. Validate uniqueness of non-missing sequencing identifiers
# ------------------------------------------------------------------------------

stopifnot(
  anyDuplicated(
    na.omit(sample_mapping$dbgap_rnaseq_sample)
  ) == 0L,
  
  anyDuplicated(
    na.omit(sample_mapping$rna_seq_id)
  ) == 0L,
  
  anyDuplicated(
    na.omit(sample_mapping$dbgap_dnaseq_sample)
  ) == 0L,
  
  anyDuplicated(
    na.omit(sample_mapping$dna_seq_id)
  ) == 0L
)


# 13.4. Validate patient identifier relationships
# ------------------------------------------------------------------------------

stopifnot(
  nrow(patient_to_dbgap_conflicts) == 0L,
  
  nrow(dbgap_to_patient_conflicts) == 0L
)


# 13.5. Validate RNA and DNA missingness consistency
# ------------------------------------------------------------------------------

stopifnot(
  all(unlist(rna_missingness_checks)),
  
  all(unlist(dna_missingness_checks))
)


# 13.6. Generate a final summary of key findings
# ------------------------------------------------------------------------------

final_mapping_summary <- data.frame(
  metric = c(
    "Total mapping records",
    "Unique laboratory identifiers",
    "Unique internal patient identifiers",
    "Unique dbGaP subject identifiers",
    "Explicit healthy control records",
    "Records not explicitly classified as healthy controls",
    "Available RNA sequencing identifiers",
    "Available DNA sequencing identifiers",
    "Both RNA and DNA identifiers available",
    "RNA identifiers only",
    "DNA identifiers only",
    "RNA analysis inclusion: yes",
    "DNA analysis inclusion: yes",
    "Drug analysis annotation: yes",
    "Different laboratory and RNA sequencing identifiers",
    "Different laboratory and DNA sequencing identifiers",
    "Completely duplicated records"
  ),
  
  count = c(
    nrow(sample_mapping),
    
    n_distinct(sample_mapping$labId),
    
    n_distinct(sample_mapping$patientId),
    
    n_distinct(sample_mapping$dbgap_subject_id),
    
    sum(mapping_annotated$is_healthy_control),
    
    sum(!mapping_annotated$is_healthy_control),
    
    sum(!is.na(sample_mapping$dbgap_rnaseq_sample)),
    
    sum(!is.na(sample_mapping$dbgap_dnaseq_sample)),
    
    sum(
      !is.na(sample_mapping$dbgap_rnaseq_sample) &
        !is.na(sample_mapping$dbgap_dnaseq_sample)
    ),
    
    sum(
      !is.na(sample_mapping$dbgap_rnaseq_sample) &
        is.na(sample_mapping$dbgap_dnaseq_sample)
    ),
    
    sum(
      is.na(sample_mapping$dbgap_rnaseq_sample) &
        !is.na(sample_mapping$dbgap_dnaseq_sample)
    ),
    
    sum(
      sample_mapping$rna_include_in_analysis == "yes",
      na.rm = TRUE
    ),
    
    sum(
      sample_mapping$dna_include_in_analysis == "yes",
      na.rm = TRUE
    ),
    
    sum(
      sample_mapping$analysisDrug == "yes",
      na.rm = TRUE
    ),
    
    rna_identifier_comparison$different_ids,
    
    dna_identifier_comparison$different_ids,
    
    n_duplicate_records
  )
)

print(final_mapping_summary, row.names = FALSE)


# ==============================================================================
# Preliminary data integration decisions
# ==============================================================================

# D01: Preserve healthy controls during source data exploration.
#
# D02: Retain original analysis inclusion flags and missing values.
#
# D03: Preserve both patient-level identifier systems.
#
# D04: Explicitly map laboratory and sequencing identifiers rather than
#      assuming that their literal values are interchangeable.
#
# D05: Preserve differences in molecular modality coverage.
#
# D06: Use labId as the candidate primary specimen identifier, pending
#      validation against the clinical, molecular, and drug-response files.
#
# No source records have been removed or permanently transformed.
# Cross-dataset identifier validation remains pending.


# ==============================================================================
# End of script
# ==============================================================================

message("Sample mapping structural validation passed.")

message("BeatAML2 sample mapping exploration completed successfully.")

source(
  "scripts/02_explore_sample_mapping.R",
  echo = TRUE
)