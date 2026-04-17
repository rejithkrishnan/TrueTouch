# Product Requirements Document (PRD): TrueTouch

## 1. Executive Summary & Product Vision

**TrueTouch** is a modular toddler companion app designed for children around 18 months of age. It provides a collection of safe, sensory-rich activities — starting with an interactive digital board book. The app prioritizes real-world imagery, authentic audio, and Montessori-aligned learning. It removes the overstimulation, gamification, and advertisements common in modern kids' apps, offering a safe digital environment that encourages independent discovery. The architecture is designed so that new games and features can be added as self-contained modules without modifying existing code.

## 2. Core Design Philosophy

* **Absolute Realism:** No cartoons, vector art, or synthesized MIDI sounds. A lion must look like a real lion and sound like a real lion.
* **Minimalist Interface:** The screen should only display the core learning items. No visible menus, back buttons, or scoring systems on the main play screen.
* **Cause and Effect:** Every interaction must yield immediate, predictable, and rewarding feedback (visual pop, haptic vibration, and audio).
* **Error-Free Exploration:** There is no "wrong" button to press.

## 3. Target Audience & Personas

* **Primary User (The Toddler):** Operates via rapid, sometimes imprecise single-taps. Requires immediate sensory feedback to stay engaged. Can easily get frustrated by complex navigation or accidental app exits.
* **Secondary User (The Parent):** Requires peace of mind regarding screen safety (no ads, no external links). Values educational content over mere distraction.

## 4. Functional Requirements

### 4.1 Application Flow & Navigation

#### Navigation Flow Map

```
┌──────────┐     instant     ┌──────────┐    tap activity    ┌──────────────┐
│  Native  │ ──────────────→ │   Home   │ ─────────────────→ │  Game Module │
│  Splash  │                 │   Hub    │ ←───────────────── │ (Board Book) │
└──────────┘                 └──────────┘   hidden back btn  └──────────────┘
                                  │                                │
                             3s long-press                    3s long-press
                                  │                                │
                                  ▼                                ▼
                            ┌──────────┐                     ┌──────────┐
                            │  Parent  │                     │  Parent  │
                            │   Menu   │                     │   Menu   │
                            └──────────┘                     └──────────┘
```

**Inside Board Book:**
```
┌───────────┐  swipe left   ┌───────────┐  swipe left   ┌───────────┐
│  Farm     │ ────────────→ │   Wild    │ ────────────→ │ Vehicles  │ → ...
│  Animals  │ ←──────────── │  Animals  │ ←──────────── │           │
│ 🐶🐱🐄🐔 │  swipe right  │ 🦁🐘🐦🐻 │  swipe right  │ 🚗🚌🚂✈️ │
│     ●○○○○ │               │     ○●○○○ │               │     ○○●○○ │
└───────────┘               └───────────┘               └───────────┘
     ↑ bounce                                                bounce ↑
  (can't go                                              (can't go
   further left)                                          further right)
```

#### User Actions Reference

| Action | Who | How | Result |
|--------|-----|-----|--------|
| Choose a game | Parent or toddler | Tap activity card on Home Hub | Fade → game loads |
| Tap any card in the grid | Toddler | Tap freely, any order, any card | 5-step sensory sequence plays |
| Tap the same card again | Toddler | Tap after 1.5s debounce | Sequence replays |
| See next category | Toddler or parent | Swipe left on the grid | Page slides to next category |
| See previous category | Toddler or parent | Swipe right on the grid | Page slides back |
| Swipe past first/last page | Toddler | Swipe at edge | Elastic bounce (no wrapping) |
| Return to Home Hub | Parent | Hidden back button in game | Fade → Home Hub |
| Open settings | Parent | 3-second long-press (top-right) | Parent Menu overlay |
| Exit the app | Parent | "Exit" in Parent Menu | App closes |
| Press Android back button | Anyone | Press hardware/software back | **Nothing happens** (disabled) |

* **Splash Screen (Two-Stage):**
  * **Stage 1 — Native Boot Splash:** A static `.png` image of the TrueTouch logo, configured in Godot's Android export settings. Android displays this **instantly** when the app is tapped, before the engine has loaded. This eliminates the black screen on cold start.
  * **Stage 2 — Godot Splash Scene (Optional):** Once the engine loads, a brief in-engine splash scene can display a subtle fade-in animation before transitioning to the Home Hub. If loading is fast enough (< 1 second), this stage can be skipped and the app goes straight to the Home Hub.
* **Home Hub (Activity Picker):**
  * The first screen the child/parent sees after the splash. Displays available activities as large, tappable cards with real images and labels (e.g., "Board Book", "Coming Soon").
  * Uses the same toddler-friendly grid layout.
  * Tapping an activity card loads that game module via the `SceneManager`.
  * **Home Hub Tap Feedback:** When an activity card is tapped, it plays a subtle scale pop (110% → 100%, 0.2s) and a soft tap sound. No particles — keep it simpler than in-game feedback.
  * New games are added here as new cards — no changes to existing game code required.
* **The "Parental Gate" (Settings/Exit):**
  * A hidden button placed in the extreme top-right corner — available on **every screen** (Home Hub and all games).
  * Requires a continuous **3-second long-press** to activate.
  * Opens the Parent Menu (see Section 4.6).
* **Android Back Button Handling:**
  * On the **Home Hub:** The Android back button is **disabled/ignored**. The only way to exit is through the Parental Gate. This prevents the toddler from accidentally closing the app.
  * Inside a **game module:** The back button is also **disabled**. Returning to the Home Hub requires using the hidden "Back to Home Hub" mechanism within the game.

### 4.2 Board Book (First Game Module)

* **Main Play Screen (The Grid):**
  * Displays items in a large, easily tappable format.
  * Cards are displayed in a **single-column layout** (1 card per row), each card 660×660px (square), filling the full screen width. This gives toddlers large, easy-to-tap surfaces.
  * Each category page is **vertically scrollable** — all 4 items are accessible by scrolling down. This keeps each card big without reducing the number of items per category.
  * Each card displays a **name label** (animal/item name) at the bottom of the image in large, clear text.
* **Swipe Navigation (Category Switching):**
  * Hidden swiping mechanism (left/right) to flip "pages" or categories.
  * **Direction Locking:** The first 10 pixels of a drag determine whether the gesture is horizontal (category swipe) or vertical (card scroll). This prevents accidental category changes when scrolling.
  * **Swipe Threshold:** A swipe must cover at least ~20% of the screen width to trigger a page change. Shorter drags snap back.
  * **First/Last Page Behavior:** No wrapping. Swiping past the edge triggers elastic resistance (30% movement factor) and springs back.
  * **Page Indicator Dots:** Small, non-interactive dots at bottom. Active dot is full opacity; inactive are 30% opacity.
* **Back to Home Hub:** A subtle corner button (top-left). The `CategoryContainer` uses `mouse_filter = PASS` so the button remains tappable.


### 4.3 Interaction & Sensory Sequencing (Board Book)

When a card is tapped, the app executes a sequence to reinforce learning:

1. **Visual "Pop":** The tapped card scales up to 110% and back to 100% within 0.3 seconds (Tween).
2. **Haptic Feedback:** The device triggers a light, 50-millisecond vibration.
3. **Vocal Identification:** A clear, gentle human voice says the name of the item (e.g., "Elephant"). *(Milestone 8 — pending audio assets)*
4. **Visual Reward:** A colorful burst of particles (`CPUParticles2D`) emits **from the exact point the toddler tapped** — not from the card center. Particles emit **continuously while the finger is held down** and stop when the finger is released.
5. **Authentic Audio:** Following a 0.5-second pause after the voice, the real-world sound effect plays. Sound won't restart if it's already playing.

**Reactive taps:** There is no debounce. Every tap immediately triggers the pop, haptic, and particles. The sound guard (`if not sound_player.playing`) prevents audio from overlapping itself without blocking other feedback.

### 4.4 Content Categorization

The app will launch with distinct "Libraries":

> **Rule:** Each category contains **exactly 4 items** to fill the 2×2 grid. If a topic has more than 4 items, split it into sub-categories (e.g., "Farm Animals" and "Wild Animals"). This keeps every page visually consistent and prevents cognitive overload.

* **Farm Animals:** Dog, Cat, Cow, Chicken.
* **Wild Animals:** Lion, Elephant, Bird, Bear.
* **Vehicles:** Car, Bus, Train, Airplane.
* **Everyday Objects:** Ball, Spoon, Shoe, Clock.
* **Nature:** Apple, Banana, Flower, Tree.

### 4.5 Screen Transitions

#### Module Transitions (Home Hub ↔ Game)

* **Style:** Fade through a soft dark overlay.
* The screen fades to dark (0.3s), the new scene loads underneath, then fades back in (0.3s).
* Implemented with a single `ColorRect` node and a `Tween` on its alpha.
* Gentle on the eyes and hides the scene swap seamlessly.

#### Category Transitions (Board Book — Swiping between pages)

* **Style:** Horizontal slide with finger-follow.
* As the child drags, the current category page **moves 1:1 with the finger**. The next page peeks in from the side.
* On release past 20% threshold → pages slide to final position (0.25s, ease-out).
* On release under 20% → snaps back with elastic bounce (0.2s, ease-out-back).
* At first/last page → elastic overscroll + spring back (0.3s, ease-out-back).

#### Transition Reference Table

| Transition | Style | Duration | Easing |
|-----------|-------|----------|--------|
| Home Hub → Game | Fade through dark | 0.3s out + 0.3s in | Ease-in-out |
| Game → Home Hub | Fade through dark | 0.3s out + 0.3s in | Ease-in-out |
| Category swipe (complete) | Horizontal slide | 0.25s | Ease-out |
| Category swipe (snap back) | Elastic bounce | 0.2s | Ease-out-back |
| Edge bounce (first/last) | Elastic overscroll | 0.3s | Ease-out-back |

### 4.6 Parent Menu (Settings)

Opened via the Parental Gate (3-second long-press). Presented as a full-screen overlay with large, clear controls.

* **Sound Volume:** On/Off toggle (not a slider — keep it simple for Phase 1).
* **Vibration:** On/Off toggle.
* **Exit App:** A clearly labeled button to close the app safely.
* **About:** App version, credits, and a link to the privacy policy (opens in external browser only if tapped by the parent).
* **Close Menu:** A clearly labeled button to dismiss the menu and return to the current screen.

> *Future additions:* "Reset Progress" (for AI features), language selection, parent voice recording (Phase 2).

### 4.7 Sound Match (Game Module 2)

* **Core Concept:** An interactive listening game. The app plays a real-world sound (e.g., a dog barking), and the toddler must tap the corresponding image from a selection of 2-3 cards.
* **Visual Aesthetic (Phase 1 Inheritance):** 
  * Reuses the soft pastel drifting background.
  * Cards use the same `PanelContainer` styling: 24px rounded corners, soft drop shadows, and dynamic random text colors.
  * Images within the cards must feature the "Alive" Ken Burns drifting effect.
* **Layout:**
  * Top-center: A large, pulsing "Speaker" button to replay the target sound.
  * Bottom/Center: An evenly spaced horizontal or grid layout of 2-3 `MatchCard` instances.
* **Interaction & Toddler Psychology:**
  * **Success:** Tapping the correct card triggers the classic reward: 110% scale pop, rainbow particle burst from the finger, and the voice speaking the item's name. After a 1-second delay, the next puzzle loads smoothly.
  * **Failure (Error-Free Exploration):** There are **no negative fail states** (no red X's, no harsh buzzers). Tapping the wrong card simply triggers a gentle horizontal "wiggle" (elastic Tween) and a soft, non-threatening sound (like a wooden block tap). This encourages the toddler to keep exploring without feeling punished.

## 5. Non-Functional & Technical Requirements

### 5.1 Tech Stack & Engine Configuration

* **Engine:** Godot 4.x.
* **Renderer:** Mobile/Compatibility (Ensures it runs smoothly on any Android device without overheating).
* **Screen Orientation:** Locked to **Portrait** mode to mimic holding a physical book.
* **Stretch Settings:** `Stretch Mode` set to `canvas_items` and `Aspect` set to `expand` so the UI adapts flawlessly to different phone aspect ratios.

#### Target Device Specs

| Setting | Value | Reason |
|---------|-------|--------|
| **Minimum Android Version** | Android 7.0 (API 24) | Godot 4.x floor; covers ~97% of active devices. Toddler devices are often older hand-me-downs. |
| **Target Android Version** | Android 14 (API 34) | Required by Google Play Store for new app submissions. |
| **Reference Resolution** | 720 × 1280 (HD, portrait) | Runs well on low-end phones. Godot scales up automatically for higher-res screens. |
| **Minimum Screen Size** | ~4.5 inches | Smaller screens make tapping too difficult for toddlers. |

#### Performance Targets

| Metric | Target | Reason |
|--------|--------|--------|
| **FPS** | 60fps stable | Smooth animations, no visual jank |
| **RAM usage** | < 150 MB | Low-end phones often have only 2–3 GB total |
| **APK size** | < 50 MB (Phase 1) | Faster downloads, less storage pressure on old devices |
| **Cold start** | < 3 seconds | Including native splash — child shouldn't have to wait |

### 5.2 Input Management (Toddler-Proofing)

* **Touch Emulation:** Godot must be set to "Emulate Mouse From Touch" (for PC testing). On Android, real `InputEventScreenTouch` and `InputEventScreenDrag` events are used.
* **Direction Locking (Board Book):** When a drag begins, the first 10px determine the gesture direction. Horizontal locks to page swiping; vertical locks to card scrolling. This prevents conflicts between the two axes.
* **Input Reactivity:** Cards respond to every tap immediately — no debounce. Every tap triggers the visual pop and haptic. The sound guard (`if not sound_player.playing`) prevents audio from overlapping without blocking visual feedback.
* **`mouse_filter` management:**
  * `CategoryContainer`: `MOUSE_FILTER_PASS` — allows BackButton to receive input
  * `Card`: `MOUSE_FILTER_PASS` — allows ScrollContainer to receive vertical scroll events when drag starts on a card image
* **Haptic Feedback (Technical Note):**
  * `Input.vibrate_handheld(50)` triggers 50ms vibration on Android.
  * Should be **toggleable** via the Parent Menu settings.
  * On devices that don't support vibration, the app gracefully skips this step.

### 5.3 Asset Pipeline & Storage

* **Offline-First:** All assets must be bundled locally. The app requires zero internet connection to function.
* **Data Structure:** Content is organized using a **modular data schema** (see Section 5.4).

#### Image Preparation

| Spec | Value |
|------|-------|
| **Aspect Ratio** | 1:1 (square) |
| **Resolution** | 512 × 512 px (sufficient for mobile, keeps APK small) |
| **Subject** | Centered on a solid white or neutral background |
| **Format** | `.webp` (lossy, quality 80) |
| **Source** | Real photographs only — no cartoons, no vector art |

**Preparation workflow:**
1. Source a high-quality real photo of the subject.
2. Crop to square (1:1) with the subject centered.
3. Resize to 512×512 px.
4. Convert to `.webp` using: `cwebp -q 80 input.png -o output.webp`
5. Place in the module's `images/` folder.

#### Audio Preparation

| Spec | Value |
|------|-------|
| **Format** | `.mp3` |
| **Bitrate** | 128 kbps (good quality, small size) |
| **Sample Rate** | 44100 Hz |
| **Channels** | Mono (saves space, no stereo needed on phone speakers) |
| **Loudness** | Normalized to **-14 LUFS** (consistent volume across all files) |

**Voice files** (spoken labels like "Lion"):
* Recorded in a clear, gentle, warm human voice.
* Each file is 1–2 seconds long.
* No background noise or music.

**Sound effect files** (real-world sounds like a lion roaring):
* Sourced from royalty-free sound libraries or recorded directly.
* Trimmed to 2–4 seconds of the most recognizable part of the sound.

**Preparation workflow:**
1. Source or record the audio clip.
2. Trim to the desired length.
3. Normalize to -14 LUFS using: `ffmpeg -i input.wav -filter:a loudnorm=I=-14 -ar 44100 -ac 1 -b:a 128k output.mp3`
4. Place in the module's `audio/voice/` or `audio/sounds/` folder.

#### Naming Convention

All asset files use **lowercase snake_case** matching the item `id` in `content.json`:

```
lion.webp, lion.mp3
elephant.webp, elephant.mp3
red_car.webp, red_car.mp3
```

### 5.4 Data Schema (Modular)

Each game module owns its own data and assets. A top-level `modules.json` drives the Home Hub, and each module has its own `content.json`.

**`res://assets/data/modules.json`** — Module registry for the Home Hub:

```json
{
  "modules": [
    {
      "id": "board_book",
      "name": "Board Book",
      "icon": "res://assets/modules/board_book/icon.webp",
      "scene": "res://scenes/board_book/board_book.tscn",
      "data": "res://assets/modules/board_book/content.json",
      "enabled": true
    },
    {
      "id": "future_game",
      "name": "Coming Soon",
      "icon": "res://assets/modules/future_game/icon.webp",
      "scene": "",
      "data": "",
      "enabled": false
    }
  ]
}
```

**`res://assets/modules/board_book/content.json`** — Board Book content:

```json
{
  "categories": [
    {
      "id": "animals",
      "name": "Animals",
      "items": [
        {
          "id": "lion",
          "label": "Lion",
          "image": "res://assets/modules/board_book/images/lion.webp",
          "voice": "res://assets/modules/board_book/audio/voice/lion.mp3",
          "sound": "res://assets/modules/board_book/audio/sounds/lion.mp3"
        }
      ]
    }
  ]
}
```

**Asset folder structure:**

```
assets/
└── modules/
    └── board_book/
        ├── content.json
        ├── icon.webp
        ├── images/
        │   ├── lion.webp
        │   ├── elephant.webp
        │   └── ...
        └── audio/
            ├── voice/
            │   ├── lion.mp3
            │   └── ...
            └── sounds/
                ├── lion.mp3
                └── ...
```

Adding a new game module = creating a new folder under `assets/modules/` with its own `content.json` and assets, then registering it in `modules.json`.

### 5.5 Scene Architecture

TrueTouch uses a modular architecture where the app shell manages shared systems, and each game is a self-contained scene.

```
App (Node2D)                           — Root: global state, data loading
├── SplashScreen (Control)             — Boot splash (Stage 2, optional)
├── SceneManager (Node)                — Loads/unloads game modules
│   └── [Active Scene]                 — Currently running module:
│       ├── HomeHub.tscn               — Activity picker grid
│       ├── BoardBook.tscn             — Digital board book game
│       └── [FutureGame.tscn]          — Any future game module
├── GlobalAudio (AudioStreamPlayer)    — Shared audio (voice labels)
├── ParentalGate (Button)              — Always accessible, top-right
└── ParentMenu (Control)               — Settings overlay (hidden)
```

**Board Book Scene (`BoardBook.tscn`):**

```
BoardBook (Control)
├── CategoryContainer (Control)        ← MOUSE_FILTER_PASS; slides horizontally for page swipe
│   ├── CategoryPage_N (ScrollContainer) ← one per category; vertical scroll only
│   │   └── Margin (MarginContainer)  ← 30px L/R padding, 60px top
│   │       └── Grid (GridContainer) ← 1 column; Card instances added at runtime from JSON
│   └── ...more CategoryPages
└── PageIndicator (HBoxContainer)      ← subtle category dots at bottom
```

**Reusable Card Scene (`Card.tscn`):**

```
Card (TextureButton)                   ← MOUSE_FILTER_PASS; 660×660 in Board Book context
├── ColorRect                          ← card background
├── CardImage (TextureRect)            ← real photo, full rect, keep-aspect-covered
├── CardLabel (Label)                  ← item name; 52px; white; dark outline; bottom anchor
├── RewardParticles (CPUParticles2D)   ← continuous; z_as_relative=false; z_index=100
└── SoundPlayer (AudioStreamPlayer)    ← per-card real-world sound
```

**Key architectural rules:**

* **`SceneManager`** is a simple node that handles `switch_to(scene_path)` — it removes the current active scene and loads the new one.
* **Each game module** is a standalone `.tscn` file with its own script. It knows nothing about other modules.
* **Adding a new game** requires: (1) creating a new `.tscn` scene, (2) adding an `ActivityCard` in the Home Hub. No existing code changes needed.
* **`Card.tscn`** is a reusable scene instanced dynamically from `data.json` at runtime — not manually placed in the editor.
* **Shared systems** (Parental Gate, Global Audio, Parent Menu) live at the `App` level and are accessible from any active module.

### 5.6 Accessibility & Tap Targets

* **Minimum Tap Target Size:** All interactive elements must be at least **80 × 80 dp** (density-independent pixels). Toddler fingers are imprecise — larger is always better.
* **Card Spacing:** Cards in the 2x2 grid must have sufficient spacing (~16dp) to prevent accidentally tapping the wrong card.
* **Color Contrast:** Card images should have clear visual boundaries against the background. Use a subtle card border or shadow if needed.
* **Audio Auto-Play:** All sounds play automatically on tap — no secondary confirmation or long-press required.
* **No Text Dependencies:** The toddler cannot read. All navigation and interaction must be image/icon-based. Text labels (e.g., "Lion") are for the parent's benefit and spoken via audio.

## 6. Future Roadmap

### Phase 1.5 — Aesthetic & Engagement Polish

Before moving on to entirely new game modules, the app needs a pass to enhance the visual and auditory experience, making it feel less like a prototype and more like a premium toddler application.

* **🎵 Soothing Background Music:** Add a gentle, looping ambient track to both the Home Hub and Board Book modules. It should be calming and unobtrusive, and respect a new "Music" toggle in the Parent Menu.
* **🌄 Aesthetic Backgrounds:** Replace the plain grey backgrounds with warm, appealing, Toddler-friendly imagery (e.g., soft pastel abstract shapes, a sunny sky, or a cozy nursery wall).
* **✨ Engaging Home Hub:** Make the Home Hub feel "alive" while waiting for input. This includes idle animations for the activity cards (like a soft, slow breathing/scaling effect) or subtle, slow-moving background elements (such as floating dust motes or bubbles).
* **🎭 Alive Images (Ken Burns Effect):** Make the images in both the Home Hub and Board Book feel "alive." Instead of static images, apply a subtle, continuous, slow random movement (pan and zoom) within their boundary/frame to keep toddlers visually engaged.
* **🖼️ Soft Edges & Shadows:** Apply rounded corners and soft drop shadows to all interactive images and UI elements. The cards should look like tangible, high-quality physical objects.
* **📖 Book-Like Framing:** Rather than presenting standalone images in the Board Book, frame them within a UI element that mimics a physical board book, a polaroid, or a sturdy wooden frame to enhance the tactile feel.

### Phase 2 — New Game Modules & Platform Enhancements

**Game Modules:**

* **🫧 Peek-a-Boo:** Cards start covered by a soft blanket texture. Child taps to "lift" and reveal the image with a gentle animation. Voice says the name. Teaches object permanence — a key milestone at 18 months. Reuses existing Card scene and assets.
* **🥁 Music Box:** A screen with 4–6 real instrument images (drum, piano, guitar, bell). Tap any instrument → hear the real sound. No rules, no sequence — pure sensory play. Can evolve into rhythm games later.
* **🎵 Sound Match:** The app plays a real-world sound (e.g., dog barking). Child sees 2–4 cards and taps the matching image. No penalty for wrong taps — the wrong card plays its own sound, teaching by exploration. Reuses Board Book assets entirely.

**Platform Enhancements:**

* **Parent Voice Integration:** A feature in the settings allowing parents to use the device microphone to overwrite the default voice with their own recordings.
* **Video Touch:** Upgrading from static photos to 5-second looping `.webm` videos of the animals in their natural habitats.
* **iOS Support:** Port TrueTouch to iOS (iPhone/iPad) using Godot's iOS export. No architecture changes needed — the modular design is platform-agnostic.

### Phase 3 — Advanced Game Modules

* **🔤 First Words:** A single large card fills the screen. Child sees a real photo and hears the word spoken slowly. Swipe to go to the next word. Flash-card style, one-at-a-time focus.
* **🧩 Shape Sorter:** 2–3 shapes appear at the bottom with matching silhouette outlines at the top. Child drags the shape to the correct slot. On match: shape snaps in with a satisfying sound + particles. Teaches spatial reasoning.
* **🎨 Color Touch:** The screen shows a real photo of a color (e.g., a red apple). Voice says "Red!" Then 4 items appear, and the child taps items of the same color. Every tap is rewarded, but matching colors get a bigger celebration.
* **📖 Story Time:** Simple 3–4 frame visual stories using real photos. "The cat sits. The cat eats. The cat sleeps." Voice narrates. Child swipes through frames. Builds basic narrative comprehension.

### Phase 4 — AI-Powered Features (On-Device)

* **🗣️ Say It! (AI Game Module):** The app shows an image and says the word. Listens for the child's attempt via microphone. Any vocal attempt triggers a celebration animation. Tracks pronunciation progress for parents.
* **Vocal Echo:** On-device speech detection rewards the child with an on-screen animation when they attempt to mimic an animal sound or say a word.
* **Adaptive Learning Engine:** Track which items/categories the child interacts with most and least. Subtly prioritize less-explored items to encourage balanced learning (e.g., if the child always taps "Lion" but never "Cow," Cow shifts to a more prominent position).
* **Smart Content Sequencing:** As the child masters a category (high interaction count + vocal attempts), the app gently introduces more complex items or new categories. Progressive difficulty without gamification.
* **Engagement Detection:** Track session patterns (time of day, session length, tap frequency). If the child seems disengaged (long pauses, random rapid tapping), suggest switching to a different activity module.
* **Camera Object Recognition ("Find It!" Module):** A new game module where the child points the phone camera at a real-world object (e.g., a shoe), and the app identifies it, shows the matching card, and plays the sound. Bridges digital and physical learning.
* **Pronunciation Progress:** As the child grows (18 months → 2–3 years), track pronunciation improvement over time. Simple on-device speech scoring — not for grading, but for the **parent** to see developmental milestones.
* **Natural Voice Generation (TTS):** On-device text-to-speech with a warm, child-friendly voice to generate labels in multiple languages. Enables easy localization without recording every word manually.

### AI Design Constraints (Permanent)

* **On-device only:** All AI features must run locally. No cloud processing, no data leaves the device. This is non-negotiable for child privacy and offline-first design.
* **No AI-generated content:** All images and sounds must remain real, human-curated photographs and recordings. AI assists learning — it does not create the content.
