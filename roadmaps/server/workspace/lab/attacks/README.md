# Attack kit

One script per attack. Each reproduces a flaw against your own target, then
asserts it is blocked after your fix: exit 0 means blocked (good), non-zero
means the vulnerability is still present (fail the build).

`just attack` runs them all. On Windows it runs in PowerShell 7 and also picks up `*.ps1` attacks, which follow the same exit code contract. CI runs them on every push.

Example skeleton (`00-template.sh`):

```sh
#!/bin/sh
# Attack: <name>. Target: <your own service>. Asserts the flaw is blocked.
set -eu
BASE="${BASE:-http://localhost:8080}"
# ... send the crafted request ...
# exit 0 if the server correctly refused, exit 1 if the attack succeeded.
```

Never run these against anything you do not own.
