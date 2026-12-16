import pathlib
import re
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent


class SecurityAndDomainInvariantsTests(unittest.TestCase):
    def test_no_unredacted_logging_in_lib(self) -> None:
        lib_dir = ROOT / "lib"
        for dart_file in lib_dir.rglob("*.dart"):
            if dart_file.name.endswith(".g.dart"):
                continue
            text = dart_file.read_text(encoding="utf-8")
            self.assertIsNone(
                re.search(r"\b(print|debugPrint)\s*\(", text),
                f"Avoid print/debugPrint in {dart_file}",
            )

    def test_engines_do_not_use_double_for_money(self) -> None:
        engines_dir = ROOT / "lib" / "domain" / "engines"
        for dart_file in engines_dir.rglob("*.dart"):
            text = dart_file.read_text(encoding="utf-8")
            self.assertNotIn("double ", text, f"Found double in {dart_file}")
            self.assertNotIn("toDouble(", text, f"Found toDouble in {dart_file}")

    def test_ios_info_plist_has_scheme_and_bgtask(self) -> None:
        plist = (ROOT / "ios" / "Runner" / "Info.plist").read_text(encoding="utf-8")
        self.assertIn("smsworkbench", plist)
        self.assertIn("BGTaskSchedulerPermittedIdentifiers", plist)


if __name__ == "__main__":
    unittest.main()
