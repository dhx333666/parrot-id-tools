# Panduan Simpan & Bagikan idtools di GitHub

Proyek ini bisa dipakai banyak orang: cukup push ke GitHub, lalu orang lain `git clone` + `bash install.sh`.

## 1. Buat akun / siapkan akses GitHub

### Opsi A — GitHub CLI (paling mudah)
```bash
# Termux
pkg install -y gh
# Parrot / Kali
sudo apt install -y gh

gh auth login
```
Pilih: **GitHub.com → HTTPS → Login with a web browser**, lalu ikuti kode yang muncul.

### Opsi B — Personal Access Token (PAT)
1. Buka https://github.com/settings/tokens → **Generate new token (classic)**
2. Centang **`repo`** (dan `workflow` bila perlu), simpan tokennya.
3. Simpan di Termux/Parrot:
```bash
echo "ghp_TOKEN_ANDA" > ~/.config/gh-host-token
chmod 600 ~/.config/gh-host-token
export GH_TOKEN="$(cat ~/.config/gh-host-token)"
```
> Jangan pernah menempelkan token ke chat atau commit ke repo.

## 2. Ubah `<USERNAME>` di README.md
```bash
cd parrot-id-tools
nano README.md      # ganti <USERNAME> dengan username GitHub Anda
git add README.md
git commit -m "docs: isi username GitHub"
```

## 3. Buat repo publik & push

### Lewat gh (otomatis)
```bash
cd parrot-id-tools
gh repo create parrot-id-tools --public --source=. --remote=origin --push
```

### Lewat git + PAT (manual)
```bash
cd parrot-id-tools
git remote add origin "https://<USERNAME>:$(cat ~/.config/gh-host-token)@github.com/<USERNAME>/parrot-id-tools.git"
git branch -M main
git push -u origin main
```
Setelah push, hapus URL ber-token agar tidak tersimpan di `.git/config`:
```bash
git remote set-url origin "https://github.com/<USERNAME>/parrot-id-tools.git"
```

## 4. Cara dipakai orang lain (Parrot / Kali / Termux)

### Parrot OS / Kali Linux — untuk SEMUA pengguna
```bash
sudo apt update && sudo apt install -y python3 git
git clone https://github.com/<USERNAME>/parrot-id-tools.git
cd parrot-id-tools
sudo bash install.sh
source /etc/profile.d/idtools.sh
```

### Termux (Android)
```bash
pkg update && pkg install -y python git
git clone https://github.com/<USERNAME>/parrot-id-tools.git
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

## 5. Memperbarui / menghapus
```bash
cd parrot-id-tools && git pull
sudo bash install.sh            # atau bash install.sh di Termux

idtools --pasang-shim           # pasang ulang setelah install tool baru
idtools --hapus-shim            # hapus seluruh penerjemah otomatis
idtools --cektest               # uji cepat
```

## 6. Catatan untuk pengguna
- Membutuhkan koneksi internet untuk terjemahan penuh; saat offline output tetap tampil asli tanpa error.
- Shim dipasang otomatis untuk **semua executable di PATH** (Parrot/Kali: system-wide `/usr/local/share/idtools/shims`, >3000 tool), bukan daftar terbatas.
- Flag, path, URL, IP, hash, JSON, dan tag HTML/XML dilindungi agar perintah tidak rusak.
- Setiap pengguna bisa menonaktifkan sementara dengan `IDTOOLS_ACTIVE=1 <perintah>` atau menghapus permanen dengan `idtools --hapus-shim`.
