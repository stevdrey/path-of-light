"""Regression tests for Godot diagnostic classification in the practice runner."""

import unittest

from src.tests.run_player_setup_checks import failure_diagnostics


TEARDOWN = b"ERROR: 2 resources still in use at exit (run with --verbose for details)."


class PracticeRunnerDiagnosticsTests(unittest.TestCase):
    def test_only_two_levels_stderr_allows_exact_teardown_line(self):
        self.assertEqual(failure_diagnostics("two_levels", b"PASS: reached level two", TEARDOWN), [])
        self.assertEqual(failure_diagnostics("player_setup", b"PASS: practice", TEARDOWN), [TEARDOWN.decode()])
        self.assertEqual(failure_diagnostics("two_levels", TEARDOWN, b""), [TEARDOWN.decode()])

    def test_other_engine_errors_remain_fatal(self):
        for line in (b"ERROR: missing resource", TEARDOWN + b" Unexpected state"):
            with self.subTest(line=line):
                self.assertEqual(failure_diagnostics("two_levels", b"", line), [line.decode()])

    def test_script_failures_remain_fatal_in_either_stream(self):
        for prefix in (b"SCRIPT ERROR: ", b"Parse Error: ", b"FAIL: "):
            line = prefix + TEARDOWN
            with self.subTest(prefix=prefix):
                self.assertEqual(failure_diagnostics("two_levels", line, b""), [line.decode()])
                self.assertEqual(failure_diagnostics("two_levels", b"", line), [line.decode()])
