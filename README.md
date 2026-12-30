# PSP Dock

Plug your PSP into your laptop, and PPSSPP opens by itself. Nothing on the PSP is modified.

For Windows. Setup: keep all files in one folder and double-click install.bat. Remove with uninstall.bat.

## What it does (and doesn't)

PPSSPP runs the game **on your laptop**. The PSP works like a USB drive that holds your files.

It is not like a Nintendo Switch dock:

- The PSP screen is not mirrored to the laptop.
- The PSP buttons don't control PPSSPP. Use your keyboard or a gamepad.
- UMD discs can't be read this way. You need game files (ISO/CSO) on the memory stick, dumped from games you own.

## How it works

1. A small watcher script starts quietly when you log in to Windows.
2. You plug in the PSP and turn on **USB Connection**.
3. The PSP appears as a removable drive.
4. The script sees a drive with a `PSP` folder on it.
5. It opens PPSSPP.
6. When you unplug, it waits for the next time.

A script is needed because Windows no longer auto-runs programs from USB drives.

## What you need

- A Windows laptop with PPSSPP installed
- A USB **data** cable (PSP 1000/2000/3000 use Mini-B, PSP Go uses its own cable). Some cables only charge.
- A memory stick in the PSP

## Using it

1. Plug the PSP into the laptop.
2. On the PSP, go to **Settings > USB Connection**. If your PSP has **USB Auto Connect** under System Settings, turn it on to skip this step.
3. PPSSPP opens.
4. Close PPSSPP, eject the drive in Windows, then unplug.

## Save syncing

- Runs when you plug in (before PPSSPP opens) and when you close PPSSPP.
- Copies whichever side changed. If both changed, the newer file wins.
- The replaced save goes to `PSPDock Backups` in your user folder.
- A save deleted on one side comes back from the other.
- PPSSPP save states do not work on a real PSP, so save from inside the game.
