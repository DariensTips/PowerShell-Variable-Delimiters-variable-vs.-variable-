<!--
Title: PowerShell Variable Delimiters: $variable vs. ${variable}
Author: Darien Hawkins
Channel: Darien's Tips
Purpose: Ordered reference for the demonstrated PowerShell commands.
Source: PSVARDELIM_Title-Script_20261207.txt
Preparation date: 2026-12-07
Tested environment: No independent PowerShell execution during preparation.
The source states Windows PowerShell 5.1 and PowerShell 7 applicability.
Usage: Copy individual examples; do not run this as one continuous procedure.
Prerequisites: Windows for the filesystem examples; a defined demonstration
prefix; appropriate directory access; a verified GLOBALROOT device path.
Warning: The invalid colon example must be submitted separately.
-->

# Command reference

**PowerShell Variable Delimiters: $variable vs. ${variable}**

All commands below are from the supplied final script, in the same order. They run locally in **Windows PowerShell 5.1 or PowerShell 7**. Filesystem examples target Windows. String operations need no elevation; directory listing requires the normal read permissions for the selected location.

These are independent teaching examples, with shared variables where explicitly noted. They are not a single unattended script. Expected outputs are documented or derived results, not captured execution logs. See [README.md](README.md#official-references) for supporting Microsoft references and compatibility qualifications.

## 1. Initialize the hostname prefix

```powershell
$server = "DC"
```

Creates a local session variable. Expected output: none. Keep this assignment in the session for examples 2–4. No domain connection or Active Directory module is needed.

## 2. Compare the two references

```powershell
"$server"
"${server}"
```

Expected output:

```text
DC
DC
```

These are equivalent alternatives for this unambiguous position, displayed consecutively for comparison.

## 3. Demonstrate the unintended name, then the intended name

Submit each line separately:

```powershell
"$server01"
```

Expected result: an empty string if `server01` is undefined and strict mode is off. An existing `server01` variable or strict mode version 2.0+ changes the result.

```powershell
"${server}01"
```

Expected output:

```text
DC01
```

## 4. Generate the demonstrated hostname list

```powershell
$nums = 0..9
$nums | ForEach-Object {"${server}0${_}"}
```

Expected output:

```text
DC00
DC01
DC02
DC03
DC04
DC05
DC06
DC07
DC08
DC09
```

`ForEach-Object` processes each supplied number; `${_}` references the current item and its delimiters are optional in this position. The outer braces after `ForEach-Object` define a script block. Only strings are generated. The original range and literal zero are retained; this is not a general padding routine.

## 5. Initialize the drive letter

```powershell
$drive = "C"
```

Expected output: none. The colon is intentionally absent from the variable value.

## 6. Demonstrate the colon parser error

**Intentional invalid syntax. Copy only this line into the console and submit it independently.**

```powershell
"$drive:\Windows"
```

Expected identifier:

```text
InvalidVariableReferenceWithDrive
```

The colon makes the parser interpret a qualified variable reference; the backslash cannot begin its variable-name component. No filesystem lookup occurs. Error layout can vary with the host/version.

Expected diagnostic text:

```text
Variable reference is not valid. ':' was not followed by a valid variable name character. Consider using ${} to delimit the name.
```

Do not combine this line with the rest of the examples as executable script source.

## 7. Delimit the variable before the literal colon

```powershell
"${drive}:\Windows"
```

Expected output:

```text
C:\Windows
```

This displays a path string; it does not test existence or permissions.

## 8. Read the environment variable with parentheses in its name

```powershell
"${env:ProgramFiles(x86)}"
```

Typical output when the variable exists and uses the usual Windows value:

```text
C:\Program Files (x86)
```

The value is environment-specific. Braces identify the full name, including `(x86)`.

## 9. Enumerate that environment-variable path

```powershell
Get-ChildItem -Path "${env:ProgramFiles(x86)}"
```

Expected behavior: list child items of the directory named by the environment variable. Results depend on installed applications and permissions. `-Path` supplies the expanded string as the location.

## 10. Append a directory to the supplied GLOBALROOT path

```powershell
$GlobalCSymLnk = "\\?\GLOBALROOT\Device\HarddiskVolume3\"
Get-ChildItem -LiteralPath "${GlobalCSymLnk}Program Files (x86)"
```

**Environment check:** verify which device contains the intended directory before running the listing. The sample does not establish that `HarddiskVolume3` is the C: volume on your computer.

Expected argument value:

```text
\\?\GLOBALROOT\Device\HarddiskVolume3\Program Files (x86)
```

Expected behavior: enumerate that directory if the device/path exists and access is allowed. No fixed directory output is specified.

The braces separate the variable name from `Program`; the stored trailing backslash supplies the separator; `-LiteralPath` avoids wildcard interpretation of the resulting path. These three roles are distinct. See the [narration clarification](README.md#clarification-to-the-recorded-explanation).

## 11. Insert the value and evaluate its Length property

Keep the exact assignment from example 10 to reproduce these outputs:

```powershell
"Global Root: ${GlobalCSymLnk}"
"Global Root Character Count: $($GlobalCSymLnk.Length)"
```

Expected output:

```text
Global Root: \\?\GLOBALROOT\Device\HarddiskVolume3\
Global Root Character Count: 38
```

The first line references the value; the second evaluates a property access inside `$()`. The count includes the trailing backslash. Assigning or measuring this string does not require the target volume to exist; listing the directory does.

## Verification record to keep

When repeating the demonstration, record the exact shell version, Windows build, process architecture, strict-mode/profile context, and the actual environment-variable/device-path values. Compare the fixed string outputs with those above and record directory results separately. No successful filesystem access or dual-version runtime validation was claimed during this package's preparation.
