# BeatAML2-PharmacoSet

## Project Overview

This project aims to develop a reproducible bioinformatics pipeline for constructing a PharmacoSet from the publicly available BeatAML2 dataset using R, PharmacoGx, and Bioconductor.

## Objectives

- Investigate and characterize the original BeatAML2 datasets.
- Identify relationships between clinical, molecular, and pharmacological data.
- Harmonize sample, molecular feature, and treatment identifiers.
- Integrate the processed datasets into a standardized PharmacoSet.
- Implement data integrity and quality control checks.
- Establish a documented and reproducible computational workflow.

## Data Source

BeatAML2 — Integrative Analysis of Drug Response and Clinical Outcome in Acute Myeloid Leukemia (Bottomly et al., 2022).

Official data portal: https://biodev.github.io/BeatAML2/

## Project Structure

| Directory | Description |
|---|---|
| `data/raw/` | Original source datasets |
| `data/processed/` | Processed and harmonized datasets |
| `scripts/` | R scripts for data exploration and processing |
| `docs/` | Documentation and data dictionaries |
| `results/` | Generated outputs and quality control results |
| `renv/` | R environment management infrastructure |

## Reproducibility

This project uses Git for version control and renv for R package dependency management. Data sources, processing decisions, software dependencies, and validation procedures will be documented throughout development.

## Project Status

Under development — project initialization and source data exploration.

## Author

Sara Gharouni