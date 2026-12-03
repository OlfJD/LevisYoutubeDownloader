<div align="center">

<img src="docs/icon.png" width="88" alt="Levi's Downloader icon">

# Levi's Downloader

Save videos and music from YouTube and almost any other site as MP4, MP3 or WAV.\
Paste a link, click a format, done. No ads, no account.

[**Download Levi's Downloader (.zip)**](https://github.com/OlfJD/LevisYoutubeDownloader/releases/latest/download/LevisDownloader-win-x64.zip)

<br>

<img src="docs/images/main.png" width="800" alt="Levi's Downloader: a link field with MP3, MP4 and WAV buttons">

</div>

## How it works

- **Extract the zip anywhere and run `LevisDownloader.exe`.** On the first start it fetches its download tools (yt-dlp and FFmpeg, about 230 MB) and checks them; a small card shows the progress.
- **Paste a link and click MP3, MP4 or WAV.** Files go to your Downloads folder. *Folder* picks another one, *Rename* sets the name of the next file.
- **Playlist links** ask whether you want the whole playlist or just that video.
- **Updates install themselves**: a new version of the app when you close it, yt-dlp once a day. Nothing pops up.

## Features

- **Simple mode** (on by default) keeps it to the downloader. Turn it off in Settings for:
  - **Live recorder**: record a YouTube Live or Twitch stream, from the beginning if the site allows it, saved as MP4 when you stop.
  - **GIF studio**: a GIF or a looping MP4 from a link, a downloaded video or a file on your PC. Trim, crop (also 9:16 with blurred sides for Reels and Shorts), speed, boomerang and captions.
  - **More download options**: H.264 or AV1, Turbo downloads (16 parallel parts), one file per chapter for albums and DJ sets, and skipping sponsor segments (SponsorBlock).
- **Quality** from 480p up to whatever the video has (4K and more).
- **Members-only, age-restricted videos and Twitch sub VODs**: copy your YouTube login from your browser, import a `cookies.txt`, or paste your Twitch token (Settings > Sign-in). Only youtube.com cookies are kept.
- **Send to your phone**: a QR code from the download history; your phone fetches the file over your Wi-Fi.
- **Checked downloads**: the tools and every update are checked against the SHA-256 that GitHub publishes before anything is installed.

## Coming from v1.0.4 or older?

Those versions can't update themselves. Download the zip above once; from then on updates are automatic. Your settings and history are kept.

## Where are my files?

Downloads go to your Downloads folder, or the one you picked. Settings, history, the download tools and `errors.log` are in `%AppData%\LeviDownloader`.

## Requirements

Windows 10 or 11 (64-bit) with WebView2, which current Windows already includes. Internet on the first start.

Only download what you have the right to, and respect the sites' terms.

## Building

```bash
git clone https://github.com/OlfJD/LevisYoutubeDownloader.git
cd LevisYoutubeDownloader
start.bat
```

Needs Python 3.8+ (`pip install flask pywebview`) and Node.js. `start.bat` runs it from source, `build.bat` builds `release\LevisDownloader-win-x64.zip`. Tests: `python -m unittest discover -s app_backend/tests` (they never touch your real files). To release, bump `CURRENT_VERSION` in `app_backend/backend.py`, run `build.bat` and attach the zip to a release tagged `v<version>`; installed copies pick it up on their own. Development notes are in [DEVLOG.md](DEVLOG.md).

Built on [yt-dlp](https://github.com/yt-dlp/yt-dlp), [FFmpeg](https://ffmpeg.org) and [aria2](https://github.com/aria2/aria2).
