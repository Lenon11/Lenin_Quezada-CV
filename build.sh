#!/usr/bin/env bash
# Compila el CV en local (ES + EN) igual que el workflow de GitHub, para revisarlo
# antes de hacer push. Los PDFs de prueba quedan en build/; los oficiales
# (Lenin_Quezada_CV*.pdf) solo los genera el CI.
#
# Requiere TinyTeX en ~/.TinyTeX (TeX Live mínimo, ~370 MB; no usar Docker:
# la imagen texlive/texlive pesa 5-6 GB y congeló la PC).
set -euo pipefail

cd "$(dirname "$0")"
export PATH="$HOME/.TinyTeX/bin/x86_64-linux:$PATH"
out=build
mkdir -p "$out"

# Baja prioridad de CPU y disco para no trabar el escritorio
run() { nice -n 19 ionice -c3 "$@"; }

compile() { # $1 = archivo .tex, $2 = nombre final del PDF
  local job="${1%.tex}"
  if ! run latexmk -g -pdf -file-line-error -halt-on-error -interaction=nonstopmode \
       -outdir="$out" "$1" > "$out/$job.stdout" 2>&1; then
    echo "ERROR al compilar $1:" >&2
    grep -E '^(\./|!)|not found' "$out/$job.log" | head -20 >&2 || tail -20 "$out/$job.stdout" >&2
    exit 1
  fi
  cp "$out/$job.pdf" "$out/$2"
  echo "OK  $out/$2  ($(pdfinfo "$out/$2" 2>/dev/null | awk '/^Pages/{print $2}') hojas)"
}

compile cv.tex Lenin_Quezada_CV.pdf
printf '\\def\\CVEN{}\n\\input{cv.tex}\n' > cv_en.tex
compile cv_en.tex Lenin_Quezada_CV_EN.pdf
rm -f cv_en.tex cv_en.xmpdata cv.xmpdata
