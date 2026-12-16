
## Define the data source

# BeatAML2 data acquisition
# Source: Zenodo release v3.0

data_url <- paste0(
  "https://zenodo.org/records/10654808/files/",
  "biodev/beataml2.0_data-v3.0.zip"
)

archive_path <- file.path(
  "data",
  "raw",
  "beataml2_v3.0.zip"
)

## Create the destination directory

dir.create(
  "data/raw",
  recursive = TRUE,
  showWarnings = FALSE
)

## Download the archive

options(timeout = max(600, getOption("timeout")))

if (!file.exists(archive_path)) {
  
  download.file(
    url = data_url,
    destfile = archive_path,
    mode = "wb"
  )
  
} else {
  
  message("BeatAML2 archive already exists.")
  
}

## Calculate and compare the checksum

expected_md5 <- "f2a60f0df1da9b11366efc5401ff1149"

observed_md5 <- unname(
  tools::md5sum(archive_path)
)

print(observed_md5)

identical(
  observed_md5,
  expected_md5
)

## Make checksum verification mandatory

if (!identical(observed_md5, expected_md5)) {
  
  stop(
    "Checksum verification failed. ",
    "Inspect or remove the archive and download it again."
  )
  
}

message("BeatAML2 archive checksum verified.")

## Investigate and extract the archive

archive_contents <- unzip(
  archive_path,
  list = TRUE
)

print(archive_contents)

## Extract the archive

unzip(
  archive_path,
  exdir = "data/raw",
  overwrite = FALSE
)

list.files(
  "data/raw",
  recursive = TRUE
)

## Execute your script

source("scripts/01_download_data.R")