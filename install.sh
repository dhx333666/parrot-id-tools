#!/usr/bin/env bash
# idtools 3.0.5 — pemasang penerjemah otomatis SEMUA alat ke Bahasa Indonesia
# Mendukung Parrot OS, Kali Linux, Debian/Ubuntu, dan Termux (Android).
# IDTOOLS_ACTIVE=1 mencegah terjemahan output perintah saat instalasi (mis. dircolors).
set -euo pipefail
export IDTOOLS_ACTIVE=1

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT_DIR/bin/idtools"

if [ ! -f "$SRC" ]; then
  echo "[!] File tidak ditemukan: $SRC" >&2
  exit 1
fi

is_termux() {
  if [ -n "${TERMUX_VERSION:-}" ]; then return 0; fi
  if [ -f /etc/debian_version ] || [ -f /etc/parrot-version ]; then return 1; fi
  [ -d "/data/data/com.termux/files/usr/bin" ]
}

install_to() {
  local dest="$1"
  mkdir -p "$(dirname "$dest")"
  cp "$SRC" "$dest"
  chmod 755 "$dest"
  echo "[+] Terpasang: $dest"
}

if is_termux; then
  PREFIX_DIR="${PREFIX:-/data/data/com.termux/files/usr}"
  install_to "$PREFIX_DIR/bin/idtools"
  echo "[*] Memasang penerjemah otomatis untuk SEMUA alat Termux..."
  "$PREFIX_DIR/bin/idtools" --pasang-shim
  if command -v proot-distro >/dev/null 2>&1 && proot-distro list 2>/dev/null | grep -q "parrot"; then
    echo "[+] Mendeteksi container Parrot, memasang penerjemah system-wide di dalam Parrot..."
    proot-distro login parrot -- bash -lc 'mkdir -p /usr/local/bin && cat > /usr/local/bin/idtools && chmod 755 /usr/local/bin/idtools' < "$SRC"
    proot-distro login parrot -- bash -lc '/usr/local/bin/idtools --pasang-shim'
    proot-distro login parrot --user parrot -- bash -lc 'mkdir -p ~/bin && cp /usr/local/bin/idtools ~/bin/idtools && chmod 755 ~/bin/idtools' || true
    echo "[+] Shim tool Parrot juga tersedia langsung dari Termux."
  fi
  echo
  echo "[✓] Selesai. Jalankan: source ~/.bashrc"
  echo "    Coba langsung: nuclei -help | nuclei -u https://target | nmap --help"
  exit 0
fi

# Linux: Parrot OS / Kali Linux / Debian / Ubuntu
if [ "$(id -u)" -eq 0 ]; then
  install_to "/usr/local/bin/idtools"
  echo "[*] Memasang penerjemah otomatis untuk SEMUA alat & SEMUA pengguna..."
  /usr/local/bin/idtools --pasang-shim
  echo
  echo "[✓] Selesai (system-wide, bash & zsh, semua pengguna)."
  echo "    Untuk terminal yang sudah terbuka, jalankan: source /etc/profile.d/idtools.sh"
  echo "    Coba langsung: nuclei -help | nuclei -u https://target | nmap --help | msfconsole"
else
  install_to "$HOME/.local/bin/idtools"
  echo "[*] Memasang penerjemah otomatis untuk user $USER..."
  "$HOME/.local/bin/idtools" --pasang-shim
  echo "[i] Untuk SEMUA pengguna jalankan dengan sudo: sudo bash install.sh"
  echo
  echo "[✓] Selesai. Jalankan: source ~/.bashrc"
  echo "    Coba langsung: nuclei -help | nuclei -u https://target | nmap --help"
fi
