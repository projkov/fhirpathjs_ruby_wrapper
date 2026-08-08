#!/usr/bin/env bash
# Vendors a fresh build of fhirpath.js into lib/fhirpath_ruby/vendor.
#
# Usage:
#   script/update_vendor.sh          # latest published version
#   script/update_vendor.sh 5.1.1    # a specific version
set -euo pipefail

VERSION="${1:-latest}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENDOR_DIR="$SCRIPT_DIR/../lib/fhirpath_ruby/vendor"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

command -v npm >/dev/null || { echo "npm is required to update the vendored bundle" >&2; exit 1; }

echo "Fetching fhirpath@${VERSION}..."
npm install --prefix "$TMP_DIR" --no-save --silent "fhirpath@${VERSION}" esbuild

RESOLVED_VERSION="$(node -p "require('$TMP_DIR/node_modules/fhirpath/package.json').version")"

cat > "$TMP_DIR/entry.js" <<'EOF'
module.exports = {
  fhirpath: require('fhirpath'),
  fhirpath_r4_model: require('fhirpath/fhir-context/r4'),
  fhirpath_r5_model: require('fhirpath/fhir-context/r5'),
};
EOF

echo "Bundling with esbuild..."
"$TMP_DIR/node_modules/.bin/esbuild" "$TMP_DIR/entry.js" \
  --bundle --minify --format=iife --global-name=__fhirpath_bundle \
  --define:global=globalThis \
  --footer:js=$'var fhirpath = __fhirpath_bundle.fhirpath;\nvar fhirpath_r4_model = __fhirpath_bundle.fhirpath_r4_model;\nvar fhirpath_r5_model = __fhirpath_bundle.fhirpath_r5_model;' \
  --outfile="$TMP_DIR/fhirpath.min.js"

cp "$TMP_DIR/fhirpath.min.js" "$VENDOR_DIR/fhirpath.min.js"
cp "$TMP_DIR/node_modules/fhirpath/LICENSE.md" "$VENDOR_DIR/LICENSE.md"
echo "$RESOLVED_VERSION" > "$VENDOR_DIR/VERSION"

echo "Vendored fhirpath.js ${RESOLVED_VERSION} -> ${VENDOR_DIR}/fhirpath.min.js"
