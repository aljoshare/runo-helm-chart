#!/usr/bin/env sh
# Bump runo's appVersion in runo/Chart.yaml.
#
# This is the ONLY thing that should change when bumping runo to a new release.
# The chart `version` and `.release-please-manifest.json` are owned by
# release-please and must NOT be edited here - touching them creates untagged
# "phantom" versions that break release-please's changelog anchoring.
#
# Usage: scripts/bump-app-version.sh <version>
# Example: scripts/bump-app-version.sh 0.7.0

set -e

if [ "$#" -ne 1 ]; then
  echo "usage: $0 <version>" >&2
  exit 1
fi

NEW_VERSION="$1"
CHART=runo/Chart.yaml

if [ ! -f "$CHART" ]; then
  echo "error: $CHART not found" >&2
  exit 1
fi

# Enforce that the chart `version` stays unchanged (release-please owns it).
BEFORE_VERSION="$(grep '^version:' "$CHART" | awk '{print $2}')"

# shellcheck disable=SC2016
sed -i.bak "s/^appVersion:.*/appVersion: \"$NEW_VERSION\"/" "$CHART"
rm -f "$CHART.bak"

AFTER_VERSION="$(grep '^version:' "$CHART" | awk '{print $2}')"

if [ "$BEFORE_VERSION" != "$AFTER_VERSION" ]; then
  echo "error: chart 'version' changed ($BEFORE_VERSION -> $AFTER_VERSION); it is owned by release-please" >&2
  exit 1
fi

grep -E '^(version|appVersion):' "$CHART"