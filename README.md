# audiobookshelf-termux

Unofficial installer for running [Audiobookshelf](https://github.com/advplyr/audiobookshelf) natively in Termux on arm64 Android. Not affiliated with or supported by the Audiobookshelf team.

Audiobookshelf is GPL-3.0. This repo only contains install scripts and a one-line patch; the server source is cloned from the official repo.

**Status:** tested on a rooted Samsung S20 Ultra and not Rooted Samsung M30 : install, first start, library creation through `add-library.sh`, scan and playback. Also tested from a clean Termux install on a non-rooted Samsung Galaxy A06 (no root needed for the default setup).

## Requirements

- Android phone, **arm64** (aarch64)
- Termux from **F-Droid or GitHub** (not the Play Store version)
- About 3 GB free space and a stable connection
- Expect 15-30 minutes: SQLite is compiled on the phone

## Install

```bash
pkg install -y git
git clone https://github.com/GiJorge/audiobookshelf-termux
bash audiobookshelf-termux/install.sh
```

Keep the screen on while it compiles. Then start the server:

```bash
~/abs/start.sh
```

Open `http://localhost:13378` and create the admin account. From other devices on your Wi-Fi use `http://<phone-ip>:13378`.

**Reinstalling:** the installer never deletes `~/abs/config`. If it already exists, your old users, libraries and progress are reused and you will not see the "create admin" screen. For a fresh server, move `~/abs/config` and `~/abs/metadata` aside first. The installer also refuses to run if `~/audiobookshelf` already exists.

## Add a library (no root)

Without root, the web folder picker shows "No Folders Available" because Termux cannot list `/`. Create the library with the helper instead (after creating your admin account):

```bash
termux-setup-storage
bash audiobookshelf-termux/add-library.sh USERNAME PASSWORD ~/storage/shared/Audiobooks
```

Notes:

- `termux-setup-storage` asks `y/n` if `~/storage` already exists. Answer `y`; it does not delete your files.
- Single-quote the password so the shell leaves special characters alone: `add-library.sh jo 'p@ss"word!' ~/storage/shared/Audiobooks`. A password containing a single quote must be written as `'it'\''s'`.
- The helper creates the library with the folder watcher disabled. Scan manually after adding books. If your library shows the watcher still on, turn it off in the library settings.
- Your password ends up in your shell history. Clear it with `history -c` if that matters.

On an SD card, Termux can only write to `/storage/XXXX-XXXX/Android/data/com.termux/files/`. Turn off the folder watcher in the library settings and scan manually.

## Keep it running

Android may kill background processes. Do these:

- Set Termux battery usage to **Unrestricted**
- Android 12+ with root: 
  ```bash
  su -c "device_config put activity_manager max_phantom_processes 2147483647"
  su -c "settings put global settings_enable_monitor_phantom_procs false"
  ```
  Without root, this can be done over adb from a PC.
- Run inside `tmux`, or use Termux:Boot to start on boot.

## Optional: root + PM2

Running as root lets the folder picker work and gives access to internal storage (`/data/media/0`) and SD cards.

```bash
cp audiobookshelf-termux/root/start-root.sh audiobookshelf-termux/root/abs-pm2.sh ~/abs/
npm install -g pm2
pm2 start audiobookshelf-termux/root/ecosystem.config.js
pm2 save
```

Notes: root-created files (such as `abs.pid`) are root-owned, which is normal. Do not switch the same config folder between root and normal user. If the root shell sees an empty `/storage/emulated`, use `/data/media/0` as the library path.

## Known limitations

- ffmpeg/ffprobe 9.x from Termux is newer than what Audiobookshelf is tested with; the installer patches the version check. Scanning and playback work, but transcoding edge cases are untested.
- `libnusqlite3` (accent-insensitive search) is not available on Android. The error in the log is harmless.
- arm64 only.
- Updating to a new Audiobookshelf version needs a new client build and a new release; the version is pinned in `install.sh`.
- Back up `~/abs/config`: it holds your database and users.

## License

The scripts in this repository are released under the [MIT License](LICENSE).
Audiobookshelf itself is licensed under GPL-3.0 and is cloned from the official
repository at install time; it is not included here.

## License

The scripts in this repository are released under the [MIT License](LICENSE).
Audiobookshelf itself is licensed under GPL-3.0 and is cloned from the official
repository at install time; it is not included here.
