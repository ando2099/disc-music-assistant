# Music Assistant for the Snowsky DISC

An unofficial, source-only extension for [diskOS Disco!](https://github.com/zmd22/diskos-disco). It adds a Music Assistant browser to the DISC's native Library and uses the existing Music screen for playback. The patch targets **Disco! v3.7.2** at `797b81280a406c9fc6b0b637bc86178846f71171` on a Snowsky DISC running FiiO V2.57.

## What it does

- Browse and search albums, artists, tracks, playlists, and radio stations. Album rows show cover thumbnails. Album and artist pages use dimmed artwork.
- Play on the DISC through Sendspin or control a different Music Assistant output. Use the regular Music screen for the current track.
- Hold **Play** to switch between Music Assistant and Now Playing. During Music Assistant playback, short Play toggles playback and double Play skips forward. In the browser, swipe in from the opposite edge to return to Now Playing.
- Download original files from your own SMB3 music share. Completed tracks appear in the native Library. Album status shows verified local file presence, and removing a download checks whether the downloader owns the file.

## Build

Use Linux or an x86-64 Ubuntu WSL environment with Git, Python 3, Make, standard C build tools, and the Disco-compatible MIPS toolchain. Download and verify the archive from the [upstream toolchain release](https://github.com/zmd22/diskos-disco/releases/tag/toolchain-gcc11.2), or use the [upstream toolchain recipe](https://github.com/zmd22/diskos-disco/blob/v3.7.2/ui/README.md). The target ABI is static musl, MIPS32r2, little-endian, FP64 and NaN2008.

From this repository's root:

```sh
git clone --branch v3.7.2 --depth 1 https://github.com/zmd22/diskos-disco.git upstream
sh scripts/apply.sh upstream
sh scripts/build.sh upstream /path/to/mipsel-n2008-musl-cross
```

The build writes `build/device/mq_ui` and `build/device/manifest.json`. For a share rooted differently, set `MA_MUSIC_ROOT` in the patched `upstream/ui/ma_download.h` before building. The default is the share-relative directory `media/music`. Keep this a relative directory inside the share. Music Assistant's filesystem provider should index that directory, so the provider's relative track paths resolve beneath it.

## Install on your DISC

Start with a backed-up card and a working **Disco! v3.7.2** installation with SD updates enabled. Follow the [official Disco! installation guide](https://github.com/zmd22/diskos-disco/blob/v3.7.2/README.md) if starting from FiiO firmware. Keep the stock recovery backup and the owner keys used to enable SD updates.

Sign the interface with **your own existing DISC keys**. Use a new output directory because the upstream signer recreates it.

```sh
sh upstream/ui/tools/owner-keys/diskos-sign.sh   build/device/mq_ui 3.7.2-community-ma   /path/to/your/private-owner-keys ./signed-update/diskos-update
```

Copy the generated `diskos-update` folder to the microSD root. On the DISC, select **Settings → System → Maintenance → Update from SD Card → Update**, then restart. Verify the build boots and plays a track before accepting the trial. For rollback and signing errors, see [upstream SD update instructions](https://github.com/zmd22/diskos-disco/blob/v3.7.2/docs/UPDATING.md).

## Set up Music Assistant

1. On the DISC, open **Library → Music Assistant → Setup**. Enter the Music Assistant server's private IPv4 address and optional port. The default port is 8095.
2. Create a Music Assistant access token for the account the DISC should use. Store the token as the only line in a file called `music-assistant-token.txt` at the microSD root. Choose **Import token from SD** on the DISC, then remove that text file from the card.
3. Choose **Output** in the browser and select a player. For playback on the DISC, pair the built-in Sendspin player in Disco! first.
4. For offline music, choose **Setup → File login** and enter the private SMB server IPv4 address, share name, username, and password. A configured Disc Shelf SMB profile can also supply those fields. The server needs SMB3 encryption and read access to the library.

The Music Assistant API connection uses HTTP. Use a trusted private network or a trusted encrypted tunnel and keep the API port off the public internet. The token and saved SMB password are stored on the device. Use a dedicated account or token with the permissions the device needs.

Offline downloads cover local filesystem originals that can be mapped to the configured share. Files from streaming services remain streaming. The progress estimate applies to the current file.

## Development and sharing

Run the API fixture and theme check from the patched tree:

```sh
python3 upstream/ui/tests/ma_browser_api_test.py
make -C upstream/ui CROSS= check-theme
make -C upstream/ui CROSS= host-render
python3 upstream/ui/tests/discshelf/smb_test.py
```

The SMB fixture uses localhost shares and temporary test files. Build the native renderer before running the SMB test so its native SQLite object is available. See [upstream development instructions](https://github.com/zmd22/diskos-disco/blob/v3.7.2/docs/DEV_WORKFLOW.md) for native prerequisites.

The project is a Git repository with the patch, scripts, license, and documentation. A fresh clone can apply the patch to the pinned upstream tag. Review the repository before sharing.

```sh
git status --short
git ls-files
git log -1 --oneline
```

Create an empty repository under your own account. Replace `YOUR-ACCOUNT` in the remote URL and push when ready.

```sh
git remote add origin https://github.com/YOUR-ACCOUNT/disc-music-assistant.git
git push -u origin main
```

Keep release assets source-only. Keep media, personal settings, firmware backups, signed update packages and signing keys private. A Git bundle is also available for sharing the repository as one file. Clone it with `git clone disc-music-assistant.bundle disc-music-assistant`.

See [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md).
