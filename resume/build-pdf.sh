#!/usr/bin/env bash
# Render HTML → Letter PDF via headless Chrome (isolated profile).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
HTML="${1:-${ROOT}/index.html}"
OUT="${2:-${ROOT}/Stu-Williams-Resume.pdf}"
PROFILE="$(mktemp -d)"
trap 'rm -rf "$PROFILE"' EXIT

if [[ ! -f "$HTML" ]]; then
  echo "Missing $HTML" >&2
  exit 1
fi

rm -f "${OUT}"
FILE_URL="file://${HTML}"

# Chrome sometimes hangs after writing the PDF; treat a valid output file as success.
set +e
timeout 25 google-chrome \
  --headless=new \
  --disable-gpu \
  --no-sandbox \
  --disable-dev-shm-usage \
  --user-data-dir="${PROFILE}" \
  --no-first-run \
  --no-default-browser-check \
  --disable-extensions \
  --no-pdf-header-footer \
  --print-to-pdf="${OUT}" \
  --no-margins \
  "${FILE_URL}" \
  >/tmp/chrome-pdf.log 2>&1
set -e

if [[ ! -s "${OUT}" ]]; then
  echo "Chrome PDF failed:" >&2
  cat /tmp/chrome-pdf.log >&2
  exit 1
fi

# Basic PDF magic check
if ! head -c 5 "${OUT}" | grep -q '%PDF'; then
  echo "Output is not a PDF:" >&2
  file "${OUT}" >&2
  exit 1
fi

mkdir -p /opt/cursor/artifacts
cp -f "${OUT}" /opt/cursor/artifacts/"$(basename "${OUT}")"
echo "Wrote ${OUT}"
ls -lh "${OUT}"
