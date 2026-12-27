#!/usr/bin/env bash
# idtools 3.1.4 — pemasang penerjemah otomatis SEMUA alat ke Bahasa Indonesia
# Mendukung Parrot OS, Kali Linux, Debian/Ubuntu, dan Termux (Android).
# IDTOOLS_ACTIVE=1 mencegah terjemahan output perintah saat instalasi (mis. dircolors).
set -euo pipefail
export IDTOOLS_ACTIVE=1

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT_DIR/bin/idtools"
SRC_BAHASA="$ROOT_DIR/bin/bahasa"
SRC_IDLANG="$ROOT_DIR/bin/idlang"

if [ ! -f "$SRC" ]; then
  echo "[!] File tidak ditemukan: $SRC" >&2
  exit 1
fi

# Pasang perintah pendek `bahasa` (ganti Indonesia <-> Inggris) di samping idtools.
install_bahasa_to() {
  local dest="$1"
  [ -f "$SRC_BAHASA" ] || return 0
  mkdir -p "$(dirname "$dest")"
  cp "$SRC_BAHASA" "$dest"
  chmod 755 "$dest"
  echo "[+] Terpasang: $dest"
}

# Pasang `id` dan `en`: paksa bahasa PER-PERINTAH (id nmap -h / en nmap -h).
install_iden_to() {
  local dir="$1"
  [ -f "$SRC_IDLANG" ] || return 0
  mkdir -p "$dir"
  for n in id en; do
    cp "$SRC_IDLANG" "$dir/$n"
    chmod 755 "$dir/$n"
    echo "[+] Terpasang: $dir/$n"
  done
}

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
  install_bahasa_to "$PREFIX_DIR/bin/bahasa"
  install_iden_to "$PREFIX_DIR/bin"
  echo "[*] Memasang penerjemah otomatis untuk SEMUA alat Termux..."
  "$PREFIX_DIR/bin/idtools" --pasang-shim
  if command -v proot-distro >/dev/null 2>&1 && proot-distro list 2>/dev/null | grep -q "parrot"; then
    echo "[+] Mendeteksi container Parrot, memasang penerjemah system-wide di dalam Parrot..."
    proot-distro login parrot -- bash -lc 'mkdir -p /usr/local/bin && cat > /usr/local/bin/idtools && chmod 755 /usr/local/bin/idtools' < "$SRC"
    proot-distro login parrot -- bash -lc 'mkdir -p /usr/local/bin && cat > /usr/local/bin/bahasa && chmod 755 /usr/local/bin/bahasa' < "$SRC_BAHASA"
    proot-distro login parrot -- bash -lc '/usr/local/bin/idtools --pasang-shim'
    proot-distro login parrot --user parrot -- bash -lc 'mkdir -p ~/bin && cp /usr/local/bin/idtools ~/bin/idtools && cp /usr/local/bin/bahasa ~/bin/bahasa && chmod 755 ~/bin/idtools ~/bin/bahasa' || true
    proot-distro login parrot -- bash -lc 'mkdir -p /usr/local/bin && cat > /usr/local/bin/id && chmod 755 /usr/local/bin/id && cp /usr/local/bin/id /usr/local/bin/en && chmod 755 /usr/local/bin/en' < "$SRC_IDLANG"
    proot-distro login parrot --user parrot -- bash -lc 'mkdir -p ~/bin && cp /usr/local/bin/id ~/bin/id && cp /usr/local/bin/en ~/bin/en && chmod 755 ~/bin/id ~/bin/en' || true
    echo "[+] Shim tool Parrot juga tersedia langsung dari Termux."
  fi
  echo
  echo "[✓] Selesai. Jalankan: source ~/.bashrc"
  echo
  echo "=== CARA PENGGUNAAN ==="
  echo "  id nmap -h                  -> bantuan nmap Bahasa Indonesia (dipaksa)"
  echo "  id nmap -sV web.com         -> hasil scan Bahasa Indonesia (dipaksa)"
  echo "  id nuclei -u http://web.com -> hasil scan Bahasa Indonesia (dipaksa)"
  echo "  en nmap -h                  -> tampil asli (Inggris mentah)"
  echo "  bahasa id | bahasa en       -> ubah bahasa permanen untuk SEMUA alat"
  echo "  bahasa status               -> lihat bahasa aktif"
  echo "  idtools terjemahkan \"teks\"  -> terjemahkan teks bebas EN<->ID"
  exit 0
fi

# Linux: Parrot OS / Kali Linux / Debian / Ubuntu
if [ "$(id -u)" -eq 0 ]; then
  install_to "/usr/local/bin/idtools"
  install_bahasa_to "/usr/local/bin/bahasa"
  install_iden_to "/usr/local/bin"
  echo "[*] Memasang penerjemah otomatis untuk SEMUA alat & SEMUA pengguna..."
  /usr/local/bin/idtools --pasang-shim
  echo
  echo "[✓] Selesai (system-wide, bash & zsh, semua pengguna)."
  echo "    Untuk terminal yang sudah terbuka, jalankan: source /etc/profile.d/idtools.sh"
  echo
  echo "=== CARA PENGGUNAAN ==="
  echo "  id nmap -h                  -> bantuan nmap Bahasa Indonesia (dipaksa)"
  echo "  id nmap -sV web.com         -> hasil scan Bahasa Indonesia (dipaksa)"
  echo "  id nuclei -u http://web.com -> hasil scan Bahasa Indonesia (dipaksa)"
  echo "  en nmap -h                  -> tampil asli (Inggris mentah)"
  echo "  bahasa id | bahasa en       -> ubah bahasa permanen untuk SEMUA alat"
  echo "  bahasa status               -> lihat bahasa aktif"
  echo "  idtools terjemahkan \"teks\"  -> terjemahkan teks bebas EN<->ID"
else
  install_to "$HOME/.local/bin/idtools"
  install_bahasa_to "$HOME/.local/bin/bahasa"
  install_iden_to "$HOME/.local/bin"
  echo "[*] Memasang penerjemah otomatis untuk user $USER..."
  "$HOME/.local/bin/idtools" --pasang-shim
  echo "[i] Untuk SEMUA pengguna jalankan dengan sudo: sudo bash install.sh"
  echo
  echo "[✓] Selesai. Jalankan: source ~/.bashrc"
  echo
  echo "=== CARA PENGGUNAAN ==="
  echo "  id nmap -h                  -> bantuan nmap Bahasa Indonesia (dipaksa)"
  echo "  id nmap -sV web.com         -> hasil scan Bahasa Indonesia (dipaksa)"
  echo "  id nuclei -u http://web.com -> hasil scan Bahasa Indonesia (dipaksa)"
  echo "  en nmap -h                  -> tampil asli (Inggris mentah)"
  echo "  bahasa id | bahasa en       -> ubah bahasa permanen untuk SEMUA alat"
  echo "  idtools terjemahkan \"teks\"  -> terjemahkan teks bebas EN<->ID"
fi
