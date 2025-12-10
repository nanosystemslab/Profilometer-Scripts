clear; clc;

tic% Start timer

%% PARAMETERS
% Define spacing value
spacing = 0.344934; % [µm] Pixel spacing in micrometers

% Load file names and corresponding thresholds for each image
height_files = {'6 files'};
cor_height_files = {'6 files'};
thresholds = ['6 values'];

%% INITIALIZE OUTPUT STORAGE
% Each cell will hold data for a single image

% Initialize total pore volumes
total_pore_results = cell(length(height_files), 1);

% Initialize cells to store pore areas and volumes
all_pore_results = cell(length(height_files), 1);
binary_images = cell(length(height_files), 1);
cor_segmented_images = cell(length(height_files), 1);
uncor_segmented_images = cell(length(height_files), 1);

%% PART 1: PORE DETECTION AND VOLUME CALCULATION
% Loop over files and corresponding thresholds
parfor file_index = 1:length(height_files)
    % Load uncorrected and corrected height maps
    uncor_height_data = readmatrix(height_files{file_index});
    cor_height_data = readmatrix(cor_height_files{file_index});
    
    % Apply threshold to corrected data
    threshold = thresholds(file_index);
    unc_height_data = uncor_height_data;
    height_data = cor_height_data;
    
    % Create binary mask of pores
    height_data(height_data > threshold) = 0; % Suppress values above threshold
    binary_image = height_data;
    binary_image(binary_image < threshold) = 255;
        
    % Apply mask to original and corrected height maps
    pore_mask = binary_image == 255;
    segmented_height_data = height_data .* pore_mask;
    uncor_segmented_height_data = unc_height_data .* pore_mask;

    % Remove small pores (less than 18 pixels)
    min_pore_area = 18;
    bw_cleaned = bwareaopen(binary_image, min_pore_area);

    % Label each connected pore region
    [pore_labels, num_pores] = bwlabel(bw_cleaned, 4);

    % Initialize arrays to hold area and volume of each pore
    pore_areas = zeros(num_pores, 1);
    pore_volumes = zeros(num_pores, 1);

    % Loop over all detected pores
    for i = 1:num_pores
        pore_mask = pore_labels == i;
        pore_areas(i) = sum(pore_mask(:)) * spacing^2; % Adjusted for spacing
        pore_volumes(i) = abs(sum(segmented_height_data(pore_mask))) * spacing^2; % Adjusted for spacing and made positive
    end

    % Store pore areas and volumes for this file
    pore_results = [pore_areas, pore_volumes];
    
    % Filter out pores smaller than 2 µm²
    x = 2; % Threshold value
    indices_to_keep = pore_results(:, 1) >= x;
    pore_results_filtered = pore_results(indices_to_keep, :);

    % Store results
    all_pore_results{file_index} = pore_results_filtered;
    total_pore_result=zeros(length(2));
    % Store total area and volume
    total_pore_result(1) = sum(pore_results_filtered(:, 1));
    total_pore_result(2) = sum(pore_results_filtered(:, 2));
    total_pore_results{file_index} = total_pore_result;

    % Save final images
    bw_c2 = imfill(bw_cleaned, 'holes');
    binary_images{file_index} = bw_c2;
    cor_segmented_images{file_index} = segmented_height_data;
    uncor_segmented_images{file_index} = uncor_segmented_height_data;
end


%% PART 2: THRESHOLD SWEEP ANALYSIS (VOLUME ADJUSTMENT)

% Define sweep range
threshold_start = -5;
threshold_stop = 4;
step = 0.1;

% Initialize output
total_modified_volumes = cell(length(height_files),1);
thresholds = cell(length(height_files),1);

% Loop through each file
parfor file_index = 1:length(height_files)
    
    binary_image = binary_images{file_index};
    height_data= cor_segmented_images{file_index} %corrected

    % label the remaining pores
    [pore_labels, num_pores] = bwlabel(binary_image, 4);
    all_pores_mask = pore_labels > 0;

    % Preallocate
    modified_volumes = zeros(length(threshold_start:step:threshold_stop), 1);
    threshs = zeros(length(threshold_start:step:threshold_stop), 1);

    % Sweep through thresholds
    for threshold_index = 1:length(threshold_start:step:threshold_stop)
        thresh = threshold_start + (threshold_index-1)*step;
        threshs(threshold_index) = thresh;

        % Shift pore height values
        modified_height_data = height_data + thresh;

        % Calculate the volume of all pores
        modified_pore_volumes = abs(sum(modified_height_data(all_pores_mask), 'all')) * spacing^2;  % Sum the segmented height for all pores
        modified_volumes(threshold_index) = modified_pore_volumes;
    end
    thresholds{file_index} = -1*threshs; % Flip sign for plotting
    total_modified_volumes{file_index} = modified_volumes;
end
%% PART 3: AGGREGATE RESULTS INTO A MATRIX
modified_volume_results=zeros(length(height_files),length(threshold_start:step:threshold_stop));
for file_index = 1:length(height_files)
    if(file_index==1)
        modified_volume_results(1,:)= thresholds{file_index};
    end
        modified_volume_results(file_index+1,:)= total_modified_volumes{file_index};
end

modified_volume_results= modified_volume_results';

%% PART 4: SAVE BINARY IMAGES FOR EXPORT

% Save all binary images as .tif files
output_folder = 'Binary_TIFs'; % Output directory

% Create output directory if it doesn't exist
if ~exist(output_folder, 'dir')
    mkdir(output_folder);
end

% Loop through each binary image and save it
for file_index = 1:length(binary_images)
    % Get the binary image
    binary_img = binary_images{file_index};

    % Convert to uint8 for saving (imwrite expects uint8 or logical for binary images)
    binary_uint8 = uint8(binary_img);
    binary_uint8(binary_uint8 > 0) = 255; % Ensure binary format (0 or 255)

    % Construct output filename using the original file name (without extension)
    [~, name, ~] = fileparts(height_files{file_index});
    output_filename = fullfile(output_folder, [name '_binary.tif']);

    % Save the image
    imwrite(binary_uint8, output_filename);
end

disp('✅ All binary images saved as .tif files.');

toc % End timer
