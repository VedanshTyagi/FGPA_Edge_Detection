import numpy as np
import matplotlib.pyplot as plt

# =========================
# CONFIG
# =========================
IMG_WIDTH = 512
IMG_HEIGHT = 512
INPUT_FILE = "edge_output.txt"   # change if needed
OUTPUT_IMAGE = "window_output.png"

# =========================
# LOAD DATA
# =========================
data = []
with open(INPUT_FILE, "r") as f:
        for line in f:
            for i in line.split():
                data.append(int(i) if i != "x" else 0)  # Convert 'x' to 0, otherwise convert to int

# Convert to numpy array
pixels = np.array(data, dtype=np.uint8)

# =========================
# HANDLE SIZE MISMATCH
# =========================
expected_size = IMG_WIDTH * IMG_HEIGHT

if len(pixels) < expected_size:
    print(f"Warning: Not enough pixels ({len(pixels)}). Padding with zeros.")
    pixels = np.pad(pixels, (0, expected_size - len(pixels)))

elif len(pixels) > expected_size:
    print(f"Warning: Too many pixels ({len(pixels)}). Truncating.")
    pixels = pixels[:expected_size]

# =========================
# RESHAPE TO IMAGE
# =========================
image = pixels.reshape((IMG_HEIGHT, IMG_WIDTH))

# =========================
# DISPLAY IMAGE
# =========================
plt.imshow(image, cmap='gray')
plt.title("Edge Detection Output")
plt.axis('off')
plt.show()

# =========================
# SAVE IMAGE
# =========================
plt.imsave(OUTPUT_IMAGE, image, cmap='gray')

print(f"Image saved as {OUTPUT_IMAGE}")