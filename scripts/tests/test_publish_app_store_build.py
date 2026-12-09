from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from publish_app_store_build import editable_version


class VersionAPI:
    def __init__(self, versions):
        self.versions = [{"id": version, "attributes": {"versionString": version, "appStoreState": state}} for version, state in versions]
        self.mutations = []

    def request(self, method, path, body=None):
        if method == "GET":
            return {"data": self.versions}
        self.mutations.append((method, path, body))
        return {"data": {"id": "new", "attributes": {**body["data"]["attributes"], "appStoreState": "PREPARE_FOR_SUBMISSION"}}}


class EditableVersionTests(unittest.TestCase):
    def test_new_version_requires_explicit_package_authorization(self):
        api = VersionAPI([("1.5.7", "READY_FOR_SALE")])
        with self.assertRaises(ValueError):
            editable_version(api, "app", "1.5.8")
        self.assertEqual(api.mutations, [])

    def test_authorized_creation_holds_public_release(self):
        api = VersionAPI([("1.5.7", "READY_FOR_SALE")])
        version = editable_version(api, "app", "1.5.8", True)
        self.assertEqual(version["attributes"]["releaseType"], "MANUAL")
        self.assertEqual(api.mutations[0][2]["data"]["relationships"]["app"]["data"]["id"], "app")

    def test_released_or_in_progress_version_is_never_modified(self):
        for state in ["READY_FOR_SALE", "WAITING_FOR_REVIEW", "IN_REVIEW", "PENDING_DEVELOPER_RELEASE"]:
            api = VersionAPI([("1.5.8", state)])
            with self.subTest(state=state), self.assertRaises(ValueError):
                editable_version(api, "app", "1.5.8", True)
            self.assertEqual(api.mutations, [])

    def test_existing_draft_is_reused_without_creating_a_duplicate(self):
        api = VersionAPI([("1.5.8", "PREPARE_FOR_SUBMISSION")])
        self.assertEqual(editable_version(api, "app", "1.5.8", True)["id"], "1.5.8")
        self.assertEqual(api.mutations, [])

    def test_another_pending_version_prevents_creation(self):
        api = VersionAPI([("1.5.8", "WAITING_FOR_REVIEW"), ("1.5.7", "READY_FOR_SALE")])
        with self.assertRaises(ValueError):
            editable_version(api, "app", "1.5.9", True)
        self.assertEqual(api.mutations, [])

    def test_version_order_is_numeric(self):
        api = VersionAPI([("1.5.10", "READY_FOR_SALE")])
        with self.assertRaises(ValueError):
            editable_version(api, "app", "1.5.9", True)
        self.assertEqual(api.mutations, [])


if __name__ == "__main__":
    unittest.main()
