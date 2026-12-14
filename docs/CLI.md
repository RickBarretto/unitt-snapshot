Command line
============

Load `snapshot` by adding `plugins: ["snapshot"]` to `config.art`.

Run `unitt` from the project root to check snapshots. Set `UNITT_SNAPSHOT_DIR`
to a project-relative directory if you want to override `specs/snapshots`.

~~~~ sh
unitt --output full
snapshot update --file specs/html.spec.art
snapshot update --file specs/html.spec.art --case CASE_ID
~~~~

The update launcher uses a POSIX shell. The update command forwards Unitt
options and returns its exit status. Only snapshot calls executed by the
selected tests can write files. When updating a custom directory, specify the
same directory when checking the snapshots.

Updates use hard links for per-file locks and a same-directory rename for
publication. Use a filesystem that supports both. A collision fails the
assertion. After an interrupted run, verify that every writer has stopped
before removing its `.unitt-snapshot-lock-*` and `.unitt-snapshot-stage-*`
files. A filename has one owner even when its specs run sequentially.
