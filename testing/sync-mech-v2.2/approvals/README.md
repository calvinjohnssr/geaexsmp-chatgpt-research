# Approvals registry (F-D16, binding half — v2.2)

This directory is the machine-checkable approvals registry for the
preview sync. It exists because v2.1 only *format-checked* the
`approval_ref` dispatch input: any well-formed string passed, bound
to no record at all (the open half of F-D16, OBSERVATION in v2.1,
HIGH-adjacent in ChatGPT's v2.1 verification disposition).

## The authority chain

1. **The authority is the approval record itself**: an entry in
   `LEDGER.md` in `calvinjohnssr/geaexsmp-ai-collaboration` (the
   project's single ledger), or an Austin decision record. That
   record names the exact source SHA being approved and who approved
   it.
2. **Before dispatching**, a person with write access to the preview
   repo creates the registry entry for that record here:
   `approvals/<APPROVAL_REF>.approval`, a `key: value` file:

   ```
   record: MSG-2026-0000
   approved_sha: <the exact 40-char SHA the record approves>
   approver: <the human who approved>
   status: ACTIVE
   ```

   Creating the entry is a commit in the preview repo, made by an
   identified repo writer — the entry can always be audited back to
   the ledger record it names, and its creation is itself in git
   history.
3. **The sync verifies the entry before any fetch** and fails closed
   when: the entry does not exist (nonexistent reference), its
   `record:` line differs from the dispatched reference or its
   `approved_sha:` differs from the dispatched SHA (mismatched
   reference), its `status:` is not `ACTIVE` (revoked /
   unauthorized), or it names no approver.

## Revocation

Set `status:` to `REVOKED` (and commit) — every later dispatch
naming that reference fails at the gate. Do not delete entries:
the registry is an audit trail.

## What this does NOT do

The registry does not replace the ledger, and a registry entry is
not itself an approval — it is the receipt the sync can verify
without secrets or a private-repo token. If an entry and the ledger
disagree, the ledger governs and the entry is wrong; fix the entry.
