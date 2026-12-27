# idtools — Penerjemah Otomatis SEMUA Alat ke Bahasa Indonesia

`idtools` memasang **penerjemah otomatis (shim) untuk setiap executable yang ditemukan di `PATH`** sehingga **semua tools** di **Parrot OS**, **Kali Linux**, dan **Termux** langsung menampilkan bantuan, log, dan **hasil/hasil scan dalam Bahasa Indonesia** tanpa perlu mengetik awalan apa pun.

Contoh setelah terpasang:
```bash
nuclei -help                 # bantuan Bahasa Indonesia
nuclei -u https://target     # hasil scan Bahasa Indonesia
nmap --help                  # bantuan Bahasa Indonesia
nmap -sV 127.0.0.1           # hasil pemindaian Bahasa Indonesia
sqlmap -h                    # bantuan Bahasa Indonesia
msfconsole                   # output & db_status Bahasa Indonesia
msfvenom --help              # bantuan Bahasa Indonesia
hydra -h | hashcat -h | john -h | nikto -h | ffuf -h ...  # semua Bahasa Indonesia
```

## Dukungan platform
| Platform | Cara pasang | Cakupan |
|---|---|---|
| **Parrot OS** | `sudo bash install.sh` | **Semua executable** di `/usr/bin`, `/bin`, `/usr/local/bin`, `/usr/sbin`, `/sbin`, `/usr/games`, `/opt/*/bin`, `/snap/bin`, semua dir di `$PATH` — berlaku untuk **semua user** |
| **Kali Linux** | `sudo bash install.sh` | Sama seperti Parrot (semua user) |
| **Termux (Android)** | `bash install.sh` | Semua executable Termux + **semua tool Parrot** (otomatis dijalankan di dalam `parrot` lewat `proot-distro`) |

> Tidak dibatasi 10/20/30 tool: installer memindai seluruh direktori executable secara dinamis saat dipasang. Di Parrot/Kali system-wide ada **~3200+ shim** di `/usr/local/share/idtools/shims` (cek: `ls /usr/local/share/idtools/shims | wc -l`), di Termux ~2300 shim (Termux + tool Parrot).
> Pemasangan ulang (`idtools --pasang-shim`) otomatis menambah tool baru yang baru di-install dan menghapus shim tool yang sudah dihapus.

## Cara kerja
1. Installer membuat satu shim per executable di direktori shim, lalu menempatkannya **paling depan di `PATH`**.
2. Saat Anda mengetik `nuclei -u ...`, shim menjalankan `idtools` yang menangkap stdout & stderr (PTY untuk alat interaktif seperti `msfconsole`, pipe untuk non-interaktif).
3. Teks diterjemahkan **per-batch dalam satu permintaan** ke Bahasa Indonesia dengan **ladder penerjemahan**:
   - **Frasa siap pakai Bahasa Indonesia sehari-hari** (`Cara pakai:`, `Opsi:`, `Cara pakai: nuclei [opsi]`, `Host aktif`, `Pemindaian selesai dalam ... Ditemukan N temuan`, `Terhubung ke msf (jenis koneksi: postgresql).`, port `terbuka/tertutup`, `port`, `host`, `templat`, `muatan`, dll.) — tidak kaku seperti terjemahan kata-per-kata.
   - **Google Translate** (`gtx`, cadangan `dict-chrome-ex` bila kena 429) + **perapian pasca-terjemahan** agar istilah tetap natural.
   - **Cache permanen per baris** + **kamus istilah CLI/keamanan lokal** saat offline/429.
   - **Perlindungan** untuk:
   - kode warna/ANSI, URL, path, flag (`-u`, `--help`), alamat IP, hex, `key=value`, tag HTML/XML, JSON;
   - **alias yang Anda pasang sendiri** (mis. `alias nuclei='nuclei -duc'` ikut diteruskan ke shim).
4. Variabel `IDTOOLS_ACTIVE=1` mencegah terjemahan berulang saat sebuah tool memanggil tool lain.
5. Hasil terjemahan di-cache di `~/.cache/idtools/translate-cache.json` agar makin cepat.

## Instalasi

### Parrot OS / Kali Linux (semua user)
```bash
sudo apt update && sudo apt install -y python3 git
git clone https://github.com/dhx333666/parrot-id-tools.git
cd parrot-id-tools
sudo bash install.sh
source /etc/profile.d/idtools.sh   # atau buka terminal baru
```
Shim system-wide dipasang di `/usr/local/share/idtools/shims` dan diaktifkan untuk **semua pengguna** lewat `/etc/profile.d/idtools.sh` + `/etc/bash.bashrc`.

### Termux (Android)
```bash
pkg update && pkg install -y python git
git clone https://github.com/dhx333666/parrot-id-tools.git
cd parrot-id-tools
bash install.sh
source ~/.bashrc
```
Jika `proot-distro` berisi container `parrot`, installer **juga memasang shim di dalam Parrot** dan membuat shim tool Parrot di Termux (ketik `nuclei` di Termux → otomatis jalan di Parrot + Bahasa Indonesia).

### Hapus / pasang ulang
```bash
idtools --hapus-shim      # hapus semua shim
idtools --pasang-shim     # pasang ulang (misal setelah apt install tool baru)
idtools --cektest         # uji cepat penerjemah
```

## Perintah idtools
```bash
idtools --pasang-shim        # pasang shim untuk semua alat
idtools --hapus-shim         # hapus shim
idtools --cektest            # uji penerjemah
idtools nmap --help          # jalankan satu perintah + terjemahkan
idtools --no-translate nmap --help   # jalankan tanpa terjemahan
idtools --mode parrot -- apt update  # paksa jalankan di Parrot (dari Termux)
```

## Paksa Bahasa Per-Perintah: `id` dan `en`
Cara paling pasti: taruh **`id`** atau **`en`** di depan perintah apa pun. Bahasa di depan SELALU menang — tidak peduli pengaturan `bahasa`, tidak ada kemungkinan kembali ke Inggris atau bahasa tidak berubah:

```bash
id nmap -h                   # bantuan nmap -> PASTI Bahasa Indonesia
id nmap -sV web.com          # hasil scan    -> PASTI Bahasa Indonesia
id nuclei -u http://web.com  # hasil scan    -> PASTI Bahasa Indonesia
id msfconsole                # Metasploit    -> Bahasa Indonesia
en nmap -h                   # -> PASTI tampil asli (Inggris, 100% mentah)
```

`id`/`en` hanya berlaku untuk perintah itu saja — pengaturan permanen tetap lewat `bahasa id|en|toggle`. Nama `id` tetap aman: `id`, `id -u`, `id <nama-user>` (coreutils) berperilaku normal seperti bawaan Linux.

## Ganti Bahasa: Indonesia ↔ Inggris (nyata & tersimpan)
Selain otomatis diterjemahkan ke Indonesia, Anda bisa **mematikan/mengubah bahasa** kapan saja. Pengaturan tersimpan permanen per pengguna (`~/.config/idtools/bahasa`) dan langsung memengaruhi **semua alat**:

```bash
bahasa              # atau: idtools bahasa        -> lihat bahasa aktif
bahasa id           # mode Indonesia: keluaran alat DITERJEMAHKAN (default)
bahasa en           # mode Inggris: keluaran alat TAMPIL ASLI (mentah, tanpa terjemahan)
bahasa toggle       # bolak-balik Indonesia <-> Inggris
```

Terjemahkan teks bebas dua arah (deteksi bahasa otomatis):
```bash
idtools terjemahkan "Scan completed, 1 match found"        # EN -> ID
idtools terjemahkan "Pemindaian selesai, 1 temuan"         # ID -> EN (otomatis)
idtools terjemahkan en "HOST AKTIF DAN PORT TERBUKA"      # paksa ke Inggris
```

> Di mode `en`, keluaran diteruskan **100% mentah** (warna, progress bar, dan animasi utuh) — cocok saat Anda ingin output asli alat.

## Catatan penting
- **Butuh internet** untuk terjemahan penuh; bila offline atau layanan terjemahan sedang membatasi (`HTTP 429`), cache + kamus darurat tetap menampilkan terjemahan sebagian besar istilah umum tanpa error dan tanpa memperlambat perintah.
- Nama perintah & flag tetap asli agar semua skrip/tool tetap bekerja; yang diterjemahkan adalah **teks bantuan, log, dan hasil**.
- Data mesin (JSON mentah, hex, tag HTML, URL, IP) sengaja dilindungi agar tidak rusak.
- Shim infrastruktur inti (`bash`, `sh`, `python3`, `sudo`, `proot`, `apt`, `pactl`, dll.) tidak dibungkus agar sistem tetap stabil — **semua tool pengguna/keamanan dibungkus**.
- **Package manager & installer** (`npm`, `npx`, `yarn`, `pnpm`, `bun`, `pip`, `pipx`, `conda`, `cargo`, `rustup`, `go`, `gem`, `composer`, `brew`, `snap`, `flatpak`, `msfupdate`, dll.) **sengaja TIDAK dibungkus** — jadi `npm install`, `pip install`, `apt upgrade`, dll. berjalan **100% natural**: animasi, progress bar, spinner, dan prompt interaktif lancar tanpa gangguan terjemahan.
- **`git`, `gh`, `git-lfs`, `tig` & alat sistem/pemantauan** (`ps`, `top`, `htop`, `timeout`, `watch`, `strace`, `lsof`, `free`, `dmesg`, `clear`, dll.) juga **tidak dibungkus** — output teknis, manajemen proses, dan prompt interaktif (mis. kredensial git) tidak pernah terganggu.
- **Animasi/progress bar** (carriage return `\r`, spinner, `45.2/100 MB`, `50%`) pada tool apa pun otomatis **diteruskan mentah** (tidak diterjemahkan) agar tidak rusak.

### Mengatasi error `$'\r': command not found`
Error itu muncul bila ada file shell (mis. `install.sh`, `~/.bashrc`) yang tersimpan dengan akhiran baris Windows (CRLF) — biasanya karena pernah diedit di Windows. Solusi:
```bash
sed -i 's/\r$//' install.sh   # atau file mana pun yang kena
idtools --pasang-shim         # versi 3.1.3+ otomatis membersihkan CR dari file rc yang dikelolanya
```

## Publikasi ke GitHub (untuk dipakai banyak orang)
Lihat **[PANDUAN_GITHUB.md](PANDUAN_GITHUB.md)**.

## Lisensi
MIT
