%QUS multiple frames
%Test the variation of QUS values across multiple frames of the same
%placenta
%6/16/2023 - created by Andrew Markel

%Creating labels for data.
id = 'RTG121_14_1';
fid = [id,'_RF.mat'];
date_str = datestr(datetime,'yyyy-mm-dd');
qus_fid = ['qus_results_',date_str,'.mat'];

%
frames = 5;
gd = 14;

%Compile RF data and save name of .mat file
%NEED TO ADD WAY TO PROCESS MULTIPLE FRAMES
placenta.iq2rf(id,frames);

%Segment frame 1
%NEED TO ADD A WAY TO COPY FIRST SEGMENTATION TO MULTIPLE FRAMES
seg_struct = placenta.segment_placenta_frames(fid,1);

for frame = 2:frames
    seg_struct(frame) = seg_struct(1);
    % Save the segmentation structure to the .mat file with the RF data
    save(fid,'seg_struct','-append');
end

for frame = 1:frames
    %Run the QUS
    placenta.qus_processing(fid,frame,qus_fid);
    
    %NEED TO ADD A WAY TO LOOK AT DIFFERENT FRAMES
    placenta.plot_bmode_qus_overlay(gd,qus_fid);
end

%NEED A WAY TO COMPILE THE RESULTS?
