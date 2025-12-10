# 🕳️ Pore Analysis from Height Maps (MATLAB)

This MATLAB script processes 2D height map data (e.g., from microscopy) to automatically detect surface pores, measure their area and volume, perform sensitivity analysis through a threshold sweep, and export pore binary masks as `.tif` images.

---

## 📂 Description

The script performs the following operations:

1. **Pore Detection**:
   - Thresholds height maps to detect low-height regions (pores)
   - Removes noise and small artifacts
2. **Quantitative Analysis**:
   - Computes individual and total pore **areas** (µm²) and **volumes** (µm³)
3. **Threshold Sweep**:
   - Simulates adjusting the "top" of the pores and recomputes total volume for each threshold
4. **Image Export**:
   - Saves binary pore masks as `.tif` images for visualization or documentation

---

## ⚙️ Requirements

- MATLAB R2018 or later
- Image Processing Toolbox
- Parallel Computing Toolbox
- Height map data in `.csv` format

---

## 📁 Inputs

Edit the following arrays at the top of the script:

- `height_files`: Uncorrected height map `.csv` file names
- `cor_height_files`: Corrected height map `.csv` file names
- `thresholds`: Threshold values (µm) for each file

Each CSV file must be a 2D matrix representing surface height.

---

## 🧪 Methodology

### 🟦 1. Thresholding
Pores are identified where height < threshold. Binary masks are created.

### 🔍 2. Pore Segmentation
- Small objects (less than 18 pixels) are removed.
- Connected pore regions are labeled using 4-connectivity.

### 📐 3. Area & Volume Calculation
- **Area** = pixel count × spacing² (µm²)
- **Volume** = sum of pixel values × spacing² (µm³)
- Only pores with area ≥ 2 µm² are kept.

### 📊 4. Threshold Sweep
A range of vertical offsets (`-5 µm` to `+4 µm`, step `0.1 µm`) is applied to simulate how volume estimation changes with top-reference adjustment.

### 🖼️ 5. Image Export
Binary pore masks are saved as `.tif` images to the `Binary_TIFs` folder.

---

## 📤 Outputs

- `all_pore_results`: Cell array of pore `[area, volume]` for each image
- `total_pore_results`: Cell array of total `[area, volume]` for each image
- `binary_images`: Binary pore masks (after hole-filling)
- `cor_segmented_images`: Corrected height map of only pore regions
- `modified_volume_results`: Matrix of volume vs. threshold shift
- `Binary_TIFs/`: Folder containing binary pore masks in `.tif` format

---

## 🖼️ Visualization Example Using `imshow`

You can use MATLAB's `imshow` to display the **binary images** and the **uncorrected segmented height maps** side by side for visual inspection.

### 📌 Example Code

```matlab
for file_index = 1:length(height_files)
    figure('Name', ['Pore Visualization: ' height_files{file_index}], 'NumberTitle', 'off');

    % Display binary pore mask
    subplot(1, 2, 1);
    imshow(binary_images{file_index}, []);
    title('Binary Pore Mask');

    % Display uncorrected segmented height map
    subplot(1, 2, 2);
    imshow(uncor_segmented_images{file_index}, []);
    title('Uncorrected Segmented Height');
end
