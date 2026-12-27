# Tested programs

State of 27 December 2026. Aurea OS runs programs made for Windows and for Linux without changing them. This page lists every program on my two test lists with what I saw. The groups say how far each one was checked. The same lists, kept current, are at [dotrock.info](https://dotrock.info/programs.html).

**Everything here was checked in a virtual machine, where Aurea OS itself runs inside QEMU.** That makes every time slower than on a real computer. On my test laptop, an ASUS X555LA, 7-Zip, Rufus, the command prompt and the Visual C++ setup have run. Its own reports from 27 December 2026 give two times: the 7-Zip file manager had its window after 9 seconds, Rufus 4.14 after 40. Chrome for Linux has started there too. The lists as a whole have not been measured on hardware.

## Windows programs

123 programs, chosen by the parts of Windows they need: 1 works completely, 13 work in part, 22 start, 7 do not work yet, 80 are not tested.

The programs run in the Windows runtime: a 64-bit Windows 11 that Aurea OS starts in the background, with each program's window on the Aurea desktop. The runtime needs an installation medium from Microsoft. No image I publish contains it, and the step that prepares the runtime from a medium you supply is not built yet, so these results are from my own test setup. A program is not listed as working because its window appeared; a window alone puts it in the group "Starts". Where two times are given, they are the first and the second start in seconds.

### Works (1)

Everything on my list for the program is checked, it can be closed and started a second time.

| Program | Built with | What I saw |
|---|---|---|
| Command Prompt (cmd) | console | Commands, redirection and batch files checked. Ready in 2 s. |

### Works in part (13)

Some functions are checked and work. The rest is unchecked or has a known fault.

| Program | Built with | What I saw |
|---|---|---|
| Windows PowerShell 5.1 | .NET console | Script and pipeline checked (37 s while three other checks ran). Modules not checked. |
| Registry Editor | Win32 | Export checked, far too slow under load (148 s). Search and creating keys not checked. |
| 7-Zip | Win32 | Starts from the desktop and from Explorer; it has also run on the test laptop. Packing with a password, the options and the context menu are on my list and not checked through. |
| Microsoft Word | Office, 32-bit | Setup takes 33 minutes. Start picture after 3 s, start page after 7 to 8 s. Writing, saving as DOCX and PDF and opening go through the Aurea file dialog; the files lie in the Documents folder of Aurea OS. About 0.4 s per typed letter, which is too slow. Print preview appears; printing does not work. |
| Audacity | wxWidgets | Start picture, main window and settings can be used; a click shows after about 0.6 s. Two title bars. Sound not checked. |
| FL Studio | Delphi, very large | Partly checked. Project, sound and extensions are not checked through. |
| Firefox | own interface, several processes | Pages, tabs and downloads work; the downloaded file lies in the Downloads folder of Aurea OS. Start takes 50 to 60 s. |
| curl | console | Download over HTTP checked (2.5 s). HTTPS not checked. |
| CPU-Z | MFC, driver | Partly checked. Not every page is checked. |
| HWMonitor | MFC, driver | Partly checked. |
| Rufus | Win32, packed with UPX | Partly checked. On the test laptop its window opened after 40 seconds, and it closed cleanly. |
| Visual C++ Redistributable x64 | WiX setup | The setup ran, also on the test laptop. Installing and removing are not checked through. |
| VirtualBox | Qt, driver | Needs the Visual C++ runtime. Window after 34.3 s, 8.0 s at the second start. Creating a machine works. Starting one does not: the runtime offers no VT-x to its programs. |

### Starts (22)

The window appears. I have not checked what the program does after that.

| Program | Built with | Time to the window |
|---|---|---|
| Character Map | Win32 dialog | 1.6 / 2.0 s |
| Total Commander | Delphi | Setup 11 s. 7.5 / 3.1 s |
| Double Commander | Lazarus | Setup 50 s. 9.8 / 0.5 s |
| Everything | Win32, service | Setup 14 s. 1.3 / 0.9 s. Stays in the notification area afterwards. |
| WinDirStat | MFC | 5.8 / 1.5 s |
| TreeSize Free | Delphi | Setup 95 s. 14.6 / 15.0 s |
| Sublime Text | own interface | 18.4 / 1.3 s |
| SumatraPDF | Win32 | 22.5 / 4.4 s. Two title bars. |
| IrfanView | Win32 | 0.5 / 1.4 s |
| XnView MP | Qt | Setup 62 s. 32.4 / 2.2 s (first start shows its setup assistant). |
| foobar2000 | Win32 | Setup 23 s. Window after 2.1 s. Playback not checked. |
| MPC-HC | MFC, DirectShow | Setup 26 s. 8.1 / 3.5 s |
| WinSCP | C++Builder | Setup 39 s. 8.6 / 11.3 s |
| PuTTY | Win32 | 2.2 / 0.6 s |
| qBittorrent | Qt | Setup 145 s. 40.8 / 1.8 s. Stays in the notification area afterwards. |
| Python 3 (IDLE) | console, Tk | 13.4 / 8.3 s |
| DB Browser for SQLite | Qt | 19.0 / 8.0 s |
| HWiNFO | driver | 4.7 / 7.0 s |
| CrystalDiskInfo | MFC | Setup 28 s. 12.1 / 9.4 s |
| Process Explorer | Sysinternals, driver | Setup 28 s. 12.1 / 9.4 s |
| KeePass | WinForms | Setup 31 s. Runs as a normal user. |
| OpenTTD | GDI / OpenGL | Setup 58 s. 9.1 / 1.4 s. Asks for its graphics files. |

### Does not work yet (7)

Installed, but unusable for the reason named.

| Program | Built with | What I saw |
|---|---|---|
| WinMerge | MFC | Setup 118 s. The program opens inside Windows, but its window does not appear on the Aurea desktop. A correction exists and is not checked. |
| Notepad++ | Win32, Scintilla | Setup 21 s. Same fault: open inside Windows, no window on the Aurea desktop. |
| VLC | Qt | Setup 197 s. Same fault, and the process keeps running after closing. |
| HeidiSQL | Delphi | Setup 28 s. Same fault. |
| Greenshot | WinForms | Setup 23 s. The start ends with code 0xff. |
| HandBrake | .NET | Setup 50 s. Asks for another .NET version than the one installed. |
| MuseScore | Qt / QML | Setup 105 s. Start window after 74 s; it did not respond. |

### Not tested yet (80)

| Area | Programs |
|---|---|
| Parts of Windows | System Information, Device Manager, Event Viewer, Remote Desktop |
| Archives and files | WinRAR, PeaZip, FreeCommander, FreeFileSync |
| Editors and notes | Notepad2, gVim, GNU Emacs, HxD, CherryTree, Obsidian |
| Office and documents | Microsoft Excel, Microsoft PowerPoint, LibreOffice, Foxit PDF Reader, Adobe Acrobat Reader, Calibre, Scribus, Zotero |
| Pictures and graphics | Paint.NET, GIMP, Inkscape, Krita, Blender, FreeCAD, ShareX, ImageMagick |
| Sound and music | Winamp 5, AIMP, MusicBee, REAPER, LMMS |
| Video | mpv, OBS Studio, Shotcut, FFmpeg |
| Internet | Google Chrome, Opera, Thunderbird, FileZilla, Discord, Telegram Desktop |
| Development | Visual Studio Code, Git for Windows, Node.js, Eclipse Temurin (Java), IntelliJ IDEA Community, .NET SDK, Visual Studio Build Tools, Go, Rust, CMake, AutoHotkey, Arduino IDE |
| Hardware and system | GPU-Z, CrystalDiskMark, Prime95, Cinebench R23, Process Monitor, Autoruns, VeraCrypt, Bitwarden, Malwarebytes AdwCleaner |
| Runtimes and installers | .NET Desktop Runtime 8, .NET Framework 3.5, DirectX runtime (June 2010), WebView2 runtime, winget |
| Games | Minesweeper X, DOSBox, ScummVM, Chocolate Doom with Freedoom, SuperTux, Battle for Wesnoth, Luanti, SuperTuxKart, Steam |

## Linux programs

176 programs from Debian, from version 8 to 13. 85 of them have run inside Aurea OS: 59 work, 14 work with faults, of 11 only the start was seen and 1 does not work. The other 91 are not tested in Aurea OS.

I packed the Debian packages of each program, as they are, into one file. That file was installed, the program opened, looked at in a picture and closed with Alt+F4. Some also got a small task, such as opening a file or calculating; the last column says which. Typing and a second start were measured only where the last column says so. Checked with my working builds of 26 December 2026. The runtime used hardware virtualization; 5 programs were also run on SoftCPU, my binary translator. The test machine had no sound device.

### Works (59)

The main window was seen, no fault showed, and the program closed cleanly. For most programs that is all that was checked.

| Program | Version | First window | What I saw |
|---|---|---|---|
| AbiWord | 3.0.6~dfsg, Debian 13 | 10.1 s | Installed, opened with the right picture and closed. |
| Archive Manager (file-roller) | 44.5, Debian 13 | 5.1 s | Installed, opened with the right picture and closed. |
| Ark | 25.04.3, Debian 13 | 5.6 s | Opened a ZIP archive. |
| Atril | 1.26.2, Debian 13 | 6.4 s | Installed, opened with the right picture and closed. |
| BleachBit | 4.6.2, Debian 13 | 4.4 s | Installed, opened with the right picture and closed. |
| Calculator (gnome-calculator) | 48.1, Debian 13 | 8.1 s | Calculated 12+30. |
| CherryTree | 1.2.0, Debian 13 | 3.9 s | Installed, opened with the right picture and closed. |
| DB Browser for SQLite | 3.13.0, Debian 13 | 4.9 s | Opened a database. |
| Dia | 0.98, Debian 13 | 4.7 s | Opened a drawing. |
| Disk Usage Analyzer (baobab) | 48.0, Debian 13 | 8.4 s | Measured the home folder. |
| Document Viewer (evince) | 48.1, Debian 13 | 4.1 s | Installed, opened with the right picture and closed. |
| Drawing | 1.0.2, Debian 13 | 5.4 s | Installed, opened with the right picture and closed. |
| EasyTAG | 2.4.3, Debian 13 | 4.1 s | Read the tags of a FLAC file. |
| Emacs | 30.1, Debian 13 | 4.6 s | Installed, opened with the right picture and closed. |
| Engrampa | 1.26.2, Debian 13 | 3.9 s | Opened a ZIP archive and extracted it. |
| FeatherPad | 1.6.1, Debian 13 | 3.9 s | Installed, opened with the right picture and closed. |
| Files (nautilus) | 48.3, Debian 13 | 8.7 s | Created a folder. |
| FileZilla | 3.68.1, Debian 13 | 5.9 s | Installed, opened with the right picture and closed. |
| FocusWriter | 1.8.11, Debian 13 | 5.6 s | Installed, opened with the right picture and closed. |
| Galculator | 2.1.4, Debian 13 | 2.8 s | Installed, opened with the right picture and closed. |
| Geany | 2.0, Debian 13 | 4.4 s | Installed, opened with the right picture and closed. |
| gedit | 48.1, Debian 13 | 3.8 s | Installed, opened with the right picture and closed. |
| ghostwriter | 25.04.0, Debian 13 | 6.6 s | Installed, opened with the right picture and closed. |
| GnuCash | 5.10, Debian 13 | 6.9 s | Installed, opened with the right picture and closed. |
| Gnumeric | 1.12.57, Debian 13 | 3.9 s | Installed, opened with the right picture and closed. |
| gThumb | 3.12.7, Debian 13 | 7.8 s | Opened a picture. |
| HomeBank | 5.8.6, Debian 13 | 4.1 s | Installed, opened with the right picture and closed. |
| Image Viewer (eog) | 47.0, Debian 13 | 5.4 s | Opened a picture and its properties. |
| KCalc | 25.04.0, Debian 13 | 4.1 s | Installed, opened with the right picture and closed. |
| Kdenlive | 24.12.3, Debian 13 | 10.4 s | Opened a menu; editing a video was not tried. |
| KeePassXC | 2.7.10, Debian 13 | 5.4 s | Installed, opened with the right picture and closed. |
| LibreCAD | 2.2.0.2, Debian 13 | 6.1 s | Installed, opened with the right picture and closed. |
| LibreOffice | 26.8.3.1, Debian 13 | 9.2 s | Installed, opened with the right picture and closed. Also run on SoftCPU. |
| Liferea | 1.15.8, Debian 13 | 8.4 s | Installed, opened with the right picture and closed. |
| Meld | 3.22.3, Debian 13 | 4.6 s | Installed, opened with the right picture and closed. |
| Mousepad | 0.6.3, Debian 13 | 3.9 s | Typing measured, started a second time. Also run on SoftCPU. |
| mpv | 0.40.0, Debian 13 | 6.9 s | Installed, opened with the right picture and closed. |
| NetSurf | 3.11, Debian 13 | 3.6 s | Installed, opened with the right picture and closed. |
| Okular | 25.04.2, Debian 13 | 6.4 s | Installed, opened with the right picture and closed. |
| OpenGL Gears | 9.0.0, Debian 13 | 3.8 s | Installed, opened with the right picture and closed. |
| OpenSCAD | 2021.01, Debian 13 | 8.9 s | Installed, opened with the right picture and closed. |
| PCManFM | 1.4.0, Debian 13 | 3.6 s | Installed, opened with the right picture and closed. |
| PuTTY | 0.83, Debian 13 | 3.1 s | Installed, opened with the right picture and closed. |
| Qalculate | 5.5.1, Debian 13 | 3.6 s | Calculated 12+30. |
| RawTherapee | 5.11, Debian 13 | 8.7 s | Installed, opened with the right picture and closed. |
| Remmina | 1.4.39, Debian 13 | 5.1 s | Installed, opened with the right picture and closed. |
| Rhythmbox | 3.4.8, Debian 13 | 7.4 s | Added two sound files and started one; the test machine had no sound device. |
| Scribus | 1.6.3, Debian 13 | 8.3 s | Installed, opened with the right picture and closed. |
| Shotcut | 25.03.29, Debian 13 | 8.7 s | Installed, opened with the right picture and closed. |
| SMPlayer | 24.5.0, Debian 13 | 7.9 s | Installed, opened with the right picture and closed. |
| Thunar | 4.20.2, Debian 13 | 4.4 s | Created a folder. |
| Transmission | 4.1.0~beta2, Debian 13 | 6.1 s | Installed, opened with the right picture and closed. |
| Vim | 9.1.1230, Debian 13 | 5.1 s | Installed, opened with the right picture and closed. |
| VLC | 3.0.24, Debian 13 | 6.7 s | Installed, opened with the right picture and closed. |
| Vulkan Cube | 1.4.304.0, Debian 13 | 3.6 s | Installed, opened with the right picture and closed. |
| Wireshark | 4.4.19, Debian 13 | 6.1 s | Installed, opened with the right picture and closed. |
| xcalc | 7.7, Debian 13 | 4.1 s | Installed, opened with the right picture and closed. |
| Xournal++ | 1.2.6, Debian 13 | 4.9 s | Installed, opened with the right picture and closed. |
| xterm | 398, Debian 13 | 3.8 s | Installed, opened with the right picture and closed. |

### Works with faults (14)

Usable, with the fault named.

| Program | Version | First window | What I saw |
|---|---|---|---|
| Audacity | 3.7.3, Debian 13 | 11.5 s | Works, but took 11.5 s to open. Recording and playback not checked. |
| Chromium | ?, Debian 13 |  | Works; with SoftCPU typing in the address bar is slow (650 ms per letter). Also run on SoftCPU. |
| darktable | 5.0.1, Debian 13 | 5.4 s | The first start stays on "preparing database" for more than a minute and the program could not be closed in the check. |
| Dino | 0.5.0, Debian 13 | 14.5 s | Works, but took 14.5 s to open. |
| Falkon | 25.04.1, Debian 13 | 14.2 s | Works, but took 14.2 s to open. |
| Firefox | 153.9.0esr, Debian 13 | 16.2 s | Works, but the first start took 16.2 s. |
| GIMP | 3.0.4, Debian 13 | 6.1 s | Main window works; plug-in dialogs are not attached to it yet, and the first start is slow. |
| Hydrogen | 1.2.2, Debian 13 | 19.6 s | Took 19.6 s to open; reports that it cannot start the audio driver (the test machine had no sound device). |
| KMyMoney | 5.1.3, Debian 13 | 6.9 s | Opens with its setup assistant, but does not end when its windows are closed. |
| LyX | 2.4.3, Debian 13 | 18.8 s | Took 18.8 s to open; the LaTeX document classes are missing in the package. |
| MyPaint | 2.0.1, Debian 13 | 6.7 s | Showed its own "programming error" message during the check; cause not examined yet. |
| Strawberry | 1.2.10, Debian 13 | 17.5 s | Works, but took 17.5 s to open. |
| TeXstudio | 4.8.7, Debian 13 | 6.9 s | Opens, but the automatic check could not close it in the last runs, and one start failed. No LaTeX in the package. Also run on SoftCPU. |
| Thunderbird | 153.9.0esr, Debian 13 | 20.3 s | Opens its account page, but took 20.3 s. |

### Only the start was seen (11)

The program opened, but only a start picture or a first dialog was seen. That is neither a pass nor a fault.

| Program | Version | First window | What I saw |
|---|---|---|---|
| Claws Mail | 4.3.1, Debian 13 | 4.6 s | Only the setup assistant was seen. |
| GIMP | 2.10.8, Debian 10 | 6.1 s | Only the start picture was seen in the kept image. Also run on SoftCPU. |
| Grisbi | 3.0.4, Debian 13 | 5.9 s | Only the setup assistant was seen. |
| Inkscape | 1.4, Debian 13 | 5.3 s | Only the welcome window was seen. |
| Krita | 5.2.9, Debian 13 | 8.2 s | Only the start picture was seen before it was closed. |
| Leafpad | 0.8.18.1, Debian 8 |  | Opened during other checks; no complete run of its own yet. |
| LMMS | 1.2.2, Debian 13 | 6.4 s | Only the question about its working folder was seen. |
| MuseScore | 3.2.3, Debian 13 | 5.4 s | Only the start picture and the setup assistant were seen. |
| qBittorrent | 5.1.0, Debian 13 | 4.6 s | Only the legal notice at the first start was seen. |
| Web (epiphany) | 48.5, Debian 13 |  | The start page opened; closing was not checked. |
| Zim | 0.76.3, Debian 13 | 5.4 s | Only the dialog for a new notebook was seen. |

### Does not work yet (1)

| Program | Version | First window | What I saw |
|---|---|---|---|
| Frozen Bubble | 2.212, Debian 13 |  | Ends right after the start, also directly on Linux with this package. Cause not examined yet. |

### Not tested in Aurea OS yet (91)

These opened their window directly on Linux with the display server I wrote for the runtime. They have not been run inside Aurea OS, so they do not count as running there.

| Area | Programs |
|---|---|
| Audio and video | Audacious, Audacity, Audacity, VLC, VLC |
| Development | Code::Blocks, gitk, Glade, IDLE, Qt Creator, Spyder |
| Finance | GnuCash |
| Game | 2048 (gnome-2048), AisleRiot, Battle for Wesnoth, Chess (gnome-chess), Chocolate Doom, DOSBox, KPatience, LBreakout2, Mines (gnome-mines), Neverball, OpenTTD, ScummVM, SuperTux, SuperTuxKart, XBoard |
| Graphics | Blender, FreeCAD, GIMP, GIMP, GIMP, GIMP, Inkscape, Inkscape, Inkscape, Inkscape, Sweet Home 3D, Tux Paint, Xfig, XPaint |
| Internet | Dillo, Firefox, Firefox, Firefox, Firefox, HexChat, Iceweasel, Pidgin, Sylpheed, Thunderbird |
| Office | AbiWord, AbiWord, Calendar (gnome-calendar), Evince, Evince, Gnumeric, Gnumeric, Gnumeric, Gnumeric, GV, LibreOffice, LibreOffice, LibreOffice, LibreOffice, LibreOffice, Okular, Osmo, Xpdf |
| Science and learning | GNU Octave, Gramps, Kalzium, Klavaro, Marble, Stellarium |
| Text editor | Geany, gedit, gedit, gedit, gedit, Kate, Kate, Kate, Mousepad, NEdit |
| Tool | foot, GKrellM, System Monitor (gnome-system-monitor), Terminal (gnome-terminal), XCalc, XTerm |
