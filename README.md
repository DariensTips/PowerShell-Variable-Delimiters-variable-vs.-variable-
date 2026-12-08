<!--
Title: PowerShell Variable Delimiters: $variable vs. ${variable}
Author: Darien Hawkins
Channel: Darien's Tips
Purpose: Companion documentation for the PSVARDELIM Quick Tips video.
Source: PSVARDELIM_Title-Script_20261207.txt
Preparation date: 2026-12-07
Tested environment: The source states Windows PowerShell 5.1 and PowerShell 7
applicability; it supplies no OS build, architecture, complete version output,
or captured transcript. Preparation used documentation and static review only.
Usage: Read the prerequisites, then copy individual examples into PowerShell.
Warnings: Execute the intentional parser error separately. The GLOBALROOT
device path is specific to the demonstration computer.
-->

# PowerShell Variable Delimiters: $variable vs. ${variable}

**Darien's Tips · PowerShell Quick Tips · Video ID: PSVARDELIM**

**Watch the video:** https://www.youtube.com/watch?v=UkCDLaMC6YE  
Publication placeholder: replace `VIDEO_URL` with the published YouTube URL.

Curly braces make a PowerShell variable reference explicit. This short tutorial demonstrates how `${variable}` identifies the intended variable when text follows it, when a colon would otherwise be parsed as part of a qualified variable reference, or when a variable name contains special characters. It also distinguishes variable references from the `$()` subexpression operator.

The examples follow the supplied final title-script in its original order: hostname construction, hostname enumeration, drive-letter paths, `ProgramFiles(x86)`, a GLOBALROOT path, and a string-length subexpression. They do not change system configuration.

## Files

| File | Purpose |
| --- | --- |
| [COMMAND_REFERENCE.md](COMMAND_REFERENCE.md) | Copy-ready commands, expected results, and environment notes. |
| [PSVARDELIM_Command_Reference.ps1](PSVARDELIM_Command_Reference.ps1) | The demonstrated commands preserved in non-executing comment blocks. Open in an editor and copy one example at a time. |

**The `.ps1` is a reference, not an unattended script.** Running or dot-sourcing it intentionally performs no actions. This also keeps the deliberate syntax error from preventing the reference file itself from parsing.

## Applies to and validation status

| Area | Applicability and evidence |
| --- | --- |
| Variable delimiters, expandable strings, and subexpressions | Documented PowerShell language behavior applicable to Windows PowerShell 5.1 and PowerShell 7. |
| `C:\Windows` and `ProgramFiles(x86)` examples | Windows examples. The environment variable and target directory must exist. |
| GLOBALROOT path | A Windows namespace example. The actual device number, directory, access rights, and command result depend on the computer. |
| Recorded environment | The supplied script states Windows PowerShell 5.1 and PowerShell 7 applicability. It does not identify an OS build, process architecture, exact PowerShell 7 version, or provide a test transcript. |
| Preparation validation | Commands compared with the final script; explanations checked against Microsoft documentation. The supplied ASCII path was independently counted as 38 characters. No PowerShell runtime or Windows filesystem test was performed during package preparation. |

The demonstrated string syntax is established language functionality. This document does not infer that every filesystem example was tested on both PowerShell generations. Microsoft documents Win32 namespace paths and `-LiteralPath`; each concrete device path still needs validation on the target computer. [1][2][7][8]

## Prerequisites and permissions

- Open a PowerShell session on Windows for the filesystem examples. The hostname examples need only a PowerShell session.
- Use a clean demonstration session in which `$server01` has not been defined. The empty-string example assumes strict mode is off; strict mode version 2.0 or higher changes the undefined-variable result to an error. [6]
- Confirm the process has a `ProgramFiles(x86)` environment variable before using that example. A typical value on 64-bit Windows is `C:\Program Files (x86)`; do not assume that value on every system.
- Confirm the relevant device and directory before trying the GLOBALROOT listing. `HarddiskVolume3` is the supplied example, not a portable identifier for the C: volume.
- String construction and length inspection do not require elevation. Directory enumeration requires the normal permissions for the selected directory. A different path syntax does not bypass access controls.

## Environment-specific values

| Value | Meaning and substitution guidance |
| --- | --- |
| `$server = "DC"` | Hostname prefix used to produce `DC01` and `DC00`–`DC09`. It does not locate, create, rename, or contact a domain controller. |
| `$nums = 0..9` | Demonstration range. Preserve it for the listed outputs. The literal `0` in the interpolated string is not a general-purpose numeric padding function. |
| `$drive = "C"` | A drive letter without its colon. The string supplies `:\Windows`; displaying it does not verify that the path exists. |
| `${env:ProgramFiles(x86)}` | The actual environment-variable name. Do not replace the name with a guessed path. Its value is system-dependent. |
| `\\?\GLOBALROOT\Device\HarddiskVolume3\` | Original demonstration value. Substitute a verified device path for your computer if necessary and retain the trailing separator before appending the directory name. A different value can change the length result. |
| `VIDEO_URL` | Publishing placeholder for the final YouTube video link. |

## 1. Compare implicit and explicit variable boundaries

```powershell
$server = "DC"

"$server"
"${server}"
```

Expected output:

```text
DC
DC
```

Both references identify `server`. Here the braces are optional because the closing quote already separates the reference from subsequent text. In an expandable string, PowerShell substitutes the referenced value. [1][2]

## 2. Append characters to a hostname prefix

With the assignment above still in the session:

```powershell
"$server01"
```

PowerShell reads `server01` as the variable name. If that variable is undefined and strict mode is off, the result is an empty string. If the variable exists, its value is used instead. Strict mode version 2.0 or higher rejects the undefined reference inside a string; version 1.0 has an exception for that situation. [3][6]

```powershell
"${server}01"
```

Expected output:

```text
DC01
```

The braces end the reference before `01`. This is the intended hostname text; no server is created or queried.

### Generate the demonstrated sequence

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

`${_}` is the braced reference to `$_`, the current pipeline object. Its braces are optional here because no adjacent name characters follow it. The braces around `server` separate that name from the literal `0`. The outer `{ ... }` after `ForEach-Object` forms a script block; those braces serve a different purpose from the variable delimiters inside the string. Preserve `0..9` when reproducing the shown outputs. [9]

## 3. Put a colon immediately after a variable

First run the assignment:

```powershell
$drive = "C"
```

Then submit the following line **by itself**. It is intentionally invalid:

```powershell
"$drive:\Windows"
```

Expected parser-error identifier: `InvalidVariableReferenceWithDrive`.

The parser treats the colon as part of a qualified variable reference and cannot accept the following backslash as the beginning of the required variable name. The error suggests using `${}` to delimit the name. It occurs while parsing, before the filesystem is accessed. [1][10]

Now submit the corrected example:

```powershell
"${drive}:\Windows"
```

Expected output:

```text
C:\Windows
```

Do not place the invalid line as active code in an otherwise executable `.ps1` file: a parser error can prevent that script from starting. The provided reference file keeps it inside a comment block.

## 4. Reference an environment variable containing parentheses

```powershell
"${env:ProgramFiles(x86)}"
```

Typical output on a Windows installation where that environment variable has the usual value:

```text
C:\Program Files (x86)
```

The parentheses are part of the environment-variable name. Braces keep the complete name in one reference. Microsoft uses this environment variable in its own variable documentation. [3]

The demonstrated directory listing is:

```powershell
Get-ChildItem -Path "${env:ProgramFiles(x86)}"
```

Expected result: the child items of the directory named by that environment variable. Installed applications, names, timestamps, and formatting vary. An absent environment variable or inaccessible path can produce an error; no fixed listing is promised. [5]

## 5. Append a directory name to the GLOBALROOT value

```powershell
$GlobalCSymLnk = "\\?\GLOBALROOT\Device\HarddiskVolume3\"
Get-ChildItem -LiteralPath "${GlobalCSymLnk}Program Files (x86)"
```

The string passed to `-LiteralPath` is:

```text
\\?\GLOBALROOT\Device\HarddiskVolume3\Program Files (x86)
```

Expected behavior: enumerate that directory **if** the selected device contains it, the account can read it, and the target environment accepts the path. Otherwise expect an environment-specific path or access error. Do not assume `HarddiskVolume3` is the system volume.

Three separate details matter:

1. `${GlobalCSymLnk}` ends the variable reference before the letters `Program`. Without that boundary, the string refers to a different variable name, `GlobalCSymLnkProgram`.
2. The trailing backslash is part of the stored value and supplies the directory separator. It is not what makes the braces necessary in this expression.
3. `-LiteralPath` prevents wildcard interpretation of the resulting path, including its `?`. It does not control variable expansion or confer additional filesystem permissions. [1][5][7][8]

The exact example uses a **GLOBALROOT device path**, not a Volume GUID path. The video mentions Volume GUID paths as a related context; it does not supply a second GUID-based command sequence.

### Clarification to the recorded explanation

Section C.6 of the source script associates the need for braces with a value that ends in a backslash. The code is retained exactly, but that explanation is too broad: the decisive factor is the literal name characters immediately following the variable reference in the source string. The contents of the substituted value do not determine the variable-name boundary. This clarification is separate from the demonstrated commands.

## 6. Compare delimiters and subexpressions

Using the exact `$GlobalCSymLnk` value from the previous section:

```powershell
"Global Root: ${GlobalCSymLnk}"
"Global Root Character Count: $($GlobalCSymLnk.Length)"
```

Expected output:

```text
Global Root: \\?\GLOBALROOT\Device\HarddiskVolume3\
Global Root Character Count: 38
```

`${GlobalCSymLnk}` references the variable directly. `$($GlobalCSymLnk.Length)` evaluates property access and inserts its result into the string. Braces do not evaluate a property expression; `$()` does. The braces are optional in the first line because the closing quote already ends the reference. [1][4]

**The supplied path has 38 characters, including the final backslash.** A count of 37 would describe this particular string without that final backslash. The displayed number measures the string, not a volume or directory. Its verification here was an independent count of the supplied literal, not a captured PowerShell execution. For non-ASCII text, .NET `String.Length` counts UTF-16 code units; that distinction does not alter this all-ASCII example. [11]

## When are braces necessary or optional?

| Situation in this video | Use |
| --- | --- |
| `"$server"` versus `"${server}"` | Braces are optional; either refers to `server`. |
| `"${server}01"` | Braces separate `server` from the appended digits in this interpolation form. |
| `"${drive}:\Windows"` | Braces separate the variable name from the literal colon. |
| `"${env:ProgramFiles(x86)}"` | Braces include the parentheses in the intended variable reference. |
| `"${GlobalCSymLnk}Program Files (x86)"` | Braces separate `GlobalCSymLnk` from `Program`. |
| `"Global Root: ${GlobalCSymLnk}"` | Braces are optional and make the boundary explicit. |
| `"Global Root Character Count: $($GlobalCSymLnk.Length)"` | Use a subexpression for the property access inside the string. |

This describes the demonstrated interpolation syntax. It does not imply that braces are the only possible way to construct equivalent strings.

## Verification and troubleshooting

Perform the examples individually in both intended PowerShell environments before relying on the filesystem results. Note the PowerShell version, Windows version/build, process architecture, and any profile or strict-mode settings with your results.

| Symptom | What to check |
| --- | --- |
| `"$server01"` shows text instead of an empty result | A variable named `server01` already exists in the session. |
| Undefined-variable error instead of an empty result | Strict mode version 2.0 or higher may be active. Do not disable an established production setting simply to imitate a demonstration. |
| Parser error around a drive colon | Submit the corrected `${drive}` form. This is a syntax issue, not a missing drive. |
| Empty or failing `ProgramFiles(x86)` example | Check that the environment variable exists in the current Windows process and that its directory is accessible. |
| GLOBALROOT listing fails or lists the wrong directory | Verify the actual device path and contents on that computer, then check access rights and the target shell/provider environment. |
| Length result differs from 38 | Compare the literal, including both leading backslashes, the device number, and the trailing backslash. A different path can have a different length. |
| A `.ps1` fails before any examples run | Check whether the intentionally invalid colon line was copied as active source code. |
| The supplied reference `.ps1` does nothing | Expected: all examples are comments. Open it and copy the desired example into an interactive session. |

The expected outputs above are deductions from the exact supplied examples and documented language behavior. No filesystem listing, error transcript, or dual-version runtime test is represented as independently captured.

## Operational mindset

Read the variable reference before evaluating the path it produces. Confirm that the intended name, appended text, and resulting destination are all correct. Explicit boundaries improve predictability, while `-LiteralPath` and access permissions address separate filesystem concerns.

## Official references

1. **about_Quoting_Rules, PowerShell 7 documentation** — expandable strings, delimiters before following characters/colons, and member access within subexpressions: https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_quoting_rules?view=powershell-7.5
2. **about_Quoting_Rules, Windows PowerShell 5.1** — the corresponding language rules for the video's other stated shell: https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_quoting_rules?view=powershell-5.1
3. **about_Variables** — variable names and the `ProgramFiles(x86)` example: https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_variables?view=powershell-7.5
4. **about_Operators** — subexpression operator: https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_operators?view=powershell-7.5
5. **Get-ChildItem** — directory enumeration and `-LiteralPath`: https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/get-childitem?view=powershell-7.5
6. **Set-StrictMode** — undefined variables and version-specific behavior: https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/set-strictmode?view=powershell-7.5
7. **about_Path_Syntax** — Win32 namespace paths and literal path handling: https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_path_syntax?view=powershell-5.1
8. **Naming Files, Paths, and Namespaces** — Windows path namespaces and `GLOBALROOT`: https://learn.microsoft.com/en-us/windows/win32/fileio/naming-a-file
9. **about_Automatic_Variables** — `$_`, the current pipeline object: https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_automatic_variables?view=powershell-7.5
10. **PowerShell parser resources** — `InvalidVariableReferenceWithDrive` diagnostic: https://github.com/PowerShell/PowerShell/blob/master/src/System.Management.Automation/resources/ParserStrings.resx
11. **System.String.Length** — string length semantics: https://learn.microsoft.com/en-us/dotnet/api/system.string.length

Documentation was reviewed during package preparation. The PowerShell 7 links select a documentation view; they are not claims about the exact version used in the video or the latest available release.

## Disclaimer

The examples illustrate PowerShell parsing and read-only directory enumeration. Validate environment variables and device paths on your own system; results and permissions vary. The deliberate parser error is for isolated demonstration and should remain commented out in reusable scripts.

## Author

**Darien Hawkins**  
**Channel:** [Darien's Tips](https://www.youtube.com/@darienstips9409)  
**Source:** `PSVARDELIM_Title-Script_20261207.txt`  
**Prepared:** 2026-12-07
