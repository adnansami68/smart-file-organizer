
#!/bin/bash

# Smart File Organizer and Permission Manager

# Project folders
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEST_DIR="$PROJECT_DIR/TestFiles"
ORGANIZED_DIR="$PROJECT_DIR/OrganizedFiles"
LOG_DIR="$PROJECT_DIR/logs"
LOG_FILE="$LOG_DIR/activity.log"
MANUAL_DIR="$ORGANIZED_DIR/Manual"

# Create folders if they do not exist
mkdir -p "$TEST_DIR" "$ORGANIZED_DIR" "$LOG_DIR" "$MANUAL_DIR"
touch "$LOG_FILE"


# ---------------- Header ----------------

header() {
    clear
    echo "=============================================="
    echo "     SMART FILE ORGANIZER & PERMISSION MANAGER"
    echo "=============================================="
    echo "Project Location: $PROJECT_DIR"
    echo
}

pause() {
    echo
    read -p "Press Enter to continue..."
}

# Save activities in log file
log_activity() {
    echo "$(date): $1" >> "$LOG_FILE"
}


# ---------------- File Category ----------------

get_category() {
    filename="$1"
    extension="${filename##*.}"

    case "$extension" in
        pdf)
            echo "PDFs"
            ;;
        jpg|jpeg|png|gif|bmp)
            echo "Images"
            ;;
        doc|docx|txt|rtf|csv|xls|xlsx|ppt|pptx)
            echo "Documents"
            ;;
        mp3|wav|mp4|mkv|avi|mov)
            echo "Media"
            ;;
        c|cpp|h|java|py|js|html|css|php|sh|sql)
            echo "Code"
            ;;
        zip|tar|gz|rar|7z)
            echo "Archives"
            ;;
        *)
            echo "Others"
            ;;
    esac
}


# ---------------- Feature 1: Scan Files ----------------

scan_files() {
    header
    echo "========== FILE SCANNER =========="

    total=0
    pdf=0
    images=0
    documents=0
    media=0
    code=0
    archives=0
    others=0

    for file in "$TEST_DIR"/* "$ORGANIZED_DIR"/*/*; do

        if [ -f "$file" ]; then

            total=$((total + 1))
            category=$(get_category "${file##*/}")

            case "$category" in
                PDFs)
                    pdf=$((pdf + 1))
                    ;;
                Images)
                    images=$((images + 1))
                    ;;
                Documents)
                    documents=$((documents + 1))
                    ;;
                Media)
                    media=$((media + 1))
                    ;;
                Code)
                    code=$((code + 1))
                    ;;
                Archives)
                    archives=$((archives + 1))
                    ;;
                *)
                    others=$((others + 1))
                    ;;
            esac
        fi
    done

    echo
    echo "Total Files : $total"
    echo "PDF Files   : $pdf"
    echo "Images      : $images"
    echo "Documents   : $documents"
    echo "Media       : $media"
    echo "Code Files  : $code"
    echo "Archives    : $archives"
    echo "Others      : $others"

    log_activity "Scanned files. Total files: $total"
    pause
}


# ---------------- Feature 2: Automatic Organizer ----------------

organize_files() {
    header
    echo "========== AUTOMATIC FILE ORGANIZER =========="

    moved=0
    skipped=0

    for file in "$TEST_DIR"/*; do

        if [ -f "$file" ]; then

            filename="${file##*/}"
            category=$(get_category "$filename")

            mkdir -p "$ORGANIZED_DIR/$category"

            if [ -e "$ORGANIZED_DIR/$category/$filename" ]; then
                echo "Skipped: $filename"
                skipped=$((skipped + 1))
            else
                mv "$file" "$ORGANIZED_DIR/$category/"

                echo "Moved: $filename -> $category"
                moved=$((moved + 1))

                log_activity "Moved $filename to $category"
            fi
        fi
    done

    echo
    echo "Organizer Finished!"
    echo "Moved Files: $moved"
    echo "Skipped Files: $skipped"

    pause
}


# ---------------- Feature 3: Search Files ----------------

search_files() {
    header
    echo "========== FILE SEARCH =========="

    read -p "Enter file name or keyword: " query

    if [ -z "$query" ]; then
        echo "Search text cannot be empty."
        pause
        return
    fi

    echo
    echo "Search Results:"

    found=0

    while IFS= read -r file; do
        echo "${file#$PROJECT_DIR/}"
        found=$((found + 1))
    done < <(find "$TEST_DIR" "$ORGANIZED_DIR" -type f -iname "*$query*")

    if [ "$found" -eq 0 ]; then
        echo "No file found."
    else
        echo
        echo "Total files found: $found"
    fi

    log_activity "Searched for $query"
    pause
}


# ---------------- Feature 4: Permission Manager ----------------

permission_manager() {
    header
    echo "========== PERMISSION MANAGER =========="

    files=()

    while IFS= read -r file; do
        files+=("$file")
    done < <(find "$TEST_DIR" "$ORGANIZED_DIR" -type f)

    if [ ${#files[@]} -eq 0 ]; then
        echo "No files found."
        pause
        return
    fi

    echo "Available Files:"

    for i in "${!files[@]}"; do
        echo "$((i + 1)). ${files[$i]#$PROJECT_DIR/}"
    done

    echo
    read -p "Choose file number: " choice

    if ! [[ "$choice" =~ ^[0-9]+$ ]] ||
       [ "$choice" -lt 1 ] ||
       [ "$choice" -gt ${#files[@]} ]; then

        echo "Invalid choice."
        pause
        return
    fi

    selected="${files[$((choice - 1))]}"

    echo
    echo "Selected File: ${selected#$PROJECT_DIR/}"
    echo "Current Permission:"
    stat -c "%A (%a)" "$selected"

    echo
    echo "1. 644 - Read and Write"
    echo "2. 600 - Owner Only"
    echo "3. 755 - Full Access"
    echo "4. 700 - Owner Full Access"
    echo "5. 444 - Read Only"
    echo "6. Custom Permission"

    read -p "Choose permission: " option

    case "$option" in
        1) mode="644" ;;
        2) mode="600" ;;
        3) mode="755" ;;
        4) mode="700" ;;
        5) mode="444" ;;
        6)
            read -p "Enter permission mode: " mode

            if ! [[ "$mode" =~ ^[0-7]{3,4}$ ]]; then
                echo "Invalid permission mode."
                pause
                return
            fi
            ;;
        *)
            echo "Invalid choice."
            pause
            return
            ;;
    esac

    chmod "$mode" "$selected"

    echo
    echo "Permission Updated Successfully!"
    echo "New Permission:"
    stat -c "%A (%a)" "$selected"

    log_activity "Changed permission of ${selected##*/} to $mode"

    pause
}


# ---------------- File Selection Function ----------------

select_test_file() {
    files=()

    for file in "$TEST_DIR"/*; do
        if [ -f "$file" ]; then
            files+=("$file")
        fi
    done

    if [ ${#files[@]} -eq 0 ]; then
        echo "No files available in TestFiles."
        return 1
    fi

    echo "Available Files:"

    for i in "${!files[@]}"; do
        echo "$((i + 1)). ${files[$i]##*/}"
    done

    read -p "Choose file number: " choice

    if ! [[ "$choice" =~ ^[0-9]+$ ]] ||
       [ "$choice" -lt 1 ] ||
       [ "$choice" -gt ${#files[@]} ]; then

        echo "Invalid choice."
        return 1
    fi

    selected="${files[$((choice - 1))]}"
    return 0
}


# ---------------- Feature 5: File Management ----------------

file_management() {

    while true; do

        header
        echo "========== FILE MANAGEMENT =========="

        echo "1. List Files"
        echo "2. Create File"
        echo "3. Rename File"
        echo "4. Copy File"
        echo "5. Move File"
        echo "6. Delete File"
        echo "7. Back to Main Menu"

        echo
        read -p "Enter your choice: " choice

        case "$choice" in

            1)
                echo
                echo "Files in TestFiles:"

                found=0

                for file in "$TEST_DIR"/*; do
                    if [ -f "$file" ]; then
                        echo "- ${file##*/}"
                        found=$((found + 1))
                    fi
                done

                if [ "$found" -eq 0 ]; then
                    echo "No files found."
                fi

                pause
                ;;

            2)
                read -p "Enter new file name: " name

                if [ -z "$name" ] || [[ "$name" == */* ]] ||
                   [ "$name" = "." ] || [ "$name" = ".." ]; then

                    echo "Invalid file name."

                elif [ -e "$TEST_DIR/$name" ]; then
                    echo "File already exists."

                else
                    touch "$TEST_DIR/$name"
                    echo "File created successfully."

                    log_activity "Created file $name"
                fi

                pause
                ;;

            3)
                if select_test_file; then

                    read -p "Enter new name: " new_name

                    if [ -z "$new_name" ] || [[ "$new_name" == */* ]] ||
                       [ "$new_name" = "." ] || [ "$new_name" = ".." ]; then

                        echo "Invalid file name."

                    elif [ -e "$TEST_DIR/$new_name" ]; then
                        echo "This name already exists."

                    else
                        mv "$selected" "$TEST_DIR/$new_name"
                        echo "File renamed successfully."

                        log_activity "Renamed file to $new_name"
                    fi
                fi

                pause
                ;;

            4)
                if select_test_file; then

                    read -p "Enter copy name: " new_name

                    if [ -z "$new_name" ] || [[ "$new_name" == */* ]] ||
                       [ "$new_name" = "." ] || [ "$new_name" = ".." ]; then

                        echo "Invalid file name."

                    elif [ -e "$TEST_DIR/$new_name" ]; then
                        echo "This name already exists."

                    else
                        cp "$selected" "$TEST_DIR/$new_name"
                        echo "File copied successfully."

                        log_activity "Copied file as $new_name"
                    fi
                fi

                pause
                ;;

            5)
                if select_test_file; then

                    if [ -e "$MANUAL_DIR/${selected##*/}" ]; then
                        echo "File already exists in Manual folder."
                    else
                        mv "$selected" "$MANUAL_DIR/"
                        echo "File moved to OrganizedFiles/Manual."

                        log_activity "Moved ${selected##*/} to Manual folder"
                    fi
                fi

                pause
                ;;

            6)
                if select_test_file; then

                    read -p "Are you sure you want to delete this file? (yes/no): " confirm

                    if [ "$confirm" = "yes" ]; then
                        rm "$selected"
                        echo "File deleted successfully."

                        log_activity "Deleted ${selected##*/}"
                    else
                        echo "Delete cancelled."
                    fi
                fi

                pause
                ;;

            7)
                return
                ;;

            *)
                echo "Invalid choice."
                pause
                ;;
        esac
    done
}


# ---------------- Feature 6: Activity Logs ----------------

view_logs() {
    header
    echo "========== ACTIVITY LOGS =========="

    if [ -s "$LOG_FILE" ]; then
        cat "$LOG_FILE"
    else
        echo "No activity found."
    fi

    pause
}


# ---------------- Project Information ----------------

project_information() {
    header

    echo "PROJECT TITLE"
    echo "Smart File Organizer & Permission Manager"

    echo
    echo "DEVELOPER"
    echo "Name: Md. Adnan Sami"

    echo
    echo "COURSE INFORMATION"
    echo "Course: Operating System"
    echo "Language: Bash Shell Scripting"
    echo "Platform: Linux / UNIX"

    echo
    echo "PROJECT FEATURES"
    echo "1. File Scanner"
    echo "2. Automatic File Organizer"
    echo "3. File Search"
    echo "4. Permission Manager"
    echo "5. File Management"
    echo "6. Activity Logger"

    echo
    echo "PROJECT DESCRIPTION"
    echo "This project helps users manage files easily."
    echo "It can organize, search, copy, move and delete files."
    echo "It can also change file permissions and save activities."

    echo
    echo "All file operations are limited to the project folders."

    pause
}


# ---------------- Main Menu ----------------

while true; do

    header

    echo "1. Scan Directory"
    echo "2. Organize Files Automatically"
    echo "3. Search Files"
    echo "4. Manage File Permissions"
    echo "5. File Management"
    echo "6. View Activity Logs"
    echo "7. Project Information"
    echo "8. Exit"

    echo
    read -p "Enter your choice: " choice

    case "$choice" in

        1)
            scan_files
            ;;

        2)
            organize_files
            ;;

        3)
            search_files
            ;;

        4)
            permission_manager
            ;;

        5)
            file_management
            ;;

        6)
            view_logs
            ;;

        7)
            project_information
            ;;

        8)
            log_activity "Program exited."
            echo "Thank you for using the project!"
            break
            ;;

        *)
            echo "Invalid choice. Please try again."
            pause
            ;;
    esac

done
