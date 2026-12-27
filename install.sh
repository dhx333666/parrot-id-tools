#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$ROOT_DIR/bin/idtools"

if [ ! -f "$SRC" ]; then
  echo "[!] File tidak ditemukan: $SRC" >&2
  exit 1
fi

is_termux() {
  [ -n "${TERMUX_VERSION:-}" ] || [ -d "/data/data/com.termux/files/usr" ]
}

is_root() {
  [ "$(id -u)" -eq 0 ]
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
  # also install into Parrot if available
  if command -v proot-distro >/dev/null 2>&1 && proot-distro list 2>/dev/null | grep -q "parrot"; then
    echo "[+] Mendeteksi Parrot (proot-distro), memasang di dalam Parrot..."
    proot-distro login parrot -- bash -lc 'mkdir -p /usr/local/bin && cat > /usr/local/bin/idtools && chmod 755 /usr/local/bin/idtools' < "$SRC"
    proot-distro login parrot --user parrot -- bash -lc 'mkdir -p ~/bin && cp /usr/local/bin/idtools ~/bin/idtools && chmod 755 ~/bin/idtools; grep -q "\$HOME/bin" ~/.bashrc || echo "export PATH=\"\$HOME/bin:\$PATH\"" >> ~/.bashrc' || true
    echo "[+] Terpasang di Parrot: /usr/local/bin/idtools"
  fi
  echo
  echo "Selesai. Coba: idtools nmap --help"
  exit 0
fi

# Linux (Parrot/Kali/Ubuntu/Debian)
if is_root; then
  install_to "/usr/local/bin/idtools"
else
  install_to "$HOME/.local/bin/idtools"
  if ! echo ":$PATH:" | grep -q ":$HOME/.local/bin:"; then
    echo "[i] Tambahkan ke PATH: export PATH=\"$HOME/.local/bin:$PATH\""
  fi
fi

echo
echo "Selesai. Coba: idtools nmap --help"
