#!/usr/bin/env bash
# Apply cpday11 source patches onto an Android ROM tree root.
# Usage: ./patches/apply-patches.sh /path/to/pixelos
set -euo pipefail

TOP="${1:?Usage: $0 /path/to/rom/root}"
PATCH_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

apply_repo() {
    local rel="$1"
    local dir="$2"
    local target="${TOP}/${rel}"
    if [[ ! -d "$target" ]]; then
        echo "SKIP (missing): $target"
        return 0
    fi
    for p in "${PATCH_ROOT}/${dir}"/*.patch; do
        [[ -f "$p" ]] || continue
        if git -C "$target" apply --reverse --check "$p" >/dev/null 2>&1; then
            echo "ALREADY APPLIED: ${rel} <- $(basename "$p")"
        else
            echo "APPLYING: ${rel} <- $(basename "$p")"
            git -C "$target" apply "$p"
        fi
    done
}

apply_repo "frameworks/base" "frameworks_base"
apply_repo "frameworks/opt/telephony" "frameworks_opt_telephony"
apply_repo "packages/apps/Settings" "packages_apps_Settings"
apply_repo "packages/apps/OpenEUICC" "packages_apps_OpenEUICC"
echo "All cpday11 patches verified/applied."
