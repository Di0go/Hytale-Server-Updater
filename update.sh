#!/bin/bash

# ---------------------------------------------------------
# 1. Setup & Checks
# ---------------------------------------------------------

# Determine where this script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
DOWNLOADER="$SCRIPT_DIR/hytale-downloader-linux-amd64"

# Usage Check
if [ -z "$1" ]; then
    echo "Usage: $0 <path_to_server_1> [path_to_server_2 ...]"
    echo "Example: $0 ../Prototype /opt/hytale/production"
    exit 1
fi

# Dependency Check: Downloader
if [ ! -f "$DOWNLOADER" ]; then
    echo "Error: Downloader not found at '$DOWNLOADER'"
    echo "Please ensure the Hytale downloader is in the same folder as this script."
    exit 1
fi

# Dependency Check: realpath
if ! command -v realpath &> /dev/null; then
    echo "Error: 'realpath' utility is missing. Please install it (usually part of coreutils)."
    exit 1
fi

# ---------------------------------------------------------
# 2. Resolve Server Paths
# ---------------------------------------------------------
RESOLVED_PATHS=()
for USER_PATH in "$@"; do
    if [ -d "$USER_PATH" ]; then
        # Convert user input to an absolute path (e.g., /home/user/Prototype)
        ABS_PATH=$(realpath "$USER_PATH")
        RESOLVED_PATHS+=("$ABS_PATH")
    else
        echo "Warning: Directory '$USER_PATH' does not exist. Skipping."
    fi
done

# If no valid directories were found, stop here.
if [ ${#RESOLVED_PATHS[@]} -eq 0 ]; then
    echo "Error: No valid server directories found to update."
    exit 1
fi

# ---------------------------------------------------------
# 3. Download Process
# ---------------------------------------------------------

# Move to the script directory so temp files are contained
cd "$SCRIPT_DIR" || exit

# Get version string
VERSION=$("$DOWNLOADER" --print-version | tr -d '[:space:]')
ZIP_NAME="${VERSION}.zip"

echo "[Updater] Detected version: $VERSION"
echo "[Updater] Expecting filename: $ZIP_NAME"

# Run Downloader
"$DOWNLOADER"

# Sanity Check
if [ ! -f "$ZIP_NAME" ]; then
    echo "Error: Expected file '$ZIP_NAME' not found!"
    exit 1
fi

# Extract to temp folder
mkdir -p temp_update
unzip -o "$ZIP_NAME" -d temp_update

# ---------------------------------------------------------
# 4. Apply Updates
# ---------------------------------------------------------
echo "------------------------------------------------"
echo "Applying updates to selected servers..."

for TARGET_DIR in "${RESOLVED_PATHS[@]}"
do
    echo "Updating: $TARGET_DIR"

    # Path files
    cp -rf temp_update/Assets.zip "$TARGET_DIR/"
    cp -rf temp_update/Server "$TARGET_DIR/"
done

# ---------------------------------------------------------
# 5. Cleanup
# ---------------------------------------------------------
echo "------------------------------------------------"
echo "[Updater] Cleaning up..."
rm -rf temp_update
rm "$ZIP_NAME"

echo "[Updater] Successfully updated to version $VERSION."
