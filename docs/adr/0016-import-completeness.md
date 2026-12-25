# 0016. A batch is complete when the file is intact and readable

Status: Accepted · Date: 2026-12-25 · Refines [ADR-0015](0015-absent-revisions.md)

## Context and problem statement

Only a complete batch may hide records that the city removed. We need to decide what "complete" means. A `200` status
is not enough: it is sent before the content, so a download cut halfway still has it.

Checked on the live file on 2026-12-25: the server sends `Content-Length` and an MD5 checksum (`x-goog-hash`), and
both match the downloaded file.

## Considered options

- A. Check the HTTP status.
- B. Check the size, and the MD5 checksum when the server provides it.
- C. Check the structure: expected header, file read to the end, every `id_poursuite` readable.
- D. Refuse absences above a threshold (for example 2 % of records).
- E. Hide a record only when it is missing from two successive publications.

## Decision outcome

A, B and C. The city is responsible for the correctness of its content; we are responsible for receiving and reading it
intact. The site therefore follows what the city publishes, without a threshold to tune or a delay.

| Anomaly | New and changed records | Absences |
|---|---|---|
| Bad status, wrong or missing size, or wrong MD5 | Batch rejected, retried | None |
| MD5 header missing | Applied, warning logged | Applied if the other checks pass |
| Unexpected CSV header | Batch rejected, error reported | None |
| Unreadable `id_poursuite` | Applied | None |
| None | Applied | Applied |

Ingestion runs the checks and tells Registry whether the batch is complete. Each import logs the number of records it
hides.

## Consequences

- Good: no threshold, no manual confirmation, no extra state.
- Good: a mistake by the city is reversible; the records reappear when it publishes them again, without new alerts.
- Bad: if the city publishes an incomplete file, the missing records are hidden until it publishes a corrected one.
- Good: the MD5 header is specific to Google Cloud Storage; if it disappears, imports continue and the log shows it.
- Bad: without the MD5, a file altered but of the right size is no longer detected; HTTPS makes this unlikely.
