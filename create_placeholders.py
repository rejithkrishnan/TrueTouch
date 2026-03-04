from PIL import Image, ImageDraw

dest_dir = r"d:\Coding\GoDot\Projects\true-touch\assets\modules\board_book\images"


def create_shape(filename, color, text):
    img = Image.new("RGB", (512, 512), color="white")
    d = ImageDraw.Draw(img)

    # Draw a colored circle
    d.ellipse([(50, 50), (462, 462)], fill=color)

    # Save the image
    img.save(f"{dest_dir}/{filename}.webp", "WEBP", quality=80)
    print(f"Created {filename}.webp")


create_shape("apple", "red", "Apple")
create_shape("banana", "yellow", "Banana")
create_shape("flower", "magenta", "Flower")
create_shape("tree", "green", "Tree")
