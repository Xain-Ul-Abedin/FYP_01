import os
from PIL import Image, ImageDraw, ImageFilter

elements_dir = r"c:\Users\User\Documents\Obsidian\ASE\Brain\01_Projects\FYP_01\apps\mobile\assets\elements"
os.makedirs(elements_dir, exist_ok=True)

def process_jpg_to_clean_png(jpg_path, png_path):
    if not os.path.exists(jpg_path):
        return
    img = Image.open(jpg_path).convert("RGBA")
    # Save high-quality PNG
    img.save(png_path, format="PNG", optimize=True)
    print(f"Processed: {png_path}")

# 1. Process generated AI images
process_jpg_to_clean_png(os.path.join(elements_dir, "shield_booster.jpg"), os.path.join(elements_dir, "shield_booster.png"))
process_jpg_to_clean_png(os.path.join(elements_dir, "elixir_potion.jpg"), os.path.join(elements_dir, "elixir_potion.png"))
process_jpg_to_clean_png(os.path.join(elements_dir, "honor_crest.jpg"), os.path.join(elements_dir, "honor_crest.png"))

# 2. Programmatically generate sleek complementary graphics for remaining items
def create_code_crest(out_path):
    size = (512, 512)
    img = Image.new("RGBA", size, (232, 242, 216, 255))
    draw = ImageDraw.Draw(img)
    
    # Outer golden ring
    draw.ellipse([64, 64, 448, 448], fill=(245, 158, 11), outline=(217, 119, 6), width=12)
    # Inner matcha disc
    draw.ellipse([88, 88, 424, 424], fill=(142, 182, 101), outline=(91, 138, 60), width=8)
    
    # Code brackets & slash symbol
    # Left bracket <
    draw.line([(210, 180), (160, 256), (210, 332)], fill=(255, 255, 255), width=24, joint="round")
    # Slash /
    draw.line([(280, 170), (232, 342)], fill=(255, 248, 230), width=20, joint="round")
    # Right bracket >
    draw.line([(302, 180), (352, 256), (302, 332)], fill=(255, 255, 255), width=24, joint="round")
    
    img.save(out_path, "PNG")
    print(f"Generated: {out_path}")

def create_cafe_voucher(out_path):
    size = (512, 512)
    img = Image.new("RGBA", size, (232, 242, 216, 255))
    draw = ImageDraw.Draw(img)
    
    # Outer circle
    draw.ellipse([64, 64, 448, 448], fill=(255, 255, 255), outline=(168, 207, 128), width=10)
    
    # Coffee Mug body
    draw.rounded_rectangle([160, 200, 352, 380], radius=32, fill=(142, 182, 101), outline=(91, 138, 60), width=8)
    # Coffee Mug handle
    draw.arc([320, 230, 410, 350], start=-90, end=90, fill=(91, 138, 60), width=16)
    
    # Steam lines
    draw.arc([190, 120, 230, 180], start=-60, end=60, fill=(168, 207, 128), width=8)
    draw.arc([240, 100, 280, 170], start=-60, end=60, fill=(142, 182, 101), width=8)
    draw.arc([290, 120, 330, 180], start=-60, end=60, fill=(168, 207, 128), width=8)
    
    # Matcha leaf inside mug
    draw.chord([220, 250, 292, 330], start=45, end=225, fill=(232, 242, 216), outline=(255, 255, 255), width=4)
    
    img.save(out_path, "PNG")
    print(f"Generated: {out_path}")

def create_theme_sage(out_path):
    size = (512, 512)
    img = Image.new("RGBA", size, (27, 29, 30, 255))
    draw = ImageDraw.Draw(img)
    
    # Palette circle previews
    draw.ellipse([80, 80, 432, 432], fill=(34, 43, 37), outline=(142, 182, 101), width=12)
    draw.ellipse([140, 140, 230, 230], fill=(142, 182, 101), outline=(255, 255, 255), width=6)
    draw.ellipse([282, 140, 372, 230], fill=(168, 207, 128), outline=(255, 255, 255), width=6)
    draw.ellipse([140, 282, 230, 372], fill=(91, 138, 60), outline=(255, 255, 255), width=6)
    draw.ellipse([282, 282, 372, 372], fill=(232, 242, 216), outline=(255, 255, 255), width=6)
    
    img.save(out_path, "PNG")
    print(f"Generated: {out_path}")

def create_theme_sakura(out_path):
    size = (512, 512)
    img = Image.new("RGBA", size, (253, 242, 248, 255))
    draw = ImageDraw.Draw(img)
    
    # Outer circle
    draw.ellipse([80, 80, 432, 432], fill=(251, 207, 232), outline=(244, 114, 182), width=12)
    draw.ellipse([140, 140, 230, 230], fill=(244, 114, 182), outline=(255, 255, 255), width=6)
    draw.ellipse([282, 140, 372, 230], fill=(168, 207, 128), outline=(255, 255, 255), width=6)
    draw.ellipse([140, 282, 230, 372], fill=(251, 113, 133), outline=(255, 255, 255), width=6)
    draw.ellipse([282, 282, 372, 372], fill=(240, 253, 244), outline=(255, 255, 255), width=6)
    
    img.save(out_path, "PNG")
    print(f"Generated: {out_path}")

create_code_crest(os.path.join(elements_dir, "code_crest.png"))
create_cafe_voucher(os.path.join(elements_dir, "cafe_voucher.png"))
create_theme_sage(os.path.join(elements_dir, "theme_sage.png"))
create_theme_sakura(os.path.join(elements_dir, "theme_sakura.png"))
