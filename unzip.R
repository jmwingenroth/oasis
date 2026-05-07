dir.create("extracted", showWarnings = FALSE)

zips <- list.files("raw", pattern = "\\.zip$", full.names = TRUE)

for (z in zips) {
  files <- unzip(z, list = TRUE)$Name
  lmp <- grep("PRC_LMP_DAM_LMP", files, value = TRUE)
  unzip(z, files = lmp, exdir = "extracted")
}

cat("Extracted", length(zips), "zip files to extracted/\n")
