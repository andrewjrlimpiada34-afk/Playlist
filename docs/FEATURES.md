# Features Specification

## 1. Branding & Animated Launch Experience
- **3D Clay Logo & Platform Icons:** White-background app icons for Android (legacy + adaptive) and iOS, paired with a transparent in-app logo mark.
- **Animated Launch Intro (`SplashIntroOverlay`):** Elastic spring reveal of the clay logo followed by a time-aware greeting:
  - `05:00 – 11:59`: **Good Morning**
  - `12:00 – 16:59`: **Good Afternoon**
  - `17:00 – 20:59`: **Good Evening**
  - `21:00 – 04:59`: **Good Night**
- **Personalization:** Displays the user's saved name (editable from Home, Customize, or Settings) and includes a **Preview intro** control to replay the animation anytime. Respects Reduce Motion.

## 2. Matte Claymorphism & Themes
- **Surface Modes:** **Soft Light** (default) and **Velvet Dark** matte claymorphism with grounded neutral shadows and no glow effects.
- **5 Built-in Color Palettes:**
  1. **Lavender** — soft violet-lilac clay matching the app logo.
  2. **Rose** — warm blush-berry pastel clay.
  3. **Sage** — calm botanical mint-sage clay.
  4. **Monochrome** — pure matte black-and-white grayscale clay.
  5. **Kahel** — warm pastel orange / soft apricot clay.
- **Custom Background Photos:** Import, replace, or remove a background image with live dimming and blur sliders plus automatic contrast-safe scrims in both light and dark clay modes.

## 3. Floating-Notch Navigation & Bottom Mini-Player
- **Floating-Notch Nav Bar:** Suspended clay dock at the bottom with five destinations (**Home**, **Library**, **Collections**, **History**, **Customize**), responsive label scaling, and tactile active state.
- **Floating Mini-Player:** Hovering clay now-playing pill docked cleanly above the floating nav bar (and anchored to the bottom on secondary routes like Collection Detail and Settings) with artwork, live progress bar, Play/Pause, and Next controls.

## 4. Playlist View Modes (`List`, `Vinyl`, `Grid`)
Users can choose how to view their music across **Library**, **Collections**, **Collection Detail**, and **Customize** (preference persisted across restarts):
- **List:** Compact clay rows with artwork, title, artist, duration, active equalizer badge, one-tap queue add, options menu, and drag-to-reorder in collections.
- **Vinyl:** Sculpted clay record sleeve with a peeking grooved vinyl disc that slides out further and rotates gently while that track is playing.
- **Grid:** Responsive 2-column (3-column on wide screens) clay cover-art cards with floating play and menu controls.

## 5. Live Song Queuing
- **Play Next:** Inserts a track immediately after the active song (or starts playback if idle).
- **Add to Queue:** Appends a track or an entire collection/library to the end of the queue.
- **Interactive Queue Sheet:** Accessible from the AppBar queue badge, Home hero card, and Now Playing screen:
  - Drag-and-drop live reordering without stopping audio.
  - Tap any track to jump immediately or remove individual items.
  - Toggle **Shuffle** and cycle **Repeat** (`Off` / `All` / `One`).
  - **Clear Up Next** and **Save as Playlist** (converts active queue into a saved collection).

## 6. Listening History
- Automatically logs every played song (including auto-advances and lock-screen skips) into persistent local storage (up to 200 recent plays).
- Displays **Total Plays** and **Unique Songs** metrics, chronological grouping (**Today**, **Yesterday**, **Earlier**), relative timestamps, **Play Recent**, per-item queue/collection/remove actions, and **Clear History**.
- Surfaces a **Recently Played** horizontal strip directly on the Home screen.

## 7. Local Library, Collections & Android Native Integration
- Streams `MP3`, `M4A`, `AAC`, `WAV`, `FLAC`, `OGG`, and `Opus` files from the system file picker into app-private storage with native metadata and embedded artwork extraction.
- Collections support creation, renaming, deletion, custom covers, song picker, drag reordering, Play/Shuffle, and Queue All.
- Android foreground audio service, media notification / lock-screen transport controls, audio-focus interruption handling, and native `RemoteViews` home-screen widget.
- Honest **Not configured · coming later** states for Spotify and Apple Music.

