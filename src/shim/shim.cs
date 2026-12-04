// Tiny exe shim. Copy as <name>.exe next to <name>.shim, whose first line is the
// full path of the real program. Runs it with the same arguments in the same
// console, passes Ctrl-C through (the child handles it, the shim just waits), and
// returns the child's exit code. GUI targets (e.g. gvim) are started without waiting.
using System;
using System.Diagnostics;
using System.IO;

static class Shim
{
    static int Main()
    {
        string self = Process.GetCurrentProcess().MainModule.FileName;
        string shimFile = Path.ChangeExtension(self, ".shim");
        if (!File.Exists(shimFile))
        {
            Console.Error.WriteLine("shim: missing " + shimFile);
            return 1;
        }
        string target = File.ReadAllLines(shimFile)[0].Trim().Trim('"');

        var psi = new ProcessStartInfo(target, RawArgs()) { UseShellExecute = false };
        bool gui = IsGuiApp(target);

        // Ignore Ctrl-C/Ctrl-Break ourselves; the child (same console) still gets it.
        Console.CancelKeyPress += (s, e) => e.Cancel = true;

        using (var p = Process.Start(psi))
        {
            if (gui) return 0;
            p.WaitForExit();
            return p.ExitCode;
        }
    }

    // Everything after argv[0] in the original command line, quoting untouched.
    static string RawArgs()
    {
        string cl = Environment.CommandLine;
        int i = 0;
        if (cl.Length > 0 && cl[0] == '"')
        {
            i = cl.IndexOf('"', 1);
            i = i < 0 ? cl.Length : i + 1;
        }
        else
        {
            while (i < cl.Length && cl[i] != ' ' && cl[i] != '\t') i++;
        }
        while (i < cl.Length && (cl[i] == ' ' || cl[i] == '\t')) i++;
        return cl.Substring(i);
    }

    // PE optional header Subsystem: 2 = Windows GUI, 3 = console.
    static bool IsGuiApp(string path)
    {
        try
        {
            using (var r = new BinaryReader(File.OpenRead(path)))
            {
                r.BaseStream.Seek(0x3C, SeekOrigin.Begin);
                int peOffset = r.ReadInt32();
                r.BaseStream.Seek(peOffset + 4 + 20 + 68, SeekOrigin.Begin);
                return r.ReadUInt16() == 2;
            }
        }
        catch { return false; }
    }
}
