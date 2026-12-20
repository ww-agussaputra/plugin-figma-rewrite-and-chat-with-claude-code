# Aturan pengembangan

Plugin Figma dengan dua versi yang terpisah penuh: `mac/` dan `windows/`. Masing-masing punya kode plugin, penghubung, pemasang, dan `VERSION` sendiri. Repo ini publik.

## Satu versi per perubahan

1. **Tanya dulu.** Sebelum mengubah apa pun, tanyakan versi mana yang disentuh: Mac atau Windows. Jika permintaannya sudah jelas menyebut salah satu, itu jawabannya.
2. **Sentuh satu versi saja.** Jangan mengubah `mac/` dan `windows/` dalam satu sesi perubahan, satu branch, atau satu PR, walaupun perbaikannya sama persis.
3. **Tawarkan versi lainnya.** Setelah perubahan lolos uji dan PR-nya dibuka, tanyakan apakah perubahan yang sama perlu diterapkan ke versi lain. Jangan mengerjakannya sebelum dijawab.
4. **Jika ya, mulai sesi perubahan baru:** branch baru dari `main`, nomor versi sendiri, dan PR terpisah. Sesuaikan dengan sistemnya; jangan sekadar menyalin file, karena isi kedua versi bisa berbeda.

Jika pengguna meminta kedua versi sekaligus, tetap kerjakan berurutan dalam dua PR.

File bersama (`README.md`, `CHANGELOG.md`) boleh diubah, tetapi hanya bagian yang terkait dengan versi yang sedang dikerjakan.

## Penomoran versi

Format `MAJOR.MINOR.PATCH`, ditulis di `mac/VERSION` atau `windows/VERSION`.

| Naikkan | Jika | Contoh |
|---|---|---|
| MAJOR | Pengguna harus melakukan sesuatu sendiri selain memperbarui, atau ada fitur yang dihapus | 1.4.2 → 2.0.0: perlu impor ulang di Figma, perintah pemasangan berubah, kebutuhan baru |
| MINOR | Ada fitur baru atau cara kerja berubah | 1.4.2 → 1.5.0: tombol baru di tab Chat |
| PATCH | Perbaikan bug, teks, atau tampilan kecil | 1.4.2 → 1.4.3: pesan kesalahan diperjelas |

- Pilih tingkat tertinggi yang cocok. Angka di kanannya kembali ke 0.
- Satu PR menaikkan versi satu kali. Revisi di PR yang sama tidak menaikkannya lagi.
- Nomor Mac dan Windows tidak harus sama. Perubahan yang diterapkan ke versi lain memakai nomor berikutnya milik versi itu.
- Nomor yang sudah masuk `main` tidak dipakai ulang atau diubah.
- Perubahan yang hanya menyentuh dokumentasi tidak menaikkan versi.

Setiap versi baru wajib punya satu baris di tabel yang sesuai di `CHANGELOG.md`, di paling atas, dengan deskripsi satu kalimat dari sudut pandang pengguna.

## Git

- Jangan push ke `main` dan jangan me-merge PR. Pemilik repo yang mereview dan me-merge.
- Nama branch: `mac/<topik>` atau `windows/<topik>`.
- Judul PR: `[Mac 1.1.0] Deskripsi singkat` atau `[Windows 1.0.1] Deskripsi singkat`.
- Buka PR hanya setelah perubahan lolos uji.

## Uji

Folder `tests/` hanya disimpan di komputer pemilik repo dan tidak diunggah ke `main` atau PR. Jalankan `tests/jalankan.sh mac` atau `tests/jalankan.sh windows` untuk menguji commit saat ini di mesin GitHub; skrip itu memakai branch sementara dan menghapusnya sendiri.
