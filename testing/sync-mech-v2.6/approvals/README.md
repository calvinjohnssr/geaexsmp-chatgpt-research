# Approvals registry (F-D16, binding half — v2.2; F-D23 strictness — v2.3; F-D25 byte-exact parsing — v2.4)

This directory is the machine-checkable approvals registry for the
preview sync. It exists because v2.1 only *format-checked* the
`approval_ref` dispatch input: any well-formed string passed, bound
to no record at all (the open half of F-D16, OBSERVATION in v2.1,
HIGH-adjacent in ChatGPT's v2.1 verification disposition). v2.2
bound the reference to an entry here; v2.3 hardened how the entry
is located and read, after ChatGPT's adversarial execution of
v2.2 (MSG-2026-0024) passed three crafted entries through the
v2.2 gate: a duplicate `status:` field (first-match parsing read
ACTIVE and never saw the REVOKED line after it), a
whitespace-only approver, and a reference whose path escaped this
directory. See "Strictness (F-D23)" below.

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

## Strictness (F-D23, v2.3)

The entry is a small file, so the sync reads it under a strict
grammar — no field can hide behind another:

- **Containment first.** The entry's path is canonicalized
  (`realpath -e`, all symlinks resolved) and must lie **strictly
  inside** this directory's canonical path. A reference containing
  parent segments that resolves outside the registry is refused
  before the file is read, and an entry that is itself a **symlink
  is refused outright** — registry entries are plain files
  committed in the repo.
- **Exactly four fields, each exactly once.** `record`,
  `approved_sha`, `approver`, `status`. A duplicate field fails
  the gate (the first value never shadows a second), an unknown
  field fails it, a missing field fails it, and a line that is
  not a `key: value` field (blank lines and `#` comments aside)
  fails it.
- **Values are whitespace-trimmed** (spaces and tabs, both ends)
  before any comparison. An approver that is only whitespace is
  an anonymous approval and fails, exactly like an absent one.

## Byte-exact parsing (F-D25, v2.4)

v2.3's strict grammar ran on lines produced by bash `read`, and
bash `read` silently **deletes NUL bytes** — so the grammar
judged a NUL-normalized rendering of the entry, not its bytes.
The publisher-side CG-V23 evaluation confirmed the differential
against v2.3: a status of `ACT\0IVE` passed as `ACTIVE`; a
field key `stat\0us` passed as `status`; and an `approved_sha`
with a NUL embedded so that deleting it yields exactly the
dispatched SHA passed as naming that SHA — the SHA never
appears as contiguous bytes in such an entry. (The deletion
cannot flip a value whose NUL-deleted form differs — `REVOKED`
stays refused — and planting a byte-dirty entry takes a repo
writer, the same trust position as planting a clean forged
entry. What broke is the receipt's evidentiary property: the
sync printed "registry entry verified" over bytes that do not
literally contain the approval, and a strict consumer of the
same receipt rejects what the sync accepted.)

v2.4 therefore parses the entry **byte-exactly** (a Python
parser over the raw bytes):

- **Byte gate first.** Any byte outside {TAB, LF, printable
  ASCII} refuses the entry before the grammar runs — NULs,
  other control bytes, CR (a CRLF line ending is refused, not
  stripped; entries are Unix files in git), and non-ASCII.
- **The F-D23 grammar, on the un-normalized text.** Exactly the
  four fields, each exactly once; unknown or malformed lines
  fail; values trimmed of spaces/tabs. Nothing is normalized
  before it is judged.

## Local validation vs. authoritative approval

Passing this gate proves one thing only: *a registry entry exists
here, in valid form, naming this reference, this SHA, an ACTIVE
status, and a named approver.* That is **local validation of a
receipt**. It is not, by itself, an authoritative approval: the
authority remains the record the entry names — the `LEDGER.md`
entry in `calvinjohnssr/geaexsmp-ai-collaboration`, or the Austin
decision record. If an entry and that record disagree, the record
governs and the entry is wrong, however cleanly it parses.

## Revocation

Set `status:` to `REVOKED` (and commit) — every later dispatch
naming that reference fails at the gate. Do not delete entries:
the registry is an audit trail.

## What this does NOT do

The registry does not replace the ledger, and a registry entry is
not itself an approval — it is the receipt the sync can verify
without secrets or a private-repo token. If an entry and the ledger
disagree, the ledger governs and the entry is wrong; fix the entry.
