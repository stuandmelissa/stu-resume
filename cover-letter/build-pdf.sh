#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
exec "${ROOT}/../resume/build-pdf.sh" "${ROOT}/index.html" "${ROOT}/Stu-Williams-Cover-Letter.pdf"
