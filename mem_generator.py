#convert image to .mem format 512*512 in hex
from PIL import Image
import numpy as np
def image_to_mem(image_path, mem_path):
    # Load the image and convert to grayscale
    img = Image.open(image_path).convert('L')
    
    # Resize the image to 512x512
    img = img.resize((512, 512))
    
    # Convert the image to a numpy array
    img_array = np.array(img)
    
    # Flatten the array and convert to hexadecimal
    with open(mem_path, 'w') as mem_file:
        for pixel in img_array.flatten():
            mem_file.write(f"{pixel:02x}\n")
# Example usage
image_to_mem('im1.webp', 'image.mem')