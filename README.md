# ✳ Claude Rewrite & Chat untuk Figma

Plugin Figma untuk menulis ulang teks desain dan mengobrol dengan Claude tentang frame atau layer yang sedang dipilih. Plugin memakai Claude Code di komputer Anda dengan akun langganan Claude Anda sendiri, jadi tidak perlu API key.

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
| Mac, atau Windows 10/11 | Linux belum didukung |
| [Figma desktop](https://www.figma.com/downloads/) | Diperlukan untuk mengimpor plugin Development |
| [Claude Code](https://code.claude.com/docs/en/setup) versi terbaru | Sudah login dengan akun Anda |
| Langganan Claude | Paket yang mencakup Claude Code, misalnya Pro atau Max |
| Python 3 | **Mac:** dari Command Line Tools Apple; pemasang membuka jendelanya jika belum ada. **Windows:** `winget install --id Python.Python.3.13 -e` |

## Pemasangan

Di Mac, jalankan perintahnya di **Terminal**. Di Windows, pakai **PowerShell** (bukan Command Prompt), tanpa perlu Run as administrator.

**1. Siapkan Claude Code.** Lewati jika sudah terpasang dan sudah login.

Mac:

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Windows:

```powershell
irm https://claude.ai/install.ps1 | iex
```

Buka jendela baru, lalu login.

Mac:

```bash
claude auth login
```

Windows:

```powershell
& "$HOME\.local\bin\claude.exe" auth login
```

**2. Pasang plugin.**

Mac:

```bash
curl -fsSL https://raw.githubusercontent.com/ww-agussaputra/plugin-figma-rewrite-and-chat-with-claude-code/main/mac/setup.sh | bash
```

Windows:

```powershell
irm https://raw.githubusercontent.com/ww-agussaputra/plugin-figma-rewrite-and-chat-with-claude-code/main/windows/setup.ps1 | iex
```

Perintah ini mengunduh plugin ke folder `claude-rewrite-chat` di folder pengguna Anda dan memasang program penghubung. Anda bisa membaca [mac/setup.sh](mac/setup.sh) atau [windows/setup.ps1](windows/setup.ps1) dulu sebelum menjalankannya.

**3. Impor ke Figma.** Langkah ini cukup sekali dan hanya bisa dilakukan dari aplikasi Figma. Buka sebuah file desain, pilih **Plugins → Development → Import plugin from manifest…**, lalu pilih `manifest.json` yang ditampilkan di Finder atau File Explorer.

Jangan memindahkan folder `claude-rewrite-chat` setelahnya, karena Figma membaca plugin dari sana.

## Cara pakai

Jalankan **✳ Claude Rewrite & Chat** dari menu **Plugins → Development**.

- **Rewrite:** pilih teks atau frame, tulis permintaan, lalu klik **Tulis ulang**.
- **Chat:** pilih frame atau layer, lalu kirim pesan. Baris di atas kotak pesan menunjukkan konteks yang aktif.
- **Desain berubah:** lepas pilihan, pilih lagi, lalu kirim pesan agar Claude membaca versi terbaru.
- **Chat baru:** menghapus konteks percakapan sebelumnya.

Batas chat: 5 pilihan dan sekitar 20.000 karakter teks layer per pesan. Halaman yang sangat panjang diperkecil, jadi sebaiknya pilih per bagian.

## Memperbarui

Jalankan lagi perintah pada langkah 2, lalu tutup dan buka ulang plugin di Figma. Perubahan yang Anda buat sendiri di folder `claude-rewrite-chat` akan tertimpa.

## Melepas

Mac:

```bash
zsh ~/claude-rewrite-chat/uninstall.command && rm -rf ~/claude-rewrite-chat
```

Windows:

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\claude-rewrite-chat\uninstall.ps1"; Remove-Item "$HOME\claude-rewrite-chat" -Recurse -Force
```

Setelah itu, hapus plugin dari menu **Plugins → Development** di Figma.

## Cara kerja dan privasi

```
Plugin Figma → penghubung di localhost:4747 → Claude Code → akun Claude Anda
```

- Penghubung hanya menerima koneksi dari komputer yang sama.
- **Mac:** macOS menyalakan penghubung hanya saat plugin memanggilnya. **Windows:** penghubung menyala di latar belakang sejak Anda login ke Windows, dan terlihat sebagai `pythonw.exe` di Task Manager.
- Setiap orang memakai login Claude Code di komputernya sendiri. Repo ini tidak menyimpan akun, token, atau API key.
- Penghubung mengabaikan `ANTHROPIC_API_KEY` dan `ANTHROPIC_AUTH_TOKEN`.
- Teks yang ditulis ulang, pesan chat, serta gambar dan teks dari pilihan Anda dikirim ke Claude. Pastikan desainnya boleh dibagikan ke layanan tersebut.
- Riwayat chat disimpan di komputer Anda oleh Figma dan Claude Code.

## Jika ada masalah

| Pesan | Solusi |
|---|---|
| Program penghubung tidak bisa dihubungi | Jalankan lagi perintah pemasangan |
| Claude Code tidak ditemukan | Pasang Claude Code, lalu jalankan lagi perintah pemasangan |
| Claude Code gagal, belum login | Jalankan `claude auth login` |
| BELUM TERPASANG: … | Ikuti petunjuk di pesan itu, lalu ulangi perintah pemasangan |
| Port 4747 masih dipakai | Tutup program yang memakai port itu, termasuk `start.command` |

## Pengembangan

Versi Mac dan Windows terpisah penuh dan punya nomor versi sendiri. Lihat [CHANGELOG.md](CHANGELOG.md) untuk riwayatnya dan [CLAUDE.md](CLAUDE.md) untuk aturannya.

```
mac/                semua file versi Mac
  VERSION             nomor versi Mac
  setup.sh            mengunduh dan memasang dari GitHub
  install.command     memasang penghubung dari folder ini
  uninstall.command   melepas penghubung
  start.command       menjalankan penghubung di Terminal untuk melihat log
  plugin/             kode plugin Figma
  penghubung/         server lokal antara plugin dan Claude Code
windows/            semua file versi Windows
  VERSION             nomor versi Windows
  setup.ps1           mengunduh dan memasang dari GitHub
  install.ps1         memasang penghubung dari folder ini
  uninstall.ps1       melepas penghubung
  plugin/             kode plugin Figma
  penghubung/         server lokal antara plugin dan Claude Code
tests/              uji otomatis, dijalankan GitHub Actions saat file terkait berubah
CHANGELOG.md        riwayat versi Mac dan Windows
CLAUDE.md           aturan pengembangan dan penomoran versi
```

```bash
git clone https://github.com/ww-agussaputra/plugin-figma-rewrite-and-chat-with-claude-code.git
cd plugin-figma-rewrite-and-chat-with-claude-code
./mac/install.command
```

Di Windows, ganti baris terakhir dengan `powershell -ExecutionPolicy Bypass -File windows\install.ps1`.

Setelah mengubah `server.py`, jalankan pemasang itu lagi. Perubahan di folder `plugin/` cukup dimuat dengan membuka ulang plugin.

Untuk melihat log di Mac, jalankan `./mac/uninstall.command`, lalu `./mac/start.command`. Modelnya bisa diganti di mode ini, misalnya `LOCALIZATION_MODEL=opus ./mac/start.command`. Di Windows, jalankan `windows\uninstall.ps1`, lalu `python windows\penghubung\server.py`.
