<#
.SYNOPSIS
PowerShell Variable Delimiters: $variable vs. ${variable}

.DESCRIPTION
Non-executing reference examples for the PSVARDELIM Quick Tips video.
Every example is inside a comment block. Running or dot-sourcing this file
performs no actions. Open it in an editor and copy one command example at a
time into an interactive PowerShell console.

.NOTES
Author: Darien Hawkins
Channel: Darien's Tips
Purpose: Preserve the demonstrated commands, sequence, and expected behavior.
Source title-script: PSVARDELIM_Title-Script_20261207.txt
Preparation date: 2026-12-07
Applies to: Windows PowerShell 5.1 and PowerShell 7.
Tested environment: The supplied source states the two PowerShell generations
above but provides no OS build, architecture, exact PowerShell 7 version, or
captured transcript. No independent PowerShell execution was performed during
preparation. Validation consisted of documentation and static source review.

Prerequisites:
- Use Windows for the filesystem examples.
- Use the assignments shown before examples that depend on their values.
- The empty-string example assumes server01 is undefined and strict mode is off.
- ProgramFiles(x86) must exist in the current process environment.
- Verify the GLOBALROOT device path and directory before enumerating it.
- String examples need no elevation. Directory listings require normal access
  rights; these examples do not bypass access controls.

Warnings and usage:
- The invalid colon example intentionally fails while parsing. Submit that one
  line separately. Do not uncomment it in a batch script.
- HarddiskVolume3 is the original demonstration value, not a portable identity
  for the C: volume. Adjust only after verifying the intended device.
- The exact supplied GLOBALROOT string has 38 characters, not 37.
- The braces in the GLOBALROOT concatenation are needed because Program follows
  the variable reference, not because the stored value ends in a backslash.
- See README.md and COMMAND_REFERENCE.md for explanations and references.

.LINK
https://www.youtube.com/@darienstips9409
#>

# B.1 - Define the hostname prefix. Expected output: none.
<#
$server = "DC"
#>

# B.2 - Compare implicit and explicit boundaries. Both output DC.
# Prerequisite: the server assignment above is present in this session.
<#
"$server"
"${server}"
#>

# B.3-B.5 - Reference server01, not server followed by 01.
# Expected with server01 undefined and strict mode off: an empty string.
# Strict mode 2.0 or higher errors on an undefined variable inside a string.
<#
"$server01"
#>

# B.6 - Explicit boundary. Expected output: DC01.
<#
"${server}01"
#>

# B.7 - Enumerate the original range; preserves the supplied syntax exactly.
# Expected: DC00 through DC09, one name per line. No computers are contacted.
# Braces around _ are optional here but retained from the recorded source.
# The outer ForEach-Object braces form a script block, not variable delimiters.
<#
$nums = 0..9
$nums | ForEach-Object {"${server}0${_}"}
#>

# C.1a - Store the drive letter without a colon. Expected output: none.
<#
$drive = "C"
#>

# C.1b-C.2 - INTENTIONAL PARSER ERROR. Submit this line by itself.
# Expected diagnostic identifier: InvalidVariableReferenceWithDrive.
# This is a parser error, not a missing-path or permissions error.
<#
"$drive:\Windows"
#>

# C.3 - Correct variable boundary before the colon.
# Expected output: C:\Windows. This does not check that the directory exists.
<#
"${drive}:\Windows"
#>

# C.4 - Include the parentheses in the environment-variable name.
# Typical output: C:\Program Files (x86), if that is the environment value.
<#
"${env:ProgramFiles(x86)}"
#>

# C.5 - Enumerate the directory. Installed items and access vary by computer.
# Prerequisite: the environment variable exists and its directory is readable.
<#
Get-ChildItem -Path "${env:ProgramFiles(x86)}"
#>

# C.6 - Original GLOBALROOT path and listing. Verify the device before use.
# The braces delimit the variable before Program; -LiteralPath avoids wildcard
# interpretation. The trailing backslash in the value is a path separator.
# Expected: a directory listing only if this device/path exists and is readable.
<#
$GlobalCSymLnk = "\\?\GLOBALROOT\Device\HarddiskVolume3\"
Get-ChildItem -LiteralPath "${GlobalCSymLnk}Program Files (x86)"
#>

# D.2-D.3 - Direct variable reference versus evaluated property access.
# Prerequisite: the exact GlobalCSymLnk assignment above.
# Expected:
# Global Root: \\?\GLOBALROOT\Device\HarddiskVolume3\
# Global Root Character Count: 38
# Counting the stored string does not require the device to exist.
<#
"Global Root: ${GlobalCSymLnk}"
"Global Root Character Count: $($GlobalCSymLnk.Length)"
#>
