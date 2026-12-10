#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP="$(mktemp -d)"
CACHE="$(mktemp -d)"
ENV_DIR="$(mktemp -d)"
trap 'rm -rf "${APP}" "${CACHE}" "${ENV_DIR}"' EXIT

mkdir -p "${APP}/cmd/myfluxrssaggregator"
printf 'module not-myflux\n\n go 1.26.0\n' >"${APP}/go.mod"

for script in detect compile release; do
  bash -n "${ROOT}/bin/${script}"
done

if "${ROOT}/bin/detect" "${APP}" >/dev/null 2>&1; then
  echo "detect accepted an app without the expected files" >&2
  exit 1
fi

echo 'module not-myflux' >"${APP}/go.mod"
if "${ROOT}/bin/detect" "${APP}" >/dev/null 2>&1; then
  echo "detect accepted an app without the expected main package" >&2
  exit 1
fi
printf 'package main\nfunc main() {}\n' >"${APP}/cmd/myfluxrssaggregator/main.go"
printf 'module myfluxrssaggregator\n\ngo 1.26.0\n' >"${APP}/go.mod"
"${ROOT}/bin/detect" "${APP}" >/dev/null
"${ROOT}/bin/compile" "${APP}" "${CACHE}" "${ENV_DIR}"
[[ -x "${APP}/bin/myfluxrssaggregator" ]]
[[ -f "${APP}/.profile.d/myfluxrssaggregator.sh" ]]
[[ -f "${APP}/Procfile" ]]
"${ROOT}/bin/release" "${APP}" | grep -q '^default_process_types:'

echo "SMOKE TEST PASSED"
