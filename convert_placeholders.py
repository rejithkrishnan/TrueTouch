from PIL import Image
import os

dest_dir = r"d:\Coding\GoDot\Projects\true-touch\assets\modules\board_book\images"
files = ["apple", "banana", "flower", "tree"]

for file in files:
    png_path = os.path.join(dest_dir, f"{file}.png")
    webp_path = os.path.join(dest_dir, f"{file}.webp")

    if os.path.exists(png_path):
        with Image.open(png_path) as img:
            # Resize and crop to 512x512 if necessary
            img = img.resize((512, 512), Image.Resampling.LANCZOS)
            img.save(webp_path, "WEBP", quality=80)
        print(f"Converted {png_path} -> {webp_path}")
        os.remove(png_path)  # Clean up the png
        print(f"Removed {png_path}")
