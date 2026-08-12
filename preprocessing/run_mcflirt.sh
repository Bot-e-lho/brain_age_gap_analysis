#!/bin/bash

BASE_DIR="/mnt/c/Users/migue/Downloads/Adni_smooth" # Healthy_smooth
OUTPUT_BASE="/mnt/c/Users/migue/Downloads/Adni_mcflirt" # Healthy_mcflirt
FSLDIR="/home/migue/fsl"
MCFLIRT_BIN="$FSLDIR/bin/mcflirt"
BET_BIN="$FSLDIR/bin/bet"
FLIRT_BIN="$FSLDIR/bin/flirt"
MNI_TEMPLATE="$FSLDIR/data/standard/MNI152_T1_2mm_brain.nii.gz"

mkdir -p "$OUTPUT_BASE"
mkdir -p "$OUTPUT_BASE/logs"

log_and_run() {
  logfile="$1"; shift
  echo "+ $*" | tee -a "$logfile"
  ("$@" ) 2>&1 | tee -a "$logfile"
  return ${PIPESTATUS[0]}
}

for patient_dir in "$BASE_DIR"/*; do
  [ -d "$patient_dir" ] || continue
  pid=$(basename "$patient_dir")
  LOG="$OUTPUT_BASE/logs/${pid}.log"
  : > "$LOG"

  RAW_FILE=$(find "$patient_dir" -maxdepth 2 -type f \( -iname "*.nii" -o -iname "*.nii.gz" \) \
    ! -iname "*mask*" ! -iname "*anat*" ! -iname "*mprage*" | head -n 1)

  if [ -z "$RAW_FILE" ]; then
    echo "Nenhum BOLD encontrado para $pid" | tee -a "$LOG"
    continue
  fi

  OUTDIR="$OUTPUT_BASE/$pid"
  mkdir -p "$OUTDIR"

  BOLD_MCFLIRT="$OUTDIR/${pid}_mcflirt.nii.gz"

  log_and_run "$LOG" "$MCFLIRT_BIN" \
    -in "$RAW_FILE" \
    -out "$BOLD_MCFLIRT" \
    -plots \
    -mats

  if [ $? -ne 0 ]; then
    echo "Erro MCFLIRT em $pid" | tee -a "$LOG"
    continue
  fi

  MASK_BASE="$OUTDIR/${pid}_brain"
  BRAIN="$MASK_BASE.nii.gz"

  log_and_run "$LOG" "$BET_BIN" "$BOLD_MCFLIRT" "$MASK_BASE" -F

  if [ $? -ne 0 ]; then
    echo "Erro BET em $pid" | tee -a "$LOG"
    continue
  fi

  BOLD_MNI="$OUTDIR/${pid}_mcflirt.nii.gz" # mni152
  MAT_MNI="$OUTDIR/${pid}_to_mni.mat"

  log_and_run "$LOG" "$FLIRT_BIN" \
    -in "$BRAIN" \
    -ref "$MNI_TEMPLATE" \
    -out "$BOLD_MNI" \
    -omat "$MAT_MNI" \
    -dof 12

  if [ $? -ne 0 ]; then
    echo "Erro FLIRT em $pid" | tee -a "$LOG"
    continue
  fi

  echo "$(date) - $pid finalizado" | tee -a "$LOG"
done

echo "Pipeline finalizado"
