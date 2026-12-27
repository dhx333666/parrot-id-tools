# idtools — Penerjemah Semua Alat ke Bahasa Indonesia

`idtools` adalah alat pembungkus (wrapper) untuk menjalankan **alat/perintah apa pun** lalu menerjemahkan **keluaran/hasilnya ke Bahasa Indonesia** secara langsung (baris demi baris), termasuk bantuan (`--help`) dan hasil pemindaian/eksekusi.

Dibuat untuk:
- **Termux (Android)** ✅ (utama)
- **Parrot OS** ✅ (utama, termasuk lewat `proot-distro`)
- **Kali Linux** ✅

## Fitur
- Menerjemahkan **output/hasil semua tools** ke Bahasa Indonesia (stdout & stderr).
- Bisa dipakai untuk alat interaktif seperti `msfconsole`.
- Mode **auto**: saat dijalankan di Termux, jika perintah tidak ada di Termux maka otomatis dijalankan di dalam **Parrot OS**.
- Mendukung mode `parrot` / `local` / `termux`.
- Cache terjemahan lokal agar lebih cepat dan hemat permintaan.

## Contoh pakai
```bash
# Terjemahkan bantuan alat
idtools nmap --help
idtools sqlmap -h
idtools nuclei -h

# Jalankan alat dan terjemahkan hasilnya
idtools nmap -sV 127.0.0.1
idtools nuclei -u https://example.com

# Metasploit (termasuk hasil/output)
idtools msfconsole -q -x "db_status; version; exit -y"
idtools msfconsole

# Paksa jalankan di dalam Parrot (dari Termux)
idtools --mode parrot -- apt update

# Shell interaktif dengan output diterjemahkan
idtools --shell

# Tanpa terjemahan (jalankan biasa)
idtools --no-translate nmap --help
```

## Instalasi

### Termux
```bash
pkg update
pkg install -y python git
git clone https://github.com/<USERNAME>/parrot-id-tools.git
cd parrot-id-tools
bash install.sh
```

### Parrot OS / Kali Linux
```bash
sudo apt update
sudo apt install -y python3 git
git clone https://github.com/<USERNAME>/parrot-id-tools.git
cd parrot-id-tools
sudo bash install.sh
```

## Cara kerja
- `idtools` menjalankan perintah target (PTY untuk mode interaktif, pipe untuk non-interaktif).
- Teks keluaran dibersihkan dari kode ANSI lalu diterjemahkan ke Bahasa Indonesia lewat endpoint Google Translate (`client=gtx`).
- Token sensitif seperti URL, path, opsi (`--flag`), IP, dan hex dipertahankan agar hasil tetap bisa dipakai.

## Catatan
- Butuh **koneksi internet** untuk menerjemahkan.
- Nama perintah/flag tetap asli (agar tetap bisa dijalankan), yang diterjemahkan adalah **penjelasan/hasil/output**.
- Untuk hasil yang sangat panjang, terjemahan dilakukan bertahap per baris/chunk.

## Lisensi
MIT
