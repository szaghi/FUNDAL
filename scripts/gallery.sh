#!/usr/bin/env bash
# Render the gallery of the landing pages: terminal captures of the documentation examples, as SVG images.
#
#   docs/public/gallery/<name>.svg and <name>-dark.svg    generated here, never edited by hand
#
# FUNDAL draws no figures: the gallery shows what its examples print. scripts/docs_examples.sh builds the library
# (make, gfortran and the OpenACC backend, through the MPI wrapper), compiles every example of docs/examples/src
# against it, runs them on the host (ACC_DEVICE_TYPE=host, no GPU visible; the MPI ones on 2 ranks) and writes their
# outputs, which are free of timings, addresses and device names, to docs/examples/output/ (the committed outputs: a
# run that differs from them fails the docs-examples check). Each image is a terminal window of 84 columns and at least
# 12 lines showing one to three of these outputs, rendered by scripts/ansi2svg.py in the documentation's colours
# (light and dark). Running it twice gives the same bytes.
#
# Usage: bash scripts/gallery.sh      (MPIFC=/path/to/mpif90: another MPI wrapper, as for docs_examples.sh)
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
out=$root/docs/examples/output
gallery=$root/docs/public/gallery
export CUDA_VISIBLE_DEVICES= # the gallery shows CPU runs
bash "$root/scripts/docs_examples.sh"
mkdir -p "$gallery"
rm -f -- "$gallery"/*.svg
image() { # image NAME TITLE CAPTURE...
  local name=$1 title=$2; shift 2
  local captures=()
  for id in "$@"; do captures+=("$out/$id.txt"); done
  python3 "$root/scripts/ansi2svg.py" --theme light --cols 84 --rows 12 --title "$title" "${captures[@]}" \
          "$gallery/$name.svg"
  python3 "$root/scripts/ansi2svg.py" --theme dark --cols 84 --rows 12 --title "$title" "${captures[@]}" \
          "$gallery/$name-dark.svg"
}
image kernels    'cookbook/kernels: OpenACC on the host'     kernels-collapse kernels-reduction kernels-jacobi
image registry   'cookbook/debugging: OpenACC on the host'   debugging-leak debugging-double-free debugging-dev-id
image mpi        'cookbook/mpi: 2 ranks, OpenACC on the host' mpi-devices mpi-allreduce
image memory     'cookbook/memory: OpenACC on the host'      memory-bounds memory-assign memory-transpose
image bounds     'tutorial 2: OpenACC on the host'           heat_2
image production 'tutorial 7: OpenACC on the host'           heat_7-strict heat_7-double-free
echo "gallery: $(ls "$gallery"/*.svg | wc -l) images in docs/public/gallery"
