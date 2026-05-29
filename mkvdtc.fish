function mkvdtc
    # Usage:
    #   mkvdtc "Dialogue"     # Set "Dialogue" as default on all MKV files in current directory
    #   mkvdtc ember          # Use preset (same as before)

    if test (count $argv) -eq 1
        switch (string lower "$argv[1]")
            case ember
                set TARGET_NAME "Dialogue"
            case '*'
                set TARGET_NAME "$argv[1]"
        end
    else
        echo "Usage:"
        echo '  mkvdtc "Dialogue"'
        echo '  mkvdtc ember'
        return 1
    end

    # Prefer native binaries
    if command -q mkvmerge
        set MKVMERGE mkvmerge
        set MKVPROPEDIT mkvpropedit
    # Fallback to Flatpak
    else if command -q flatpak
        if flatpak info org.bunkus.mkvtoolnix-gui >/dev/null 2>&1
            set MKVMERGE "flatpak run --command=mkvmerge org.bunkus.mkvtoolnix-gui"
            set MKVPROPEDIT "flatpak run --command=mkvpropedit org.bunkus.mkvtoolnix-gui"
        else
            echo "mkvtoolnix not found."
            return 1
        end
    else
        echo "mkvtoolnix not found."
        return 1
    end

    if not command -q jq
        echo "jq is required."
        return 1
    end

    for file in *.mkv
        if not test -f "$file"
            continue
        end

        echo
        echo "Processing: $file"

        # Build subtitle track list with subtitle-relative index
        set tracks (eval $MKVMERGE -J \"\$file\" | jq -r '
            [
              .tracks[]
              | select(.type == "subtitles")
            ]
            | to_entries[]
            | "\(.key + 1)|\(.value.properties.track_name // "")|\(.value.properties.default_track)"
        ')

        set target_index ""
        set found_track_name ""

        set edit_args

        # Clear all subtitle defaults first
        for track in $tracks
            set parts (string split "|" "$track")
            set sub_index $parts[1]
            set -a edit_args --edit track:s$sub_index --set flag-default=0
        end

        # Find the target track (with flexible matching)
        for track in $tracks
            set parts (string split "|" "$track")
            set sub_index $parts[1]
            set name $parts[2]
            
            # Handle minor variations like spaces in brackets
            if string match -q "$TARGET_NAME" "$name"
                # Exact match
                set target_index "$sub_index"
                set found_track_name "$name"
                break
            else if string match -q "*$TARGET_NAME*" "$name"
                # Partial match (handles cases like "English [Full]" vs "English[Full]")
                set target_index "$sub_index"
                set found_track_name "$name"
                break
            else if string match -q "$TARGET_NAME" (string replace -r '\s+' '' "$name")
                # Match without spaces (handles "English [Full]" vs "English[Full]")
                set target_index "$sub_index"
                set found_track_name "$name"
                break
            else if string match -q (string replace -r '\s+' '' "$TARGET_NAME") "$name"
                # Match target without spaces against name with spaces
                set target_index "$sub_index"
                set found_track_name "$name"
                break
            end
        end

        if test -z "$target_index"
            echo "  Target subtitle track '$TARGET_NAME' not found."
            continue
        end

        # Set target subtitle default
        set -a edit_args --edit track:s$target_index --set flag-default=1

        echo
        echo "  Setting default subtitle to:"
        echo "    $found_track_name (s$target_index)"

        eval $MKVPROPEDIT \"\$file\" $edit_args

        if test $status -ne 0
            echo "  Failed."
            continue
        end

        echo
        echo "  Verification:"

        eval $MKVMERGE -J \"\$file\" | jq -r '
            [
              .tracks[]
              | select(.type == "subtitles")
            ]
            | to_entries[]
            | "  [s\(.key + 1)] \(.value.properties.track_name // "") => default=\(.value.properties.default_track)"
        '

        echo "  Done."
    end
end
