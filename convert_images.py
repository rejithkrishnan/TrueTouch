import os
import glob
from PIL import Image

src_dir = r"C:\Users\rejit\.gemini\antigravity\brain\d020aa24-b6dd-4a49-b2c3-9d86e4d511f4"
dest_dir = r"d:\Coding\GoDot\Projects\true-touch\assets\modules\board_book\images"

# Mapping of file prefixes to final names
mappings = {
    "farm_dog": "dog.webp",
    "farm_cat": "cat.webp",
    "farm_cow": "cow.webp",
    "farm_chicken": "chicken.webp",
    "wild_lion": "lion.webp",
    "wild_elephant": "elephant.webp",
    "wild_bird": "bird.webp",
    "wild_bear": "bear.webp",
    "vehicles_car": "car.webp",
    "vehicles_bus": "bus.webp",
    "vehicles_train": "train.webp",
    "vehicles_airplane": "airplane.webp",
    "everyday_ball": "ball.webp",
    "everyday_spoon": "spoon.webp",
    "everyday_shoe": "shoe.webp",
    "everyday_clock": "clock.webp"
}

for prefix, final_name in mappings.items():
    search_pattern = os.path.join(src_dir, f"{prefix}_*.png")
    files = glob.glob(search_pattern)
    if files:
        latest_file = max(files, key=os.path.getctime)
        dest_path = os.path.join(dest_dir, final_name)
        try:
            with Image.open(latest_file) as img:
                img.save(dest_path, "WEBP", quality=80)
            print(f"Converted {latest_file} -> {dest_path}")
        except Exception as e:
            print(f"Error converting {latest_file}: {e}")
    else:
        print(f"No files found for {prefix}")
