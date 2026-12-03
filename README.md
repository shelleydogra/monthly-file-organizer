
# Automatic Monthly File Organizer

Developed and provided by **Code Structure Web Solutions**.

![Version](https://img.shields.io/badge/version-1.0.0-blue)
![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux-lightgrey)
![Language](https://img.shields.io/badge/language-Bash-green)
![License](https://img.shields.io/badge/license-MIT-blue)

> Declutter your desktop. Organize your files.
> Take control of your digital workspace.

## Overview

Automatic Monthly File Organizer is a lightweight,
privacy-focused command-line utility that automatically
organizes files into chronological year and month
directories.

Designed for macOS and Linux, it helps users maintain
a clean digital workspace without manually sorting
hundreds of documents, screenshots, downloads, and
other files.

Every execution begins with a detailed preview.
Nothing is moved until the user explicitly approves
the proposed organization.

No subscriptions, external services, or additional
software packages are required beyond Bash and
standard system utilities.

## Features

### File Organization

- Automatic chronological file organization
- Historical, current, and future year support
- No annual configuration changes required
- Automatic year and month directory creation
- Reuse of existing destination directories
- File creation date detection
- Modification date fallback
- Support for filenames containing spaces

### Terminal Experience

- Code Structure branded interface
- Color-coded terminal output
- Chronologically grouped year headings
- Monthly file grouping
- Individual file sizes
- Monthly folder statistics
- Year and month directory counts
- New directory statistics
- Total data size calculations
- Detailed preview summary
- Final execution report
- Plain-text fallback for unsupported terminals

### Safety

- Automatic dry run before every execution
- Explicit user confirmation before moving files
- Safe cancellation by default
- Dedicated preview-only command-line option
- Duplicate filename protection
- Destination path validation
- File change detection
- Execution limited to previously previewed files
- No recursive processing
- Hidden files and symbolic links ignored
- Existing source directories left untouched

### Privacy

- Runs entirely on your computer
- No network requests by the script
- No telemetry
- No data collection
- No external accounts
- No hardcoded usernames

## Multi-Year Organization

The organizer is not restricted to the current year.

Files from different years and decades are automatically
organized into their corresponding year and month
directories.

For example, files from 2004, 2005, 2010, 2026, and
future years can all be processed in the same execution.

The year is determined dynamically using filesystem
metadata.

No annual configuration changes are required.

Supported dates depend on the operating system,
filesystem, date utilities, and four-digit year
format used by the script.

## Folder Structure

By default, files are moved from your Desktop into
a structured archive inside your Documents folder.

Example:

    Documents/
    └── triage/
        ├── 2004/
        │   ├── 2004-03-March/
        │   └── 2004-08-August/
        ├── 2005/
        │   ├── 2005-01-January/
        │   └── 2005-12-December/
        ├── 2010/
        │   └── 2010-05-May/
        ├── 2020/
        │   └── 2020-06-June/
        ├── 2025/
        │   └── 2025-11-November/
        ├── 2026/
        │   ├── 2026-01-January/
        │   ├── 2026-06-June/
        │   └── 2026-12-December/
        └── 2027/
            └── 2027-01-January/

Only the year and month directories needed for
approved files are created.

Existing directories are reused.

Directory names use English month names and numerical
prefixes to ensure chronological sorting.

## Requirements

### macOS

- macOS
- Bash 3.2 or newer
- Standard macOS command-line utilities

### Linux

- Linux
- Bash
- GNU Coreutils
- Standard command-line utilities

No administrator privileges or sudo commands are
required when working with directories you already
have permission to access.

## Installation

### Step 1: Download

Download `organize-files.sh` from this GitHub Gist.

Review the script before executing it.

### Step 2: Open Terminal

Navigate to the directory containing the script.

For example:

    cd ~/Downloads

### Step 3: Make Executable

    chmod +x organize-files.sh

## Usage

Run the script:

    ./organize-files.sh

The script automatically:

1. Detects your operating system.
2. Validates the source and destination directories.
3. Scans the source directory.
4. Determines file creation or modification dates.
5. Calculates year and month destinations.
6. Detects duplicate filenames.
7. Groups files chronologically.
8. Calculates file and directory statistics.
9. Displays a detailed preview.
10. Requests explicit confirmation.

No files or directories are modified during
the preview.

## Command-Line Options

### Interactive Mode

    ./organize-files.sh

Displays the preview and asks whether to proceed.

### Preview Only

    ./organize-files.sh --dry-run

Displays the preview without requesting confirmation.

No files or directories are modified.

### Display Version

    ./organize-files.sh --version

### Display Help

    ./organize-files.sh --help

## Example Terminal Preview

The following example illustrates a source directory
containing files from several different years.

    ------------------------------------------------------------
    CODE STRUCTURE
    AUTOMATIC MONTHLY FILE ORGANIZER
    Version 1.0.0 | macOS & Linux
    ------------------------------------------------------------
    Operating system:    macOS
    Source:              /home/example/Desktop
    Destination:         /home/example/Documents/triage
    Sorting method:      Creation date with fallback
    Year range:          All supported years
    Current mode:        DRY RUN
    ------------------------------------------------------------

    PROPOSED FILE ORGANIZATION
    ------------------------------------------------------------

    YEAR 2004
    ------------------------------------------------------------

      2004-03-March
      1 file(s) | 1.25 MiB
      [NEW FOLDER]
        └── Old Family Photo.jpg (1.25 MiB)

    YEAR 2005
    ------------------------------------------------------------

      2005-12-December
      1 file(s) | 2.50 MiB
      [NEW FOLDER]
        └── Personal Records.pdf (2.50 MiB)

    YEAR 2026
    ------------------------------------------------------------

      2026-11-November
      1 file(s) | 8.50 MiB
        └── Website Design.fig (8.50 MiB)

      2026-12-December
      2 file(s) | 12.55 MiB
        ├── Annual Report.pdf (10.00 MiB)
        └── Screenshot.png (2.55 MiB)

    PREVIEW SUMMARY
    ------------------------------------------------------------
    Files ready to move:             5
    Duplicate files:                 0
    Ignored visible entries:         0
    Years represented:               3
    New year folders required:       2
    Target monthly folders:          4
    New monthly folders required:    2
    Total file size:                 24.80 MiB
    Modification date fallbacks:     0
    Preview errors:                  0
    ------------------------------------------------------------

    Preview completed successfully.
    No files or directories have been modified.

    Proceed with moving these 5 file(s)? [y/N]:

The example uses illustrative filenames, paths,
dates, and file sizes.

Actual output depends on the user's files and
operating system.

## Confirming or Cancelling

When prompted:

    Proceed with moving these files? [y/N]:

Type `y` or `yes` and press Enter to proceed.

To cancel:

- Press Enter without typing anything.
- Type `n` and press Enter.
- Press Ctrl+C before execution begins.

The default response is No.

No script modification is required to switch
between previewing and moving files.

Once execution begins, cancelling the script
does not undo moves that have already completed.

## Example Execution Report

    ORGANIZATION REPORT
    ------------------------------------------------------------
    Files approved:                  5
    Files successfully moved:        5
    Duplicates skipped:              0
    Skipped during execution:        0
    Preview errors:                  0
    Failed moves:                    0
    Total data organized:            24.80 MiB
    Destination:                     /home/example/Documents/triage
    ------------------------------------------------------------

    Organization completed successfully.

    ------------------------------------------------------------
    Developed by Code Structure Web Solutions
    Wheaton, Illinois, USA
    Copyright (c) 2026 | MIT License | v1.0.0
    ------------------------------------------------------------

## Configuration

The configuration section is located near the
top of the script.

### Default Source Directory

    SOURCE="$HOME/Desktop"

### Default Destination Directory

    DESTINATION="$HOME/Documents/triage"

These variables may be changed to organize
any accessible local directory.

### Organize Downloads

    SOURCE="$HOME/Downloads"

### Organize Documents

    SOURCE="$HOME/Documents"

### Organize Pictures

    SOURCE="$HOME/Pictures"

### Organize a Custom Directory

    SOURCE="/path/to/folder"

### Use a Different Archive Location

    DESTINATION="$HOME/Documents/Archive"

Always use absolute paths or paths beginning
with `$HOME`.

Choose source and destination directories
that you control and trust.

Keep the organizer script outside the directory
being organized if you do not want the script
itself included in the preview.

Some Linux distributions use localized Desktop
and Documents directory names. Adjust the paths
as necessary.

## How File Dates Are Determined

The organizer uses the filesystem creation date,
also known as the birth date, when available.

If the creation date is unavailable, the organizer
falls back to the file modification date.

Files using the fallback method are identified
in the preview.

The script treats zero and minus-one birth timestamps
as unavailable.

Dates are interpreted using the system's local
time zone.

Dates contained within filenames or document
contents are not used.

For example, a document originally authored in
2004 but downloaded in 2026 might have a filesystem
creation date of 2026.

The organizer may therefore place it in a 2026
directory.

This is expected behavior when sorting by
filesystem creation dates.

## Duplicate Handling

If a file with the same name already exists
in its intended destination folder, the source
file is skipped.

Existing destination files are not intentionally
overwritten.

Duplicate files remain in their original location
for manual review.

Destination conflicts are checked during both
the preview and execution phases.

Duplicate detection is based on filenames,
not file content or cryptographic hashes.

Files with identical names in different year or
month directories are permitted.

## File Change Protection

The script records file identity, size, and
timestamp information during the preview.

Before moving each file, the script checks
whether that information has changed.

Files that appear to have changed after the
preview are skipped.

New files added to the source directory after
the preview are not included in the approved move.

This is a practical safety mechanism, not a
guarantee against all concurrent filesystem changes.

Avoid changing the source or destination directories
while the organizer is running.

## File Size Reporting

File sizes are calculated using binary units:

- B: Bytes
- KiB: Kibibytes
- MiB: Mebibytes
- GiB: Gibibytes
- TiB: Tebibytes
- PiB: Pebibytes

Each unit represents 1,024 of the preceding unit.

The reported size is the logical file size,
not necessarily the physical disk space occupied.

## Terminal Colors

The organizer automatically detects whether
terminal color output is appropriate.

To manually disable colors:

    NO_COLOR=1 ./organize-files.sh

Color meanings:

- Cyan: Application and section headings
- Green: Successful operations
- Yellow: Warnings and confirmation prompts
- Blue: Directory information
- Red: Errors

A UTF-8-capable terminal is recommended for
displaying the tree-style file listing.

## Non-Interactive Execution

When interactive terminal input is unavailable,
the script displays the preview and exits
without moving files.

For automated preview reports, use:

    ./organize-files.sh --dry-run

## Safety and Privacy

- All processing takes place locally.
- No files are moved without explicit approval.
- No directories are created during the preview.
- Existing destination files are protected by
  conflict checks and the no-overwrite move option.
- Existing source directories are not moved.
- Subdirectories are not processed recursively.
- Hidden files are ignored.
- Source symbolic links are ignored.
- No personal information is collected or transmitted.

Always review the proposed organization and maintain
backups of important files.

## What the Script Does Not Do

- Intentionally delete files
- Recursively organize subdirectories
- Move existing source directories
- Process hidden files
- Follow source symbolic links
- Intentionally overwrite destination files
- Rename files
- Detect duplicate file contents
- Upload files
- Collect personal information
- Automatically undo completed moves

## Frequently Asked Questions

### Can I organize files from 2004 or earlier?

Yes. The organizer is not restricted to the current
year and supports historical dates that can be
represented by the system's date utilities and
the script's four-digit year format.

### Do I need to update the script every year?

No. Year and month directories are determined
automatically.

### Will the organizer create every month of every year?

No. Only the directories needed for approved
files are created.

### Will this delete my files?

The script does not issue a file deletion command.
Approved files are moved to the destination.

Moving a file removes it from its original location.

### Can I preview without moving anything?

Yes. Every execution begins with a dry run.

You can press Enter at the confirmation prompt
or use:

    ./organize-files.sh --dry-run

### Can I run the script multiple times?

Yes. Successfully moved files are no longer
present in the original source directory.

### Does the script require administrator access?

No, provided you have the necessary permissions
for the source and destination directories.

### Does it work offline?

Yes. All file organization takes place locally.

### Can I undo an organization operation?

There is no automatic undo functionality
in version 1.0.0.

Files can be manually moved back to their
original locations.

### What happens if a file cannot be moved?

The failure is reported in the terminal.

The script continues processing other approved
files where possible.

### What if my destination already exists?

Existing year and month directories are reused.

Files with conflicting names are skipped.

## Compatibility and Testing

| Platform | Status |
| --- | --- |
| macOS | Validation pending |
| Linux | Validation pending |
| Windows | Not supported natively |

Linux creation date support depends on the
filesystem and installed system utilities.

The script is designed to be compatible with
the Bash 3.2 version traditionally included
with macOS.

## Testing Checklist

- [ ] macOS syntax validation
- [ ] Linux syntax validation
- [ ] Single-file dry run
- [ ] Confirmation cancellation
- [ ] Single-file confirmed move
- [ ] Multiple-file organization
- [ ] Historical year organization
- [ ] Multiple-year organization
- [ ] New year directory creation
- [ ] New month directory creation
- [ ] Existing directory reuse
- [ ] Duplicate filename protection
- [ ] Empty source directory handling
- [ ] Filenames containing spaces
- [ ] Filenames containing Unicode characters
- [ ] Hidden file protection
- [ ] Symbolic link protection
- [ ] File change detection
- [ ] Non-interactive preview
- [ ] Permission error handling

## Roadmap

Potential improvements for future releases:

- Command-line source and destination arguments
- Exportable organization reports
- Undo manifests
- File type filtering
- Date range filtering
- Optional modification date sorting
- Additional sorting methods
- Optional recursive organization
- Duplicate content detection
- Automated test suite

## Changelog

### Version 1.0.0

Initial release.

- Cross-platform operating system detection
- Historical, current, and future year support
- Automatic year and month directory creation
- Automatic dry-run preview
- Dedicated preview-only command-line option
- Interactive confirmation
- Chronological year and month grouping
- Individual and combined file size calculations
- Year and monthly directory statistics
- Duplicate filename protection
- File identity and change detection
- Execution limited to approved files
- Adaptive terminal colors
- Detailed execution statistics
- Code Structure branding

## Developer

**Code Structure Web Solutions**

Wheaton, Illinois, USA

Code Structure specializes in modern responsive
web design, web development, search engine
optimization, and digital solutions for
small businesses.

## Contributing

Suggestions, improvements, and feedback
are welcome.

Use the comments section of this GitHub Gist
to report issues or suggest new features.

When reporting an issue, please include:

- Operating system
- Operating system version
- Bash version
- Script version
- Relevant terminal output

Remove any personal information from terminal
output before sharing it publicly.

## License

Released under the MIT License.

See the accompanying LICENSE file for details.

Copyright (c) 2026 Code Structure Web Solutions.

## Disclaimer

This software is provided as-is, without warranty.

Always review the proposed file organization
before approving any operation.

Maintain appropriate backups of important files.

The developer is not responsible for data loss,
unexpected filesystem behavior, or improper use
of the software, as described in the MIT License.

---

Developed by **Code Structure Web Solutions**.

Built to simplify your digital workspace.

---

## Compatibility and Testing

**Last tested: December 3, 2026**

### Verified Environment

- macOS on Apple Silicon (ARM64)
- Native GNU Bash 3.2.57
- Direct script execution
- Historical file creation dates spanning 2004–2026

### Validated Functionality

- Chronological year and month organization
- Automatic directory creation
- Non-destructive dry-run previews
- Interactive confirmation and cancellation
- Duplicate filename detection and overwrite prevention
- Hidden file, directory, and symbolic link exclusion
- Filenames containing spaces
- Successful file movement and repeat execution

### Known Limitations

- Linux support is implemented but has not yet been independently validated.
- Modification-date fallback requires additional testing.
- The header may display "DRY RUN" during normal interactive
  execution. Files are still moved only after explicit confirmation.
- Destination paths may display redundant directory separators.
- Duplicate detection is based on destination filename conflicts,
  not file-content comparison.

### Planned Improvements — v1.0.1

- Improve execution mode labels.
- Normalize displayed directory paths.
- Clarify duplicate filename terminology.
- Expand Linux compatibility testing.
- Validate modification-date fallback.
- Expand automated regression testing.

