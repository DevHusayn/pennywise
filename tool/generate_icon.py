from PIL import Image, ImageDraw, ImageFont  # type: ignore
import os

def create_icon(size, output_path, with_background=True):
    """Create a professional business-like app icon"""
    
    # Professional color scheme: Deep teal/blue-green
    primary_color = (16, 124, 116)  # Professional teal
    accent_color = (255, 193, 7)    # Gold accent
    
    # Create image
    if with_background:
        img = Image.new('RGB', (size, size), color=primary_color)
    else:
        img = Image.new('RGBA', (size, size), color=(0, 0, 0, 0))
    
    draw = ImageDraw.Draw(img)
    
    # Draw modern circular badge
    center = size // 2
    radius = int(size * 0.38)
    
    # White circle background
    draw.ellipse(
        [center - radius, center - radius, center + radius, center + radius],
        fill=(255, 255, 255)
    )
    
    # Draw "PW" monogram
    try:
        # Try to use a bold font if available
        font = ImageFont.truetype("arialbd.ttf", int(size * 0.35))
    except:
        # Fallback to default font
        font = ImageFont.load_default()
    
    text = "PW"
    
    # Get text bounding box for centering
    bbox = draw.textbbox((0, 0), text, font=font)
    text_width = bbox[2] - bbox[0]
    text_height = bbox[3] - bbox[1]
    
    # Draw text in professional teal
    text_x = center - text_width // 2
    text_y = center - text_height // 2 - int(size * 0.02)
    
    draw.text((text_x, text_y), text, fill=primary_color, font=font)
    
    # Add subtle accent line at bottom
    accent_thickness = int(size * 0.08)
    accent_y = center + radius - accent_thickness
    draw.arc(
        [center - radius, center - radius, center + radius, center + radius],
        start=180, end=360,
        fill=accent_color,
        width=accent_thickness
    )
    
    # Save
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    img.save(output_path, 'PNG')
    print(f'✓ Created: {output_path}')

# Create both icons
print('Generating app icons...')
create_icon(1024, 'assets/icon/app_icon.png', with_background=True)
create_icon(1024, 'assets/icon/app_icon_foreground.png', with_background=False)
print('\n✅ Icons generated successfully!')
print('📁 Location: assets/icon/')
print('\nNext steps:')
print('1. Run: flutter pub run flutter_launcher_icons')
print('2. Run: flutter clean && flutter run')
