# Device acceptance checklist

Run on an Android phone/emulator before calling the first release device-verified. Use your own authorized audio or generated test tones, not bundled commercial music.

- Fresh install: Home/Library/Collections contain real empty states; import and create actions work without login.
- Import two supported files, a damaged file and files with/without tags/artwork. Cancel the picker and try a cloud file with unavailable access. Valid imports should persist; errors should not crash the app.
- Restart; confirm audio copies still play even if the original files are moved. Reimport a missing app copy and verify the missing-file message.
- Play/pause/seek; select queue items; skip both ways. Verify previous restarts after three seconds, repeat off stops at the end, repeat all wraps, repeat one repeats the track, and shuffle changes effective order.
- Check the mini-player, Now Playing, notification and lock screen all report the same song and playback state.
- Lock the phone and background/swipe away the activity while audio plays. Test incoming calls, competing audio, Bluetooth/wired headphone disconnection and resumption without unexpected speaker playback.
- Add the Playlist widget from the launcher, resize it, play/pause with the app backgrounded, and tap the title area to open Now Playing. Check portrait/artwork fallback. Force-stop/reboot and confirm reopening clears stale widget state; choose a song again.
- Create, rename and delete collections. Add/remove/reorder songs, choose/replace/remove a cover, restart and verify results. Confirm library songs remain after collection deletion.
- Choose/replace/remove a background, change blur/dimming and each palette, restart and restore defaults. Test a white background, long song names, landscape/tablet widths, large text, system reduced motion and in-app reduced motion.
- Settings must show Spotify/Apple Music as not configured. No button should report a successful connection.
- On an iPhone: compile with Xcode/signing on macOS, then check Files/iCloud import, background playback, audio interruptions, Control Center metadata/artwork and all local flows. iOS widgets are not implemented.

Automated host tests validate Dart logic and layouts. They do not validate Android services, codecs, iOS compilation, physical audio output or launcher behavior.
