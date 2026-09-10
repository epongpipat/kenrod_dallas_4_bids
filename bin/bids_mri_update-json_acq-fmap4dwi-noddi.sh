#!/bin/bash

# ------------------------------------------------------------------------------
# modules
# ------------------------------------------------------------------------------
module load bashHelperKennedyRodrigue
source bashHelperKennedyRodrigueFunctions.sh
module load bashHelperBIDS
module load containers/r

# ------------------------------------------------------------------------------
# args/hdr
# ------------------------------------------------------------------------------
parse_args "${@}"
req_args=(study sub ses)
check_req_args ${req_args[@]}
set -e
print_header

# ------------------------------------------------------------------------------
# paths
# ------------------------------------------------------------------------------
root_dir=`get_root_dir kenrod`
code_dir=`dirname ${0}`

declare -A in_paths
in_dwi=`get_bids_paths --bids_dir $(get_bids_dir ${study}) \
--sub ${sub} \
--ses ${ses} \
--datatype dwi \
--suffix dwi \
--extension .nii.gz \
--acq noddi`
in_fmap_json=(`get_bids_paths --bids_dir $(get_bids_dir ${study}) \
--sub ${sub} \
--ses ${ses} \
--datatype fmap \
--suffix epi \
--extension .json \
--acq noddi`)

# ------------------------------------------------------------------------------
# check paths
# ------------------------------------------------------------------------------
check_in_paths ${in_dwi} ${in_fmap_json[@]}

# ------------------------------------------------------------------------------
# main
# ------------------------------------------------------------------------------
for i in ${!in_fmap_json[@]}; do
    i1=$((i+1))
    msg-info "fmap #$i1"
    cmd="r-exec Rscript --vanilla ${code_dir}/bids_mri_update-json_acq-fmap4dwi-noddi.R \
    --in-dwi ${in_dwi} \
    --in-fmap-json ${in_fmap_json[$i]} \
    --overwrite ${overwrite}"
    eval_cmd -c "${cmd}" --print ${print}
done

# ------------------------------------------------------------------------------
# end
# ------------------------------------------------------------------------------
print_footer