#!/usr/bin/env bash
set -euo pipefail
umask 077
export AWS_PAGER=""

cd "$(dirname "$0")/.."

# Validate original CSV
./scripts/validate-users.sh data/users.csv

# Prepare sanitized audit report
mkdir -p audit
tmp=$(mktemp audit/.users.XXXXXX.csv)
trap 'rm -f -- "$tmp"' EXIT

echo 'username,group,create_date' > "$tmp"

{
  read -r header

  while IFS=, read -r user owner group status || [[ -n $user ]]; do

    [[ ${status%$'\r'} == active ]] || continue

    # Retrieve IAM user creation date
    created=$(aws iam list-users \
      --query "Users[?UserName=='$user'].CreateDate" \
      --output text)

    [[ $created =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T ]] || {
      echo "STOP: Missing IAM user or date" >&2
      exit 1
    }

    # Retrieve actual group membership
    actual=$(aws iam list-groups-for-user \
      --user-name "$user" \
      --query 'Groups[].GroupName' \
      --output text)

    [[ $actual == "$group" ]] || {
      echo "STOP: Group membership mismatch" >&2
      exit 1
    }

    # Export permitted fields only
    printf '%s,%s,%s\n' \
      "$user" "$group" "${created:0:10}" >> "$tmp"

  done
} < data/users.csv
# Compare audit information with Terraform outputs
work=$(mktemp -d)

trap 'rm -f -- "$tmp"; rm -rf -- "$work"' EXIT

cp "$tmp" "$work/report.csv"

# Retrieve Terraform outputs
terraform -chdir=terraform output -json user_groups \
  > "$work/users.json"

terraform -chdir=terraform output -json group_policy_arns \
  > "$work/policies.json"

# Retrieve attached AWS managed policies
for g in CloudAdmins Developers Auditors; do

  aws iam list-attached-group-policies \
    --group-name "$g" \
    --query 'AttachedPolicies[].PolicyArn' \
    --output json > "$work/$g.json"

done

# Prepare isolated Terraform comparison
cat > "$work/check.tf" <<'HCL'
locals {

  exported = {
    for r in csvdecode(file("report.csv")) :
    r.username => r.group
  }

  users = jsondecode(file("users.json"))

  expected = {
    for name, arns in jsondecode(file("policies.json")) :
    name => toset(arns)
  }

  attached = {
    for name in ["CloudAdmins", "Developers", "Auditors"] :
    name => toset(jsondecode(file("${name}.json")))
  }
}
HCL

# Block inconsistent audit reports
p7_compare() {
  local result

  result=$(command terraform -chdir="$work" \
    console -no-color <<< "$1")

  [[ $result == true ]] || {
    echo "STOP: $2 mismatch" >&2
    exit 1
  }

  echo "PASS: $2 match Terraform"
}

p7_compare 'local.exported == local.users' "User groups"

p7_compare 'local.attached == local.expected' "Group policies"

mv -- "$tmp" audit/users.csv

echo "PASS: Sanitized CSV generated"
