#!/usr/bin/env bash
# Vercel build script for the CGMA Flutter web app.
#
# Vercel's build image has no Flutter SDK, so we install a pinned Flutter
# release first (with a git fallback), then compile the web bundle that
# vercel.json publishes from build/web.
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.7}"
FLUTTER_DIR="${HOME}/flutter-sdk"

if [ ! -x "${FLUTTER_DIR}/bin/flutter" ]; then
  echo "── Installing Flutter ${FLUTTER_VERSION} ──"
  mkdir -p "${FLUTTER_DIR}"
  ARCHIVE_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"
  if curl -fsSL "${ARCHIVE_URL}" -o /tmp/flutter.tar.xz; then
    tar xf /tmp/flutter.tar.xz -C "${FLUTTER_DIR}" --strip-components=1
  else
    echo "Release archive unavailable, falling back to the Flutter git repository."
    git clone --depth 1 --branch "${FLUTTER_VERSION}" https://github.com/flutter/flutter.git "${FLUTTER_DIR}" \
      || git clone --depth 1 https://github.com/flutter/flutter.git "${FLUTTER_DIR}"
  fi
fi

export PATH="${FLUTTER_DIR}/bin:${PATH}"

flutter config --no-analytics
flutter --version
flutter pub get
flutter build web --release
