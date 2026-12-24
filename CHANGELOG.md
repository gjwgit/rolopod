# Rolo Pod Change Log

Noted here are the high level changes for the app.  Each update
includes a short user-oriented description.

See the [Install
Guide](https://gjwgit.github.io/rolopod/INSTALL.html) for
installation instructions on any platform.

Contributions are welcome. Visit
[github](https://github.com/gjwgit/rolopod) to submit an issue or, even
better, fork the repository yourself, update the code, and submit a
Pull Request. Coding documentation is
[available](https://solidcommunity.au/docs/rolopod/).

We make this project available for free so if you appreciate the app
then please show some ❤️ and tap on the star at
[GitHub](https://github.com/gjwgit/rolopod) to support our work.

This app has been pair programmed by [Graham
Williams](https://togaware.com/Graham.Williams.html) and [Claude
Code](https://claude.com/product/claude-code).

## 2.1 Use Without a Pod

+ Pod login record now kept by solidui 2.3 [2.1.8 20261224 gjw]
+ Say Unlocking your Pod at start up only with a Pod login [2.1.7 20261224 gjw]
+ Android adaptive icon and signed release builds [2.1.6 20261224 gjw]
+ Start into app if no Pod, else Login page if timed out [2.1.5 20261223 gjw]
+ Note at start up when a previous Pod login has expired [2.1.4 20261223 gjw]
+ Default profile menu with Refresh from Pod, Login, Logout [2.1.3 20261221 gjw]
+ Snap keeps its key via the secret portal, no snap connect [2.1.2 20261221 gjw]
+ Update to solidui 2.1.3, sharing pages back and titles [2.1.1 20261221 gjw]
+ Use without a Pod, contacts move to the Pod on first login [2.1.0 20261221 gjw]

## 2.0 Shared address books

+ Show who a book is shared with, fix Shared With Me back [2.0.1 20261220 gjw]
+ Share address books with other Pods, read-only [2.0.0 20261220 gjw]

## 1.3 Dated contact details

+ Tags page to list, rename and delete tags [1.3.4 20261220 gjw]
+ Template v0.8.14, drop the XWayland workaround [1.3.3 20261213 gjw]
+ Busy spinner on Save until the contact is written [1.3.2 20261206 gjw]
+ Updated to material_ui with solidui 2.0.0 [1.3.1 20261206 gjw]
+ Dated contact details listed newest first, Wayland fix [1.3.0 20261206 gjw]

## 1.2 Migrate to using Copier for Templates

+ Move to copier [1.2.0 20261103 gjw]

## 1.1 Fine tuning and updated installers

+ Remove CONTINUE from login [1.1.2 20261029 gjw]
+ Add a flatpak build [1.1.1 20261029 gjw]
+ Update installers to innerpod, skip iOS without secrets [1.1.0 20261029 gjw]

## 1.0 New secret keey handling

+ Replace the deprecated SolidLogin required parameter [1.0.28 20261029 gjw]
+ Remove deprecated file_picker parameters [1.0.27 20261029 gjw]
+ View a PDF of or copy a single contact, upgrade packages [1.0.26 20261029 gjw]
+ Open the keyboard shifted for the first and last name [1.0.25 20260926 gjw]
+ Capitalise the first and last name as you type [1.0.24 20260926 gjw]
+ Update to solidui 1.1 [1.0.23 20260925 gjw]
+ Updated macOS installer builder [1.0.22 20260922 gjw]
+ Share the SnackBar helper with solidui [1.0.21 20260921 gjw]
+ Tap an address to map it, or copy it [1.0.20 20260921 gjw]
+ Date-stamp comments at the start rather than the end [1.0.19 20260914 gjw]
+ Update to solidpod 1.0.22 and solidui 1.0.41 [1.0.18 20260914 gjw]
+ Remember the window size between sessions [1.0.17 20260913 gjw]
+ Keep the window open when a save fails on close [1.0.16 20260808 gjw]
+ Fix merge losing the contact when it emptied the book [1.0.15 20260808 gjw]
+ Report failed contact saves instead of failing silently [1.0.14 20260808 gjw]
+ Wait for in-flight Pod writes before closing [1.0.13 20260808 gjw]
+ Prompt to save unsaved contact on window close [1.0.12 20260808 gjw]
+ OIDC updates [1.0.11 20260712 tonypioneer]
+ Update solidpod/solidui dependencies [1.0.10 20260703 gjw]
+ Bug fix interaction between CONTACTS and CALENDAR [1.0.9 20260628 gjw]
+ Bug fix age calculation [1.0.8 20260628 gjw]
+ Add CALENDAR [1.0.7 20260628 gjw]
+ Update ABOUT [1.0.6 20260623 gjw]
+ Add a REFRESH button [1.0.5 20260619 gjw]
+ Add ABOUT text [1.0.4 20260614 gjw]
+ Format markdown NOTES in PDF. Use emacs_widget edit [1.0.3 20260614 gjw]
+ Add PDF view/print support [1.0.2 20260614 gjw]
+ Add a HOME page and reorgnise BACKUP [1.0.1 20260614 gjw]
+ Migrate to latest solid_auth with secure key [1.0.0 20260614 gjw]

## 0.1 Basic Functionality

+ Ensure popups don't dismiss without save [0.1.17 20260412 gjw]
+ Support tap of tel number to call tel: [0.1.16 20260410 gjw]
+ Support dark/light theme [0.1.15 20260410 gjw]
+ Auto complete tags based on current tags [0.1.14 20260407 gjw]
+ ADD TAG focus to the new TAG text field [0.1.13 20260331 gjw]
+ Add visible last updated [0.1.12 20260331 gjw]
+ Bug - Can not delete Display Name [0.1.11 20260331 gjw]
+ Bug - delete phone retains old labels [0.1.10 20260331 gjw]
+ Cleanup and export with timestamp [0.1.9 20260326 gjw]
+ Be more informative with the deduplicate operation [0.1.8 20260326 gjw]
+ Import and Export internal JSON format for backup [0.1.7 20260326 gjw]
+ Initial address book sharing functionality [0.1.6 20260326 gjw]
+ Prompt for the security key if it is not cached [0.1.5 20260324 gjw]
+ Updated icons [0.1.4 20260324 gjw]
+ Meta infrastructure for building installers [0.1.3 20260324 gjw]
+ Support load, save, editing, linking contacts [0.1.2 20260323 gjw]
+ Support basic import of BBDB [0.1.1 20260323 gjw]
+ Initial working app to view the design [0.1.0 20260323 gjw]
