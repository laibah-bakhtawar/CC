#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

d=$(mktemp -d)
trap 'rm -rf -- "$d"' EXIT

mkdir "$d/scripts" "$d/data"

cp scripts/{export-audit,validate-users}.sh "$d/scripts/"

cd "$d"

# Sample CSV input
printf '%s\n' \
  'username,owner,group,status' \
  'p7-demo01,sample-team,CloudAdmins,active' \
  'p7-demo02,sample-team,Developers,inactive' \
  > data/users.csv

# Simulated AWS responses
aws() {
  case "$2" in

    list-users)
      echo '2026-01-15T10:00:00Z'
      ;;

    list-groups-for-user)
      echo CloudAdmins
      ;;

    list-attached-group-policies)
      case "$4" in
        CloudAdmins) echo '["B","A"]' ;;
        Developers) echo '["B"]' ;;
        Auditors) echo "$MOCK_POLICIES" ;;
        *) return 1 ;;
      esac
      ;;

    *)
      return 1
      ;;
  esac
}

# Simulated Terraform outputs
terraform() {
  case "$*" in

    '-chdir=terraform output -json user_groups')
      printf '{"p7-demo01":"%s"}\n' "$MOCK_GROUP"
      ;;

    '-chdir=terraform output -json group_policy_arns')
      echo '{"CloudAdmins":["A","B"],"Developers":["B"],"Auditors":["A"]}'
      ;;

    *)
      return 1
      ;;
  esac
}

export -f aws terraform

export MOCK_GROUP=CloudAdmins
export MOCK_POLICIES='["A"]'

echo "MOCK TEST - No AWS calls or remote state reads"

# Test successful export
bash scripts/export-audit.sh

printf '%s\n' \
  'username,group,create_date' \
  'p7-demo01,CloudAdmins,2026-01-15' \
  > expected.csv

cmp expected.csv audit/users.csv

echo "PASS: Only active user and permitted fields exported"

# Test unsuccessful verification
expect_audit_block() {
  local msg

  if msg=$(bash scripts/export-audit.sh 2>&1); then
    echo "FAIL: $1 mismatch accepted"
    exit 1
  fi

  [[ $msg == *"STOP: $1 mismatch"* ]] || {
    echo "$msg"
    exit 1
  }

  cmp expected.csv audit/users.csv

  echo "PASS: $1 mismatch blocked, previous CSV unchanged"
}

# Incorrect Terraform membership
export MOCK_GROUP=Auditors

expect_audit_block "User groups"

# Unexpected additional policy
export MOCK_GROUP=CloudAdmins
export MOCK_POLICIES='["A","B"]'

expect_audit_block "Group policies"

echo "PASS: All audit security tests completed"