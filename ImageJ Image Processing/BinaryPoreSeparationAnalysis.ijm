// Combined pore analysis macro
// - Runs initial cleanup + irregular watershed
// - Builds pore-size and shape-class masks
// - Applies Disconnect Particles to split connected pores
// - Combines all masks into a final "Result Separation" image
// - Computes nearest-neighbor distances (Nnd)
// - Generates an edge-corrected final mask without file extension inside the name

// =============================
// 1) Initial cleanup & irregular watershed (first macro)
// =============================

// Start from the currently active image and remember its title
// (this should be your original pore image, e.g. "sample1.tif")
originalImageTitle = getTitle();

// Restore the image to its last saved state on disk
run("Revert");

// Set spatial calibration (pixel size). Here: 2.89983022 pixels = 1 unit
run("Set Scale...", "distance=2.89983022 known=1 unit=unit");

// Make sure there is no active selection so operations affect the whole image
run("Select None");

// Fill any internal holes inside binary objects (pores)
run("Fill Holes");

// First particle analysis before watershed
// - size >= 2
// - exclude edge-touching particles
// - display results and add ROIs to ROI Manager
run("Analyze Particles...", "size=2-Infinity display exclude clear add");

// Apply BioVoxxel's Watershed Irregular Features to split touching irregular objects
run("Watershed Irregular Features", "erosion=1 convexity_threshold=0 separator_size=0-3");

// Second particle analysis after watershed
run("Analyze Particles...", "size=2-Infinity display exclude clear add");

// =============================
// 2) Pore class masks + Disconnect Particles + Result Separation (second macro)
// =============================

// Re-define originalImageTitle as the current main working image
// (still the same image window, but now processed)
originalImageTitle = getTitle();

// ---- Small pores branch ----
// Create an image where large pores (size >= 500) are removed and
// only smaller pores remain and are analyzed.
run("Fill Holes");
run("Duplicate...", "title=small_pores");
run("Analyze Particles...", "size=500-Infinity circularity=0-1.00 display clear add");
roiManager("Select All");
roiManager("Fill");         // Fill large pores (>=500) in this copy
roiManager("Deselect");
rename("small_pores");      // Working copy containing mainly small pores
run("Analyze Particles...", "size=0-Infinity pixel display clear add");
selectWindow("Results");
selectWindow(originalImageTitle);   // Return to main image

// ---- Low-circularity pores branch (named circ_pores in the original macro) ----
// Duplicate the main image and blank out low-circularity (elongated) pores.
run("Duplicate...", "title=circ_pores");
run("Fill Holes");
run("Analyze Particles...", "size=0-Infinity pixel circularity=0-0.5 display clear add");
roiManager("Select All");
roiManager("Fill");         // Fill low-circularity pores in this branch
rename("circ_pores");
run("Analyze Particles...", "size=0-Infinity pixel display clear add");
selectWindow("Results");
selectWindow(originalImageTitle);

// ---- High-circularity pores branch (named noncirc_pores in the original macro) ----
// Duplicate the main image and blank out high-circularity (rounder) pores.
run("Duplicate...", "title=noncirc_pores");
run("Fill Holes");
run("Analyze Particles...", "size=0-Infinity pixel circularity=0.5-1.00 display clear add");
roiManager("Select All");
roiManager("Fill");         // Fill high-circularity pores in this branch
rename("noncirc_pores");
run("Analyze Particles...", "size=0-Infinity pixel display clear add");
selectWindow("Results");
selectWindow(originalImageTitle);

// ---- Big pores branch ----
// Make an image where only big pores (>500) remain by removing small ones.
run("Duplicate...", "title=big_pores");
run("Fill Holes");
run("Analyze Particles...", "size=0.00-500.00 display clear add");  // Select small pores
roiManager("Select All");
roiManager("Fill");         // Fill small pores, leaving big ones
roiManager("Deselect");
rename("big_pores");
run("Analyze Particles...", "size=0-Infinity pixel display clear add");
selectWindow("Results");

// ---- Setup mask (subset of big pores) ----
// Duplicate big_pores and fill a subset of pores based on circularity.
run("Duplicate...", "title=setup");
run("Analyze Particles...", "circularity=0-0.5 display clear add"); // low-circularity subset
roiManager("Select All");
roiManager("Fill");         // Modify setup mask
roiManager("Deselect");
rename("setup");

// ---- Pre-pores for Disconnect Particles ----
// From big_pores, create pre_pores for the Disconnect Particles step by
// selecting based on circularity and filling that subset.
selectImage("big_pores");
run("Duplicate...", "title=circ");
run("Analyze Particles...", "size=0-Infinity circularity=0.50-1.00 display clear add"); // high-circularity
roiManager("Select All");
roiManager("Fill");
roiManager("Deselect");
rename("pre_pores");        // Image that will be processed by Disconnect Particles
run("Analyze Particles...", "size=0-Infinity pixel display clear add");
selectWindow("Results");

// ---- Disconnect Particles on pre_pores ----
// Set voxel size parameters (x and y) and the distance parameter d.
x = 0.0765;
y = x;
d = x/2;                     // distance parameter for the plugin

// Apply Xlib's Disconnect Particles plugin to split pores connected
// by narrow bottlenecks in pre_pores.
run("Disconnect Particles", "disconnection=0.7000 rgb xsize=x ysize=y zsize=1.0000 algorithm=[new algorithm] euler=[  8] sigma=1,1,1 distance=d holes,=0.0000 particles,=0.0000 separate");

// ---- Convert Disconnect Particles result to binary mask (post_pores) ----
// Convert the plugin output (often multi-label / color) into a simple binary mask.
rename("post_pores");
run("8-bit Color", "number=2");      // Reduce to two colors
run("Threshold...");
setThreshold(1, 255);                   // Everything >0 becomes foreground
setOption("BlackBackground", true);
run("Convert to Mask");                // Convert to 0/255 mask
run("Close");                          // Close threshold window if open

// Restore physical scale for the mask
run("Set Scale...", "distance=2.89983022 known=1 unit=unit");
rename("post_pores");                  // Ensure window name is post_pores

// Measure all post-disconnection pores
run("Analyze Particles...", "size=0-Infinity pixel display clear add");
selectWindow("Results");

// ---- Combine post_pores, setup, and small_pores to build Result Separation ----
// 1) Combine post_pores and setup into "Result of post_pores"
imageCalculator("Add create", "post_pores", "setup");
// 2) Combine that result with small_pores into "Result Separation"
imageCalculator("Add create", "Result of post_pores", "small_pores");
rename("Result Separation");

// Restore scale again for the combined result
run("Set Scale...", "distance=2.89983022 known=1 unit=unit");

// ---- Final particle analysis on Result Separation ----
selectImage("Result Separation");
rename("Result Separation");           // Ensure consistent naming
run("Analyze Particles...", "size=2-Infinity display exclude clear add");
selectWindow("Results");

// ---- Cleanup of intermediate images ----
// Close all helper windows and keep only Result Separation.
selectImage("big_pores"); close();
selectImage("setup"); close();
selectImage("noncirc_pores"); close();
selectImage("circ_pores"); close();
selectImage("small_pores"); close();
selectImage("pre_pores"); close();
selectImage("post_pores"); close();
selectImage("Result of post_pores"); close();

// =============================
// 3) Nearest Neighbor Distance + edge-corrected mask (third macro)
// =============================

// Make sure Result Separation is the active image
selectImage("Result Separation");

// We now want the final output name to be based on the ORIGINAL image name
// but without its file extension (e.g. remove ".tif").
// originalImageTitle still contains the original name from earlier, e.g. "sample1.tif".

// Find the first dot in the original title
dotIndex = indexOf(originalImageTitle, ".");

// If there is a dot, keep only the part before it; otherwise use the full title
if (dotIndex != -1)
    baseTitle = substring(originalImageTitle, 0, dotIndex);  // e.g. "sample1"
else
    baseTitle = originalImageTitle;                           // no extension present

// Rename the current image from "Result Separation" to
// "<baseTitle> Separation" (e.g. "sample1 Separation")
rename(baseTitle + " Separation");

// Update originalImageTitle to the new, extension-free base name + suffix
// e.g. "sample1 Separation"
originalImageTitle = getTitle();

// First Analyze Particles to feed Nnd
// - size >= 2
// - exclude edge-touching particles
run("Analyze Particles...", "size=2-Infinity display exclude clear add");

// Nearest-neighbor distance computation using the Nnd plugin
run("Nnd ");

// Re-select the main result image ("<baseTitle> Separation")
selectWindow(originalImageTitle);

// Recompute particles and directly output an edge-corrected mask image
// show=Masks creates a new binary image with the measured particles only
run("Analyze Particles...", "size=2-Infinity show=Masks display exclude clear add");

// Rename the final mask and invert LUT for display
// The mask name becomes "<baseTitle> Separation_edge", with no extension embedded.
rename(originalImageTitle + "_edge");
run("Invert LUT");
