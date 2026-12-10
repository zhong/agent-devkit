#!/usr/bin/env bash
set -euo pipefail

main() {
  local target="${1:-world}"
  printf 'hello, %s\n' "${target}"
}

main "$@"
