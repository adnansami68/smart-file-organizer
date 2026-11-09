# Smart File Organizer & Permission Manager

A menu-driven UNIX/Bash project for an Operating Systems course.

## Features

1. Scan files in `TestFiles` and `OrganizedFiles` and show category counts.
2. Automatically organize files from `TestFiles` by extension.
3. Search for files by full or partial filename.
4. View and change UNIX file permissions with `chmod` and `stat`.
5. Create, rename, copy, move, and delete files inside the sample workspace.
6. Record important actions in `logs/activity.log`.

## Requirements

- Linux, Ubuntu, or WSL2 with Bash.
- Standard GNU/Linux utilities: `find`, `sort`, `stat`, `chmod`, `mkdir`, `mv`, `cp`, `rm`, `date`.
- No third-party packages are required.

## Run in VS Code Terminal

Open this project folder in VS Code. Select a Bash/Linux terminal and run:

```bash
chmod +x smart_organizer.sh
./smart_organizer.sh
```

## Add sample files

Put test files directly inside `TestFiles/`, or create quick empty test files:

```bash
touch TestFiles/notes.txt TestFiles/report.pdf TestFiles/photo.jpg
touch TestFiles/song.mp3 TestFiles/video.mp4 TestFiles/program.c
```

Then choose **2. Organize Files Automatically** from the program menu.

## File categories

- `PDFs`: `.pdf`
- `Images`: `.jpg`, `.jpeg`, `.png`, `.gif`, `.bmp`, `.svg`, `.webp`, `.tif`, `.tiff`
- `Documents`: `.doc`, `.docx`, `.txt`, `.rtf`, `.odt`, `.md`, `.csv`, `.xls`, `.xlsx`, `.ppt`, `.pptx`
- `Media`: common audio and video extensions
- `Code`: common programming and web extensions
- `Archives`: `.zip`, `.tar`, `.gz`, `.bz2`, `.xz`, `.7z`, `.rar`
- `Others`: unrecognized extensions and files without extensions

## Safety notes

- Use only sample files in this project's `TestFiles/` folder when demonstrating the project.
- The organizer never overwrites a file already present in a destination category folder; it skips the duplicate.
- File create/rename/copy/delete operations are restricted to direct files in `TestFiles/`.
- The manual move option moves a selected sample file to `OrganizedFiles/Manual/`.
- Permission management only lists files under `TestFiles/` and `OrganizedFiles/`.
- Do not run the program with `sudo`; it is not needed for this project.

## Suggested demonstration sequence

1. Add sample files to `TestFiles/`.
2. Run the scanner and capture the output.
3. Run the organizer and capture the output.
4. Search for a moved file and capture the result.
5. Change a sample file's permission (for example, `644`) and capture before/after values.
6. View the activity log and capture it.

## Project structure

```text
Smart-File-Organizer/
├── smart_organizer.sh
├── TestFiles/
├── OrganizedFiles/
├── logs/
│   └── activity.log
├── screenshots/
└── README.md
```
