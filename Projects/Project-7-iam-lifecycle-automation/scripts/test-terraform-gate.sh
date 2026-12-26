#!/usr/bin/env bash
set -e

cd "$(dirname "$0")/.."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

mkdir -p "$tmp"/{scripts,data,terraform,bin}

cp scripts/{validate-users,checked-terraform}.sh "$tmp/scripts/"

cd "$tmp"

printf '%s\n' 'username,owner,group,status' \
  'p7-admin,team,CloudAdmins,active' > data/users.csv

export HOME="$tmp" PATH="$tmp/bin:$PATH"

# Create mock Terraform command
cat > bin/terraform <<'MOCK'
#!/bin/bash
echo "$2" >> "$HOME/calls"

if [[ $2 == plan ]]; then
  echo mock > "${4#-out=}"
fi
MOCK

chmod +x bin/terraform

[[ $(command -v terraform) == "$tmp/bin/terraform" ]] || exit 1

gate=scripts/checked-terraform.sh

# Test valid CSV
"$gate" plan >/dev/null

[[ $(cat calls) == plan ]] || exit 1

echo "PASS: Valid CSV reached mock plan"

: > calls

# Verify blocked execution
blocked() {
  if msg=$("$gate" "$1" <<< APPLY 2>&1) ||
     [[ $msg != *"BLOCKED: $2"* || -s calls ]]; then
    echo "ERROR: Check $1"
    exit 1
  fi

  echo "PASS: $1 blocked - $2"
}

# Test invalid group
echo 'p7-test,dev-team,Unknown,active' >> data/users.csv

blocked plan "CSV validation failed"
blocked apply "CSV validation failed"

# Test changed CSV after planning
sed -i 's/,Unknown,/,Developers,/' data/users.csv

blocked apply "CSV or plan changed"
