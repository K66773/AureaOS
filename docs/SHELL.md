# The Shell

This guide describes the Shell in Aurea OS 0.2.18 (Preview 2.1, build 3306).

What I checked: I sent the learning steps and the example scripts below to an installed Preview 2.1 in QEMU, 52 inputs in all, and compared each output. 51 matched. The one that did not is the Linux program started from a script; see the next paragraph. The command tables at the end come from the command register of the same build. I have not run every command in them.

Known fault in 0.2.18: `run --runtime linux` and `jobs start linux` do not work. A script that uses them waits until its time limit and ends with `timeout`. `linux-app` typed into the Shell window is not affected. The fix is planned for the next update.

To run a Linux program in this build, type it into the Shell window:

```text
linux-app /bin/uname -a
```

Look for one line that identifies the Linux 6.18 guest, then the prompt. I ran this in QEMU with KVM on a Linux host. I have not run it on a Windows host.

Not in this guide yet, because I have not seen them work to the end: the `-su` examples.

[Learn it in ten minutes](#learn-it-in-ten-minutes) · [Syntax](#syntax) · [Examples](#examples) · [Commands](#commands)

## Learn it in ten minutes

Open Shell from the desktop. The prompt shows your account and current folder, followed by `>`. Type only the input column. Press Enter after each line. The last column shows what to look for.

Use a new folder. If `Shell notes` already exists, choose another name in both folder steps. Writing a file replaces its contents.

| Try this | Input | What you should see |
| --- | --- | --- |
| Check the version at the prompt. | `version` | A line with `0.2.18` and the build number. |
| Find the command groups. | `help` | `AureaOS commands` and the groups. |
| Look up the script options. | `help script` | `Parameters:`, `Errors:` and the syntax starting with `script [--non-interactive]`. |
| Move to your documents and print the path. | `cd %DOCUMENTS% && pwd` | Your Documents path. |
| Create a folder with a space in its name. | `mkdir "Shell notes"` | `Directory created:` and the path. |
| Enter the folder and check the prompt. | `cd "Shell notes" && pwd` | The path ends in `Shell notes`. |
| Store a number and use it in a calculation. | `$x=2; $x*31+5` | `67` |
| Pick a branch. | `if false { echo no } else { echo yes }` | `yes` |
| Count the registered services. | `service list \| count` | One whole number. |
| Save a loop as your first script. | `file write labels.script 'for $x in $args { echo -- $x }'` | `Wrote 30 bytes to` and the path. |
| Pass two labels, keeping the first together. | `script labels.script -- "one value" two` | `one value` and `two` on separate lines. |

The outer quotes kept the loop intact while you wrote the file. On each run, `$args` holds the new labels. Change the arguments to reuse the same file.

## Syntax

### Lines, words and keys

A command starts with a literal name. Separate its options and arguments with spaces or tabs. Commands define their own options. Put `--help` after a registered name for help. Use `--` where the command accepts literal arguments. Put shell options such as `-su` before that separator.

In a file, end a statement with a newline or `;`. The last statement can end at `}` or the end of the file. Blank lines are fine. Start a comment with `#` at the start of a statement. A comment lasts until the next newline.

A statement can print a value, assign a pipeline to a variable, run a command or control a block. The Shell parses the whole file before running it. It checks command arguments and access as it runs. A later error leaves earlier changes in place.

At the prompt, ordinary commands use the command parser. It accepts up to 16 commands joined by `&&`. Put a command that takes over the console last. Expressions, control words, pipes, redirects and multiple statements select the script parser. An explicit executable name ending in `.run` or `.aex` takes priority. Use `run` for a program in a pipeline. After a standalone `--`, ordinary command lines can pass `$` and `;` literally. In a script, `--` affects option handling while variables still evaluate.

Use Left and Right to move, Home and End to jump, Backspace and Delete to edit, and Tab to complete. Up and Down recall up to 100 lines. Consecutive duplicates share an entry. Page Up and Page Down scroll. Ctrl+C copies a selection or requests cancellation. The history filter skips some sensitive lines. Keep secrets out of commands and script files.

### Quotes

Quote a whole word with `'…'` or `"…"`. Both forms preserve spaces and protect operators. Neither substitutes `$name` inside the quotes. Use a separate variable word or build text with `+`. Single quotes keep backslashes. In double quotes, `\\` and an embedded `\"` can escape a backslash or quote. Directory operands and drive paths beginning with `C:\` keep their separators. Use single quotes for literal backslashes. Close each string on the same line.

Inside a script, `echo --` prints the following words as data, including option-like arguments. At the ordinary prompt, `echo` can print the separator itself.

### Paths and drives

`C:/` is the system drive root. Paths can use `/` or `\`. A relative path starts in the current folder. `.` means here and `..` means the parent. From `C:/`, `cd ..` enters the shared tree at `aurea:/`. Bound USB drives appear under `aurea:/USB/`. A drive path such as `D:/` requires an accessible volume.

`cd` alone returns to `C:/`. `cd -` switches to the previous folder. `cd` can take an unquoted folder name with spaces. Quote it for clarity. Use `cd -- <path>` for a name beginning with a dash. UNC directories are unsupported. The prompt uses forward slashes even when `pwd` prints backslashes.

### Variables and types

Assign with `$name = pipeline`. Read a value with `$name` or a field with `$name.field`. Names are case-sensitive. Start with an ASCII letter or underscore, then use letters, digits or underscores. The prompt keeps script variables and functions for the interactive session. Each file gets its own bindings. `$args` and `$exitcode` are read-only.

The command parser also has an environment. `set NAME=value` sets one word, `set` lists entries and `unset NAME` removes one. These are prompt operations. Commands such as `cd` and ordinary `echo` expand `%NAME%` themselves. The shell updates `%ERRORLEVEL%` with the last exit code. Script variables and environment entries are separate.

| Value | How to write or obtain it |
| --- | --- |
| Integer | Signed 64-bit, from `-9223372036854775808` to `9223372036854775807`. |
| Decimal | Use a point, as in `1.25`. The signed 64-bit coefficient allows up to six fractional digits. |
| Text | Quoted text or a number with a unit such as `10MB`. The receiving command interprets the unit. |
| Boolean | `true` or `false`. Conditions require a Boolean. |
| List | `[2,3,5]`. Iterate over the values or send them through a pipeline. |
| Object | `{id:"cpu",nested:{value:42}}`. Duplicate or unknown fields are errors. |
| Bytes | Read binary data with `file read-bytes`. JSON represents bytes as hexadecimal text. |
| Missing value | `null`. Check for it before doing arithmetic. |

### Expressions and operators

Parentheses group an expression. Operators of the same binary precedence group from the left. From strongest to weakest, the groups are

1. Unary `+`, `-`, `!` and `not`
2. `*`, `/` and `%` for multiplication, division and remainder
3. `+` and `-` for addition and subtraction
4. `==`, `!=`, `<`, `<=`, `>` and `>=` for comparisons
5. `and`
6. `or`

`+` also joins two strings. Mixing a number and a string is an error. Arithmetic is exact. Overflow, division by zero and an inexact quotient such as `1/3` stop evaluation. A comma separates items. Compare scalars of the same type. You can compare any value with `null` for equality. `and` and `or` skip the right side when the answer is known.

### Conditions

Use `if condition { statements } else { statements }`. The second block is optional. For command status use `a && b` to run `b` on success and `a || b` to run it on failure. These links group from the left. Only the first pipeline in a chain can have an assignment. A language error ends the run before a fallback can execute.

### Loops

`for $item in list { statements }` visits items in order. With a nonnegative integer as the input, the counter starts at zero and stops just before that number. `while condition { statements }` checks before each pass. Update the value that controls the loop.

### Functions

Define `fn name($a,$b) { return expression }` before the first call. `function` is another spelling. The dollar signs are optional in the parameter declaration. Call with named arguments, as in `name(b=2,a=7)`. Keep the opening parenthesis next to the function name. Arguments evaluate in the caller. A function can read outer variables. Its assignments stay local. `return` takes a pipeline and works only inside a function. Falling through returns `null`.

### Pipelines and data types

`|` passes the previous result to the next stage. Each stage finishes before the next reads its buffered data. A failed command stops that pipeline.

Assignments and pipes request structured results from the process list, service list, CPU, memory, driver status, graphics driver, display driver and public setting readers. The Shell unwraps the `items` list when present. Otherwise it keeps the object.

File listings return rows with `name`, `kind`, `size_bytes`, `mtime_unix`, `readonly`, `write_allowed`, `drive` and `mount`. An unknown modification time is `null`. A captured file read adds `content`. A successful captured file write returns fresh metadata. For a text preview, use `type`.

| Stage | Input and result |
| --- | --- |
| `where condition` | Keep rows that match. Use field names without `$`. A null measurement fails an ordering test. |
| `sort field [--desc]` | Stable ascending or descending order. Nulls come last. |
| `select field,field` | Keep the named fields in order. Use one comma-separated word without spaces. |
| `count` | Count rows. A single value counts as one row. |
| `first [n]`, `last [n]` | Return a list of up to `n` items. Write the count as literal digits. The default is one. |
| `table` | Format object rows using the first row's columns. Wide cells can be shortened. |
| `json`, `jsonl` | Encode a whole value or one JSON value per row. |
| `text` | Render a scalar or produce a line per row. Object rows use JSON. |
| `parse-json` | Decode one complete JSON value from text. Preserve a field named `items`. Duplicate keys, invalid escapes, NUL and out-of-range numbers cause errors. |
| `utf8` | Decode valid UTF-8 bytes without NUL. |

`cpu.percent` divides `cpu_bp` by 100. A projection keeps the literal key `cpu.percent`. An ordinary text command gets piped text as one extra final argument. Use `text` or `json` to convert structured data first. A bare `echo` stage copies text. Use `file read-bytes`, a program with a byte stream, or `file write-bytes` for binary data.

### Redirection

Use `command < path` at the start of a pipeline for text input. End the pipeline with up to one output target and one separate error target, in either order.

| Operator | Effect |
| --- | --- |
| `> path` | Create or replace the output file. |
| `>> path` | Append to the file or create it. |
| `2> path` | Replace the diagnostics file. Leave a space before `2`. |

`>` compares values in expressions and after `where`. Add an output stage such as `| json` before redirecting a filter result. A reader with an explicit `--json` directly before redirection saves its full response. `| json` saves the selected value. Redirection adds no newline. `echo` supplies its own line ending.

Writes happen after evaluation. A command may already have changed something when a destination fails. Older commands have one output channel. If they fail, the Shell treats their message as a diagnostic. Parser errors and failures to write the destination appear in the terminal.

### Script files and arguments

`script [--non-interactive] [--progress] [--timeout duration] <file.script> [--] [args...]`

Save UTF-8 text with LF or CRLF. A leading UTF-8 BOM is allowed. Use the lowercase extension `.script`. `file write` saves one text argument. For longer scripts, redirect one quoted line at a time with `>` for the first line and `>>` for the rest. The file is read once before execution.

Options precede the path. `--progress` reports the job, command count and final status. Specify a positive whole number of milliseconds or seconds with `ms` or `s`. Use `--` after the path to pass option-like arguments. `$args` is a list of strings. A nested call uses `script <child.script> [--] [args...]`. Child files share the working directory, deadline and command budget. Folder changes also affect the caller.

### Return values and errors

A bare expression prints its value. Assignment captures it. `$exitcode` holds the last command status. A failed command can print an error and execution can continue. Check the status before running another command. The interpreter returns its final command status unless a language error stops it.

| Status | Meaning |
| --- | --- |
| `0` | Success. |
| `1` | Invalid argument, syntax, type or arithmetic error. |
| `2` | Command or item missing. |
| `3` | Access denied. |
| `4` | Unsupported operation. |
| `5` | Busy or a resource unavailable. |
| `6` | I/O failure. |
| `7` | Internal failure. |
| `8` | Internal wait state. A program's status 8 can appear in `$exitcode` and maps to 6 at interpreter exit. |
| `130` | Interrupted or timed out. |

Try `1/0` at the prompt. The message `script 1:2: division by zero` points to line one, byte column two. Both start at one. Keep the entire diagnostic when reporting an error. A bracketed component code such as `[STATUS/…]` or `[Switch/…]` belongs to the failing subsystem. A program has its own exit codes. A successful native `run` can print a nonzero program exit code and still report shell success.

### Rights

A signed-in administrator starts with normal shell rights. `whoami` distinguishes the account role from the current rights. `auth status` shows the remaining idle time. Detailed help can show `Requires:`, user exceptions or a read operation's scope. Both Operator and Administrator require elevation. Some handlers check a specific action or request separate approval.

To check the change in a fresh window, type `get su` and approve. Look for `Administrator rights are active in this shell.` Then type `auth drop`. The reply is `Administrator rights given up.`

- `get su` or `auth elevate` requests rights for this window. A standard account must name an administrator. Enter credentials only at the prompt. Look for `(su)`. Idle rights expire after 15 minutes. `auth drop` or `get user` releases them.
- Use `-su` on one registered command or `auth run -- <command>` for a single approval. An elevated shell reuses its approval. A normal program launch does not inherit the shell's elevation. For an elevated native launch, use plain `run` with `-su` as its own statement.
- An interactive script can pause for a standalone action. A pipe, redirect, chain or compound expression cannot pause for approval. `--non-interactive` suppresses prompts. It does not grant rights. Refused or expired one-time approval stops the run.
- A script can check and drop rights. `auth elevate`, `get su`, `passwd`, `unlock` and `authlogin` are denied inside scripts. A script containing only `auth elevate` ends with status 3. Never add `-su` to the script invocation itself.
- A non-interactive script cannot request account changes or start, stop or restart a service through a protected dialog. Use the Shell window for interactive commands such as `linux-app`. In a script, choose the runtime explicitly with `run --runtime`. **In 0.2.18 `run --runtime linux` does not work: the script ends with `timeout`.**
- A stop or restart plan records its target. Review with `plan show`. Give `plan confirm` separately at the terminal. `plan apply` checks the target again and still requires the action's rights. `plan discard` clears the plan.

### Limits

| Resource | Limit |
| --- | --- |
| Prompt and command | 511 input bytes, 64 words including the command. Expanded script arguments share 512 bytes including word terminators. |
| Script or full file read | 32,768 bytes each. A directory result can contain up to 512 entries. |
| Interpreter | 2 MiB per run. Temporary values occupy space until the run ends. |
| Output | 262,143 bytes per stage and 32,768 bytes of collected diagnostics. |
| Interactive bindings | 4,096 bytes including saved function source. |
| Nesting | Depth 24 for parsing and evaluation, eight function frames, four active files. |
| Work | 100,000 steps per interpreter and 1,024 host command calls across nested files. |
| Time | 30 seconds by default, up to 600 seconds. A synchronous command must return before cancellation can take effect. |
| Sampling and jobs | At least 10 ms between samples, up to 1,000 samples and four background jobs per session. |
| Guest launch | Up to 16 words including the program name for Linux and Windows runtime launches. |

### What the language leaves out

There is no command substitution, wildcard expansion by the parser, positional function call, array subscript, `break` or `continue` statement. Use an explicit loop over the results of a directory listing. Data cannot supply the command name. Keep program names and approval options in the script source. A pipeline buffers its stages. Long-running programs that need a live console belong in their own terminal.

## Examples

Stay in the new `Shell notes` folder. Each example is a complete file. Save the block under the indicated name, then enter the `script` line. Output depends on the system where indicated. The examples replace the named practice files.

For instance, these two commands create `free.script` from the memory example below. They produce no terminal output on success.

```text
echo '$m=memory status' > free.script
echo '$m.free_bytes' >> free.script
```

### Find the largest files

List up to three files in this folder, largest first. The script itself is a file, so even a new folder has a result.

`sizes.script`

```text
file list . | where kind == "file" | sort size_bytes --desc | first 3 | select name,size_bytes | json
```

Run `script sizes.script`.

Expected output — A JSON array of file names and byte counts.

### Remove a temporary file

Run this only in the new practice folder. The script creates or replaces one scratch file and deletes it on success.

`cleanup.script`

```text
echo draft > todo.tmp && file delete todo.tmp
```

Run `script cleanup.script`.

Expected output — `Deleted:` followed by the path to `todo.tmp`.

### Find busy processes

Filter by sampled CPU use. Put the busiest process first.

`busy.script`

```text
process list | where cpu.percent > 10 | sort cpu.percent --desc | select pid,name,cpu.percent
```

Run `script busy.script`.

Expected output — A JSON array with `pid`, `name` and `cpu.percent`. An idle machine can return `[]`.

### Read the free memory count

Capture the memory object and print one field.

`free.script`

```text
$m=memory status
$m.free_bytes
```

Run `script free.script`.

Expected output — One integer in bytes.

### Check a storage budget

Calculate the remaining space after a transfer. Change the numbers to try the other branch.

`limits.script`

```text
fn left(limit,used) { return $limit-$used }
$remaining=left(used=7,limit=12)
if $remaining > 0 { echo available $remaining } else { echo full }
```

Run `script limits.script`.

Expected output — `available 5`

### Print a short countdown

Use a loop to label the remaining batches.

`queue.script`

```text
$n=3
while $n > 0 { echo batch $n; $n=$n-1 }
```

Run `script queue.script`.

Expected output — `batch 3`, `batch 2` and `batch 1` on separate lines.

### Check network status

Read the interface summary before starting a download. DHCP alone cannot establish Internet access.

`network.script`

```text
net status
```

Run `script network.script`.

Expected output — The first line starts with `Net ifs=` and includes `e1000=`, `dhcp=` and `def=`.

### Pass JSON through a file

Save a process ID for another command. The second line reads the saved value even if the process has since exited.

`snapshot.script`

```text
ps | first 1 | select pid | json > rows.json
echo < rows.json | parse-json | json
```

Run `script snapshot.script`.

Expected output — An array with one object. Its `pid` is a number.

### Export one service per line

Take the first two names for a tool that reads JSON Lines.

`services.script`

```text
service list | first 2 | select name | jsonl
```

Run `script services.script`.

Expected output — Up to two lines, each a JSON object with a `name` field.

### Append a log entry

Replace the log, append another entry and read the complete text.

`notes.script`

```text
echo alpha > "daily log.txt"
echo beta >> "daily log.txt"
echo < "daily log.txt"
```

Run `script notes.script`.

Expected output — `alpha` and `beta` on separate lines.

### Keep a separate error log

Use an invalid process ID to check error handling. Inspect the error file before retrying.

`errors.script`

```text
memory regions --pid 0 2> reason.txt
type reason.txt
```

Run `script errors.script`.

Expected output — The preview contains `invalid argument`. The read succeeds even though the query failed.

### Check the script permission boundary

Try to elevate the whole shell from a file. This is an intentional failure.

`access.script`

```text
auth elevate
```

Run `script access.script`.

Expected output — `Command failed (exit 3): denied`. The file exits with status 3.

## Commands

In the syntax tables, choose one of the alternatives separated by `|`. Replace `<placeholders>` and omit the brackets around optional arguments. An ellipsis means more arguments can follow. In actual input, a pipe sends data to the next stage.

The tables cover commands visible in regular help, including the troubleshooting tools under `help category diagnostics`. `commands --all` also lists internal entries. For a name that doubles as a category, use `help command <name>`. Use `describe <operation> --json` for operation details. Check the Admin column even if an operation's help says `user`. File permissions, process ownership, active sessions, hardware and protected dialogs still apply.

[Shell](#shell) · [Files](#files) · [Applications](#applications) · [Processes](#processes) · [Network](#network) · [Users](#users) · [System](#system) · [Settings](#settings) · [Storage](#storage) · [Desktop](#desktop) · [Devices](#devices) · [Diagnostics](#diagnostics)

### Script commands

The Shell handles these forms separately from the command list. Pipeline stages are listed under [Pipelines and data types](#pipelines-and-data-types).

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `script [--non-interactive] [--progress] [--timeout duration] <file.script> [--] [args...]` | Run a file in its own variable scope. | Per action |
| `describe <operation> --json` | Show a command or dotted operation's syntax, fields and errors. | No |
| `jobs [list]`<br>`jobs start native\|linux\|windows -- <program> [args...]`<br>`jobs fg\|stop <id>` | Start a background program, collect it in the foreground or request a stop. **`jobs start linux` does not work in 0.2.18.** | No |
| `plan show\|discard\|confirm\|apply` | Review or act on a process stop or device restart preview. | Target rights on apply |

Use the job number printed at startup. A background program may stall when its output buffer fills. Bringing it to the foreground drains its output.

In 0.2.18 `jobs start linux` does not work; see the note at the top.

Keep `cpu watch` outside pipelines. It writes samples directly. Supply both `--interval` and `--count`. Add `--jsonl` for one JSON record per sample.

### Shell

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `clear` | Clear the display and scrollback. Also `cls`. | No |
| `commands [--all] [category]`<br>`commands --json` | List registered commands by group or return the JSON catalog. | No |
| `echo <text...>` | Print words separated by spaces. | No |
| `environment` | List environment entries. | No |
| `exit` | Close the session unless this is the primary shell. | No |
| `help [command\|category]`<br>`help command <name>`<br>`help category <name>`<br>`help <command> <action> [subaction]` | Show a command, operation or category. | No |
| `history` | List retained input lines for this session. | No |

### Files

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `archive list <archive>`<br>`archive extract <archive> <new directory> [member]` | List or extract TAR, ZIP or ZIP64 contents. | No |
| `cd [path]`<br>`cd ..`<br>`cd -`<br>`cd -- <path>` | Change the working folder. | No |
| `cp <src> <dst>` | Copy a file or folder tree. Also `copy`. | No |
| `create <path>`<br>`create --folder <name>` | Create a file or folder. | No |
| `dir [--tree\|-T\|-R] [path]` | List a folder or its tree. | No |
| `directory <create\|delete> <path>` | Create or delete a directory. | No |
| `file list [path]`<br>`file info\|stat\|read\|read-bytes\|write-bytes\|hash\|size\|delete <path>`<br>`file create <path> [text]`<br>`file write <path> <text>`<br>`file pattern-write <path> <size>`<br>`file copy\|move <src> <dst>`<br>`file recycle <action>`<br>`file mounts [--json]`<br>`file mount <drive> [--json]`<br>`file unmount <drive> [--force] [--json]` | Inspect, read, write and manage files, recycled items and USB paths. | Force on a drive you do not own |
| `ls [--tree\|-T\|-R] [path]` | List a folder or its tree. | No |
| `mkdir <path>` | Create a folder. Also `md`. | No |
| `mv <src> <dst>` | Move or rename a path. Also `move`. | No |
| `open <path>` | Open a file with its associated application. | No |
| `pwd` | Print the current path. | No |
| `rm <path>` | Delete a path directly. Also `del`. | No |
| `rmdir <path>` | Remove a directory. | No |
| `stat <path>` | Show file metadata. | No |
| `touch <path>` | Create an empty file. | No |
| `type <file>` | Preview up to 511 bytes of text. Also `cat`, `read`. | No |
| `unzip <archive> [new directory] [-p] [-l]` | List or extract a ZIP archive. | No |
| `write <file> <text>` | Replace a file with one text argument. | No |
| `zip <target.zip> <sources...> [-p]` | Create a ZIP archive and optionally request a password. | No |

For `file recycle`, choose `list`, `put <path>`, `restore <id> [destination-folder]`, `purge <id> --confirm` or `quota [bytes|default]`. A direct delete skips the Recycle Bin. In a script, `file write-bytes` consumes piped data. `file read` alone shows a preview. Capture it for the full text.

### Applications

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `app list\|running`<br>`app info\|stop <name>`<br>`app start <name> [--] [args...]` | List applications, inspect one or start and stop it by name. | No |
| `bash [status]` | Open the Linux runtime's interactive shell or check its status. | No |
| `cmd [status\|stop\|serial\|/c <command>\|start <program.exe> [arguments]]` | Open the Windows console or start a Windows program. | Only serial access (restricted) |
| `container classify\|inspect <path>` | Identify a container by its contents. | No |
| `crown -L`<br>`crown -I <package>`<br>`crown -R <package>`<br>`crown system [--check]` | List, install or remove packages and check system packages. | Approval for protected changes |
| `devmgr` | Open Device Manager. | No |
| `errorcenter` | Open the Error Center. | No |
| `explorer [path]` | Open the file browser at the requested location. | No |
| `horizon <start\|stop\|restart\|status>` | Control the Horizon desktop. | No |
| `installer [auto] <path>` | Open the package installer for a bundle. | No |
| `linux-app [PROGRAM [ARG...]]` | Start a program in a Linux terminal using its guest path. Type it into the Shell window; it is interactive. | No |
| `pkg list`<br>`pkg programs`<br>`pkg components`<br>`pkg info\|verify\|repair\|uninstall\|launch <id>`<br>`pkg inspect <path>`<br>`pkg install [--system\|--user] [--allow-unsigned] <path>`<br>`pkg preload verify` | Manage application bundles and check installed files. | No for user scope. System scope requires ZeroCore |
| `run [-d\|--diag] <path> [--] [args...]`<br>`run --runtime native\|linux\|windows -- <program> [args...]` | Launch a file or choose the program runtime explicitly. **`run --runtime linux` does not work in 0.2.18.** | No |
| `runman [status]`<br>`runman autostart linux\|windows on\|off`<br>`runman start linux`<br>`runman start windows [optical [drive]]`<br>`runman stop linux\|windows`<br>`runman windows disable-admin`<br>`runman source mount <device> <drive>`<br>`runman source status <drive>`<br>`runman source unmount <drive> <id>`<br>`runman resources linux [memory <MiB>\|tasks <count>]` | Open Runtime Manager or change runtime settings. | Approval for protected changes |
| `settings`<br>`settings debug layout on\|off` | Open Settings or switch layout debugging on or off. | No |
| `shell` | Open a new Shell window with its own session. Also `terminal`. | No |
| `taskmgr` | Open Task Manager. | No |

The published images contain no Windows runtime, so the `windows` forms have nothing to start there. In 0.2.18 `run --runtime linux` does not work; type `linux-app` into the Shell window. For Linux use a guest path. For a short Windows executable name, set a Windows program directory with `runtime bin` first. A native program in a byte pipeline needs an executable file. Use Ctrl+] to leave an attached guest console.

### Processes

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `kill <pid>` | Request termination of a process. | Yes |
| `performance <cpu\|memory> [--json]`<br>`performance <status\|process>` | Show CPU, memory or process statistics. | Except cpu and memory |
| `process list [--json]`<br>`process info\|suspend\|resume <pid>`<br>`process stop <pid> [--plan]`<br>`process stats\|tree\|metrics`<br>`process reaper status`<br>`process start <path> [--window minimized] [-- args...]` | Inspect, launch or control a process. | Except list, start and stop preview |
| `ps [--json]` | List live processes. | No |
| `task list`<br>`task info\|stop <id>`<br>`task start <name>` | Inspect and control kernel tasks. | Yes |
| `taskinfo <pid>` | Show process metrics for one ID. | Yes |
| `taskkill <pid>` | Stop an application process. | Yes |
| `tasklist [-d\|--details] [--json]` | List processes with optional details. Also `tl`. | No |

### Network

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `dns lookup <hostname>`<br>`dns set <ipv4>` | Resolve a host name or set the DNS server. | Only set |
| `http get <host\|ipv4> <port> <path> [out_path [max_bytes [sha256]]]` | Download a resource with optional size and digest checks. | No |
| `ip addr\|route` | Show network addresses or routes. | No |
| `net list\|status\|check\|usage\|adapters\|scan\|health`<br>`net wifi\|wireless list`<br>`net wifi\|wireless connect <ssid>`<br>`net disconnect\|reconnect [adapter]`<br>`net reset <adapter>`<br>`net dhcp renew` | Inspect connectivity, request a Wi-Fi connection or manage adapters. | Disconnect, reconnect, reset and DHCP renewal |
| `ping [-n count] [-t] [--timeout ms] <ipv4\|hostname>` | Check reachability with ICMP echo requests. | No |

### Users

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `auth status`<br>`auth elevate`<br>`auth drop`<br>`auth run -- <command>` | Check, request or drop shell rights. | Approval to elevate |
| `authlogin <passwordless-user>` | Sign in to an enabled passwordless account. | No |
| `get su`<br>`get user` | Request or release shell rights. | Approval for su |
| `lock` | Lock the active session. | No |
| `logout` | Sign out and close the session. | No |
| `passwd [user]` | Request a password change through protected input. | Approval to reset another account |
| `session status [id]`<br>`session owner` | Inspect a session or its owner. | No |
| `sessions [presentation]` | List system and user sessions. | No |
| `unlock` | Unlock a passwordless session. | No |
| `user list`<br>`user info <name\|id>`<br>`user avatar <image\|--reset>`<br>`user create <name> --role user\|admin [--display <text>] [--no-password]`<br>`user rename\|display <name> <text>`<br>`user role <name> user\|admin`<br>`user delete\|enable\|disable <name>`<br>`user request <id>` | Inspect accounts or request account changes. | Approval for account changes |
| `users` | List persistent accounts. | No |
| `whoami` | Show the account type and current rights. | No |

### System

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `about` | Show the product version and build. | No |
| `aurea -info` | Show build and hardware information. | No |
| `cpu status [--json]`<br>`cpu info <id>`<br>`cpu watch --interval <duration> --count <n> [--jsonl]` | Inspect a processor or sample load at fixed intervals. | No |
| `cpuinfo` | Print the CPU vendor and model. | No |
| `date` | Show the date. | No |
| `diagnostics [status]`<br>`diagnostics on`<br>`diagnostics off`<br>`diagnostics server <address>/` | Check or change technical reporting for this computer. | Admin account and elevation for changes |
| `meminfo [--json]` | Show physical memory use. | No |
| `memory [status] [--json]`<br>`memory regions --pid <pid>` | Read memory usage or the mapped regions of a visible native process. | Depends on target ownership for regions |
| `optics status\|on\|off\|start\|stop` | Control the service that draws system windows. | Only start and stop |
| `platform [resources]` | Inspect the hardware topology and resource assignments. | No |
| `power status`<br>`power shutdown\|reboot\|sleep\|lock\|logout\|halt` | Check power state or request a power or session change. | Halt or a power action from a background session |
| `reboot` | Close programs and restart the computer. | No in active session |
| `service list [--json]`<br>`service status\|info [name]`<br>`service start\|stop\|restart <name>` | List services, inspect one or change its running state. Also `services`. | Except list. Changes can require confirmation |
| `shutdown` | Close programs and turn off the computer after confirmation in the terminal. Also `poweroff`. | No in active session |
| `status [component]` | Show the state of system components. | No |
| `sysinfo` | Summarize the boot environment. | No |
| `system <status\|info\|version\|uptime\|reboot\|shutdown\|halt>` | Query system information or request a power action. | Except reboot and shutdown |
| `time`<br>`time status` | Show the time or clock service status. | No |
| `timezone status`<br>`timezone set Europe/Berlin\|UTC` | Read or change the time zone. | Only set |
| `update [status]`<br>`update check`<br>`update all`<br>`update server <address>/`<br>`update install`<br>`update cancel`<br>`update recovery` | Check for updates, follow progress or manage installation. | Admin account and elevation except status and check |
| `uptime` | Print time since startup. | No |
| `verify <component\|all>` | Check a system component or all components. | No |
| `version` | Print the version and build. Also `ver`. | No |
| `zerocore` | Switch to the retained ZeroCore console. | No |

Use `update status` to see the installed build and current progress. Checking for updates starts a background request. Installation needs administrator approval.

**Save your work before shutting down.** The interactive terminal asks for confirmation. A script can issue a shutdown request without that prompt.

### Settings

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `config list <path>`<br>`config get <path> <name>` | Read configuration entries. | Yes |
| `reg list <path>`<br>`reg query <path> <name>` | List a configuration path or query a named value. | Yes |
| `sysconf get <key> [--json]`<br>`sysconf list [--scope user --category appearance]`<br>`sysconf status`<br>`sysconf type <key>` | Read settings or inspect the configuration store. | Except get and personal appearance list |

### Storage

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `disk [list\|status]`<br>`disk info\|partitions\|probe <name>`<br>`disk diskpart <operation> ...` | Inspect disks and partitions. | Only restricted diskpart operations |
| `logs [status\|bind\|flush\|session <id>\|note serial\|smp\|linux\|device <text>]` | Check or manage persistent log storage. | Except status |
| `mount list`<br>`mount <device> <D:> [raw]` | List mounted volumes or attach a device. | Except list |
| `setup [status\|disks\|cancel]`<br>`setup install <disk> --erase`<br>`setup update <disk>` | Inspect disks, install onto an erased disk or update an installation. | Admin account and elevation for install, update and cancel |
| `umount <D:> [--force]` | Detach a mounted drive. | Yes |

### Desktop

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `compositor dirty\|status` | Inspect the compositor and changed screen regions. | No |
| `desktop <status\|restart>` | Check or restart the desktop. | No |
| `dialog status`<br>`dialog test [info\|warning\|error\|question\|confirm\|input\|progress\|progress-indeterminate\|buttons\|credential\|stress]` | Inspect the dialog service or display a sample dialog. | No |
| `icon cache clear\|reload\|status`<br>`icon status` | Inspect or refresh cached icons. | No |
| `jump console\|horizon\|wm\|status` | Switch to a running console or desktop. | No |
| `popup status` | Check the state of popup menus. | No |
| `start horizon` | Prepare the Horizon desktop. | No |
| `surface list`<br>`surface inspect <id>`<br>`surface test` | Inspect graphics buffers or check pixel output. | No |
| `wallpaper status`<br>`wallpaper mode <Fill\|Fit\|Center\|Stretch\|Tile>`<br>`wallpaper import <path>`<br>`wallpaper cache clear\|reload\|status` | Import an image or change how the desktop draws it. | No |
| `window list`<br>`window info\|close <id>` | List, inspect or close windows. | No |
| `wm status`<br>`wm surfaces`<br>`wm dirty`<br>`wm scene`<br>`wm capture`<br>`wm redraw [window-id]`<br>`wm background status` | Inspect window placement and rendering or request a redraw. | No |

### Devices

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `acpi madt\|tables\|fadt\|mcfg\|battery`<br>`acpi ec-queries on\|off` | Read firmware tables and battery data or toggle embedded controller queries. | Only ec-queries |
| `apic status` | Show interrupt controller status. | No |
| `audio list\|status\|health\|test\|play <file.wav>\|pause\|resume\|reset\|volume <0-100>\|mute\|unmute\|stats` | Control sound devices, volume and WAV playback. | No |
| `bluetooth list\|status\|health\|scan\|pair <id>\|connect <id>\|disconnect <id>\|forget <id>` | Find and manage Bluetooth devices. | No |
| `cursor status`<br>`cursor debug on\|off` | Inspect the cursor overlay or toggle debugging. | No |
| `device list`<br>`device tree`<br>`device info <id>`<br>`device resources <id>`<br>`device rescan`<br>`device restart <id>`<br>`device enable <id>`<br>`device disable <id>`<br>`device events` | Inspect devices or change their state. | Only rescan, restart, enable, disable |
| `devices` | Show a table of managed devices. | No |
| `display modes\|confirm\|status\|pixel-format\|test\|stats\|perf\|vsync-status`<br>`display set <width>x<height>`<br>`display driver status [--json]`<br>`display driver frames`<br>`display driver use basic\|universal [--json]`<br>`display measure [--json]`<br>`display scenario run\|status\|abort`<br>`display frame-rate [auto\|25\|30\|60\|120\|160\|uncapped\|unlock]` | Inspect the screen, save a boot resolution or select a driver. | Set, driver frames and driver use. Switching requires a terminal |
| `driver list\|help\|rescan`<br>`driver status [--json]`<br>`driver graphics status [--json]`<br>`driver info\|off\|on\|reload\|remove <id>`<br>`driver use <id> <name>`<br>`driver restart <id> --plan` | Inspect drivers or manage device bindings. | Changes. A restart preview grants no rights |
| `driverpkg inspect\|verify <path>` | Inspect or verify a driver package. | Yes |
| `hotbox list\|status [id]\|recover [id]` | Check isolated drivers or request recovery. | Approval for recovery |
| `input status`<br>`input selftest`<br>`input test`<br>`input debug pointer on\|off`<br>`input debug widgets`<br>`input pointer status\|stats\|raw on\|off\|trace[ on\|off]\|event stats`<br>`input hid layout\|descriptor`<br>`input capture status`<br>`input event stats`<br>`input backend status`<br>`input report stats`<br>`input transition stats` | Inspect input devices, pointer events and keyboard reports. | No |
| `keyboard status`<br>`keyboard layout`<br>`keyboard layout set GER\|ENG` | Check the keyboard or select its layout. | No |
| `mouse status`<br>`mouse test`<br>`mouse debug on`<br>`mouse debug off` | Check the fallback mouse driver. | No |
| `pci list` | List PCI devices found at boot. | No |
| `pointer status`<br>`pointer events`<br>`pointer backend`<br>`pointer devices`<br>`pointer capture`<br>`pointer reset`<br>`pointer debug on`<br>`pointer debug off`<br>`pointer test` | Inspect or reset pointer input. | No |
| `smp status`<br>`smp timers`<br>`smp idle`<br>`smp stress status\|results` | Check processor activity, timers and idle time. | No |
| `usb list`<br>`usb tree`<br>`usb device <id>`<br>`usb rescan` | List USB devices or scan again. | No |

Some builds also offer `native` as a display driver choice. Check the installed help. A driver switch needs an interactive window. A saved resolution takes effect on restart.

### Diagnostics

| Syntax | Purpose | Admin required |
| --- | --- | --- |
| `bringup` | Print the hardware inventory to the serial log. | No |
| `cache <status\|list\|clear> [name]` | Inspect or clear kernel caches. | Yes |
| `command verify\|list [--all]\|info <name>\|test <name>\|audit` | Check the command registry. | Yes |
| `crash list`<br>`crash info <pid>` | Find saved reports for crashed processes. | Yes |
| `diagnose <system\|logs>` | Inspect system health or recent logs. | Yes |
| `dmesg [--level <lvl>] [--facility <cat>] [--since <ms>] [--clear]` | Read, filter or clear the kernel log. | Yes |
| `domain status`<br>`domain linux status\|start\|stop\|restart`<br>`domain critical status\|start\|stop`<br>`domain manifest status\|update` | Inspect driver services or request a lifecycle change. | Approval for changes |
| `error list\|show <id>\|stats\|clear\|info <code>\|last\|test warning\|process\|driver\|service\|critical-sim\|storm` | Look up errors or inspect the error registry. | Yes |
| `event timeline [N] [errors\|warnings] [category]\|list\|watch [FACILITY]\|stats\|clear\|emit-test [count]` | Follow the event journal or manage its entries. | Only clear and emit-test |
| `events [N] [errors\|warnings] [category]` | Show recent journal entries with optional filters. | No |
| `font status\|report\|test\|corpus\|cache-bench\|scale-cycle [N]`<br>`font scale <pct>`<br>`font fallback on\|off`<br>`font ab on\|off`<br>`font reset-stats` | Inspect fonts, scaling and glyph caches. | No |
| `fps`<br>`fps -s`<br>`fps status`<br>`fps detailed` | Display or inspect the frame rate. | No |
| `frame timing` | Show where the last frame spent time. | No |
| `graphics stats [reset]`<br>`graphics overlay on\|off`<br>`graphics dirty-view on\|off`<br>`graphics test atomic-present`<br>`graphics cache status\|clear` | Inspect rendering statistics, overlays and cache use. | No |
| `hwdiag [vtd\|msrtest\|vmxon\|full\|--vmxon]` | Report hardware and virtualization capabilities. | No |
| `kernel-watch status\|incidents\|incident <id>\|cpus\|workers\|processes\|devices\|services` | Inspect kernel activity and recorded incidents. | Yes |
| `log status\|stats\|clear`<br>`log show [level] [category]`<br>`log level <category> <level>` | Read or configure the kernel log. | Yes |
| `perf cpu\|memory\|process [--json]`<br>`perf memory owners`<br>`perf status\|reset\|stop\|snapshot\|report\|scheduler\|input\|pacing`<br>`perf start [duration]`<br>`perf scenario <name>`<br>`perf cpu last\|raw\|top\|report\|validate` | Capture performance data or query a subsystem. | No |
| `profiler [status\|reset]` | Read or reset graphics and CPU profiling data. | No |
| `resource status`<br>`resource stress <cycles>`<br>`resource stress status`<br>`resource stress results`<br>`resource fault-test <surface\|process>` | Inspect resource use and stress results. | Yes |
| `runtime context\|list`<br>`runtime workers --runtime windows`<br>`runtime bin linux\|windows <folder>` | Check runtime availability, select a guest program folder or inspect workers. | No |
| `sched status`<br>`sched audit`<br>`sched threads`<br>`sched trace [cpu]` | Inspect scheduling, threads and processor traces. | No |
| `ui-perf baseline\|status\|trace`<br>`ui-perf recovery status\|clear\|test` | Inspect interface performance and graphics recovery. | No |
