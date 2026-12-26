#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

file=${1:-data/users.csv}
line=0
admins=0
declare -A seen=()

fail() { echo "REJECT (line $line): $1" >&2; exit 1; }

[[ -f $file && -r $file && -s $file ]] || fail "Missing or empty CSV"

while IFS= read -r row || [[ -n $row ]]; do
  ((++line))
  row=${row%$'\r'}

  if (( line == 1 )); then
    [[ $row == username,owner,group,status ]] || fail "Invalid header"
    continue
  fi

  [[ $row =~ ^[^,]*,[^,]*,[^,]*,[^,]*$ ]] || fail "Expected four fields"

  IFS=, read -r user owner group status <<< "$row"

  [[ $user =~ ^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$ ]] || fail "Invalid username"

  key=${user,,}
  [[ -z ${seen[$key]:-} ]] || fail "Duplicate username"
  seen[$key]=1

  [[ $owner =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || fail "Missing or invalid owner"

  [[ $group =~ ^(CloudAdmins|Developers|Auditors)$ ]] || fail "Unknown group"

  [[ $status == active || $status == inactive ]] || fail "Invalid status"

  if [[ $group == CloudAdmins && $status == active ]]; then
    ((++admins))
  fi

done < "$file"

(( admins > 0 )) || fail "No active CloudAdmins member"

echo "PASS: $file | users=$((line-1)) | active CloudAdmins=$admins"
