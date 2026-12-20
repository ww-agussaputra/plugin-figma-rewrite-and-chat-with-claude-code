# ✳ Claude Rewrite & Chat untuk Figma

Plugin Figma untuk menulis ulang teks desain dan mengobrol dengan Claude tentang frame atau layer yang sedang dipilih. Plugin memakai Claude Code di Mac Anda dengan akun langganan Claude Anda sendiri, jadi tidak perlu API key.

> Proyek ini tidak resmi dan tidak berafiliasi dengan Anthropic atau Figma.

## Fitur

**Rewrite**
- Menulis ulang semua teks di frame atau layer yang dipilih sesuai permintaan Anda.
- Mengisi teks placeholder seperti Lorem ipsum sesuai konteks desain.
- Bisa mengganti teks langsung atau membuat duplikat di samping aslinya.

**Chat**
- Claude melihat gambar dan teks dari frame atau layer yang dipilih.
- Desain yang sama hanya dibaca sekali agar hemat kuota.
- Tanpa pilihan di kanvas, chat berjalan tanpa konteks desain.
- Claude bisa mencari informasi di web.

## Kebutuhan

| Kebutuhan | Keterangan |
|---|---|
| Mac | Windows dan Linux belum didukung |
| [Figma desktop](https://www.figma.com/downloads/) | Diperlukan untuk mengimpor plugin Development |
| [Claude Code](https://code.claude.com/docs/en/setup) versi terbaru | Sudah login dengan akun Anda |
| Langganan Claude | Paket yang mencakup Claude Code, misalnya Pro atau Max |
| Python 3 | Dari Command Line Tools Apple; pemasang membuka jendelanya jika belum ada |

## Pemasangan

**1. Siapkan Claude Code.** Lewati jika sudah terpasang dan sudah login.

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Buka jendela Terminal baru, lalu login:

```bash
claude auth login
```

**2. Pasang plugin.**

```bash
curl -fsSL https://raw.githubusercontent.com/ww-agussaputra/plugin-figma-rewrite-and-chat-with-claude-code/main/setup.sh | bash
```

Perintah ini mengunduh plugin ke `~/claude-rewrite-chat` dan memasang program penghubung. Anda bisa membaca [setup.sh](setup.sh) dulu sebelum menjalankannya.

**3. Impor ke Figma.** Langkah ini cukup sekali dan hanya bisa dilakukan dari aplikasi Figma. Buka sebuah file desain, pilih **Plugins → Development → Import plugin from manifest…**, lalu pilih `manifest.json` yang ditampilkan di Finder.

Jangan memindahkan folder `~/claude-rewrite-chat` setelahnya, karena Figma membaca plugin dari sana.

## Cara pakai

Jalankan **✳ Claude Rewrite & Chat** dari menu **Plugins → Development**.

- **Rewrite:** pilih teks atau frame, tulis permintaan, lalu klik **Tulis ulang**.
- **Chat:** pilih frame atau layer, lalu kirim pesan. Baris di atas kotak pesan menunjukkan konteks yang aktif.
- **Desain berubah:** lepas pilihan, pilih lagi, lalu kirim pesan agar Claude membaca versi terbaru.
- **Chat baru:** menghapus konteks percakapan sebelumnya.

Batas chat: 5 pilihan dan sekitar 20.000 karakter teks layer per pesan. Halaman yang sangat panjang diperkecil, jadi sebaiknya pilih per bagian.

## Memperbarui

Jalankan lagi perintah pada langkah 2, lalu tutup dan buka ulang plugin di Figma. Perubahan yang Anda buat sendiri di `~/claude-rewrite-chat` akan tertimpa.

## Melepas

```bash
zsh ~/claude-rewrite-chat/uninstall.command && rm -rf ~/claude-rewrite-chat
```

Setelah itu, hapus plugin dari menu **Plugins → Development** di Figma.

## Cara kerja dan privasi

```
Plugin Figma → penghubung di localhost:4747 → Claude Code → akun Claude Anda
```

- Penghubung hanya menerima koneksi dari Mac yang sama. macOS menyalakannya saat plugin memanggilnya.
- Setiap orang memakai login Claude Code di Mac-nya sendiri. Repo ini tidak menyimpan akun, token, atau API key.
- Penghubung mengabaikan `ANTHROPIC_API_KEY` dan `ANTHROPIC_AUTH_TOKEN`.
- Teks yang ditulis ulang, pesan chat, serta gambar dan teks dari pilihan Anda dikirim ke Claude. Pastikan desainnya boleh dibagikan ke layanan tersebut.
- Riwayat chat disimpan di Mac Anda oleh Figma dan Claude Code.

## Jika ada masalah

| Pesan | Solusi |
|---|---|
| Program penghubung tidak bisa dihubungi | Jalankan lagi perintah pemasangan |
| Claude Code tidak ditemukan | Pasang Claude Code, lalu jalankan lagi perintah pemasangan |
| Claude Code gagal, belum login | Jalankan `claude auth login` |
| BELUM TERPASANG: … | Ikuti petunjuk di pesan itu, lalu ulangi perintah pemasangan |
| Port 4747 masih dipakai | Tutup program yang memakai port itu, termasuk `start.command` |

## Pengembangan

```
setup.sh            mengunduh dan memasang dari GitHub
install.command     memasang penghubung dari folder ini
uninstall.command   melepas penghubung
plugin/             kode plugin Figma (code.js, ui.html, manifest.json)
penghubung/         server lokal antara plugin dan Claude Code
```

```bash
git clone https://github.com/ww-agussaputra/plugin-figma-rewrite-and-chat-with-claude-code.git
cd plugin-figma-rewrite-and-chat-with-claude-code
./install.command
```

Setelah mengubah `penghubung/server.py`, jalankan `./install.command` lagi. Perubahan di `plugin/` cukup dimuat dengan membuka ulang plugin.

Untuk melihat log, jalankan `./uninstall.command`, lalu `./penghubung/start.command`. Modelnya bisa diganti di mode ini, misalnya `LOCALIZATION_MODEL=opus ./penghubung/start.command`.
