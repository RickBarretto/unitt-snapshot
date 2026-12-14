Snapshot API
============

`snapshot filename value` records one assertion inside the active Unitt case.
Select at most one format attribute.

| Call              | Value                                           | Stored contents                                                 |
| ----------------- | ----------------------------------------------- | --------------------------------------------------------------- |
| `snapshot`        | String                                          | Exact text, including whitespace and line endings               |
| `snapshot.json`   | JSON-compatible Arturo value                    | Pretty JSON with recursively sorted, case-sensitive object keys |
| `snapshot.art`    | Arturo value supported by `express.pretty.safe` | Pretty Arturo source in the supplied order                      |
| `snapshot.binary` | Binary                                          | Exact bytes                                                     |

The filename accepts forward-slash subdirectories. Use one owning call per
filename. Absolute paths, traversal, symbolic links and components beginning
with `.unitt-snapshot-` are rejected. Paths are resolved from the project
working directory at plugin load.

Each failure carries the filename in its assertion expression. Content
differences include expected and actual values, with byte counts and
hexadecimal bytes for binary mismatches.
