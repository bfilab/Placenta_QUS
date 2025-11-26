%Andrew Markel
%2/28/2023
%Run QUS code to process placenta data
 
clear all

%Runtime variables
frames = [1:105];
frame = 1;
Nframes = length(frames);
ProcessIQ = false;
Segment = false;
ProcessQUS = false; 
Burr = false;
OverlayQUS = true;
BinaryESD = false;
CompileAll = false;
CompileOne = false;
Compile3D = false;
Morphology = false;

%Add path to placenta toolbox
addpath(genpath('D:\Andrew\Placenta_QUS'));

%Go to folder where IQ data is
data_dir = 'D:\Andrew\Human Placenta 3D Ultrasound';
cd(data_dir); 
%placentas = {dir('N*M'),{dir('P3*M'),dir('P4*M')};
placentas = {dir('N5_C2_M*')};
%placentas = {dir('N6*'),dir('N7*'),dir('N8*')};

%Initialize cell arrays
date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
%qus_fid = 'qus_results_2025-08-21';
qus_fid = [convertCharsToStrings(['qus_results_',date_str])];
%qus_fid_array = ["qus_results_2025-04-22.mat",...
%    "qus_results_2025-05-15_001.mat","qus_results_2025-06-10_001.mat",...
%    "qus_results_2025-08-20_001.mat"];

%Counter for number of id's
count = 0

for p = 1:length(placentas)
    cotyledons = placentas{p};
    for c = 1:length(cotyledons)
        id = cotyledons(c).name
        placenta_dir = strcat(data_dir,'\',id) ;
        
        if ~exist(placenta_dir,'dir')
            %Skip this directory if it doesn't exist
            continue
        else
            %Go to the directory if it does
            cd(placenta_dir)
            
            %Count and ID the sample
            count = count + 1
            fid = strcat(id,'_RF.mat');

            if ProcessIQ
                %Compile RF data and save name of .mat file
                %try
                    placenta.iq2rf(id,Nframes);
                %catch
                %    continue;
                %end
            end
            
            if Segment
                %Segment frame 1
                placenta.segment_placenta_frames(fid,frames);
                %seg = placenta.segment_placenta_frames(fid,frame);
            end
            
            if ProcessQUS
                %Run the QUS
                if Burr
                    placenta.qus_processing_Burr(fid,frames,qus_fid);
                else
                     %try
                         placenta.qus_processing(fid,frames,qus_fid);
                     %catch
                     %    continue;
                     %end
                end
                
            end

            %Create array of QUS mat files to access data
            %Find whether there is a file that has results for last frame
            dir_end = dir(strcat('*',num2str(frames(end)),'.mat'));
            if isempty(dir_end)
                continue;
            else
                %Create an array with all of the frames' results
                qus_fid_array = strings(0); 
                %Use the file name from the last frame
                qus_name = dir_end(1).name;
                qus_prefix = qus_name(1:end-7)
                for f = frames
                    qus_string = sprintf('%s%03d.mat',qus_prefix,f);
                    qus_fid_array = [qus_fid_array, qus_string];
                end
            end
    
            if OverlayQUS
                placenta.plot_bmode_qus_overlay(qus_fid_array);
            end        
        
            fid_cell = {strcat(placenta_dir,"\",fid)};
            id_cell = {id};

            if CompileOne
                placenta.compile_qus_results(qus_fid_array,fid_cell,id_cell,frame);
            end

            if Compile3D
                try
                    placenta.compile_qus_results_3D(qus_fid,fid_cell,id_cell,frames);
                catch 
                    continue;
                end
            end

            %Add to cell array index
            fid_cell_array(count) = fid_cell;
            id_cell_array(count) = id_cell;
            
        end
    end
end


%Compile the results
if CompileAll
    cd(data_dir);
    placenta.compile_qus_results(qus_fid_array,fid_cell_array,id_cell_array,frame);
end

if Morphology
    cd(data_dir);
    compile_roi_morphology(qus_fid_array,fid_cell_array,id_cell_array,frame);
end
%Save cell arrays?