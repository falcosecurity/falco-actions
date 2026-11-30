#!/usr/bin/env bash
# Source this file from Bash. All inputs are data, never shell code.
resolve_image() {
  local repository=${1:?image repository required} version=${2:?image version required}
  if [[ ! "$repository" =~ ^[a-z0-9][a-z0-9._:/-]*$ || "${repository##*/}" == *:* ]]; then
    echo "::error::Expected an image repository without a tag or digest: $repository" >&2
    return 1
  fi
  if [[ "$version" =~ ^sha256:[a-f0-9]{64}$ ]]; then
    printf '%s@%s\n' "$repository" "$version"
  elif [[ "$version" =~ ^[a-zA-Z0-9_][a-zA-Z0-9_.-]{0,127}$ ]]; then
    printf '%s:%s\n' "$repository" "$version"
  else
    echo "::error::Invalid image tag or SHA256 digest" >&2
    return 1
  fi
}

pin_image() {
  local requested=$1 digest_ref
  docker pull "$requested" >&2 || return 1
  if [[ "$requested" == *@sha256:* ]]; then
    printf '%s\n' "$requested"
    return
  fi
  digest_ref=$(docker image inspect --format '{{index .RepoDigests 0}}' "$requested") || return 1
  if [[ ! "$digest_ref" =~ @sha256:[a-f0-9]{64}$ ]]; then
    echo "::error::Unable to resolve immutable image digest for $requested" >&2
    return 1
  fi
  printf '%s\n' "$digest_ref"
}

validate_mode() {
  case "$1" in live|analyze) ;; *) echo '::error::mode must be live or analyze' >&2; return 1;; esac
}

validate_sysdig_log_level() {
  case "$1" in trace|debug|info|warning|error|critical) ;; *) echo '::error::Invalid Sysdig log level' >&2; return 1;; esac
}

validate_falco_level() {
  case "$1" in emergency|alert|critical|error|warning|notice|info|debug) ;; *) echo '::error::Invalid Falco log level or priority' >&2; return 1;; esac
}
