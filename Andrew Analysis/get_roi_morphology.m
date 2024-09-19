function res_table = get_roi_morphology(rf_fid,qus_fid,qus_frame,id_str)
% Create a Table with the ROI-wise QUS results. Only include ROIs that
% are contained within the placenta segmentation region
%
%   Inputs
%       rf_fid: name of the .mat file containing the RF data. Needed to
%           load the segmentation information
%
%       qus_fid: name of the file (WITHOUT full path) containing the QUS results. Created
%           in placenta.qus_processing. Assumed to exist in same folder as
%           rf_fid
%
%       qus_frame: frame in the dataset that was processed
%
%       id_str: string to identify the dataset. Something like animal
%           number and gestation day. Whatever format is chosen, keep
%           consistent!
%
%
%% 
%%

% Function argument checking
arguments
    rf_fid string
    qus_fid string
    qus_frame (1,1) 
    id_str string
end

clc; close all;

% Name of all the QUS parameters to include in the results file
qus_params = {'HK Structure Param',...
    'HK Scatterer Clustering Param',...
    'Nak Shape Param',...
    'Nak Scale Factor',...
    'Spectral Slope',...
    'Intercept',...
    'Midband Fit', ...
    'Effective Scatterer Size', ...
    'Acoustic Concentration', ...
    'ROI Z Dist', ...
    'XCoord',...
    'YCoord',...
    'ZCoord'};

% Abbreviated names of the QUS parameters
qus_str = {'HK-alpha','HK-k','Naka-m','log10(Naka-Omega)','SS','I0','MBF','ESD','EAC','ZDist','ROIX','ROIY','ROIZ'};

qus_mean = zeros(length(qus_params),1);
qus_std = zeros(length(qus_params),1);
qus_roi_N = zeros(length(qus_params),1);
qus_roi_zero = zeros(length(qus_params),1); % keep track of the number of omitted QUS ROIs

qus_row_count = 0;

[data_folder,~,~] = fileparts(rf_fid); % folder containing the QUS results

% Load the QUS results
qus_fid = fullfile(data_folder,qus_fid); % Add the path to the QUS results file
load(qus_fid);

% Load the segmentation data
load(rf_fid,'seg_struct');

% Load placenta segmentation data
roi_poly = seg_struct(qus_frame).p_roi.Position; 

% For compatiblity with the rest of the code, convert the units of the
% segmentation points from [mm] to [m]
roi_poly = roi_poly./1000;


%%
% Find all the QUS processing ROIs whose (z,x) midpoint falls within
% the placenta segmentation boundary
num_z = length(all_roi.pos_z);
num_x = length(all_roi.pos_x);

% List of the indices of the ROIs whose midpoints are within the node
% ROI
keep_z_inds = [];
keep_x_inds = [];
keep_count = 0;

all_roi_z = all_roi.pos_z(:);
all_roi_x = all_roi.pos_x(:);
[xm,zm] = meshgrid(all_roi_x,all_roi_z);

in_roi_idx = inpolygon(xm(:),zm(:),roi_poly(:,1),roi_poly(:,2));
%in_roi_idx = find(in_roi_idx);

[p_cx,p_cz] = centroid(polyshape(roi_poly));

%ADDED BY ANDREW
%Pos_z and Pos_x at the midpoint?
% Making sure all 4 corners of the QUS ROIs are within the placenta ROI
all_roi_z2 = all_roi_z + all_roi.len_z;
all_roi_x2 = all_roi_x + all_roi.len_x;
[xm2,zm2] = meshgrid(all_roi_x2,all_roi_z2);
[xm3,zm3] = meshgrid(all_roi_x,all_roi_z2);
[xm4,zm4] = meshgrid(all_roi_x2,all_roi_z);
in_roi_idx12 = inpolygon(xm2(:),zm2(:),roi_poly(:,1),roi_poly(:,2));
in_roi_idx21 = inpolygon(xm3(:),zm3(:),roi_poly(:,1),roi_poly(:,2));
in_roi_idx22 = inpolygon(xm4(:),zm4(:),roi_poly(:,1),roi_poly(:,2));

in_roi_idx = in_roi_idx & in_roi_idx12 & in_roi_idx21 & in_roi_idx22;

p_area = sum(in_roi_idx);

in_roi_idx = find(in_roi_idx);

z_idx = zm(in_roi_idx);
max_z = max(z_idx);
min_z = min(z_idx);

res_table = table;
res_table.ID(:,1) = id_str;
res_table.Min(:,1) = min_z;
res_table.Max(:,1) = max_z;
res_table.Area(:,1) = p_area;
res_table.CentroidX(:,1) = p_cx;
res_table.CentroidZ(:,1) = p_cz;

end


