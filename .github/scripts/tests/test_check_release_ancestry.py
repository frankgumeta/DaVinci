import os
import subprocess
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).resolve().parents[1] / "check-release-ancestry.sh"


class ReleaseAncestryTests(unittest.TestCase):
    def test_accepts_main_and_its_history_but_rejects_unmerged_commits(self):
        with tempfile.TemporaryDirectory() as directory:
            environment = {
                **os.environ,
                "GIT_AUTHOR_NAME": "Fixture",
                "GIT_AUTHOR_EMAIL": "fixture@example.invalid",
                "GIT_COMMITTER_NAME": "Fixture",
                "GIT_COMMITTER_EMAIL": "fixture@example.invalid",
            }

            def git(*arguments, message=""):
                return subprocess.run(
                    ["git", *arguments], cwd=directory, env=environment,
                    input=message, text=True, capture_output=True, check=True,
                ).stdout.strip()

            git("init", "-q")
            tree = git("mktree")
            parent = git("commit-tree", tree, message="Parent")
            main = git("commit-tree", tree, "-p", parent, message="Main")
            ahead = git("commit-tree", tree, "-p", main, message="Unmerged descendant")
            side = git("commit-tree", tree, "-p", parent, message="Unmerged branch")
            git("update-ref", "refs/remotes/origin/main", main)

            for commit, expected in [(main, 0), (parent, 0), (ahead, 1), (side, 1)]:
                with self.subTest(commit=commit):
                    result = subprocess.run(
                        ["bash", str(SCRIPT), commit], cwd=directory,
                        text=True, capture_output=True,
                    )
                    self.assertEqual(result.returncode, expected, result.stderr)
