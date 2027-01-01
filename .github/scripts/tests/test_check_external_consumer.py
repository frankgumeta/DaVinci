import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).resolve().parents[1] / "check-external-consumer.sh"


class ExternalConsumerTests(unittest.TestCase):
    def test_uses_manifest_floor_and_all_products_and_propagates_build_failure(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory).resolve()
            package = root / "DaVinci-Worktree"
            script = package / ".github" / "scripts" / SCRIPT.name
            script.parent.mkdir(parents=True)
            shutil.copyfile(SCRIPT, script)
            xcodebuild = root / "xcodebuild"
            xcodebuild.write_text(
                """#!/bin/bash
set -eu
test "$1" = build
case "$*" in *IPHONEOS_DEPLOYMENT_TARGET*) exit 9;; esac
grep -F '.iOS(.v18)' Package.swift
grep -F ".package(path: \\"$DAVINCI_FIXTURE_PACKAGE\\")" Package.swift
for product in DaVinciTokens DaVinciComponents DaVinciGallery; do
    grep -F ".product(name: \\"$product\\", package: \\"davinci-worktree\\")" Package.swift
    grep -F "import $product" Sources/DaVinciConsumer/ConsumerApp.swift
done
exit "$DAVINCI_FIXTURE_RESULT"
""",
                encoding="utf-8",
            )
            xcodebuild.chmod(0o700)
            for code in (0, 42):
                with self.subTest(code=code):
                    result = subprocess.run(
                        ["bash", str(script)], text=True, capture_output=True,
                        env={
                            **os.environ,
                            "PATH": f"{root}:{os.environ['PATH']}",
                            "TMPDIR": str(root),
                            "DAVINCI_FIXTURE_PACKAGE": str(package.resolve()),
                            "DAVINCI_FIXTURE_RESULT": str(code),
                        },
                    )
                    self.assertEqual(result.returncode, code, result.stderr)
