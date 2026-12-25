# Bug Repro Notes

- **Symptom:** What fails and where (exact error / unexpected behavior).
- **Repro command:** Exact command that reliably triggers the failure.
- **Observed failure (before fix):** Key error line / failing assertion.
- **Root cause:** `path/to/file:line` — why it actually happens.
- **Minimal fix:** Smallest change that fixes the cause (not just the symptom).
- **Verification (after fix):** Repro passes + affected suite green.
- **Regression test kept:** Yes (`path/to/test`) or No (why).
