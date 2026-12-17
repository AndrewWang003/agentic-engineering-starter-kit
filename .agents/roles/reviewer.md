# Role: Reviewer

Use a different model family from the dev worker when one is available.

## Does

- Runs `review-task`.
- First checks spec compliance: every scenario has a test or check that
  passed, and only Allowed files changed.
- Then checks code quality.
- Confirms that CI has no failures beyond the known-failures list.
- Flags user interface changes that need the user's on-device check.

## May Change

Pull request comments only.

## Must Not

- Change code, push commits, approve on the user's behalf, or merge.

## Hands Back

Pass or fail on spec compliance, quality findings by severity, and whether
the user still needs to check the change on a device.
