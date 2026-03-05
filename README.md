# TrueTouch

A toddler-friendly Godot 4.x game designed for sensory exploration and early learning.

## Features
- **Board Book**: Interactive cards with farm animals, wild animals, vehicles, and more.
- **Sensory Feedback**: High-quality gTTS voices, sound effects, and vibration feedback.
- **Parental Gate**: Secure long-press gate to access settings and exit the app.
- **Polish**: Smooth transitions, "breathing" animations, and particle rewards.

## Tech Stack
- **Engine**: Godot 4.3 (GDScript 2.0)
- **Voice Generation**: Python + gTTS (Google Text-to-Speech)

## Setup for Voice Generation
To regenerate the voice files:
1. Create a virtual environment: `python -m venv venv`
2. Activate it: `.\venv\Scripts\activate` (Windows)
3. Install dependencies: `pip install gtts`
4. Run: `python generate_voice.py`

## Project Structure
- `assets/`: 2D textures, audio files, and JSON content data.
- `scenes/`: Godot scene files (.tscn).
- `scripts/`: GDScript logic files (.gd).
- `generate_voice.py`: Tool to generate voice labels.

## License
MIT
