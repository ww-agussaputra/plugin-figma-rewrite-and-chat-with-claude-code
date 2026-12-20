// Pengganti claude.exe untuk uji otomatis, karena mesin uji tidak punya akun Claude.
// Memeriksa bahwa argumen dan masukan dari server.py tiba utuh di Windows.
using System;
using System.IO;
using System.Linq;
using System.Text;

static class Program {
  static int Main(string[] args) {
    var output = new StreamWriter(Console.OpenStandardOutput(), new UTF8Encoding(false));
    output.AutoFlush = true;
    if (args.Contains("--help")) { output.WriteLine("--safe-mode --system-prompt-snapshot"); return 0; }
    if (args.Contains("auth")) return File.Exists(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "belum-login")) ? 1 : 0;

    string input = new StreamReader(Console.OpenStandardInput(), Encoding.UTF8).ReadToEnd();
    string prompt = args[Array.IndexOf(args, "--system-prompt") + 1];
    if (args.Contains("--json-schema")) {
      bool ok = prompt.Contains("\n- ") && prompt.Contains("{name}, %s, atau {{count}}")
        && args[Array.IndexOf(args, "--json-schema") + 1].StartsWith("{\"type\": \"object\"") && input.Contains("caf\u00e9");
      output.WriteLine("{\"structured_output\":{\"results\":[{\"id\":0,\"text\":\"" + (ok ? "UTUH \u2713" : "RUSAK") + "\"}]}}");
    } else {
      bool ok = prompt.Contains("pilihan_aktif") && input.Contains("caf\u00e9") && input.Contains("\"type\": \"image\"");
      output.WriteLine("{\"type\":\"system\",\"subtype\":\"init\",\"session_id\":\"00000000-0000-0000-0000-000000000000\"}");
      output.WriteLine("{\"type\":\"stream_event\",\"event\":{\"delta\":{\"type\":\"text_delta\",\"text\":\"" + (ok ? "UTUH \u2713" : "RUSAK") + "\"}}}");
      output.WriteLine("{\"type\":\"result\",\"is_error\":false}");
    }
    return 0;
  }
}
