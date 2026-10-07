using System;
using System.Diagnostics;

class Program {
    static void Main() {
        var procs = Process.GetProcessesByName("python");
        foreach (var p in procs) {
            try {
                string path = p.MainModule.FileName;
                if (path.Contains("sybase", StringComparison.OrdinalIgnoreCase)) {
                    Console.WriteLine($"PID={p.Id} StartTime={p.StartTime} Path={path}");
                }
            } catch { }
        }
    }
}
