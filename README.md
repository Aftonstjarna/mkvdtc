# mkvdtc - MKV Default Subtitle Changer

A fish shell script to easily set default subtitle tracks on MKV files.

## Description

The `mkvdtc` script automates the process of setting default subtitle tracks on MKV video files. It works with any subtitle track name and can be used to set the default subtitle track across multiple files in a directory.

## Features

- Set default subtitle track by name
- Clear all existing subtitle defaults before setting new one
- Works with any subtitle track name (including those with special characters)
- Handles minor variations like spaces in brackets
- Supports both native mkvtoolnix and Flatpak installations
- Provides verification of changes
- Works with multiple MKV files in current directory

## Installation

### Prerequisites
- Fish shell
- mkvtoolnix (mkvmerge, mkvpropedit)
- jq (JSON processor)

### Installation Steps

1. Create the scripts directory:
```sh
mkdir -p ~/scripts
```
2. Save the script to `~/scripts/mkvdtc.fish`:
```sh
nano ~/scripts/mkvdtc.fish
```
3. Paste the script content and save (Ctrl+O, Enter, Ctrl+X)

4. Make it executable:
```sh
chmod +x ~/scripts/mkvdtc.fish
```
5. Add to your fish config:
```sh
echo "source ~/scripts/mkvdtc.fish" >> ~/.config/fish/config.fish
```
## Usage

### Basic Usage
```sh
# Set a specific subtitle track as default on all MKV files in current directory
mkvdtc "Dialogue"

# Use preset (same as before)
mkvdtc ember

# Set specific track by name
mkvdtc "English" "Subtitle Track Name"
```
### Examples
```sh
# Set "English" as default subtitle on all MKV files in current directory
mkvdtc "English"

# Set "French (Full)" as default subtitle (handles spaces in brackets)
mkvdtc "French (Full)"

# Set "German [Full]" as default subtitle (handles brackets with spaces)
mkvdtc "German [Full]"

# Use preset configuration
mkvdtc ember
```
## How It Works

1. **Find all MKV files** in the current directory
2. **List all subtitle tracks** for each file
3. **Clear all existing subtitle defaults** 
4. **Find the target subtitle track** by name (with flexible matching)
5. **Set the target track** as the default subtitle
6. **Verify the changes** by showing the updated track list

## Supported Name Variations

The script handles minor differences in track names:
- "English [Full]" vs "English[Full]" (spaces in brackets)
- "English (Full)" vs "English(Full)" (parentheses)
- Other whitespace variations

## Requirements

- Fish shell
- mkvtoolnix (mkvmerge, mkvpropedit)
- jq (JSON processor)

## Troubleshooting

### Common Issues

## License

MIT License

## Author

Afton

## Contributing

Feel free to submit issues or pull requests on GitHub.

----
Generated with Claude and Qwen3 Coder 30B
Client [Alpaca](https://github.com/Jeffser/Alpaca)
