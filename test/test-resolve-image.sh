#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/../common/resolve_image.sh"
digest="sha256:$(printf '%064d' 0)"
[[ $(resolve_image ghcr.io/org/image latest) == ghcr.io/org/image:latest ]]
[[ $(resolve_image registry.example:5000/org/image "$digest") == "registry.example:5000/org/image@$digest" ]]
if resolve_image ghcr.io/org/image sha256:bad; then echo "Unexpected validation success" >&2; exit 1; fi
if resolve_image ghcr.io/org/image:latest latest; then echo "Unexpected validation success" >&2; exit 1; fi
if resolve_image 'bad;command' latest; then echo "Unexpected validation success" >&2; exit 1; fi
validate_mode live
validate_mode analyze
if validate_mode other; then echo "Unexpected validation success" >&2; exit 1; fi
validate_sysdig_log_level warning
if validate_sysdig_log_level bogus; then echo "Unexpected validation success" >&2; exit 1; fi
validate_falco_level debug
if validate_falco_level trace; then echo "Unexpected validation success" >&2; exit 1; fi
echo 'Image and log validation passed'
