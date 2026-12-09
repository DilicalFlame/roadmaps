#!/usr/bin/env pwsh
# Create ds/<name>/ from the template: <name>.h, <name>.c, test_<name>.c.
# The PowerShell twin of new-ds:
#   ./new-ds.ps1 darray
$ErrorActionPreference = 'Stop'
if ($args.Count -lt 1) { [Console]::Error.WriteLine('usage: ./new-ds.ps1 <name>  (lowercase letters, digits, underscores)'); exit 2 }
$name = [string] $args[0]
if ($name -cnotmatch '^[a-z_][a-z0-9_]*$') { [Console]::Error.WriteLine("bad name: $name"); exit 2 }
$here = $PSScriptRoot
$dir = "$here/ds/$name"
if (Test-Path -LiteralPath $dir) { [Console]::Error.WriteLine("ds/$name already exists"); exit 1 }
$upper = $name.ToUpper()
New-Item -ItemType Directory -Force -Path $dir | Out-Null
foreach ($f in 'x.h', 'x.c', 'test_x.c') {
    $out = $f -creplace 'x\.', "$name."
    # The same edits as the sed script in new-ds, in the same order.
    $lines = foreach ($line in Get-Content -LiteralPath "$here/ds/_template/$f") {
        $line = $line -creplace 'x_', "${name}_"
        $line = $line -creplace 'X_H', "${upper}_H"
        $line = $line -creplace '"x\.h"', "`"$name.h`""
        $line = $line -creplace 'test_x\.c', "test_$name.c"
        $line = $line -creplace '^/\* x:', "/* ${name}:"
        $line = ([regex] '"x: ').Replace($line, "`"${name}: ", 1)
        $line -creplace 'CHECK_INV\(x,', "CHECK_INV($name,"
    }
    Set-Content -LiteralPath "$dir/$out" -Value ((@($lines) -join "`n") + "`n") -NoNewline
}
"created ds/${name}: write its PCA and invariants block first, then make test"
