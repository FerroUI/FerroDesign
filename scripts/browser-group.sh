#!/usr/bin/env bash
# One group of the browser scenarios (scripts/browser-ci-groups.json) in one rendering mode, against
# a built site: scripts/browser-group.sh <group> <Software2D|WebGL2> [site directory]
# The group "smoke" is the short set of the same file: scenarios that are quick under the emulated GPU
# of CI (SwiftShader), for the WebGL2 surface on pull requests.
#
# The site is the third argument, else SITE (set by the browser tests of the shared FerroUI
# workflow), else target/browser/ferrodesign-app. The report goes to browser-report/<group>-<mode>.
set -euo pipefail

group="${1:?usage: browser-group.sh <group> <mode> [site]}"
mode="${2:?usage: browser-group.sh <group> <mode> [site]}"
root="$(cd "$(dirname "$0")/.." && pwd)"
site="${3:-${SITE:-$root/target/browser/ferrodesign-app}}"

scenarios="$(python3 - "$root/scripts/browser-ci-groups.json" "$group" <<'PY'
import json, sys
config = json.load(open(sys.argv[1]))
groups = {g["name"]: g["scenarios"] for g in config["groups"]}
if "smoke" in config:
    groups["smoke"] = config["smoke"]["scenarios"]
spec = sys.argv[2]
if ":" in spec:
    base, part_spec = spec.split(":", 1)
    part, total = (int(x) for x in part_spec.split("/", 1))
else:
    base, part, total = spec, 1, 1
if base not in groups or part < 1 or part > total:
    sys.exit("unknown group %r; groups: %s" % (spec, ", ".join(groups)))
items = groups[base]
size = (len(items) + total - 1) // total
print(",".join(items[(part - 1) * size : part * size]))
PY
)"

cd "$root"
slug="${group//[:\/]/-}"
FERRODESIGN_DIST="$site" FERRODESIGN_MODES="$mode" FERRODESIGN_SCENARIOS="$scenarios" \
    FERRODESIGN_REPORT="$root/browser-report/$slug-$mode" node tests/browser.mjs
