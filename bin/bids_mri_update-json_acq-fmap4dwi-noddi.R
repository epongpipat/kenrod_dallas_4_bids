# args -----
library(argparse)
parser <- argparse::ArgumentParser()
parser$add_argument("--in-dwi", type = "character", help = "input dwi file", required = TRUE)
parser$add_argument("--in-fmap-json", type = "character", help = "input fmap for dwi json file", required = TRUE)
parser$add_argument("--overwrite", type = "integer", help = "overwrite existing files", default = 0)
args <- parser$parse_args()

# root_dir <- get_root_dir('kenrod')
# bids_dir <- glue("{root_dir}/study-jlbs/sourcedata/bids")
# in_dwi <- glue("{bids_dir}/study-jlbs/sourcedata/bids/sub-1006/ses-04/dwi/sub-1006_ses-04_acq-noddi_run-01_dwi.nii.gz")
# in_fmap_json <- glue("{bids_dir}/study-jlbs/sourcedata/bids/sub-1006/ses-04/fmap/sub-1006_ses-04_acq-noddi-fmap_dir-PA_run-01_epi.json")

# main -----
json <- jsonlite::read_json(args$in_fmap_json)
sub_dir <- dirname(dirname(dirname(args$in_dwi)))
in_dwi_relative <- stringr::str_remove(args$in_dwi, paste0(sub_dir, "/"))
if (is.null(json$IntendedFor)) {
  json$IntendedFor <- in_dwi_relative
  jsonlite::write_json(json, args$in_fmap_json, pretty = TRUE, auto_unbox = TRUE)
} else if (args$overwrite) {
  eepR::warning_msg('overwriting, IntendedFor already exists and overwrite is set to 1')
  json$IntendedFor <- in_dwi_relative
  jsonlite::write_json(json, args$in_fmap_json, pretty = TRUE, auto_unbox = TRUE)
} else {
  eepR::warning_msg('skipping, IntendedFor already exists and overwrite is set to 0')
}
