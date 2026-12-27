#!/usr/bin/env python3
"""Cek regresi idtools: animasi, baris raksasa (loop tak berujung), jaringan mati.

Jalankan: python3 test_idtools.py
"""
import importlib.machinery
import importlib.util
import time

loader = importlib.machinery.SourceFileLoader("idtools", "bin/idtools")
spec = importlib.util.spec_from_file_location("idtools", "bin/idtools", loader=loader)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

# 1) Animasi/progress bar harus terdeteksi agar diteruskan mentah
assert m._looks_like_animation("  45% [====      ]") is True
assert m._looks_like_animation(" 45.2/100 MB") is True
assert m._looks_like_animation("⠹ Memuat...") is True
assert m._looks_like_animation("Usage: nmap [Scan Type(s)] [Options] {target}") is False

# 2) Jaringan mati + baris raksasa (>MAX_CHUNK): tidak boleh loop tak berujung,
#    baris raksasa diteruskan mentah, dan seluruh batch selesai cepat.
m._NET_FAILS = 99  # simulasikan DNS/tarpit mati -> fetch langsung gagal
monster = "md5 " + " ".join(f"fmt{i:05d}" for i in range(900))  # > 3500 char
lines = ["Usage: big [options] <file>", monster, "Scan completed."]
t0 = time.time()
out = m.translate_batch(lines, "en", "id", 3.0)
dt = time.time() - t0
assert len(out) == 3, f"jumlah baris berubah: {len(out)}"
assert out[1] == monster, "baris raksasa harus diteruskan mentah"
assert dt < 5.0, f"batch molor {dt:.1f}s — ada loop tak berujung?"

print("SEMUA TES LOLOS —", f"batch {len(out)} baris dalam {dt:.2f}s")
