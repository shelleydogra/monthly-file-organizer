
#!/usr/bin/env bash

# ============================================================
# AUTOMATIC MONTHLY FILE ORGANIZER
# ============================================================
#
# Version:       1.0.0
# Developer:     Code Structure Web Solutions
# Provider:      Code Structure
# Location:      Wheaton, Illinois, USA
# Copyright:     (c) 2026 Code Structure Web Solutions
# License:       MIT
# Compatibility: macOS & Linux
#
# Description:
# Automatically organizes files into chronological year
# and month directories using filesystem dates.
#
# Supports historical, current, and future calendar years
# without requiring annual configuration changes.
#
# All operations are previewed before execution.
# No files are moved without explicit user confirmation.
#
# ============================================================


# ------------------------------------------------------------
# CONFIGURATION
# ------------------------------------------------------------

SOURCE="$HOME/Desktop"
DESTINATION="$HOME/Documents/triage"

VERSION="1.0.0"

export LC_ALL=C


# ------------------------------------------------------------
# COMMAND-LINE OPTIONS
# ------------------------------------------------------------

PREVIEW_ONLY=false

case "${1:-}" in
    "")
        ;;
    --dry-run)
        PREVIEW_ONLY=true
        ;;
    --version)
        printf 'Code Structure Monthly File Organizer v%s\n' "$VERSION"
        exit 0
        ;;
    --help|-h)
        printf '%s\n' \
            "Automatic Monthly File Organizer" \
            "Developed by Code Structure Web Solutions" \
            "" \
            "Usage:" \
            "  ./organize-files.sh             Preview and confirm" \
            "  ./organize-files.sh --dry-run   Preview only" \
            "  ./organize-files.sh --version   Display version" \
            "  ./organize-files.sh --help      Display help"
        exit 0
        ;;
    *)
        printf 'Unknown option: %s\n' "$1"
        exit 1
        ;;
esac

if [[ "$#" -gt 1 ]]; then
    printf 'ERROR: Too many arguments.\n'
    exit 1
fi


# ------------------------------------------------------------
# TERMINAL COLORS
# ------------------------------------------------------------

if [[ -t 1 && "${TERM:-dumb}" != "dumb" && -z "${NO_COLOR+x}" ]]; then
    RESET=$'\033[0m'
    BOLD=$'\033[1m'
    DIM=$'\033[2m'
    CYAN=$'\033[36m'
    GREEN=$'\033[32m'
    YELLOW=$'\033[33m'
    RED=$'\033[31m'
    BLUE=$'\033[34m'
else
    RESET=""
    BOLD=""
    DIM=""
    CYAN=""
    GREEN=""
    YELLOW=""
    RED=""
    BLUE=""
fi


# ------------------------------------------------------------
# HELPER FUNCTIONS
# ------------------------------------------------------------

separator() {
    printf '%s\n' \
        "${DIM}------------------------------------------------------------${RESET}"
}

section() {
    printf '\n%s%s%s\n' "$BOLD$CYAN" "$1" "$RESET"
    separator
}

footer() {
    printf '\n'
    separator
    printf '%sDeveloped by Code Structure Web Solutions%s\n' \
        "$CYAN" "$RESET"
    printf '%sWheaton, Illinois, USA%s\n' "$DIM" "$RESET"
    printf '%sCopyright (c) 2026 | MIT License | v%s%s\n' \
        "$DIM" "$VERSION" "$RESET"
    separator
}

human_size() {
    awk -v bytes="$1" 'BEGIN {
        split("B KiB MiB GiB TiB PiB", units, " ")
        i = 1

        while (bytes >= 1024 && i < 6) {
            bytes /= 1024
            i++
        }

        if (i == 1)
            printf "%.0f %s", bytes, units[i]
        else
            printf "%.2f %s", bytes, units[i]
    }'
}

display_name() {
    # Escape unusual control characters in filenames.
    # Ordinary filenames remain readable.

    if [[ "$1" == *[[:cntrl:]]* ]]; then
        printf '%q' "$1"
    else
        printf '%s' "$1"
    fi
}

destination_available() {
    # Check destination directory and its ancestors.
    # Reject existing paths that are not directories.

    local path="$1"

    while [[ -n "$path" && "$path" != "/" ]]; do

        if [[ -e "$path" || -L "$path" ]]; then
            [[ -d "$path" ]] || return 1
        fi

        path="${path%/*}"

    done

    return 0
}


# ------------------------------------------------------------
# OPERATING SYSTEM DETECTION
# ------------------------------------------------------------

OS=$(uname -s)

case "$OS" in
    Darwin)
        OS_NAME="macOS"
        ;;
    Linux)
        OS_NAME="Linux"
        ;;
    *)
        printf '%sUnsupported operating system: %s%s\n' \
            "$RED" "$OS" "$RESET"
        exit 1
        ;;
esac


# ------------------------------------------------------------
# FILE METADATA
# ------------------------------------------------------------

get_file_metadata() {
    local file="$1"
    local timestamp

    DATE_METHOD="Creation date"

    case "$OS" in

        Darwin)

            timestamp=$(stat -f "%B" "$file") || timestamp=0

            if [[ ! "$timestamp" =~ ^-?[0-9]+$ ||
                  "$timestamp" == "0" ||
                  "$timestamp" == "-1" ]]; then

                timestamp=$(stat -f "%m" "$file") || return 1
                DATE_METHOD="Modification date"

            fi

            FILE_DATE=$(date -r "$timestamp" "+%Y-%m-%B") || return 1

            FILE_SIZE=$(stat -f "%z" "$file") || return 1

            ;;

        Linux)

            timestamp=$(stat -c "%W" "$file") || timestamp=0

            if [[ ! "$timestamp" =~ ^-?[0-9]+$ ||
                  "$timestamp" == "0" ||
                  "$timestamp" == "-1" ]]; then

                timestamp=$(stat -c "%Y" "$file") || return 1
                DATE_METHOD="Modification date"

            fi

            FILE_DATE=$(date -d "@$timestamp" "+%Y-%m-%B") || return 1

            FILE_SIZE=$(stat -c "%s" "$file") || return 1

            ;;

    esac

    # Validate metadata without restricting the current year.

    [[ "$FILE_DATE" =~ ^[0-9]{4}-[0-9]{2}-[A-Za-z]+$ ]] || return 1
    [[ "$FILE_SIZE" =~ ^[0-9]+$ ]] || return 1

    return 0
}


# Capture file identity, size, and timestamps.
# Used to detect changes after the preview.

get_file_signature() {

    case "$OS" in

        Darwin)
            stat -f "%d:%i:%z:%m:%c:%B" "$1"
            ;;

        Linux)
            stat -c "%d:%i:%s:%Y:%Z:%W" "$1"
            ;;

    esac
}


# ------------------------------------------------------------
# VALIDATE CONFIGURATION
# ------------------------------------------------------------

if [[ ! -d "$SOURCE" ]]; then

    printf '%sERROR: Source directory does not exist.%s\n' \
        "$RED" "$RESET"

    printf 'Source: %s\n' "$SOURCE"

    exit 1

fi

SOURCE=$(cd "$SOURCE" && pwd -P) || exit 1

case "$DESTINATION" in
    /*)
        ;;
    *)
        printf '%sERROR: Destination must be an absolute path.%s\n' \
            "$RED" "$RESET"
        exit 1
        ;;
esac

DESTINATION="${DESTINATION%/}"

if [[ -z "$DESTINATION" ]] ||
   ! destination_available "$DESTINATION"; then

    printf '%sERROR: Invalid destination directory.%s\n' \
        "$RED" "$RESET"

    exit 1

fi


# ------------------------------------------------------------
# APPLICATION HEADER
# ------------------------------------------------------------

printf '\n'
separator

printf '%s%sCODE STRUCTURE%s\n' "$BOLD" "$CYAN" "$RESET"

printf '%sAUTOMATIC MONTHLY FILE ORGANIZER%s\n' \
    "$BOLD" "$RESET"

printf '%sVersion %s | macOS & Linux%s\n' \
    "$DIM" "$VERSION" "$RESET"

separator

printf '%-20s %s\n' "Operating system:" "$OS_NAME"
printf '%-20s %s\n' "Source:" "$SOURCE"
printf '%-20s %s\n' "Destination:" "$DESTINATION"
printf '%-20s %s\n' "Sorting method:" "Creation date with fallback"
printf '%-20s %s\n' "Year range:" "All supported years"

printf '%-20s %s%s%s\n' \
    "Current mode:" "$YELLOW" "DRY RUN" "$RESET"

separator


# ------------------------------------------------------------
# INITIALIZE PREVIEW
# ------------------------------------------------------------

files=()
targets=()
folder_dates=()
sizes=()
signatures=()
date_methods=()

unique_months=()
unique_years=()

duplicates=()
preview_errors=()

ready=0
duplicate_count=0
error_count=0
ignored_count=0
fallback_count=0

total_bytes=0

year_count=0
folder_count=0

new_year_count=0
new_folder_count=0

unset GLOBIGNORE
shopt -s nullglob
shopt -u dotglob


# ------------------------------------------------------------
# SCAN SOURCE DIRECTORY
# ------------------------------------------------------------

section "SCANNING SOURCE DIRECTORY"

printf '%sAnalyzing files and determining destinations...%s\n' \
    "$DIM" "$RESET"

for file in "$SOURCE"/*; do

    # Ignore directories, symbolic links, and non-regular files.

    if [[ ! -f "$file" || -L "$file" ]]; then

        ((ignored_count+=1))

        continue

    fi

    # Capture identity before reading metadata.

    if ! signature=$(get_file_signature "$file"); then

        preview_errors+=("$file")
        ((error_count+=1))

        continue

    fi

    # Read file date and size.

    if ! get_file_metadata "$file"; then

        preview_errors+=("$file")
        ((error_count+=1))

        continue

    fi

    # Verify file did not change while being analyzed.

    if ! latest_signature=$(get_file_signature "$file") ||
       [[ "$latest_signature" != "$signature" ]]; then

        preview_errors+=("$file")
        ((error_count+=1))

        continue

    fi

    # Dynamically determine year and month.
    # No hardcoded year restrictions.

    year="${FILE_DATE:0:4}"

    target="$DESTINATION/$year/$FILE_DATE"

    filename="${file##*/}"

    # Reject invalid destination paths.

    if ! destination_available "$target"; then

        preview_errors+=("$file")
        ((error_count+=1))

        continue

    fi

    # Prevent overwriting existing destination files.

    if [[ -e "$target/$filename" ||
          -L "$target/$filename" ]]; then

        duplicates+=("$file")

        ((duplicate_count+=1))

        continue

    fi

    # Store the exact proposed move.

    files+=("$file")
    targets+=("$target")
    folder_dates+=("$FILE_DATE")
    sizes+=("$FILE_SIZE")
    signatures+=("$signature")
    date_methods+=("$DATE_METHOD")

    ((ready+=1))
    ((total_bytes+=FILE_SIZE))

    if [[ "$DATE_METHOD" == "Modification date" ]]; then

        ((fallback_count+=1))

    fi

    # Track unique years.

    found=false

    for existing_year in "${unique_years[@]}"; do

        if [[ "$existing_year" == "$year" ]]; then

            found=true
            break

        fi

    done

    if [[ "$found" == false ]]; then

        unique_years+=("$year")

        ((year_count+=1))

        if [[ ! -d "$DESTINATION/$year" ]]; then

            ((new_year_count+=1))

        fi

    fi

    # Track unique monthly folders.

    found=false

    for existing_month in "${unique_months[@]}"; do

        if [[ "$existing_month" == "$FILE_DATE" ]]; then

            found=true
            break

        fi

    done

    if [[ "$found" == false ]]; then

        unique_months+=("$FILE_DATE")

        ((folder_count+=1))

        if [[ ! -d "$target" ]]; then

            ((new_folder_count+=1))

        fi

    fi

done


# ------------------------------------------------------------
# DISPLAY CHRONOLOGICALLY GROUPED PREVIEW
# ------------------------------------------------------------

section "PROPOSED FILE ORGANIZATION"

if [[ "$ready" -gt 0 ]]; then

    previous_year=""

    while IFS= read -r month; do

        [[ -n "$month" ]] || continue

        year="${month:0:4}"
        folder="$DESTINATION/$year/$month"

        # Display year heading.

        if [[ "$year" != "$previous_year" ]]; then

            printf '\n%s%sYEAR %s%s\n' \
                "$BOLD" "$CYAN" "$year" "$RESET"

            separator

            previous_year="$year"

        fi

        folder_files=0
        folder_bytes=0

        for ((i=0; i<ready; i++)); do

            if [[ "${folder_dates[$i]}" == "$month" ]]; then

                ((folder_files+=1))
                ((folder_bytes+=sizes[i]))

            fi

        done

        # Display monthly folder heading.

        printf '\n  %s%s%s%s\n' \
            "$BOLD" "$YELLOW" "$month" "$RESET"

        printf '  %s%d file(s) | %s%s\n' \
            "$DIM" \
            "$folder_files" \
            "$(human_size "$folder_bytes")" \
            "$RESET"

        if [[ ! -d "$folder" ]]; then

            printf '  %s[NEW FOLDER]%s\n' "$BLUE" "$RESET"

        fi

        displayed=0

        # Display individual files.

        for ((i=0; i<ready; i++)); do

            if [[ "${folder_dates[$i]}" != "$month" ]]; then

                continue

            fi

            ((displayed+=1))

            if [[ "$displayed" -eq "$folder_files" ]]; then

                branch="└──"

            else

                branch="├──"

            fi

            filename="${files[$i]##*/}"

            printf '    %s %s %s(%s)%s' \
                "$branch" \
                "$(display_name "$filename")" \
                "$DIM" \
                "$(human_size "${sizes[$i]}")" \
                "$RESET"

            if [[ "${date_methods[$i]}" == "Modification date" ]]; then

                printf ' %s[modified date]%s' \
                    "$YELLOW" "$RESET"

            fi

            printf '\n'

        done

    done < <(printf '%s\n' "${unique_months[@]}" | sort)

else

    printf '%sNo eligible files found to organize.%s\n' \
        "$YELLOW" "$RESET"

fi


# ------------------------------------------------------------
# DUPLICATE WARNINGS
# ------------------------------------------------------------

if [[ "$duplicate_count" -gt 0 ]]; then

    section "DUPLICATE FILES"

    printf '%sThese files will remain in the source directory.%s\n' \
        "$YELLOW" "$RESET"

    for file in "${duplicates[@]}"; do

        printf '  %s[SKIP]%s %s\n' \
            "$YELLOW" \
            "$RESET" \
            "$(display_name "${file##*/}")"

    done

fi


# ------------------------------------------------------------
# PREVIEW WARNINGS
# ------------------------------------------------------------

if [[ "$error_count" -gt 0 ]]; then

    section "PREVIEW WARNINGS"

    printf 'Unable to safely prepare the following files:\n'

    for file in "${preview_errors[@]}"; do

        printf '  %s[ERROR]%s %s\n' \
            "$RED" \
            "$RESET" \
            "$(display_name "${file##*/}")"

    done

fi


# ------------------------------------------------------------
# PREVIEW SUMMARY
# ------------------------------------------------------------

section "PREVIEW SUMMARY"

printf '%-32s %s%d%s\n' \
    "Files ready to move:" \
    "$GREEN" "$ready" "$RESET"

printf '%-32s %s%d%s\n' \
    "Duplicate files:" \
    "$YELLOW" "$duplicate_count" "$RESET"

printf '%-32s %d\n' \
    "Ignored visible entries:" "$ignored_count"

printf '%-32s %s%d%s\n' \
    "Years represented:" \
    "$BLUE" "$year_count" "$RESET"

printf '%-32s %d\n' \
    "New year folders required:" "$new_year_count"

printf '%-32s %s%d%s\n' \
    "Target monthly folders:" \
    "$BLUE" "$folder_count" "$RESET"

printf '%-32s %d\n' \
    "New monthly folders required:" "$new_folder_count"

printf '%-32s %s\n' \
    "Total file size:" "$(human_size "$total_bytes")"

printf '%-32s %d\n' \
    "Modification date fallbacks:" "$fallback_count"

printf '%-32s %d\n' \
    "Preview errors:" "$error_count"

separator

if [[ "$error_count" -eq 0 ]]; then

    printf '%sPreview completed successfully.%s\n' \
        "$GREEN" "$RESET"

else

    printf '%sPreview completed with warnings.%s\n' \
        "$YELLOW" "$RESET"

fi

printf '%sNo files or directories have been modified.%s\n' \
    "$DIM" "$RESET"


# ------------------------------------------------------------
# PREVIEW-ONLY MODE
# ------------------------------------------------------------

if [[ "$PREVIEW_ONLY" == true ]]; then

    printf '\nPreview-only mode. No files were moved.\n'

    footer

    if [[ "$error_count" -gt 0 ]]; then
        exit 1
    fi

    exit 0

fi


# ------------------------------------------------------------
# EXIT IF NOTHING TO MOVE
# ------------------------------------------------------------

if [[ "$ready" -eq 0 ]]; then

    printf '\nNothing to move. Exiting safely.\n'

    footer

    if [[ "$error_count" -gt 0 ]]; then
        exit 1
    fi

    exit 0

fi


# ------------------------------------------------------------
# INTERACTIVE CONFIRMATION
# ------------------------------------------------------------

# Never move files without interactive terminal input.

if [[ ! -t 0 ]]; then

    printf '\nNo interactive input available. Preview only.\n'

    footer

    exit 0

fi

printf '\n%sProceed with moving these %d file(s)? [y/N]: %s' \
    "$BOLD$YELLOW" "$ready" "$RESET"

if ! read -r confirm; then

    confirm=""

fi

case "$confirm" in

    y|Y|yes|Yes|YES)
        ;;

    *)

        printf '\n%sOperation cancelled.%s\n' \
            "$YELLOW" "$RESET"

        printf 'No files were moved.\n'

        footer

        exit 0

        ;;

esac


# ------------------------------------------------------------
# EXECUTE APPROVED MOVES
# ------------------------------------------------------------

section "ORGANIZING FILES"

moved=0
move_skipped=0
failed=0
moved_bytes=0

for ((i=0; i<ready; i++)); do

    file="${files[$i]}"
    target="${targets[$i]}"
    filename="${file##*/}"

    # Confirm source is still a regular file.

    if [[ ! -f "$file" || -L "$file" ]]; then

        printf '%s[SKIP]%s %s - source unavailable\n' \
            "$YELLOW" "$RESET" \
            "$(display_name "$filename")"

        ((move_skipped+=1))

        continue

    fi

    # Verify file has not changed since the preview.

    if ! current_signature=$(get_file_signature "$file") ||
       [[ "$current_signature" != "${signatures[$i]}" ]]; then

        printf '%s[SKIP]%s %s - changed since preview\n' \
            "$YELLOW" "$RESET" \
            "$(display_name "$filename")"

        ((move_skipped+=1))

        continue

    fi

    # Recheck destination directory.

    if ! destination_available "$target"; then

        printf '%s[FAIL]%s %s - invalid destination\n' \
            "$RED" "$RESET" \
            "$(display_name "$filename")"

        ((failed+=1))

        continue

    fi

    # Recheck for destination conflicts.

    if [[ -e "$target/$filename" ||
          -L "$target/$filename" ]]; then

        printf '%s[SKIP]%s %s - destination exists\n' \
            "$YELLOW" "$RESET" \
            "$(display_name "$filename")"

        ((move_skipped+=1))

        continue

    fi

    # Automatically create missing year and month directories.

    if ! mkdir -p "$target"; then

        printf '%s[FAIL]%s %s - cannot create directory\n' \
            "$RED" "$RESET" \
            "$(display_name "$filename")"

        ((failed+=1))

        continue

    fi

    # Move without intentionally overwriting existing files.

    if mv -n "$file" "$target/"; then

        if [[ ! -e "$file" &&
              ! -L "$file" &&
              -f "$target/$filename" ]]; then

            printf '%s[MOVED]%s %s\n' \
                "$GREEN" \
                "$RESET" \
                "$(display_name "$filename")"

            printf '        -> %s/%s/\n' \
                "${folder_dates[$i]:0:4}" \
                "${folder_dates[$i]}"

            ((moved+=1))
            ((moved_bytes+=sizes[i]))

        else

            printf '%s[SKIP]%s %s - move not completed\n' \
                "$YELLOW" "$RESET" \
                "$(display_name "$filename")"

            ((move_skipped+=1))

        fi

    else

        printf '%s[FAIL]%s %s\n' \
            "$RED" "$RESET" \
            "$(display_name "$filename")"

        ((failed+=1))

    fi

done


# ------------------------------------------------------------
# FINAL EXECUTION REPORT
# ------------------------------------------------------------

section "ORGANIZATION REPORT"

printf '%-32s %d\n' \
    "Files approved:" "$ready"

printf '%-32s %s%d%s\n' \
    "Files successfully moved:" \
    "$GREEN" "$moved" "$RESET"

printf '%-32s %d\n' \
    "Duplicates skipped:" "$duplicate_count"

printf '%-32s %d\n' \
    "Skipped during execution:" "$move_skipped"

printf '%-32s %d\n' \
    "Preview errors:" "$error_count"

printf '%-32s %s%d%s\n' \
    "Failed moves:" "$RED" "$failed" "$RESET"

printf '%-32s %s\n' \
    "Total data organized:" "$(human_size "$moved_bytes")"

printf '%-32s %s\n' \
    "Destination:" "$DESTINATION"

separator

if [[ "$failed" -eq 0 &&
      "$move_skipped" -eq 0 &&
      "$error_count" -eq 0 ]]; then

    printf '%sOrganization completed successfully.%s\n' \
        "$GREEN" "$RESET"

else

    printf '%sOrganization completed with warnings.%s\n' \
        "$YELLOW" "$RESET"

fi

footer

if [[ "$failed" -gt 0 ||
      "$move_skipped" -gt 0 ||
      "$error_count" -gt 0 ]]; then

    exit 1

fi

exit 0
