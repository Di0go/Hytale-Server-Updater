# Hytale Server Updater

A bash script to automate updating self-hosted Hytale servers. It handles downloading, backing up, and merging updates while preserving your configuration and universe data.

## Prerequisites
* Linux
* The official **Hytale Downloader** binary.

## Installation
1.  Place the script  in the **same folder** as the `hytale-downloader-linux-amd64`.
2.  Make the script executable:
    ```bash
    chmod +x update.sh
    ```
    
## Usage
Run the script followed by the paths to the server directories you want to update.

### Update a single server
```bash
./update.sh path/to/server
```

### Update multiple servers
```bash
./update.sh ../Prototype /home/Servers/Production /opt/media/Creative_Server
```

### Directory Structure
This script assumes your server follows the standard Hytale structure (where `Assets.zip` sits next to the `Server` folder):
```
MyServer/
├── Assets.zip
├── Server/
```
