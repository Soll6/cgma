#!/usr/bin/env bash
# Vercel build script for the CGMA Flutter web app.
#
# Vercel's build image has no Flutter SDK, so we install a pinned Flutter
# release first (archive download, git clone fallback), then compile the web
# bundle that vercel.json publishes from build/web.
set -uo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.47.7}"
FLUTTER_DIR="${HOME:-/tmp}/flutter-sdk"
ARCHIVE_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz"

section() {
  echo
  echo "── $* ──"
}

section "Environnement"
echo "pwd: $(pwd)"
echo "uname: $(uname -a)"
echo "HOME: ${HOME:-<non défini>}"
for tool in curl tar git xz unzip; do
  if command -v "$tool" >/dev/null 2>&1; then
    echo "$tool: $(command -v "$tool")"
  else
    echo "$tool: absent"
  fi
done

install_from_archive() {
  section "Téléchargement de Flutter ${FLUTTER_VERSION} (archive officielle)"
  rm -rf "${FLUTTER_DIR}" /tmp/flutter.tar.xz
  mkdir -p "${FLUTTER_DIR}"
  if ! curl -fL --retry 3 --retry-delay 2 "${ARCHIVE_URL}" -o /tmp/flutter.tar.xz; then
    echo "Échec du téléchargement de l'archive (curl $?)."
    return 1
  fi
  echo "Archive téléchargée : $(du -h /tmp/flutter.tar.xz | cut -f1)"
  if ! tar -xJf /tmp/flutter.tar.xz -C "${FLUTTER_DIR}" --strip-components=1; then
    echo "Échec de l'extraction de l'archive."
    return 1
  fi
  test -x "${FLUTTER_DIR}/bin/flutter"
}

install_from_git() {
  section "Repli : clone du dépôt Flutter (tag ${FLUTTER_VERSION})"
  rm -rf "${FLUTTER_DIR}"
  mkdir -p "${FLUTTER_DIR}"
  if ! git clone --depth 1 --branch "${FLUTTER_VERSION}" https://github.com/flutter/flutter.git "${FLUTTER_DIR}"; then
    echo "Échec du clone du tag ${FLUTTER_VERSION}."
    return 1
  fi
  test -x "${FLUTTER_DIR}/bin/flutter"
}

if [ ! -x "${FLUTTER_DIR}/bin/flutter" ]; then
  if ! { install_from_archive || install_from_git; }; then
    echo "Installation de Flutter impossible."
    exit 1
  fi
fi

export PATH="${FLUTTER_DIR}/bin:${PATH}"

# Avoid git "dubious ownership" failures if the SDK comes from a cached clone.
git config --global --add safe.directory "${FLUTTER_DIR}" 2>/dev/null || true

section "Version Flutter"
flutter --version || exit 1

section "Dépendances Dart"
flutter pub get || exit 1

section "Build web (release)"
flutter build web --release || exit 1

section "Terminé"
echo "Bundle web disponible dans build/web."
