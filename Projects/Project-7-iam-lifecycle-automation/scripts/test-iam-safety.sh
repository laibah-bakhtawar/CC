#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

# Create isolated testing environment
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

tf="$tmp/terraform"

mkdir -p "$tf"/{tests,modules} "$tmp/data"

# Copy Terraform configuration without the S3 backend
cp terraform/{providers,variables,locals,main,outputs,users}.tf "$tf/"
cp terraform/.terraform.lock.hcl "$tf/"
cp -R terraform/modules/{iam_groups,iam_users} "$tf/modules/"
cp terraform/tests/iam_users.tftest.hcl "$tf/tests/"

# Define expected Terraform safety failure
cat > "$tf/tests/no_admin.tftest.hcl" <<'TF'
mock_provider "aws" {}

run "reject_missing_admin" {
  command         = plan
}
TF

# Initialize isolated Terraform environment
export TF_DATA_DIR="$tf/.terraform"

terraform -chdir="$tf" init \
  -input=false \
  -backend=false \
  -lockfile=readonly \
  -plugin-dir="$PWD/terraform/.terraform/providers" >/dev/null

# Execute each safety scenario
check_case() {
  local label=$1 expected=$2 testfile=iam_users
  shift 2

  printf '%s\n' 'username,owner,group,status' \
    'p7-demo01,dev-team,Developers,active' \
    "$@" > "$tmp/data/users.csv"

  # Verify Bash validation
  if [[ $expected == BLOCK ]]; then

    if ./scripts/validate-users.sh "$tmp/data/users.csv" \
      >"$tmp/log" 2>&1; then
      echo "FAIL: Bash accepted $label"
      exit 1
    fi

    grep -Fq 'No active CloudAdmins member' "$tmp/log" ||
      { cat "$tmp/log"; exit 1; }

    testfile=no_admin

  else
    ./scripts/validate-users.sh "$tmp/data/users.csv" >/dev/null
  fi

  # Verify Terraform validation
  local rc=0

  terraform -chdir="$tf" test -no-color \
    -filter="tests/$testfile.tftest.hcl" \
    >"$tmp/log" 2>&1 || rc=$?

  if [[ $expected == BLOCK ]]; then

    [[ $rc == 1 && $(grep -c '^Error:' "$tmp/log") == 1 ]] &&
    grep -Fxq 'Error: Module output value precondition failed' "$tmp/log" &&
    grep -Fq 'in output "user_groups":' "$tmp/log" &&
    grep -Fxq 'Keep at least one active CloudAdmins member.' "$tmp/log" &&
    grep -Fq '0 passed, 1 failed' "$tmp/log" ||
      { echo "FAIL: $label"; cat "$tmp/log"; exit 1; }

  else

    [[ $rc == 0 ]] &&
    grep -Fq '1 passed, 0 failed' "$tmp/log" ||
      { echo "FAIL: $label"; cat "$tmp/log"; exit 1; }

  fi
  echo "PASS: $label | Bash + Terraform mock: $expected"
}

# Test scenarios
check_case "Active admin" ALLOW \
  'p7-admin01,ops,CloudAdmins,active'

check_case "Last admin moved" BLOCK \
  'p7-admin01,ops,Auditors,active'

check_case "Last admin inactive" BLOCK \
  'p7-admin01,ops,CloudAdmins,inactive'

check_case "Last admin removed" BLOCK

check_case "Another admin remains" ALLOW \
  'p7-admin01,ops,CloudAdmins,inactive' \
  'p7-admin02,ops,CloudAdmins,active'
