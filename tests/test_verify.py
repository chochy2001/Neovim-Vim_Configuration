"""Guard against treating Neovim diagnostics as a successful suite."""

import subprocess
import unittest

from scripts.verify import passed


class NeovimOutputTests(unittest.TestCase):
    summary = r"RESULT integration: 0 failures"

    def test_error_immediately_after_print_fails(self):
        result = subprocess.CompletedProcess(
            [], 0, b"PASS editor actionError in command line:\n"
            b"vim.schedule callback: failing autocmd\nRESULT integration: 0 failures"
        )
        self.assertFalse(passed(result, self.summary))

    def test_signal_after_summary_fails(self):
        result = subprocess.CompletedProcess(
            [], 0, b"RESULT integration: 0 failures\nNvim: Caught deadly signal 'SIGHUP'"
        )
        self.assertFalse(passed(result, self.summary))

    def test_main_loop_errors_fail_even_with_a_summary(self):
        for error in (
            b"vim.schedule callback: boom",
            b"Error executing luv callback: boom",
            b"Lua callback:\nboom",
            b'Error in User Autocommands for "Boom":',
            b"E492: Not an editor command",
            b"NVIM_TEST_STARTUP_ERROR: boom",
        ):
            with self.subTest(error=error):
                result = subprocess.CompletedProcess(
                    [], 0, b"PASS step 1" + error + b"\nRESULT integration: 0 failures"
                )
                self.assertFalse(passed(result, self.summary))

    def test_clean_summary_passes(self):
        result = subprocess.CompletedProcess(
            [], 0, b"PASS editor actionRESULT integration: 0 failures"
        )
        self.assertTrue(passed(result, self.summary))
