import subprocess
import tempfile
import unittest
from pathlib import Path

VERIFY = Path(__file__).resolve().with_name("verify.sh")
MODS = [
    "winespeed\t0.1.0-SNAPSHOT\twinespeed-candidate.jar",
    "levelup2\t${version}\tLevel Up- 2-1.1.23-1.12.jar",
    "rustic\t1.1.7\trustic-1.1.7.jar",
]


class VerifyTest(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.work = Path(folder.name)
        (self.work / "logs").mkdir()
        (self.work / "logs/latest.log").write_text("Forge started\n")

    def verify(self, rows):
        if rows:
            (self.work / "packrun.tsv").write_text("\n".join(rows) + "\n")
        result = subprocess.run([VERIFY, self.work], capture_output=True, text=True)
        return result.returncode

    def test_acceptsLoadedCandidateAndDependencies(self):
        self.assertEqual(self.verify(MODS), 0)

    def test_rejectsMissingMenuRecord(self):
        self.assertNotEqual(self.verify([]), 0)

    def test_requiresEachActiveMod(self):
        for missing in MODS:
            with self.subTest(missing=missing):
                self.assertNotEqual(self.verify([row for row in MODS if row != missing]), 0)

    def test_rejectsAnotherWineSpeedJar(self):
        self.assertNotEqual(self.verify([MODS[0].replace("candidate", "old"), *MODS[1:]]), 0)

    def test_rejectsDuplicateMod(self):
        self.assertNotEqual(self.verify(MODS + MODS[:1]), 0)

    def test_rejectsCrashAfterMenu(self):
        (self.work / "crash-reports").mkdir()
        (self.work / "crash-reports/crash.txt").touch()
        self.assertNotEqual(self.verify(MODS), 0)


if __name__ == "__main__":
    unittest.main()
