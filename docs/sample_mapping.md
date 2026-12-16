# BeatAML2 Sample Identifier Mapping

## 1. Data Source

- Dataset: BeatAML2 v3.0
- DOI: 10.5281/zenodo.10654808
- Source file: `beataml_waves1to4_sample_mapping.xlsx`
- Worksheet: `sample_map`
- Exploration script: `scripts/02_explore_sample_mapping.R`

## 2. Dataset Structure

| Property | Value |
|---|---:|
| Mapping records | 979 |
| Variables | 12 |
| Completely duplicated records | 0 |
| Unique laboratory identifiers | 979 |
| Unique internal patient identifiers | 826 |
| Unique nonzero patient identifiers | 825 |
| Unique dbGaP subject identifiers | 826 |

## 3. Data Dictionary

| Variable | Description |
|---|---|
| `patientId` | Internal patient identifier |
| `dbgap_subject_id` | dbGaP subject identifier |
| `labId` | Laboratory specimen identifier |
| `dbgap_rnaseq_sample` | dbGaP RNA sequencing sample identifier |
| `rna_seq_id` | Internal RNA sequencing identifier |
| `rna_control` | RNA control classification |
| `rna_include_in_analysis` | Original RNA analysis inclusion indicator |
| `dbgap_dnaseq_sample` | dbGaP DNA sequencing sample identifier |
| `dna_seq_id` | Internal DNA sequencing identifier |
| `dna_capture_type` | DNA sequencing capture methodology |
| `dna_include_in_analysis` | Original DNA analysis inclusion indicator |
| `analysisDrug` | Original drug analysis annotation |

## 4. Cohort Composition

The mapping spreadsheet contains 942 records not explicitly classified as healthy RNA controls, representing 805 distinct patient identifiers, and 37 healthy control records.

These counts reconcile numerically with the published BeatAML2 cohort. Disease classifications will be further verified using the clinical dataset.

### Healthy Control Categories

| Category | Records |
|---|---:|
| Healthy Individual BM MNC | 20 |
| Healthy pooled CD34+ | 16 |
| Healthy Individual CD34+ | 1 |
| Total | 37 |

All 16 pooled CD34+ records are associated with `patientId = 0`. This identifier is not interpreted as an individual patient.

## 5. Molecular Identifier Coverage

| Modality | Available | Missing |
|---|---:|---:|
| RNA sequencing | 735 | 244 |
| DNA sequencing | 903 | 76 |

### RNA and DNA Identifier Overlap

| Coverage category | Records |
|---|---:|
| RNA and DNA | 659 |
| RNA only | 76 |
| DNA only | 244 |
| Neither | 0 |

These counts describe identifier availability in the mapping spreadsheet, rather than confirmed measurement availability in the distributed molecular files.

## 6. Original Analysis Inclusion

| Analysis | Yes | No | Missing |
|---|---:|---:|---:|
| RNA | 707 | 28 | 244 |
| DNA | 902 | 1 | 76 |
| Drug | 631 | 311 | 37 |

All 37 explicitly classified healthy control records have missing `analysisDrug` annotations.

Original inclusion flags will be preserved during data exploration and curation.

## 7. DNA Capture Technologies

| Capture type | Records |
|---|---:|
| NexteraV1.2 | 627 |
| Nimblegen Custom Capture | 276 |
| Missing | 76 |

Capture methodology may be relevant when assessing mutation data coverage. Gene-level mutation availability will require further investigation.

## 8. Identifier Relationships

### Patient-Level Identifiers

A one-to-one relationship was validated between `patientId` and `dbgap_subject_id` within the mapping spreadsheet.

Both directional mapping checks returned zero conflicting mappings.

### Laboratory Identifiers

The `labId` column contains 979 unique, non-missing identifiers and is the preliminary primary specimen identifier.

Patient identifiers are not unique at the specimen level because individuals may contribute multiple specimens.

### Sequencing Identifier Agreement

| Comparison | Matching | Different |
|---|---:|---:|
| `labId` vs. `rna_seq_id` | 359 | 376 |
| `labId` vs. `dna_seq_id` | 342 | 561 |

Laboratory identifiers and internal sequencing identifiers cannot be treated as interchangeable. Explicit mapping is required to preserve correct specimen-level relationships.

## 9. Missingness Consistency

Missingness patterns were consistent across all four RNA-related columns and all four DNA-related columns.

All six missingness consistency checks returned `TRUE`.

Missing identifiers and unavailable annotations will be preserved rather than imputed.

## 10. Preliminary Data Integration Decisions

| Decision ID | Decision |
|---|---|
| D01 | Preserve healthy controls during source data exploration. |
| D02 | Retain original analysis inclusion flags and missing values. |
| D03 | Preserve both patient-level identifier systems. |
| D04 | Explicitly map laboratory and sequencing identifiers. |
| D05 | Preserve differences in molecular modality coverage. |
| D06 | Use `labId` as the candidate primary specimen identifier. |

## 11. Outstanding Validation Tasks

- Confirm specimen identifier relationships with the clinical dataset.
- Identify the actual sample identifiers used in RNA expression and count matrices.
- Verify mutation data identifier relationships and measurement coverage.
- Investigate identifiers used in raw inhibitor and AUC datasets.
- Evaluate the relationship between original inclusion flags and distributed measurements.
- Determine final healthy control representation in the PharmacoSet.
- Validate the suitability of `labId` across all required source datasets.

## 12. Status

Sample mapping exploration and internal identifier relationship validation completed.

Cross-dataset integration and final identifier harmonization remain pending.