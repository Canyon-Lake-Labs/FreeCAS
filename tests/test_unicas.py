"""UniCAS tests. Run: python3 -m unittest discover -s tests   (from ~/unicas)"""
import io, os, sys, tempfile, unittest, contextlib

T = tempfile.mkdtemp(prefix="unicas_t_")
for k, d in (("UNICAS_ROOT", "c"), ("UNICAS_ROOT_D", "d"), ("UNICAS_ROOT_E", "e")):
    os.environ[k] = os.path.join(T, d); os.makedirs(os.environ[k])
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "shell"))
import unicas as F, layout, fcl, fccmd, fcr, core, extra
F.CMDS.update(extra.EXTRA)


def run(line):
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):
        F.run_line(line)
    return buf.getvalue()


class Shell(unittest.TestCase):
    @classmethod
    def setUpClass(cls): layout.ensure()

    def test_end_to_end(self):
        run("MD C:\\TEMP\\E2E"); run("CD C:\\TEMP\\E2E")
        run("ECHO hello world> note.txt")
        self.assertIn("hello world", run("TYPE note.txt"))
        run("ECHO PRINT 6 * 7> p.fcl")
        self.assertIn("42", run("FCLRUN p.fcl"))
        run("CD C:\\")

    def test_default_tree(self):
        for d in ("UNICAS\\SYSTEM", "UNICAS\\BIN", "USERS\\ADMINISTRATOR\\DOCUMENTS", "TEMP", "RECYCLE"):
            self.assertTrue(os.path.isdir(F.resolve("C:\\" + d)), d)
        self.assertTrue(os.path.isdir(F.resolve("D:\\")))

    def test_chain_and_case(self):
        self.assertIn("a", run("ECHO a & ECHO b"))
        self.assertTrue(F.resolve("c:\\unicas\\system"))

    def test_path_confined(self):
        p = F.resolve("C:\\..\\..\\..\\etc\\passwd")
        self.assertTrue(p is None or p.startswith(os.environ["UNICAS_ROOT"]))


class Fcl(unittest.TestCase):
    def test_run(self):
        o = []; vm = fcl.run_source("LET x = 2\nFOR i = 1 TO 3\nLET x = x * 2\nENDFOR\nPRINT x", "t", o.append)
        self.assertIn("16", "".join(o))

    def test_error(self):
        with self.assertRaises(fcl.FCLError): fcl.run_source("PRINT nope(", "t", lambda s: None)


class Pack(unittest.TestCase):
    def test_install_remove(self):
        src = os.path.join(T, "pk"); os.makedirs(src)
        open(os.path.join(src, "main.fcl"), "w").write('PRINT "hi"\n')
        import json
        json.dump({"name": "TESTPK", "version": "1.0", "entry": "main.fcl", "description": "t"}, open(os.path.join(src, "manifest.json"), "w"))
        out = os.path.join(T, "t.fca"); fccmd.pack(src, out)
        fccmd.install(out)
        self.assertIn("TESTPK", fcr.get("Packages", {}))
        self.assertTrue(fccmd.uninstall("TESTPK"))
        self.assertNotIn("TESTPK", fcr.get("Packages", {}))


class Perms(unittest.TestCase):
    def test_standard_user_denied(self):
        core.USERS.current = "USER"
        try: self.assertFalse(core.USERS.can_write(F.resolve("C:\\UNICAS\\SYSTEM")))
        finally: core.USERS.current = "ADMINISTRATOR"


if __name__ == "__main__": unittest.main()
