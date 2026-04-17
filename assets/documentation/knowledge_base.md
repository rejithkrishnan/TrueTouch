# TrueTouch Knowledge Database & Learnings 🧠

This document serves as a living repository of the specific technical solutions, architectural decisions, and UX patterns discovered and established while building **TrueTouch Phase 1**. It exists to ensure consistency and speed up development in future phases.

---

## 1. Toddler-Centric UX & UI Patterns

### The "No Negative Feedback" Philosophy
* **Rule:** Never use red buzzers, "X" marks, or hard "Game Over" states. 
* **Implementation:** When a toddler makes an incorrect choice (like in the upcoming Sound Match game), the UI should respond with a soft, forgiving "wiggle" animation (using a horizontal `Tween` on `position.x`) and a non-threatening sound (e.g., a wooden tapping sound). This encourages exploration without penalty.

### The "Pop & Particle" Sensory Reward
* **Rule:** Every correct tap or interaction must yield immediate, satisfying feedback.
* **Implementation:** The standard sequence is:
  1.  **Haptic Vibration:** (50ms) using `Input.vibrate_handheld(50)`.
  2.  **Visual Pop:** Scale the tapped object from `1.0` -> `1.10` -> `1.0` using a `Tween` (duration ~0.3s).
  3.  **Particle Burst:** A `CPUParticles2D` node emits a rainbow color ramp from the **exact `_gui_input` tap position** (not the center of the node). The particle emitter is set to `z_index = 100` and `z_as_relative = false` to guarantee it renders over everything.
  4.  **Vocal Identification:** A clear voice label ("Cow!").

### Input Discrimination (Swipe vs. Tap)
* **Problem:** Toddlers often slide their fingers when they mean to tap, causing accidental swipes, or triggering a tap when they meant to scroll.
* **Solution:** A **20-pixel drag threshold** must be exceeded before a swipe is registered as a "drag." Anything under 20 pixels upon release is treated as a tap. We also enforce a **10-pixel direction lock** on the first movement to determine if the user intends to scroll vertically or swipe horizontally.

---

## 2. Godot 4 Architectural Patterns

### The "App Shell" Scene Architecture
* **Rule:** Individual game modules (like `board_book.tscn`) must NOT handle global state or exit logic.
* **Implementation:** `app.tscn` acts as the root node and a global singleton (accessible via `get_node("/root/App")`). It manages:
  *   The `SceneManager` (which handles swapping child nodes via `.add_child()` and `.queue_free()`).
  *   The `BackgroundMusicPlayer`.
  *   The `ParentMenu` overlay (toggled via a hidden `ParentalGate` button in the top corner).

### Scene Transition Management (`SceneManager`)
* **Rule:** Transitions between modules should be seamless and not jar the user.
* **Implementation:** The `SceneManager` uses a global `FadeRect` (a `ColorRect` on a top `CanvasLayer`) to fade to a warm peach color (`#f1d7c0`), swap scenes while hidden, and fade back in.
  *   *Learning & Polish:* To ensure the initial boot Splash Screen appears instantly without a fade-in, the `SceneManager` conditionally skips the fade animation if it detects it is loading the very first scene of the app session.

### `mouse_filter` Management (Critical UI Layout)
* **Problem:** Input events get "eaten" by transparent container nodes, preventing buttons underneath or ScrollContainers above from working.
* **Solution:**
  *   `MarginContainer`, `VBoxContainer`, `HBoxContainer`: Must usually be set to `mouse_filter = PASS` or `IGNORE`.
  *   **Nested Scrolling:** To allow vertical scrolling of a page by dragging on a clickable card image, the card's `TextureButton` must be set to `mouse_filter = PASS`.

### Dynamic Instantiation via JSON
* **Rule:** Content should be entirely data-driven, allowing new items without code changes.
* **Implementation:** `assets/data/modules.json` defines top-level features. `assets/modules/board_book/content.json` defines individual categories and items.
  *   Use `FileAccess` and `JSON.parse_string()` to read data.
  *   Use `load(path)` to load images and `.tscn` templates.
  *   Instance the `card.tscn` template, populate its texture/text/audio via a `setup(data)` function, and `.add_child()` it to the grid container.

---

## 3. Visual Polish & "Juice" ✨

### The "Alive" Card Effect (Ken Burns)
* **Rule:** Static images are boring. Toddlers engage more when things feel "alive."
* **Implementation:** Inside `card.gd`, a continuous, looping `Tween` randomly shifts the `position.x` and `position.y` of the `TextureRect` inside a `clip_children = true` bounded container. 
  *   *Tip:* The internal image must be slightly larger than the container (e.g., scaled to 1.1x or 1.2x) so the edges aren't exposed when it pans.

### Soft Shadows & Rounded Corners on Real Images
* **Problem:** Godot's `TextureRect` doesn't have an easy "border radius" property, and real photos often look stark against flat backgrounds.
* **Solution:** 
  1.  Use a `PanelContainer` as the base wrapper.
  2.  Apply a `StyleBoxFlat` with `corner_radius = 24` and a subtle `shadow_color` / `shadow_size = 8`.
  3.  Set the `PanelContainer` to `clip_children = Clip Only`.
  4.  Place the `TextureRect` inside. The PanelContainer automatically crops the image to match the rounded corners.

### Dynamic Randomized Text Colors
* **Rule:** Avoid rigid, sterile primary colors. Use lively, soft nursery tones.
* **Implementation:** In `card.gd`, create an `Array[Color]` containing hand-picked hex codes (e.g., soft turquoise `#88d4d1`, warm peach `#f1d7c0`, soft lavender `#b4a6d4`). Select one using `pick_random()` when the card initializes and apply it to `CardLabel.add_theme_color_override("font_color")`.

---

## 4. Stability & Device Fixes

### Global Audio Guarding
* **Problem:** Rapidly tapping a card causes the same sound effect to play over itself, creating a harsh, clipping echo.
* **Solution:** Use a global static variable or simply check `if audio_player.playing == false:` before telling the sound effect to play. This allows the visual pop and particles to trigger on every tap, but the audio respects a natural debounce.

### Boot Sequence Optimization
* **Problem:** Godot's default loading sequence causes a black screen or an unpolished flash between the OS boot and the first scene.
* **Solution:** 
  1.  Set the custom splash image as the Godot Project Icon.
  2.  In **Project Settings -> Application -> Boot Splash**, set the "Image" to the full-size `splash_screen.png`, skip the logo, and set the BG color to match.
  3.  Set the initial app scene to exactly mirror the Boot Splash (e.g., `splash.tscn` containing the same image).
  4.  Ensure `SceneManager` skips the fade-in for this specific first load. result: A completely seamless, instant leap into the app.

---

*Last Updated during the completion of Phase 1 (Frozen Release).*
