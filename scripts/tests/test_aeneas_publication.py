"""Regression tests for the supported standalone publication layout."""
import json
from pathlib import Path
import runpy
import tempfile
import unittest

checker = runpy.run_path(str(Path(__file__).resolve().parents[2] /
                             "verification/check-aeneas-publication.py"))


class PublicationInputs(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.model = Path(tmp.name) / "model"
        self.proof = Path(tmp.name) / "proof"
        self.generated = self.model / "Generated/test-host"
        self.generated.mkdir(parents=True)
        self.proof.mkdir()
        for root in (self.model, self.proof):
            (root / "lean-toolchain").write_text("fixture")
            (root / "lake-manifest.json").write_text(json.dumps({"packages": [
                dict(name="aeneas", rev="fixed", url="fixture", subDir="lean")]}))
            (root / "Proof.lean").write_text("import Body")
        for root in (self.generated, self.proof):
            (root / "Body.lean").write_text("def body := 1")

    def test_flatten_only_selected_generated_directory(self):
        check = checker["check_modules"]
        check(self.model, self.proof, "test-host")
        for directory in (self.proof, self.model, self.generated):
            with self.subTest(directory=directory):
                with tempfile.TemporaryDirectory(dir=directory) as extra:
                    (Path(extra) / "Other.lean").write_text("def extra := 2")
                    with self.assertRaisesRegex(ValueError, "Unexpected Lean directory"):
                        check(self.model, self.proof, "test-host")

    def test_validate_requirements_before_translation(self):
        managed = self.model / "lakefile.toml"
        base = 'lean_lib=[]\n[[require]]\nname="aeneas"\npath="@AENEAS_BACKEND@"\n'
        managed.write_text(base)
        (self.proof / "lakefile.toml").write_text(
            'lean_lib=[]\n[[require]]\nname="aeneas"\nrev="fixed"\n'
            'git={url="fixture",subDir="lean"}\n')
        check = checker["check_lake"]
        check(self.model, self.proof, {"version": "fixed"})
        for changed in (base + '[[require]]\nname="other"\npath="../other"\n',
                        base.replace("@AENEAS_BACKEND@", "../other")):
            managed.write_text(changed)
            with self.assertRaisesRegex(ValueError, "managed Aeneas dependency"):
                check(self.model, self.proof, {"version": "fixed"})
