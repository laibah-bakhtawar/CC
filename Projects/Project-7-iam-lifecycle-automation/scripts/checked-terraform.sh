#!/usr/bin/env bash
set -euo pipefail
umask 077

cd "$(dirname "$0")/.."

stop() {
  echo "BLOCKED: $1" >&2
  exit 1
}

[[ $# == 1 && ( $1 == plan || $1 == apply ) ]] || stop "Use plan or apply"

# Validate CSV before Terraform execution
bash scripts/validate-users.sh data/users.csv || stop "CSV validation failed"

# Private plan storage
dir="$HOME/.p7-plans"
plan="$dir/p7-main.tfplan"

if [[ $1 == plan ]]; then

  mkdir -p "$dir"
  chmod 700 "$dir"

  : > "$plan.sha256"

  csv=$(sha256sum data/users.csv)

  terraform -chdir=terraform plan -input=false -out="$plan"

  [[ $csv == "$(sha256sum data/users.csv)" ]] || stop "CSV changed during plan"

  { echo "$csv"; sha256sum "$plan"; } > "$plan.sha256"

  echo "Plan saved. Get teammate approval before applying."

else

  [[ -s $plan && -s $plan.sha256 ]] || stop "No saved plan"

  read -r -p "After teammate approval, type APPLY: " answer

  [[ $answer == APPLY ]] || stop "Cancelled"

  sha256sum --check --status "$plan.sha256" || stop "CSV or plan changed"

  terraform -chdir=terraform apply "$plan"

  : > "$plan.sha256"

fi
