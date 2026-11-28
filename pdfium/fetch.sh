#!/usr/bin/env bash
set -euo pipefail

# Downloads prebuilt PDFium shared libraries from bblanchon/pdfium-binaries
# — not the V8/XFA variant (it's three times heavier and not needed for
# text extraction). See docs/format-coverage.md#pdf-чем-извлекать-текст.
#
# Nothing downloaded gets committed — the same approach as
# python-build-standalone in sidecar/, see docs/python-sidecar.md.
#
# The version is pinned explicitly, not "latest": the binary that CI and a
# developer's machine run today shouldn't silently get swapped out in a
# month. Bumping the version is a deliberate action, not something that
# happens in the background.
PDFIUM_TAG="chromium%2F8179"
BASE_URL="https://github.com/bblanchon/pdfium-binaries/releases/download/${PDFIUM_TAG}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HOST_DIR="${ROOT_DIR}/pdfium/native/host"
JNI_DIR="${ROOT_DIR}/app/android/app/src/main/jniLibs/arm64-v8a"

# subdir — where the library sits inside the archive: for the Windows
# build the DLL is in bin/, for the rest it's in lib/ (lib/ in the Windows
# archive has only the pdfium.dll.lib import library for linking, which we
# don't need: we load it via FFI).
fetch() (
  local asset="$1" expected_sha="$2" dest_dir="$3" lib_name="$4" subdir="${5:-lib}"
  local stamp="${dest_dir}/.pdfium-version"
  if [[ -f "${dest_dir}/${lib_name}" && -f "${stamp}" ]] &&
     [[ "$(<"${stamp}")" == "${expected_sha}" ]]; then
    echo "pdfium: уже есть ${dest_dir}/${lib_name}"
    return
  fi
  mkdir -p "${dest_dir}"
  local tmp actual_sha
  tmp="$(mktemp -d "${dest_dir}/.pdfium.XXXXXX")"
  trap 'rm -rf "${tmp}"' EXIT
  echo "pdfium: качаю ${asset}"
  curl -fsSL --retry 3 -o "${tmp}/pkg.tgz" "${BASE_URL}/${asset}"
  if command -v sha256sum >/dev/null; then
    actual_sha="$(sha256sum "${tmp}/pkg.tgz" | cut -d' ' -f1)"
  else
    actual_sha="$(shasum -a 256 "${tmp}/pkg.tgz" | cut -d' ' -f1)"
  fi
  if [[ "${actual_sha}" != "${expected_sha}" ]]; then
    echo "pdfium: SHA-256 не совпал для ${asset}: ${actual_sha} != ${expected_sha}" >&2
    exit 1
  fi
  tar xzf "${tmp}/pkg.tgz" -C "${tmp}"
  printf '%s\n' "${expected_sha}" > "${tmp}/version"
  rm -f "${stamp}"
  mv -f "${tmp}/${subdir}/${lib_name}" "${dest_dir}/${lib_name}"
  mv -f "${tmp}/version" "${stamp}"
  echo "pdfium: готово ${dest_dir}/${lib_name}"
)

# For dev/test on the host machine — macOS (dart test), Linux (CI), or
# Windows (CI on windows-latest, Git Bash: uname -s there is
# MINGW64_NT-…/MSYS_NT-…). app/windows/CMakeLists.txt places this same
# copy into the build next to the .exe.
case "$(uname -s)" in
  Darwin) fetch "pdfium-mac-x64.tgz" \
    "b29bbfe37efcad5b443fa3556c0485ec96fc1992d5b19d84df49d48fbed1d0d2" \
    "${HOST_DIR}" "libpdfium.dylib" ;;
  Linux) fetch "pdfium-linux-x64.tgz" \
    "b4766a6bf2856efbcc6c3cc7d6ae9022bdc6bb36ddc1acdd92d1f1873f773f4b" \
    "${HOST_DIR}" "libpdfium.so" ;;
  MINGW* | MSYS*) fetch "pdfium-win-x64.tgz" \
    "836a77c9053f624839c66010cddea7b675628a36b8831d2330178bb169d241b6" \
    "${HOST_DIR}" "pdfium.dll" "bin" ;;
  *)
    echo "pdfium: неизвестная платформа для dev-сборки: $(uname -s)" >&2
    exit 1
    ;;
esac

# For the app's Android build — always arm64, regardless of the host.
fetch "pdfium-android-arm64.tgz" \
  "e74f8d3deb968dcf7e09a15152f19393df932ffc4e519149e61e8e0ee15c9753" \
  "${JNI_DIR}" "libpdfium.so"
