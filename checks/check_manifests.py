import json
import pathlib
import re
import unittest
import xml.etree.ElementTree as ET

ANDROID_NS = "{http://schemas.android.com/apk/res/android}"
ROOT = pathlib.Path(__file__).resolve().parent.parent


class ManifestContractTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        contract_path = ROOT / "checks" / "manifest_contract.json"
        cls.contract = json.loads(contract_path.read_text(encoding="utf-8"))
        cls.gradle_text = (ROOT / "android" / "app" / "build.gradle.kts").read_text(
            encoding="utf-8"
        )
        cls.main_tree = ET.parse(
            ROOT / "android" / "app" / "src" / "main" / "AndroidManifest.xml"
        )

    def test_main_manifest_security_and_components(self) -> None:
        root = self.main_tree.getroot()
        app_el = root.find("application")
        self.assertIsNotNone(app_el)
        self.assertEqual(app_el.attrib.get(f"{ANDROID_NS}allowBackup"), "false")
        self.assertEqual(app_el.attrib.get(f"{ANDROID_NS}fullBackupContent"), "false")

        activities = {
            a.attrib.get(f"{ANDROID_NS}name"): a.attrib.get(f"{ANDROID_NS}exported")
            for a in app_el.findall("activity")
        }
        for req in self.contract["shared"]["requiredActivities"]:
            self.assertEqual(activities.get(req["name"]), str(req["exported"]).lower())

        receivers = {
            r.attrib.get(f"{ANDROID_NS}name"): r.attrib.get(f"{ANDROID_NS}exported")
            for r in app_el.findall("receiver")
        }
        for req in self.contract["shared"]["requiredReceivers"]:
            self.assertEqual(receivers.get(req["name"]), str(req["exported"]).lower())

        schemes = [
            d.attrib.get(f"{ANDROID_NS}scheme")
            for d in app_el.findall(".//data")
            if f"{ANDROID_NS}scheme" in d.attrib
        ]
        self.assertIn(self.contract["shared"]["deepLinkScheme"], schemes)

    def test_flavor_manifests_and_gradle_contract(self) -> None:
        main_perms = {
            p.attrib.get(f"{ANDROID_NS}name")
            for p in self.main_tree.getroot().findall("uses-permission")
        }

        for flavor, cfg in self.contract["flavors"].items():
            manifest_path = (
                ROOT / "android" / "app" / "src" / flavor / "AndroidManifest.xml"
            )
            self.assertTrue(manifest_path.exists(), f"Missing manifest for {flavor}")
            tree = ET.parse(manifest_path)
            flavor_root = tree.getroot()
            flavor_perms = {
                p.attrib.get(f"{ANDROID_NS}name")
                for p in flavor_root.findall("uses-permission")
            } | main_perms

            for req_perm in cfg["requiredPermissions"]:
                self.assertIn(req_perm, flavor_perms, f"{flavor} missing {req_perm}")
            for forbid in cfg["forbiddenPermissions"]:
                self.assertNotIn(forbid, flavor_perms, f"{flavor} must not declare {forbid}")

            sms_receivers = [
                r
                for r in flavor_root.findall(".//receiver")
                if "SmsBroadcastReceiver" in r.attrib.get(f"{ANDROID_NS}name", "")
            ]
            expected_perm = cfg["smsReceiverProtectedBy"]
            if expected_perm is None:
                self.assertEqual(len(sms_receivers), 0)
            else:
                self.assertEqual(len(sms_receivers), 1)
                self.assertEqual(
                    sms_receivers[0].attrib.get(f"{ANDROID_NS}permission"),
                    expected_perm,
                )

            # Check gradle flavor block
            pattern = rf'create\("{re.escape(flavor)}"\)\s*\{{(.*?)\}}'
            match = re.search(pattern, self.gradle_text, flags=re.DOTALL)
            self.assertIsNotNone(match, f"Missing gradle flavor {flavor}")
            block = match.group(1)
            self.assertIn(f'applicationId = "{cfg["applicationId"]}"', block)
            self.assertIn(f'targetSdk = {cfg["targetSdk"]}', block)


if __name__ == "__main__":
    unittest.main()
