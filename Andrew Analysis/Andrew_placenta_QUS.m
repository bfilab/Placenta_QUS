%Andrew Markel
%2/28/2023
%Run QUS code to process placenta data

clear all

%Runtime variables
Nframes = 100;
frames = 1:Nframes;
ProcessIQ = false;
Segment = false;
ProcessQUS = true; 
Burr = false;
OverlayQUS = false;
Compile = false;
Morphology = false;


%Go to folder where IQ data is
%data_dir = 'C:\Users\amarkel\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
data_dir = 'D:\Andrew\Preeclampsia Model';
animal = [80]; %[34,36,37,43,44,46,56,57,58]; %[11,34,36,37,43,44];
day = [18]; %[14,16,18];
animals = length(animal);
days = length(day);
placentas = [1];

%Initialize cell arrays
%fid_cell_array = cell(animals*days*placentas,1);
%id_cell_array = cell(animals*days*placentas,1);
%date_str = datestr(datetime,'yyyy-mm-dd');
date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
%qus_fid = [convertCharsToStrings(dir('ag_qus_results*').name)]
qus_fid = [convertCharsToStrings(['test_qus_results_',date_str])];
%qus_fid = ["qus_results_2023-07-21.mat","qus_results_2023-12-22.mat"];
%qus_fid = ["qus_results_2023-07-21.mat"];
%qus_fid = ["qus_results_2023-07-21.mat"];
%2023-05-08
%2023-03-27
%qus_fid = ["qus_results_2023-06-30.mat"];
%qus_fid = ["qus_results_2023-03-27.mat","qus_results_2023-05-08.mat",...
%     "qus_results_2023-05-25.mat","qus_results_2023-05-30.mat"];
%qus_fid_array = qus_fid ;
qus_fid_array = [];
%Counter for number of id's
count = 0

for a = 1:animals
    animal_dir = strcat(data_dir,"\RTG",num2str(animal(a)));
    cd(animal_dir);
    
    for d = 1:days
        day_dir = strcat(animal_dir,"\GD",num2str(day(d)));
        
        if ~exist(day_dir,'dir')
            continue
        else
            cd(day_dir);
        end
        
        for p = placentas
            placenta_dir = strcat(day_dir,"\P",num2str(p)) ;
            
            if ~exist(placenta_dir,'dir')
                %Skip this directory if it doesn't exist
                continue
            else
                %Go to the directory if it does
                cd(placenta_dir)
                
                %Count and ID the sample
                count = count + 1
                id = strcat("RTG",num2str(animal(a)),num2str(p),"_",...
                    num2str(day(d)),"_",num2str(Nframes))
                
                
                %Skip if there is alex data already
                rf_files = dir("ag_RTG*");
                if ~isempty(rf_files)
                    %Add to cell array index
                    qus_files = dir("ag_qus*");
                    qus_fid =  convertCharsToStrings(qus_files(1).name);
                    qus_fid_array = [qus_fid_array, ...
                       qus_fid];
                    fid = rf_files(1).name;
                    fid_cell_array(count) = {strcat(placenta_dir,"\",fid)};
                    id_cell_array(count) = {id};
                else
                    %Add to cell array index
                    fid = strcat(id,'_RF.mat');
                    fid_cell_array(count) = {strcat(placenta_dir,"\",fid)};
                    id_cell_array(count) = {id};
                    % qus_files = dir("test_qus*");
                    % qus_fid =  convertCharsToStrings(qus_files(1).name);
                    qus_fid_array = [qus_fid_array, ...
                       qus_fid];
                end
                
                if ProcessIQ
                    %Compile RF data and save name of .mat file
                    placenta.iq2rf(id,Nframes);
                end
                
                if Segment
                    %Segment frame 1
                    placenta.segment_placenta_frames(fid,frames);
                    %seg = placenta.segment_placenta_frames(fid,frame);
                end
                
                for f = frames
                    if ProcessQUS
                        %Run the QUS
                        if Burr
                            placenta.qus_processing_Burr(fid,f,qus_fid);
                        else
                            placenta.qus_processing(fid,f,qus_fid);
                        end
                    end
                    
                    if OverlayQUS
                        placenta.plot_bmode_qus_overlay(day(d),qus_fid,f);
                    end
                end
            end
        end
    end
end

%Compile the results
if Compile
    cd(data_dir);
    placenta.compile_qus_results(qus_fid_array,fid_cell_array,id_cell_array,Nframes);
end

if Morphology
    cd(data_dir);
    compile_roi_morphology(qus_fid_array,fid_cell_array,id_cell_array,Nframes);
end
%Save cell arrays?