# 🧩 Combined Pore Analysis Macro for ImageJ Fiji

This ImageJ Fiji macro runs a complete pore analysis pipeline. It automates cleanup, classification, separation, and measurement of pores, including nearest neighbor distance and edge correction, and prepares results for export to external analysis tools.

---

## 📚 Overview

The macro performs the following main operations on a binary or thresholded pore image:

1. **Image cleanup and segmentation refinement** using Watershed Irregular Features  
2. **Classification** of pores by size and circularity  
3. **Splitting** of connected pores using Disconnect Particles  
4. **Combination** of masks into a final Result Separation image  
5. **Nearest neighbor distance (Nnd)** calculation  
6. Creation of a clean **edge-corrected final mask** (`<basename> Separation_edge`)

---

## ⚙️ Requirements

### 🖥️ Software  
• Fiji ImageJ

### 🔌 Required Plugins  
• BioVoxxel Toolbox (Watershed Irregular Features)  
• Xlib – Disconnect Particles  
• Nnd plugin  

### 🖼️ Input Image Requirements  
• Binary or thresholded pore image  
• 2D only  
• Default scale applied in macro:

```
distance = 2.89983022
known    = 1
unit     = unit
```

Update these values if using a different calibration.

---

## 🧪 Processing Pipeline

### 1️⃣ Cleanup & Segmentation Refinement  
• Reverts image if modified  
• Applies `Set Scale`  
• Fills internal holes  
• Runs Analyze Particles to collect initial ROIs  
• Applies **Watershed Irregular Features**  
• Runs Analyze Particles again to refine pore segmentation

---

### 2️⃣ Pore Classification  
Pores are classified by:

**Size**  
• Small vs. large pores via `size=0–500` or `500–∞`

**Circularity**  
• Irregular: `0–0.5`  
• Circular: `0.5–1.0`

You may tune these thresholds.

---

### 3️⃣ Splitting Touching Pores  
Uses **Disconnect Particles** to separate merged pores and improve area/centroid accuracy.

---

### 4️⃣ Final Result Separation Mask  
All pore classes and disconnected regions are recombined into one final **Separation** image.

---

### 5️⃣ Nearest Neighbor Distance (Nnd)  
• Computes centroid distances  
• Outputs an **Nnd table** for external analysis

---

### 6️⃣ Edge-Corrected Final Mask  
Creates a final clean binary mask named:

```
<basename> Separation_edge
```

Example:

```
sample1.tif → sample1 Separation_edge
```

Extensions such as `.tif`, `.png`, `.jpg` are removed before naming.

---

## 📤 Outputs

### 🧱 Final Images  
• `sample1 Separation`  
• `sample1 Separation_edge`  

### 📊 Results Tables  
• `Results` (Analyze Particles)  
• `Nnd` (Nearest neighbor distances)

---

## ▶️ How to Run the Macro

1. Open your binary pore image in Fiji.  
2. Go to **Plugins → Macros → New…**  
3. Paste the macro code.  
4. Run using **Run** button or from Macros menu.  

---

## 💾 Exporting Results

### Save final masks  
**File → Save As…** → `TIF` or `PNG`

### Save results tables  
**File → Save As…** → `CSV` or `XLS`

---

## 🔧 Adjustable Parameters

### 📏 Size Thresholds  
• `size=2–∞` minimum pore size  
• `size=0–500` and `500–∞` for pore class separation  

### 🟠 Circularity Thresholds  
• Irregular: `0–0.5`  
• Circular: `0.5–1.0`

### 🧮 Scale Calibration  
Modify the macro’s `Set Scale` call as needed.

---

## 🏷️ Naming Convention

The macro removes file extensions from your image title:

```
sample1.tif → sample1 Separation
sample1.tif → sample1 Separation_edge
```

Keeps output names clean and consistent.

---

## 🧱 Optional Extensions

You may automate:

### 📁 Batch Processing  
Use directory loops to run the macro on an entire folder.

### 💾 Auto-Saving  
Add lines such as:

```
saveAs("Tiff", path + baseTitle + "_Separation_edge.tif");
```

This enables fully automated end-to-end image processing.
