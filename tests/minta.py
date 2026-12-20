"""Kirim permintaan seperti plugin Figma, lalu pastikan jawabannya berisi teks yang diharapkan."""
import json
import sys
import urllib.error
import urllib.request

path, expected = sys.argv[1], sys.argv[2].encode().decode("unicode_escape")
body = {
    "/rewrite": {"prompt": "Tulis ulang", "items": [{"layer": "Tombol", "text": "café"}]},
    # Gambar besar memastikan data yang jauh melebihi buffer pipa tetap sampai.
    "/chat": {"session": None, "message": "café", "selection": ["Checkout"],
              "attachments": [{"name": "Checkout", "image": "A" * 4_000_000, "texts": []}]},
}[path]
request = urllib.request.Request(
    "http://localhost:4747" + path, json.dumps(body).encode(),
    {"Origin": "null", "X-Figma-Localization": "1", "Content-Type": "application/json"})
try:
    reply = urllib.request.urlopen(request, timeout=60).read()
except urllib.error.HTTPError as error:
    reply = error.read()
reply = reply.decode("utf-8")
print(ascii(reply[:600]))
sys.exit(0 if expected in reply else "Jawaban tidak sesuai, seharusnya berisi: " + ascii(expected))
