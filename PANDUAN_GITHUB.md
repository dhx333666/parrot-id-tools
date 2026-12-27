# Panduan GitHub — parrot-id-tools

Repo publik: **https://github.com/dhx333666/parrot-id-tools**

Semua orang bisa memakai proyek ini: `git clone` + jalankan `install.sh` — selesai.

## 1. Cara dipakai orang lain (Parrot / Kali / Termux)

### Parrot OS / Kali Linux — untuk SEMUA pengguna
```bash
sudo apt update && sudo apt install -y python3 git
git clone https://github.com/dhx333666/parrot-id-tools.git
cd parrot-id-tools
sudo bash install.sh
source /etc/profile.d/idtools.sh   # untuk terminal yang sudah terbuka
```

### Termux (Android)
```bash
pkg update && pkg install -y python git
git clone https://github.com/dhx333666/parrot-id-tools.git
cd parrot-id-tools
bash install.sh
source ~/.bashrc
```

Lalu ketik langsung tanpa awalan:
```bash
nuclei -help
nuclei -u https://target
nmap -sV 127.0.0.1
msfconsole
sqlmap -h
```

## 2. Memperbarui proyek (untuk pemilik repo)
```bash
cd parrot-id-tools
git pull                                   # ambil perubahan terbaru
# ...edit kode...
git add -A
git commit -m "deskripsi perubahan"
git push
```

Bila belum login GitHub CLI di perangkat baru:
```bash
gh auth login        # pilih: GitHub.com → HTTPS → Login with a web browser
```

## 3. Pasang ulang / hapus / ganti bahasa
```bash
idtools --pasang-shim      # pasang ulang shim (mis. setelah install tool baru)
idtools --hapus-shim       # hapus seluruh penerjemah otomatis
idtools --cektest          # uji cepat penerjemah

bahasa id                  # output alat -> Bahasa Indonesia (default)
bahasa en                  # output alat -> tampil asli (Inggris, tanpa terjemahan)
bahasa toggle              # bolak-balik
idtools terjemahkan "teks" # terjemahkan teks bebas EN<->ID
```
> `npm install`, `pip install`, `apt upgrade`, dll. berjalan natural (animasi/progress bar tidak terganggu) karena package manager sengaja tidak dibungkus shim.

## 4. Catatan untuk pengguna
- Membutuhkan koneksi internet untuk terjemahan penuh; saat offline output tetap tampil asli tanpa error.
- Shim dipasang otomatis untuk **semua executable di PATH** (Parrot/Kali: system-wide `/usr/local/share/idtools/shims`, 3000+ tool), bukan daftar terbatas.
- Flag, path, URL, IP, hash, JSON, dan tag HTML/XML dilindungi agar perintah tidak rusak.
- Setiap pengguna bisa memaksa tanpa terjemahan dengan `IDTOOLS_ACTIVE=1 <perintah>` atau menghapus permanen dengan `idtools --hapus-shim`.
