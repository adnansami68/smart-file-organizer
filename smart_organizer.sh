#!/usr/bin/env bash
# Smart File Organizer & Permission Manager
# A safe, menu-driven UNIX/Bash course project.
# All file operations are restricted to this project workspace.

set -o errexit
set -o nounset
set -o pipefail

# ----------------------------- Configuration -----------------------------
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TEST_DIR="$PROJECT_DIR/TestFiles"
ORGANIZED_DIR="$PROJECT_DIR/OrganizedFiles"
LOG_DIR="$PROJECT_DIR/logs"
LOG_FILE="$LOG_DIR/activity.log"
MANUAL_DIR="$ORGANIZED_DIR/Manual"

# Basic terminal colors (the program still works if colors are unsupported).
if [[ -t 1 ]]; then
    RED=$'\033[0;31m'
    GREEN=$'\033[0;32m'
    YELLOW=$'\033[0;33m'
    BLUE=$'\033[0;34m'
    CYAN=$'\033[0;36m'
    BOLD=$'\033[1m'
    RESET=$'\033[0m'
else
    RED=""; GREEN=""; YELLOW=""; BLUE=""; CYAN=""; BOLD=""; RESET=""
fi

# Ensure the required workspace exists before any feature is used.
mkdir -p -- "$TEST_DIR" "$ORGANIZED_DIR" "$LOG_DIR" "$PROJECT_DIR/screenshots"
touch -- "$LOG_FILE"

# ----------------------------- Utility functions -----------------------------
print_header() {
    clear 2>/dev/null || true
    printf '%s\n' "${CYAN}${BOLD}============================================================${RESET}"
    printf '%s\n' "${CYAN}${BOLD}       SMART FILE ORGANIZER & PERMISSION MANAGER${RESET}"
    printf '%s\n' "${CYAN}${BOLD}============================================================${RESET}"
    printf 'Workspace: %s\n\n' "$PROJECT_DIR"
}

success() { printf '%s[+] %s%s\n' "$GREEN" "$*" "$RESET"; }
info()    { printf '%s[*] %s%s\n' "$BLUE" "$*" "$RESET"; }
warning() { printf '%s[!] %s%s\n' "$YELLOW" "$*" "$RESET"; }
error()   { printf '%s[ERROR] %s%s\n' "$RED" "$*" "$RESET" >&2; }

pause_screen() {
    printf '\n'
    read -r -p "Press Enter to continue... " _ || true
}

log_action() {
    local message="$1"
    printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$message" >> "$LOG_FILE"
}

# Accept a single filename, never a path. This prevents ../ and absolute-path access.
is_safe_filename() {
    local name="$1"
    [[ -n "$name" && "$name" != "." && "$name" != ".." && "$name" != */* ]]
}

# Return the category for a file based only on its extension.
get_category() {
    local filename="${1##*/}"
    local extension=""

    # Dotfiles such as .bashrc are treated as Others, not as files with an extension.
    if [[ "$filename" == .* && "$filename" != *.*.* ]]; then
        printf '%s\n' "Others"
        return
    fi

    if [[ "$filename" == *.* ]]; then
        extension="${filename##*.}"
        extension="${extension,,}"
    fi

    case "$extension" in
        pdf) printf '%s\n' "PDFs" ;;
        jpg|jpeg|png|gif|bmp|svg|webp|tif|tiff) printf '%s\n' "Images" ;;
        doc|docx|txt|rtf|odt|md|csv|xls|xlsx|ppt|pptx) printf '%s\n' "Documents" ;;
        mp3|wav|flac|ogg|m4a|aac|mp4|mkv|mov|avi|webm) printf '%s\n' "Media" ;;
        c|h|cpp|hpp|cc|java|py|js|ts|html|css|php|sh|bash|sql|json|xml) printf '%s\n' "Code" ;;
        zip|tar|gz|bz2|xz|7z|rar) printf '%s\n' "Archives" ;;
        *) printf '%s\n' "Others" ;;
    esac
}

# Collect files safely (including spaces in filenames) using NUL delimiters.
collect_all_files() {
    mapfile -d '' -t ALL_FILES < <(find "$TEST_DIR" "$ORGANIZED_DIR" -type f -print0 2>/dev/null | sort -z)
}

collect_test_files() {
    mapfile -d '' -t TEST_FILES < <(find "$TEST_DIR" -mindepth 1 -maxdepth 1 -type f -print0 2>/dev/null | sort -z)
}

show_relative_path() {
    local path="$1"
    printf '%s' "${path#"$PROJECT_DIR"/}"
}

# Choose one regular file from a given directory. Result is stored in SELECTED_FILE.
SELECTED_FILE=""
select_file_from_dir() {
    local directory="$1"
    local label="$2"
    local -a files=()
    local i choice

    mapfile -d '' -t files < <(find "$directory" -mindepth 1 -maxdepth 1 -type f -print0 2>/dev/null | sort -z)
    if (( ${#files[@]} == 0 )); then
        warning "No files found in $label."
        SELECTED_FILE=""
        return 1
    fi

    printf '\n%s\n' "$label files:"
    for i in "${!files[@]}"; do
        printf '  %d. %s\n' "$((i + 1))" "${files[$i]##*/}"
    done

    read -r -p "Choose a file number: " choice || return 1
    if [[ ! "$choice" =~ ^[0-9]+$ ]] || (( choice < 1 || choice > ${#files[@]} )); then
        error "Invalid selection."
        SELECTED_FILE=""
        return 1
    fi

    SELECTED_FILE="${files[$((choice - 1))]}"
    return 0
}

# ----------------------------- Feature 1: File Scanner -----------------------------
scan_directory() {
    local total=0 pdfs=0 images=0 documents=0 media=0 code=0 archives=0 others=0
    local file category

    print_header
    printf '%s\n' "${BOLD}FILE SCANNER${RESET}"
    info "Scanning TestFiles and OrganizedFiles..."

    collect_all_files
    total=${#ALL_FILES[@]}

    for file in "${ALL_FILES[@]}"; do
        category="$(get_category "$file")"
        case "$category" in
            PDFs) ((pdfs += 1)) ;;
            Images) ((images += 1)) ;;
            Documents) ((documents += 1)) ;;
            Media) ((media += 1)) ;;
            Code) ((code += 1)) ;;
            Archives) ((archives += 1)) ;;
            *) ((others += 1)) ;;
        esac
    done

    printf '\nTotal files: %d\n' "$total"
    printf '%-15s %d\n' "PDFs:" "$pdfs"
    printf '%-15s %d\n' "Images:" "$images"
    printf '%-15s %d\n' "Documents:" "$documents"
    printf '%-15s %d\n' "Media:" "$media"
    printf '%-15s %d\n' "Code:" "$code"
    printf '%-15s %d\n' "Archives:" "$archives"
    printf '%-15s %d\n' "Others:" "$others"
    log_action "Scanned workspace: $total file(s) found."
    pause_screen
}

# ----------------------------- Feature 2: Automatic Organizer -----------------------------
organize_files() {
    local -a files=()
    local file category destination filename moved=0 skipped=0

    print_header
    printf '%s\n' "${BOLD}AUTOMATIC FILE ORGANIZER${RESET}"
    mapfile -d '' -t files < <(find "$TEST_DIR" -mindepth 1 -maxdepth 1 -type f -print0 | sort -z)

    if (( ${#files[@]} == 0 )); then
        warning "TestFiles is empty. Add sample files before organizing."
        pause_screen
        return
    fi

    for file in "${files[@]}"; do
        filename="${file##*/}"
        category="$(get_category "$file")"
        destination="$ORGANIZED_DIR/$category"
        mkdir -p -- "$destination"

        # Never overwrite an existing file. A duplicate is left in TestFiles.
        if [[ -e "$destination/$filename" ]]; then
            warning "Skipped duplicate: $filename"
            ((skipped += 1))
            log_action "Organizer skipped duplicate: $filename (category: $category)."
            continue
        fi

        if mv -- "$file" "$destination/"; then
            success "Moved $filename -> $category/"
            ((moved += 1))
            log_action "Organized file: $filename -> $category/"
        else
            error "Could not move: $filename"
            log_action "ERROR: Failed to organize $filename."
        fi
    done

    printf '\nOrganizer finished. Moved: %d | Skipped: %d\n' "$moved" "$skipped"
    pause_screen
}

# ----------------------------- Feature 3: File Search -----------------------------
search_files() {
    local query
    local -a matches=()

    print_header
    printf '%s\n' "${BOLD}FILE SEARCH${RESET}"
    read -r -p "Enter full or partial file name: " query || return
    if [[ -z "$query" ]]; then
        error "Search text cannot be empty."
        pause_screen
        return
    fi

    mapfile -d '' -t matches < <(find "$TEST_DIR" "$ORGANIZED_DIR" -type f -iname "*$query*" -print0 2>/dev/null | sort -z)
    if (( ${#matches[@]} == 0 )); then
        warning "No matching files found for: $query"
    else
        success "Found ${#matches[@]} matching file(s):"
        for file in "${matches[@]}"; do
            printf '  - %s\n' "$(show_relative_path "$file")"
        done
    fi
    log_action "Searched for filename containing: $query (results: ${#matches[@]})."
    pause_screen
}

# ----------------------------- Feature 4: Permission Manager -----------------------------
permission_manager() {
    local -a files=()
    local i choice mode before after
    local selected=""

    print_header
    printf '%s\n' "${BOLD}FILE PERMISSION MANAGER${RESET}"
    collect_all_files
    files=("${ALL_FILES[@]}")

    if (( ${#files[@]} == 0 )); then
        warning "No files are available. Create or add files first."
        pause_screen
        return
    fi

    printf 'Available files:\n'
    for i in "${!files[@]}"; do
        printf '  %d. %s\n' "$((i + 1))" "$(show_relative_path "${files[$i]}")"
    done

    read -r -p "Choose a file number: " choice || return
    if [[ ! "$choice" =~ ^[0-9]+$ ]] || (( choice < 1 || choice > ${#files[@]} )); then
        error "Invalid selection."
        pause_screen
        return
    fi
    selected="${files[$((choice - 1))]}"

    before="$(stat -c '%A (numeric: %a)' -- "$selected" 2>/dev/null || true)"
    printf '\nSelected: %s\n' "$(show_relative_path "$selected")"
    printf 'Current permission: %s\n' "${before:-Unavailable}"
    printf '\nCommon permission modes:\n'
    printf '  1. 644  (owner: read/write; group & others: read)\n'
    printf '  2. 600  (owner: read/write only)\n'
    printf '  3. 755  (owner: full; group & others: read/execute)\n'
    printf '  4. 700  (owner: full access only)\n'
    printf '  5. 444  (read-only for everyone)\n'
    printf '  6. Enter a custom 3- or 4-digit octal mode\n'
    read -r -p "Choose permission option: " choice || return

    case "$choice" in
        1) mode="644" ;;
        2) mode="600" ;;
        3) mode="755" ;;
        4) mode="700" ;;
        5) mode="444" ;;
        6)
            read -r -p "Enter octal mode (example: 640): " mode || return
            if [[ ! "$mode" =~ ^[0-7]{3,4}$ ]]; then
                error "Invalid mode. Use exactly 3 or 4 octal digits (0-7)."
                pause_screen
                return
            fi
            ;;
        *)
            error "Invalid permission option."
            pause_screen
            return
            ;;
    esac

    if chmod "$mode" -- "$selected"; then
        after="$(stat -c '%A (numeric: %a)' -- "$selected")"
        success "Permission updated successfully."
        printf 'Before: %s\nAfter:  %s\n' "$before" "$after"
        log_action "Changed permission of $(show_relative_path "$selected") to $mode."
    else
        error "Permission change failed. Check file ownership and access rights."
        log_action "ERROR: Permission change failed for $(show_relative_path "$selected")."
    fi
    pause_screen
}

# ----------------------------- Feature 5: File Management -----------------------------
file_management() {
    local choice name new_name source destination confirm

    while true; do
        print_header
        printf '%s\n' "${BOLD}FILE MANAGEMENT (TestFiles workspace only)${RESET}"
        cat <<'MENU'
1. List files in TestFiles
2. Create an empty file
3. Rename a file
4. Copy a file
5. Move a file to OrganizedFiles/Manual
6. Delete a file
7. Back to main menu
MENU
        read -r -p "Choose an option: " choice || return

        case "$choice" in
            1)
                collect_test_files
                if (( ${#TEST_FILES[@]} == 0 )); then
                    warning "TestFiles is empty."
                else
                    printf '\nFiles in TestFiles:\n'
                    for source in "${TEST_FILES[@]}"; do
                        printf '  - %s\n' "${source##*/}"
                    done
                fi
                pause_screen
                ;;
            2)
                read -r -p "New filename: " name || return
                if ! is_safe_filename "$name"; then
                    error "Enter a simple filename only (no directory path)."
                elif [[ -e "$TEST_DIR/$name" ]]; then
                    error "A file with that name already exists."
                elif (umask 077; : > "$TEST_DIR/$name"); then
                    success "Created: $name"
                    log_action "Created file in TestFiles: $name."
                else
                    error "Could not create the file."
                fi
                pause_screen
                ;;
            3)
                if select_file_from_dir "$TEST_DIR" "TestFiles"; then
                    source="$SELECTED_FILE"
                    read -r -p "New filename: " new_name || return
                    if ! is_safe_filename "$new_name"; then
                        error "Enter a simple filename only (no directory path)."
                    elif [[ -e "$TEST_DIR/$new_name" ]]; then
                        error "A file with that name already exists."
                    elif mv -- "$source" "$TEST_DIR/$new_name"; then
                        success "Renamed to: $new_name"
                        log_action "Renamed TestFiles item ${source##*/} to $new_name."
                    else
                        error "Rename failed."
                    fi
                fi
                pause_screen
                ;;
            4)
                if select_file_from_dir "$TEST_DIR" "TestFiles"; then
                    source="$SELECTED_FILE"
                    read -r -p "Copy filename: " new_name || return
                    if ! is_safe_filename "$new_name"; then
                        error "Enter a simple filename only (no directory path)."
                    elif [[ -e "$TEST_DIR/$new_name" ]]; then
                        error "A file with that name already exists."
                    elif cp -- "$source" "$TEST_DIR/$new_name"; then
                        success "Copied as: $new_name"
                        log_action "Copied ${source##*/} as $new_name in TestFiles."
                    else
                        error "Copy failed."
                    fi
                fi
                pause_screen
                ;;
            5)
                if select_file_from_dir "$TEST_DIR" "TestFiles"; then
                    source="$SELECTED_FILE"
                    mkdir -p -- "$MANUAL_DIR"
                    destination="$MANUAL_DIR/${source##*/}"
                    if [[ -e "$destination" ]]; then
                        error "A file with that name already exists in OrganizedFiles/Manual."
                    elif mv -- "$source" "$MANUAL_DIR/"; then
                        success "Moved to OrganizedFiles/Manual/"
                        log_action "Manually moved ${source##*/} to OrganizedFiles/Manual/."
                    else
                        error "Move failed."
                    fi
                fi
                pause_screen
                ;;
            6)
                if select_file_from_dir "$TEST_DIR" "TestFiles"; then
                    source="$SELECTED_FILE"
                    read -r -p "Delete ${source##*/}? Type YES to confirm: " confirm || return
                    if [[ "$confirm" == "YES" ]]; then
                        if rm -- "$source"; then
                            success "File deleted."
                            log_action "Deleted file from TestFiles: ${source##*/}."
                        else
                            error "Delete failed."
                        fi
                    else
                        warning "Deletion cancelled."
                    fi
                fi
                pause_screen
                ;;
            7) return ;;
            *)
                error "Invalid option."
                pause_screen
                ;;
        esac
    done
}

# ----------------------------- Feature 6: Activity Logger -----------------------------
view_activity_logs() {
    print_header
    printf '%s\n' "${BOLD}ACTIVITY LOGS${RESET}"
    if [[ ! -s "$LOG_FILE" ]]; then
        warning "No activity has been recorded yet."
    else
        cat -- "$LOG_FILE"
    fi
    pause_screen
}

# ----------------------------- Help / Main Menu -----------------------------
show_help() {
    print_header
    cat <<'HELP'
                         PROJECT INFORMATION

PROJECT TITLE
  Smart File Organizer & Permission Manager

DEVELOPER INFORMATION
  Developed By       : Md. Adnan Sami
  Course              : Operating System
  Project Type        : UNIX / Bash Shell Implementation
  Programming Language: Bash Shell Scripting
  Platform            : Linux / UNIX (including WSL)

PROJECT OVERVIEW
  Smart File Organizer & Permission Manager is a menu-driven, Bash-based
  UNIX utility designed to simplify file organization and file management.
  It scans a designated workspace, classifies files by extension, organizes
  files into category-based directories, searches for files, manages UNIX
  permissions, and records important actions in an activity log.

CORE FEATURES
  1. Directory Scanner       - Counts files by category.
  2. Automatic File Organizer- Sorts files into folders by extension.
  3. File Search             - Finds files by full or partial name.
  4. Permission Manager      - Views and changes read/write/execute modes.
  5. File Management         - Creates, renames, copies, moves, and deletes
                               sample files within the project workspace.
  6. Activity Logger         - Records selected operations with timestamps.

SUPPORTED FILE CATEGORIES
  PDFs | Images | Documents | Media | Code | Archives | Others

SAFETY AND ACCESS SCOPE
  - Automatic organization processes files only from this project's
    TestFiles directory.
  - The organizer skips a file if a file with the same name already exists
    in its destination category; existing destination files are not
    overwritten.
  - Create, rename, copy, and delete operations are restricted to files
    directly inside the project's TestFiles directory.
  - The manual move operation sends a selected TestFiles item to
    OrganizedFiles/Manual/.
  - Permission management is limited to files found inside the project's
    TestFiles and OrganizedFiles directories.
  - Use sample files for demonstrations. Do not run this project with sudo.

ACADEMIC PURPOSE
  This project demonstrates practical use of Bash scripting and fundamental
  UNIX concepts, including directory handling, file operations, file
  permissions, command-line utilities, and activity logging.

HELP
    pause_screen
}

main_menu() {
    local choice
    while true; do
        print_header
        cat <<'MENU'
1. Scan Directory
2. Organize Files Automatically
3. Search Files
4. Manage File Permissions
5. File Management
6. View Activity Logs
7. Project Information / Help
8. Exit
MENU
        printf '\n'
        read -r -p "Enter your choice: " choice || break

        case "$choice" in
            1) scan_directory ;;
            2) organize_files ;;
            3) search_files ;;
            4) permission_manager ;;
            5) file_management ;;
            6) view_activity_logs ;;
            7) show_help ;;
            8)
                log_action "Program exited."
                success "Thank you for using Smart File Organizer!"
                break
                ;;
            *)
                error "Invalid choice. Please select 1-8."
                pause_screen
                ;;
        esac
    done
}

main_menu