function [major_axis_sampling, minor_axis_sampling] = plot_ellipse(in_fid, frame_num, n)
% Returns major and minor axis sampling (coordinates) of an ellipse fitted to manual placenta segmentation contours
%
% 26-Feb-2024 (AG): created. fit_ellipse function taken from Mathworks file exchange by author Ohad Gal
% 27-Feb-2024 (AG): included parsing the number of samples to generate along ellipse major and minor axes
%
% inputs:
%   in_fid = name of input file of 2D/3D RF echo data, format should follow that output by placenta.iq2rf, which calls read_visualsonics
%   frame_num = frame number to process
%   n = number of samples to generate along ellipse major and minor axes
%
% outputs:
%   major axis sampling = n coordinate samples along ellipse major axis
%   minor axis sampling = n coordinate samples along ellipse minor axis

% load the RF echo data and generate the image axes
load(in_fid);
[axial_vec, lateral_vec, ~, ~] = placenta.generate_image_axes(rf_data, sysParam, fs*1e6);

% take a single frame for now 
rf_data_single_frame = rf_data(:, :, frame_num);

this_bmode = 20*log10(abs(hilbert(rf_data_single_frame)));
this_bmode = this_bmode - max(this_bmode(:));

% load placenta manual segmentation
roi_poly = seg_struct(frame_num).p_roi.Position; 

% for compatiblity purposed, convert the units of the manual segmentation from [mm] to [m]
roi_poly = roi_poly./1000;

% for reference, plot the placenta segmentation on top of the B-mode image
figure(5); clf;
set(gcf, 'Units', 'Normalized', 'Position', [0.1, 0.1, 0.6, 0.8]);
imagesc(lateral_vec, axial_vec, this_bmode, [-60,0]); 
colormap gray; axis image;
xlabel('Lateral [mm]');
ylabel('Axial [mm]');
ylim([axial_vec(1), axial_vec(end)])
hold on;
placenta.plot_roi(gca,roi_poly*1000);
set(gca, 'FontSize', 16);

% plot ellipse using fit_ellipse function found on Mathworks file exchange
[a, b] = placenta.fit_ellipse(roi_poly(:, 1)*1000, roi_poly(:, 2)*1000, gcf); % function expects x, y input and in [m]

% generate 100 samples on the major axis
a_x_sampling = linspace(a(1,1), a(1,2), n); % the author of fit_ellipse chose an unusual convention
a_y_sampling = linspace(a(2,1), a(2,2), n);
major_axis_sampling = [transpose(a_x_sampling), transpose(a_y_sampling)];

% generate 100 samples on the minor axis
b_x_sampling = linspace(b(1,1), b(1,2), n);
b_y_sampling = linspace(b(2,1), b(2,2), n);
minor_axis_sampling = [transpose(b_x_sampling), transpose(b_y_sampling)];

end

