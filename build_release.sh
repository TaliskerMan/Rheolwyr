#!/usr/bin/env bash
# Rheolwyr Release Builder
# SPDX-License-Identifier: GPL-3.0-or-later
# CP-ChangeComments (2026-11-27, v0.5.22): Fixed bare-filename DEB SHA-512/SHA-256
# checksums, non-interactive binary dpkg-buildpackage + loopback GPG detached signatures,
# path-sanitized CycloneDX SBOM metadata, and sorted basename directory manifests.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}"

readonly GREEN='\033[0;32m'
readonly RED='\033[0;31m'
readonly NC='\033[0m'
readonly PKG_NAME="rheolwyr"
readonly SBOM_JSON_PATH="Audit/SBOM-Linux.json"

echo -e "${GREEN}Rheolwyr Build Helper${NC}"
echo "---------------------"

export DEBFULLNAME="Chuck Talk"
export DEBEMAIL="chuck@nordheim.online"
readonly GPG_KEY="${DEBEMAIL}"

# 1. Check Dependencies
echo -e "\n${GREEN}[1/4] Checking Dependencies...${NC}"
MISSING_DEPS=()
if ! dpkg -s debhelper >/dev/null 2>&1; then MISSING_DEPS+=("debhelper"); fi
if ! dpkg -s dh-python >/dev/null 2>&1; then MISSING_DEPS+=("dh-python"); fi
if ! dpkg -s python3-all >/dev/null 2>&1; then MISSING_DEPS+=("python3-all"); fi
if ! dpkg -s pybuild-plugin-pyproject >/dev/null 2>&1; then MISSING_DEPS+=("pybuild-plugin-pyproject"); fi

if [[ ${#MISSING_DEPS[@]} -ne 0 ]]; then
    echo -e "${RED}Missing dependencies: ${MISSING_DEPS[*]}${NC}" >&2
    echo "Please install missing packages before continuing." >&2
    exit 1
fi
echo "All dependencies installed."

rm -rf artifacts
mkdir -p artifacts

# 2. Increment Version & Run Tests
if [[ "${1:-}" != "--no-bump" ]]; then
    python3 scripts/increment_version.py
fi

NEW_VERSION="$(dpkg-parsechangelog --show-field Version | cut -d- -f1)"
echo "Building Rheolwyr version ${NEW_VERSION}..."

python3 -m unittest discover tests

# Generate CycloneDX SBOM via Syft
echo "Generating CycloneDX SBOM via Syft..."
SYFT_BIN="syft"
if ! command -v "${SYFT_BIN}" >/dev/null 2>&1 && [[ -x "${HOME}/.local/bin/syft" ]]; then
    SYFT_BIN="${HOME}/.local/bin/syft"
fi
mkdir -p Audit
"${SYFT_BIN}" dir:. \
    --source-name "${PKG_NAME}" \
    --source-version "${NEW_VERSION}-1" \
    --exclude "./artifacts" \
    --exclude "./debian" \
    --exclude "./build" \
    --exclude "./build-dir" \
    --exclude "./.flatpak-builder" \
    --exclude "./.pybuild" \
    --exclude "./.venv" \
    --exclude "./venv" \
    --exclude "./.git" \
    --exclude "./Audit" \
    --exclude './**/node_modules' \
    --exclude "./*.deb" \
    --exclude "./*.tar.gz" \
    -o cyclonedx-json > "${SBOM_JSON_PATH}"
sed -i "s|${SCRIPT_DIR}/\?||g" "${SBOM_JSON_PATH}"
# shellcheck disable=SC2016
python3 -c '
import pathlib, re, sys
p = pathlib.Path(sys.argv[1])
if p.exists():
    raw = p.read_text(encoding="utf-8")
    cleaned = re.sub(r"/(?:Users|home)/[^/\"\\]+", "$HOME", raw)
    p.write_text(cleaned, encoding="utf-8")
' "${SBOM_JSON_PATH}"
cp "${SBOM_JSON_PATH}" Audit/SBOM-Linux
cp "${SBOM_JSON_PATH}" Audit/sbom.json

# 3. Build Binary Debian Package (non-interactive; detached GPG signatures applied below)
echo -e "\n${GREEN}[3/4] Building Debian Package (Signed)...${NC}"
dpkg-buildpackage -b -us -uc

mv "../rheolwyr_${NEW_VERSION}-1_"*.deb artifacts/
rm -f "../rheolwyr_${NEW_VERSION}-1_"*.buildinfo "../rheolwyr_${NEW_VERSION}-1_"*.changes
echo "Debian package built and moved to artifacts/"

for deb in artifacts/*.deb; do
    if [[ -f "${deb}" ]]; then
        deb_base="$(basename "${deb}")"
        (
            cd artifacts
            sha512sum "${deb_base}" > "${deb_base}.sha512"
            sha256sum "${deb_base}" > "${deb_base}.sha256"
        )
        gpg --batch --no-tty --yes --armor --pinentry-mode loopback --detach-sign --output "${deb}.asc" --local-user "${GPG_KEY}" "${deb}"
        gpg --batch --no-tty --yes --pinentry-mode loopback --detach-sign --output "${deb}.sig" --local-user "${GPG_KEY}" "${deb}"
        gpg --batch --no-tty --yes --armor --pinentry-mode loopback --detach-sign --output "${deb}.sha512.asc" --local-user "${GPG_KEY}" "${deb}.sha512"
    fi
done

gpg --batch --no-tty --yes --armor --export "${GPG_KEY}" > artifacts/pubkey.asc
cp artifacts/pubkey.asc artifacts/chuck_pubkey.asc

# write_directory_checksums computes sorted basename SHA512SUMS and SHA256SUMS manifests inside target_dir.
write_directory_checksums() {
    local target_dir="$1"
    (
        cd "${target_dir}"
        rm -f -- SHA512SUMS SHA256SUMS
        find . -maxdepth 1 -type f ! -name 'SHA512SUMS' ! -name 'SHA256SUMS' -printf '%P\n' | LC_ALL=C sort | xargs sha512sum > SHA512SUMS
        find . -maxdepth 1 -type f ! -name 'SHA512SUMS' ! -name 'SHA256SUMS' -printf '%P\n' | LC_ALL=C sort | xargs sha256sum > SHA256SUMS
    )
}

# 4. Stage source archive, docs, SBOM, and NOBuilds directory
echo -e "\n${GREEN}[4/4] Copying to NOBuilds directory...${NC}"
BUILD_DATE="$(date +%m-%d-%Y)"
NOBUILDS_DIR="${HOME}/NOBuilds/Rheolwyr-${BUILD_DATE}-${NEW_VERSION}"
mkdir -p "${NOBUILDS_DIR}"

echo "Generating source tarball..."
tar --exclude=debian/rheolwyr --exclude=debian/.debhelper --exclude=.git --exclude=artifacts --exclude=Audit --exclude=.pybuild --exclude=build --exclude=.scannerwork --exclude=.sonarlint --exclude='**/node_modules' -czf "artifacts/rheolwyr_source.tar.gz" .

cp "${SBOM_JSON_PATH}" artifacts/SBOM-Linux.json
cp Audit/sbom.json artifacts/sbom.json
if [[ -f "Audit/security_report.md" ]]; then
    cp Audit/security_report.md artifacts/
fi
if [[ -f "docs/Rheolwyr_User_Guide.pdf" ]]; then
    cp docs/Rheolwyr_User_Guide.pdf artifacts/
fi

write_directory_checksums artifacts

cp -- artifacts/* "${NOBUILDS_DIR}/"
cp LICENSE "${NOBUILDS_DIR}/"
cp README.md "${NOBUILDS_DIR}/"
cp Audit/SBOM-Linux "${NOBUILDS_DIR}/"
write_directory_checksums "${NOBUILDS_DIR}"

echo -e "${GREEN}SUCCESS!${NC}"
ARTIFACT_PATH="$(realpath artifacts)"
echo " - Artifacts are in: ${ARTIFACT_PATH}"
echo " - Checksum file: ${ARTIFACT_PATH}/SHA512SUMS"
echo " - Local NOBuilds: ${NOBUILDS_DIR}"
