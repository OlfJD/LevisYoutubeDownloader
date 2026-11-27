# -*- mode: python ; coding: utf-8 -*-
# Folder build (one-dir): LevisDownloader.exe + _internal\. Nothing is unpacked to a temp folder on every
# start, and the quiet updater can copy a new release over the folder. Built by build.bat.
#
# Only aria2c (5 MB) ships with the app. yt-dlp and FFmpeg are downloaded on the first start (SHA-256-checked),
# so large exes left in tools\ are deliberately NOT bundled.
import os

datas = [('web', 'web')]
if os.path.exists(os.path.join('tools', 'aria2c.exe')):
    datas.append((os.path.join('tools', 'aria2c.exe'), 'tools'))

a = Analysis(
    ['backend.py'],
    pathex=[],
    binaries=[],
    datas=datas,
    hiddenimports=[],
    hookspath=[],
    hooksconfig={},
    runtime_hooks=[],
    excludes=[],
    noarchive=False,
    optimize=0,
)
pyz = PYZ(a.pure)

exe = EXE(
    pyz,
    a.scripts,
    [],
    exclude_binaries=True,
    name='LevisDownloader',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=False,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch=None,
    codesign_identity=None,
    entitlements_file=None,
    icon=['app_icon.ico'],
)

coll = COLLECT(
    exe,
    a.binaries,
    a.datas,
    strip=False,
    upx=False,
    name='LevisDownloader',
)
