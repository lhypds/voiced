#!/bin/bash
# Releases Voiced to GitHub and publishes the macOS app as release assets:
#   Voiced-<version>-macos.zip   the Voiced folder: Voiced.app and the README
#   Voiced-<version>-macos.dmg   the same folder plus an Applications link, for
#                                installing by dragging
#
# The version comes from the VERSION file. When it equals the latest GitHub
# release, the script asks which segment to bump, then commits and pushes the
# new VERSION (and macos/Support/Info.plist) before building.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

PLIST="macos/Support/Info.plist"

normalize_version() {
  local v="$1"
  v="${v#v}"
  v="$(printf '%s' "$v" | tr -d '[:space:]')"
  printf '%s' "$v"
}

version_compare() {
  local lhs="$1"
  local rhs="$2"
  local IFS='.'
  local -a a_parts b_parts
  local max_len i a_seg b_seg

  read -r -a a_parts <<< "$lhs"
  read -r -a b_parts <<< "$rhs"

  max_len="${#a_parts[@]}"
  if [ "${#b_parts[@]}" -gt "$max_len" ]; then
    max_len="${#b_parts[@]}"
  fi

  for ((i = 0; i < max_len; i++)); do
    a_seg="${a_parts[i]:-0}"
    b_seg="${b_parts[i]:-0}"
    if ! [[ "$a_seg" =~ ^[0-9]+$ ]] || ! [[ "$b_seg" =~ ^[0-9]+$ ]]; then
      echo "Error: VERSION contains non-numeric segments ($lhs vs $rhs)." >&2
      exit 1
    fi

    if ((10#$a_seg > 10#$b_seg)); then
      echo 1
      return
    fi
    if ((10#$a_seg < 10#$b_seg)); then
      echo -1
      return
    fi
  done

  echo 0
}

bump_version_interactive() {
  local current="$1"
  local IFS='.'
  local -a parts
  local count choice idx i

  read -r -a parts <<< "$current"
  count="${#parts[@]}"
  if [ "$count" -eq 0 ]; then
    echo "Error: invalid VERSION '$current'." >&2
    exit 1
  fi

  for i in "${parts[@]}"; do
    if ! [[ "$i" =~ ^[0-9]+$ ]]; then
      echo "Error: VERSION contains non-numeric segments ($current)." >&2
      exit 1
    fi
  done

  read -r -p "VERSION $current equals latest release. Which segment to bump from right? [1=last, 2=second last, ...] (default: 1): " choice
  choice="${choice:-1}"
  if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt "$count" ]; then
    echo "Error: invalid segment selection '$choice'." >&2
    exit 1
  fi

  idx=$((count - choice))
  parts[idx]=$((10#${parts[idx]} + 1))
  for ((i = idx + 1; i < count; i++)); do
    parts[i]=0
  done

  local result="${parts[0]}"
  for ((i = 1; i < count; i++)); do
    result+=".${parts[i]}"
  done
  printf '%s' "$result"
}

# Writes the version into the app's Info.plist. perl keeps the plist's
# indentation and key order (PlistBuddy would rewrite them).
write_plist_version() {
  local v="$1"
  perl -0pi -e "s|(<key>CFBundleShortVersionString</key>\\s*<string>)[^<]*|\${1}$v|; s|(<key>CFBundleVersion</key>\\s*<string>)[^<]*|\${1}$v|" "$PLIST"
}

# Commits and pushes VERSION and Info.plist if either changed.
commit_version() {
  local v="$1"
  local branch
  if git diff --quiet -- VERSION "$PLIST"; then
    return
  fi
  git add VERSION "$PLIST"
  git commit -m "$v"

  branch="$(git branch --show-current 2>/dev/null || true)"
  if [ -n "$branch" ]; then
    git push origin "$branch"
  else
    git push
  fi
  echo "VERSION $v committed and pushed."
}

prepare_version_for_release() {
  if [ ! -f VERSION ]; then
    echo "Error: VERSION file not found."
    exit 1
  fi

  if ! command -v gh &>/dev/null; then
    echo "Error: GitHub CLI (gh) is required."
    exit 1
  fi
  if ! gh auth status &>/dev/null; then
    echo "Error: gh is not authenticated. Run: gh auth login"
    exit 1
  fi

  local current draft_tag draft_tags latest_tag latest cmp
  current="$(normalize_version "$(cat VERSION)")"
  if [ -z "$current" ]; then
    echo "Error: VERSION file is empty."
    exit 1
  fi

  if ! draft_tags="$(gh release list --limit 1000 --json tagName,isDraft \
    --jq '.[] | select(.isDraft) | .tagName' 2>/dev/null)"; then
    echo "Error: unable to check GitHub for draft releases."
    exit 1
  fi
  if [ -n "$draft_tags" ]; then
    echo "Warning: GitHub draft release(s) found:"
    while IFS= read -r draft_tag; do
      echo "  - $draft_tag"
    done <<< "$draft_tags"
    echo "Review, publish, or delete the draft release(s) before continuing."
    exit 1
  fi

  latest_tag="$(gh release view --json tagName --jq '.tagName' 2>/dev/null || true)"
  if [ "$latest_tag" = "null" ]; then
    latest_tag=""
  fi

  if [ -z "$latest_tag" ]; then
    echo "No existing GitHub release found. Releasing VERSION $current."
    VERSION="$current"
  else
    latest="$(normalize_version "$latest_tag")"
    cmp="$(version_compare "$current" "$latest")"

    if [ "$cmp" -gt 0 ]; then
      echo "VERSION $current is greater than latest release $latest. Continue releasing."
      VERSION="$current"
    elif [ "$cmp" -lt 0 ]; then
      echo "Error: VERSION $current is lower than latest release $latest."
      exit 1
    else
      VERSION="$(bump_version_interactive "$current")"
      printf '%s\n' "$VERSION" > VERSION
      echo "VERSION bumped to $VERSION."
    fi
  fi

  write_plist_version "$VERSION"
  commit_version "$VERSION"
}

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "❌ Voiced is released from macOS."
  exit 1
fi

prepare_version_for_release
TAG="v$VERSION"

echo "==> Releasing Voiced $TAG"

ASSETS=()

# ── build macOS ──────────────────────────────────────────────────────────────
echo "==> Building macOS app…"
./macos/Scripts/build-app.sh

# The zip holds a Voiced folder — Voiced.app with the README beside it.
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
DIST="$STAGE/Voiced"
mkdir -p "$DIST"
ditto macos/.build/Voiced.app "$DIST/Voiced.app"
cp README.md "$DIST/README.md"

MACOS_ZIP="Voiced-${VERSION}-macos.zip"
echo "==> Zipping -> $MACOS_ZIP"
rm -f "$MACOS_ZIP"
# --sequesterRsrc keeps the metadata twins macOS attaches to every file out of
# the folder itself (they go under __MACOSX).
ditto -c -k --sequesterRsrc --keepParent "$DIST" "$MACOS_ZIP"
ASSETS+=("$MACOS_ZIP")

# The dmg is the same folder for people who install by dragging: Voiced.app,
# an Applications link to drop it on, and the README.
MACOS_DMG="Voiced-${VERSION}-macos.dmg"
echo "==> Building $MACOS_DMG"
rm -f "$MACOS_DMG"
ln -s /Applications "$DIST/Applications"
hdiutil create -volname "Voiced $VERSION" -srcfolder "$DIST" \
  -fs HFS+ -format UDZO -ov "$MACOS_DMG" > /dev/null
ASSETS+=("$MACOS_DMG")

# ── release notes ────────────────────────────────────────────────────────────
read -r -p "Release notes: " NOTES
if [[ -z "$NOTES" ]]; then
  echo "Release notes are empty — aborting."
  exit 1
fi

# ── git tag ──────────────────────────────────────────────────────────────────
if git rev-parse "$TAG" &>/dev/null; then
  echo "==> Tag $TAG already exists, skipping tag creation."
else
  echo "==> Creating git tag $TAG"
  git tag -a "$TAG" -m "Release $TAG"
  git push origin "$TAG"
fi

# ── github release ───────────────────────────────────────────────────────────
echo "==> Creating GitHub release $TAG"
gh release create "$TAG" \
  --title "Voiced $TAG" \
  --notes "$NOTES" \
  "${ASSETS[@]}"

echo ""
echo "Released: $TAG"
for Z in "${ASSETS[@]}"; do
  echo "  Asset:  $Z"
done

# ── cleanup ──────────────────────────────────────────────────────────────────
echo "==> Cleaning up zip and dmg files…"
rm -f Voiced-*.zip Voiced-*.dmg
