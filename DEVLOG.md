# Levi's YouTube Downloader - Developer Log & Technical Specification

## Project Overview
**Levi's YouTube Downloader** is a modern, high-performance media downloader and converter for Windows. It features a sleek translucent Obsidian/Dark Glass UI (built with React 19, Tailwind CSS, and Lucide vector icons) running inside a native Windows webview powered by a multi-threaded Python backend with `yt-dlp` and `ffmpeg`.

---

## Architecture & Subsystems

1. **Backend Subsystem (`app_backend/backend.py`)**:
   - **Engine Orchestration**:
     - Automatically manages and bundles `yt-dlp.exe`, `ffmpeg.exe`, and `ffprobe.exe`.
     - Extracts and persists tools in `%APPDATA%\LeviDownloader\tools\`.
     - Automatically synchronizes YouTube authentication cookies from `youtube.com_cookies.txt` in the user's Downloads folder.
   - **Process & Download Management**:
     - Executes `yt-dlp` commands with realtime stdout streaming to `/api/logs`.
     - Supports MP4 (Best, 1080p, 720p, 480p with thumbnail and metadata embedding), MP3 (320kbps extraction with thumbnail and tags), and high-fidelity WAV format.
     - Supports batch playlist downloading and custom destination folders.
   - **Dual Startup Update Engine**:
     - Background daemon thread automatically scans for updates on launch.
     - Checks `yt-dlp` core engine against upstream (`yt-dlp/yt-dlp/releases/latest`).
     - Checks Levi's YouTube Downloader UI against GitHub releases (`OlfJD/LevisYoutubeDownloader/releases/latest`).
     - Exposes `/api/check_updates` for reactive frontend notifications.
     - Provides `/api/update` to execute `yt-dlp -U` and refresh update state in real time.

2. **Frontend Subsystem (`app_frontend/youtube-downloader/`)**:
   - Built with **React 19**, **Vite**, **TypeScript**, **Tailwind CSS**, and **Motion** (Framer Motion).
   - Real-time download progress bar and active queue monitor.
   - Intelligent playlist detection modal popup when playlist URLs are pasted.
   - In-app notification popup and glowing button badge when updates are available.
   - Theme customization and download history management.

---

## 📌 Semantic Versioning Policy (SemVer Standard)

All future releases and updates for this project **MUST** adhere to the **Semantic Versioning (`MAJOR.MINOR.PATCH`)** standard:

```
  v [MAJOR] . [MINOR] . [PATCH]
      │         │         │
      │         │         └── PATCH : Bug fixes, hotfixes, UI tweaks
      │         └─────────── MINOR : New features, new format support, settings
      └───────────────────── MAJOR : Major redesigns, breaking architecture changes
```

### Release Workflow Rules for Future Updates:

1. **Bump Version String**:
   - Always update `CURRENT_VERSION = "vX.Y.Z"` in [`app_backend/backend.py`](file:///c:/Users/Levi/Documents/Code/Levi's%20YoutubeDownloader/app_backend/backend.py#L33).
2. **Build Frontend**:
   - Run `npm run build` in `app_frontend/youtube-downloader/`.
   - Copy `app_frontend/youtube-downloader/dist/*` to `app_backend/dist/`.
3. **Compile Standalone Executable**:
   - Run `pyinstaller LevisYoutubeDownloader.spec --noconfirm` in `app_backend/`.
   - Copy `app_backend/dist/LevisYoutubeDownloader.exe` to `release/LevisYoutubeDownloader.exe`.
4. **Package & Publish Release**:
   - Create ZIP archive `LevisYoutubeDownloader-vX.Y.Z-win-x64.zip` containing `LevisYoutubeDownloader.exe`.
   - Publish to GitHub using GitHub CLI:
     ```bash
     gh release create vX.Y.Z "LevisYoutubeDownloader-vX.Y.Z-win-x64.zip" --title "vX.Y.Z" --notes "Release description" -R OlfJD/LevisYoutubeDownloader
     ```
5. **Update Documentation**:
   - Document changes in this `DEVLOG.md` under Release History.
   - Ensure `README.md` download links point to the latest release assets.

---

## 📋 Planned Features & Roadmap (TODO)

- [x] **Live Stream DVR & Studio Custom Destination Folder Picker**:
  - Added dedicated output directory picker and browse button directly inside the **Live Stream DVR Studio** view and Settings.
  - Real-time directory display with 1-click "Open in Windows Explorer" and "Browse/Change" dialog.
  - Persisted destination directory synchronization across all engine recording processes.

- [x] **Tools: download on first start instead of bundling** (decided 2026-11-25, done 2026-11-27, see the changelog)
  - *Why*: ffmpeg.exe and ffprobe.exe are ~159 MB each, yt-dlp.exe 17 MB. Bundled into the one-file exe that is ~340 MB, unpacked to a temp folder on **every** launch, and the bundled yt-dlp is already outdated when people install it. The app needs internet to download videos anyway, so first-start downloads cost nothing. Keep only `aria2c.exe` (5 MB) bundled.
  - *Today*: the spec bundles whatever is in `app_backend/tools/` on the building PC. On a fresh checkout that is only `aria2c.exe`, so a **main** build ships without yt-dlp/FFmpeg and is broken (main never downloads tools; dev does, with a SHA-256 check).
  - [x] **First-run progress in the app**: open the window immediately and show "Setting up: downloading FFmpeg 45%" instead of downloading before the window appears (the ~200 MB FFmpeg zip currently blocks startup with no feedback). Backend: run `initialize_assets()` in a background thread, expose its progress (e.g. `/api/setup_status`), block downloads until yt-dlp is ready.
  - [x] **Port the verified first-run download to main** (no longer needed: main and dev are one codebase now): `download_verified()` (GitHub per-asset SHA-256 digest, falling back to the release's `SHA2-256SUMS` / `checksums.sha256`), so main builds stop depending on exes copied in by hand.
  - [x] **Build check in `build.bat`**: warn if `app_backend\tools\aria2c.exe` is missing, and refuse (or remove) large leftovers such as `ffmpeg.exe` / `ffprobe.exe` / `yt-dlp.exe` in `app_backend\tools\` so they don't get bundled by accident.

---

## 📜 Release History & Changelog

### **v1.1.0-dev** (2026-11-27) - *One codebase, Simple mode, folder build, quiet updates*
- **One codebase**: `main` was merged into `dev` (`-s ours`: everything on main was already covered). From now on `dev` is where work happens and `main` is the released state; releasing = moving `main` forward to `dev`.
- **Simple mode** (Settings, on by default): just the downloader (link, MP3 / MP4 / WAV, quality, playlists). Off brings back the Live recorder, the GIF studio and the extra download options. Stored as `simpleMode`.
- **Folder build instead of one exe** (`app_backend/LevisDownloader.spec`, PyInstaller one-dir): `LevisDownloader.exe` + `_internal\`. Nothing is unpacked to a temp folder on every start. The zip is always `release\LevisDownloader-win-x64.zip` (~12 MB), so `releases/latest/download/LevisDownloader-win-x64.zip` never goes stale.
- **Why the old zips grew ~100 MB per release**: `build.bat` copied the UI into `app_backend\dist`, which is also where PyInstaller put the finished exe, and the old spec bundled all of `dist`. Every build packed the previous exe. The UI now goes to `app_backend\web`, the build output to `release\`.
- **First start**: the window opens right away; yt-dlp and FFmpeg are downloaded in the background (SHA-256-checked) with a progress card; downloads wait until they're ready, and a failed setup offers *Try again*. Only aria2c ships with the app.
- **Quiet updates** (same recipe as SmartNotes and MacroMaster): 30 s after start and every 6 hours the app looks at the latest release; a newer `LevisDownloader-win-x64.zip` is downloaded, checked against GitHub's SHA-256 and unpacked. When the window is closed, a hidden script waits for the app to end and copies the new files over the app folder. yt-dlp updates itself once a day before downloads are allowed. No update notice, no badge, no Update button any more; *Automatic updates* can be switched off in Settings. Runs from source never update themselves.
- **Tests**: 37 (new: setup, daily yt-dlp update, staging a release, bad checksum / missing exe / unsafe zip paths, and the real install script copying files only after a stand-in process ends).
- **Checked**: a real `build.bat` build; the built app starts, serves the UI, reports setup ready and closes. **Not checked**: a real update from one published release to the next (needs two releases), and a first start on a PC without the tools.

### **v1.1.0-dev** (2026-11-25) - *UI cleanup: dialogs, notices, Log and Update screens*
- **Shared pieces**: one `Modal` (Esc / click outside closes it, rendered on `<body>` so it covers the whole window), one `Toast`, one `SideNavButton`, one `CornerButton`.
- **Playlist mode can be switched off again**: Settings has a "Whole playlists" switch (before, the playlist popup turned it on for good). The main screen shows chips for "Whole playlists on" and a name set with Rename, each removable.
- **Notices** stack at the bottom centre instead of covering the title. The update notice shows both version changes and offers "Update yt-dlp" and/or "New app version" (opens the release page via `/api/open_release`, which only opens our own release URL). The sign-in notice opens Settings on the Sign-in tab.
- **Log**: filters All / Downloads / Errors (with count), follows new lines, button to open the data folder with `errors.log` (`/api/open_data_folder`, takes no path).
- **Update screen**: status line with spinner / done / failed; no longer hangs on "Updating…" if the update fails.
- Rename, playlist, Wi-Fi share and GIF quality dialogs share the dialog style; the main screen stays visible behind Rename. Side arrows have 12px labels; the Log corner button is an icon; the link field has a small clear button.

### **v1.1.0-dev** (2026-11-25) - *Robustness pass from `Lessons-from-Blur-AutoClicker.md`*
- **Verified tool downloads**: the first-run fallback downloads of `yt-dlp.exe` and the FFmpeg zip are only installed when their SHA-256 matches the digest GitHub publishes for that release asset (falling back to the release's `SHA2-256SUMS` / `checksums.sha256`). A mismatch, or no published hash, installs nothing and is logged. `yt-dlp -U` already verifies its own update.
- **One copy per data folder**: a named mutex `Local\LevisDownloader-<hash of %APPDATA%\LeviDownloader>` is claimed at start. A second launch signals the running copy (named event) to restore and bring its window forward, then quits. Before, a second copy couldn't get port 54321 and both wrote the same settings/history.
- **Run numbers for background work**: every download, conversion and update gets a run number; Stop and each new job bump it, and a job only acts while its number is current. A stopped job finishing late can't start the aria2c fallback or the GIF conversion any more, and `run_process` only clears its own process reference. Crashes in a job reach the UI as `CRITICAL ERROR: … Details are in errors.log` instead of leaving it on "downloading".
- **Live DVR clean-up**: each recording thread gets its own state dict, so stopping one and starting the next can't let the old thread's clean-up mark the new recording as stopped or overwrite its file name. Clean-up runs in `finally`. Closing the window now stops running yt-dlp/ffmpeg processes.
- **Saving**: brief locks (virus scanner, OneDrive) are retried. A settings file that stays locked is never overwritten with defaults; the change is kept in memory, logged, and written with the next save that works. A damaged JSON file is kept as `*.corrupt`. History is never replaced when it can't be read.
- **`errors.log`** in `%APPDATA%\LeviDownloader`, capped at 64 KB (older half dropped): failed saves, failed tool downloads, crashed jobs.
- **Limits in one place**: settings are checked on load and on save (unknown keys and out-of-range values dropped). Download / conversion / live requests are checked against one table (formats, frame rates, speed 0.25–4×, times like `00:01:30`, captions ≤ 80 characters) and refused with a one-line reason, which the error popup now shows (also on the GIF screen, where it never appeared).
- **Less polling**: the Live DVR polls only while a recording runs, polls skip their work while the window is minimised, and the update screen stops polling when it's done (it re-ran a forced GitHub update check every 0.5 s while open).
- **GIF studio "From your downloads"** sent only the file name, which the backend rejected; names are now looked up in the download folder.
- **Tests**: `python -m unittest discover -s app_backend/tests -v` (27 tests; temp folders and faked downloads, nothing touches real data).
- **Not checked**: the real app window (second launch bringing it forward was tested between two processes with a stand-in window), a real first-run download of yt-dlp/FFmpeg (only the GitHub digest lookup ran live), a real live stream, and behaviour with OneDrive/antivirus actually locking the files.
- **Not done**: trimming WebView2 memory while minimised (needs a measurement first), moving the first-run tool download off the startup path (the window waits for it), version-free release zip names (the README links name `v1.0.4`).

### **v1.1.0-dev** (2026-11-04) - *Security & Bug-Fix Pass*
- **Local API no longer exposed to websites or the LAN (`app_backend/backend.py`)**:
  - The Flask server listens on `0.0.0.0` (needed for Wi-Fi Share) and sent `Access-Control-Allow-Origin: *`, so **any website open in the browser** could read `/api/settings` (including the Twitch auth token) or the logs, or start downloads. **Any device on the network** could call every endpoint, including `/api/close` and cookie import/clear.
  - Removed the wildcard CORS header (the UI is same-origin and doesn't need it).
  - New `before_request` guard: the API only answers loopback clients. LAN clients may only reach `/api/download_file/…`, and only for files explicitly shared through `/api/share_info`. Before, every file in the download folder was downloadable, which could include `youtube.com_cookies.txt` in Downloads.
  - Requests whose `Host` header isn't an IP or `localhost` are rejected, which blocks DNS-rebinding pages.
- **Input hardening**: URLs starting with `-` are rejected (yt-dlp would parse them as options such as `--exec`). Custom file names are stripped of Windows-illegal characters and `%`, so names like `My video: part 1?` no longer make the download fail.
- **GIF/WebP meme captions with `%` failed to render**: drawtext's `%{…}` expansion is now disabled (`expansion=none`) and backslashes are stripped.
- **Playlist progress label stuck on "Video 1 of N"**: the log scan used the first match instead of the newest one (same for the destination filename).

### **v1.1.0-dev** (2026-09-30) - *The Master Media Engine, Live Stream DVR & Spatial Studio Update*
- **3-Screen Spatial Navigation Architecture**:
  - **Left Screen: 🔵 Live Stream DVR Studio (`#3B82F6` Sapphire Blue)**:
    - Dedicated live broadcast recorder for YouTube Live and Twitch streams.
    - Full `--live-from-start` rewind DVR buffer support: record broadcasts from beginning even if joining mid-stream.
    - Live Telemetry HUD with real-time duration counter, live MB size counter, stream waveform visualizer, and 1-click `■ Stop & Finalize MP4`.
  - **Center Screen: 🎬 Universal Media Downloader (`#FF0033` Rose / Emerald / Obsidian)**:
    - Classic 3-button layout with symmetrical left (`DVR 🔴`) and right (`GIF ⚡`) glide arrows.
  - **Right Screen: ⚡ Advanced GIF Machine (`#F59E0B` Amber Yellow)**:
    - High-fidelity 2-pass palettegen GIF studio with boomerang, meme text banners, and multi-speed controls.
- **Turbo 16x Multi-Thread Acceleration (`aria2c`) with Auto-Fallback**:
  - Pre-bundled static 64-bit `aria2c.exe` in `tools/` with `--downloader aria2c --downloader-args "aria2c:-x 16 -s 16 -k 1M -j 16"`.
  - Bypasses per-connection server throttling for 5x–10x faster downloads on 4K/1080p60 media.
  - Transparent error recovery: if a host blocks multi-part requests, the engine automatically retries with native `yt-dlp` without failing.
- **Smart Chapter / Album Splitter**:
  - Automatically detects YouTube tracklists/chapters and organizes full concert/album videos into clean folders with individual numbered MP3/FLAC tracks (`--split-chapters`) with tags and embedded album art.
- **Local Wi-Fi Quick Share (Instant QR Code to Phone)**:
  - 1-click "📱 Share" action on any completed download in History or Queue.
  - Generates instant high-contrast QR code via `qrcode` for camera scanning over LAN (`http://<ip>:54321/api/download_file/<filename>`), downloading directly to mobile without cables.
- **Smart-Blur Background Margin Filters (Aspect Ratio Padding)**:
  - Added `16:9 (Smart Blur Background)` and `9:16 (Smart Blur Background)` in GIF & Video studio using two-pass FFmpeg boxblur padding filter graphs.
- **Twitch & Live Stream Robust Fallback & Smart Naming**:
  - Defaults output filenames to `Channelname - Title of the stream` (`%(uploader,channel,creator,uploader_id)s - %(title)s.%(ext)s`) for Twitch and YouTube live streams.
  - Automatically recovers and switches to `--no-live-from-start` if a live stream has no VOD archive available.
- **Obsidian Glass Custom Dropdowns**:
  - Replaced standard white Windows OS `<select>` / `<option>` menus with custom tactile dark Obsidian Glass dropdown components (`CustomDropdown.tsx`).
  - Added support for keyboard accessibility, smooth framer-motion micro-animations, custom badge chips, and click-outside dismissal.
- **WebView2 Silent Permission Auto-Grant**:
  - Intercepts Microsoft WebView2 `PermissionRequested` events on Windows to silently auto-grant `ClipboardRead`, clipboard write, and media permissions. Eliminates the browser permission dialog ("wants to See text and images copied to the clipboard") when pasting links.
- **Twitch Subscriber-Only VOD & Universal Authentication Subsystem**:
  - Direct 1-click support for **Twitch Subscriber-Only VODs** and archived live streams via Twitch `auth-token` and Netscape cookie injection.
  - Added dedicated **Twitch Auth Token** configuration input in Settings with token visibility toggle and step-by-step token extraction helper.
  - Added native **Import `cookies.txt`** file dialog via Windows file selector (`/api/import_cookies`), supporting cookies from browser extensions (e.g., *Get cookies.txt LOCALLY*).
  - Enhanced multi-platform cookie sync (`/api/sync_cookies`) with live status feedback, active cookie domain detection (Twitch, YouTube, Kick), and 1-click cookie reset.
  - Fixed false-positive "Process Finished Successfully!" bug when downloads failed on subscriber-only or age-restricted content.
  - Implemented intelligent error diagnosis that flags subscriber-only and login-restricted streams, providing instant action buttons to navigate directly to Cookie Settings.
- **Universal Downloader Power Settings**:
  - SponsorBlock integration, 1-click browser cookie synchronization (Chrome, Firefox, Brave, Edge, Opera, Vivaldi), video codec selector, and metadata embedding.

### **v1.0.5** (2026-09-29)
- **UI & Aesthetics**: Replaced standard white Windows OS `<select>` / `<option>` dropdown menus with custom tactile dark Obsidian Glass dropdown components (`CustomDropdown.tsx`).
- **Interaction**: Added smooth animations, keyboard navigation, and responsive dropdown popovers matching the application's dark aesthetic.

### **v1.0.4** (2026-09-21)
- **Fix**: Resolved false persistent "Update Available" notification on the Update Tool button by updating bundled `yt-dlp` core binary to the latest release (`2026.08.19`).
- **Fix**: Upgraded version comparison algorithm with zero-padded numeric segment comparisons to prevent false update alerts across version representations.
- **Engine**: Enhanced `initialize_assets()` to automatically upgrade local `%APPDATA%` tools when a newer bundled version is present.
- **Frontend**: Explicitly synchronized initial update check states to ensure clean initial button and notification rendering.

### **v1.0.3** (2026-09-20)
- **Release**: Published version update to verify and test the in-app update notification modal, reactive status endpoints, and badge workflows.
- **Engine**: Refreshed bundled web assets and distribution packages.

### **v1.0.2** (2026-09-19)
- **Fix**: Resolved persistent "Update Available" badge by adding auto-reset state callback when `UpdateView` completes.
- **Fix**: Synchronized `api_update()` to refresh `cached_update_info` prior to logging completion.
- **Spec**: Added `DEVLOG.md` documenting architecture, technical specifications, and SemVer release policy.

### **v1.0.1** (2026-09-19)
- **Feature**: Added dual-engine startup update scanning for `yt-dlp` core engine and application GitHub releases.
- **Feature**: Added top-right animated update notification card with 1-click update trigger.
- **Feature**: Added pulsing amber accent badge to the main "Update Tool" button.
- **Fix**: Corrected GitHub repository update endpoint to `OlfJD/LevisYoutubeDownloader`.

### **v1.0.0** (2026-09-19)
- **Initial Public Release**:
  - Full YouTube audio/video downloading engine with `yt-dlp` and `ffmpeg`.
  - Translucent Obsidian dark UI with React and Tailwind CSS.
  - Playlist batch support, custom filename pre-naming, and download history tracking.


### Opera GX Cookie Sync & Age-Restricted YouTube Fix (2026-11-12)
- **Opera GX sync**: yt-dlp's built-in `opera` only reads `Opera Stable`; the new `operagx` option passes `chrome:%APPDATA%\Opera Software\Opera GX Stable\Default` (yt-dlp's `opera` mode ignores profile paths; GX is Chromium, and chrome mode reads the key from the parent folder's `Local State`). Picking plain "Opera" falls back to GX when only GX is installed.
- **Sync writes the stored cookies.txt** and is validated from a temp file, so a failed sync no longer reports success just because an older cookies.txt exists. Locked-database (browser still open), missing-profile and decryption failures get specific messages.
- **YouTube status is now honest**: "signed in" requires a login cookie (`SID`, `__Secure-1PSID`/`3PSID`, `LOGIN_INFO`, `SAPISID`). A logged-out export with only visitor cookies (`VISITOR_INFO1_LIVE`, `YSC`...) shows "not signed in"; that was why age-restricted videos still failed with "Sign in to confirm your age".
- **Stored cookies.txt takes precedence** over live `--cookies-from-browser` (Chromium browsers lock their database while open, so live extraction usually fails).
- **JS runtime**: when `node` is on PATH (and no `deno`), yt-dlp gets `--js-runtimes node:<path>`; YouTube extraction without one is deprecated and drops formats.
- **Sync saves youtube.com cookies only.** yt-dlp can only dump a browser's whole cookie jar, so the dump goes to a temp file, gets filtered to `youtube.com` and its subdomains (never `google.com`, look-alike domains or anything else), and is deleted right away. Existing non-YouTube rows in the stored file (e.g. the Twitch token) are kept; old YouTube rows are replaced.
