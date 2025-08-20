%Andrew Markel
%2/28/2023
%Run QUS code to process placenta data

clear all

%Runtime variables
Nframes = 100;
frames = [1];
ProcessIQ = false;
Segment = false;
ProcessQUS = false; 
Burr = false;
OverlayQUS = true;
CompileOne = false;
CompileMultiple = false;
Morphology = false;


%Go to folder where IQ data is
%data_dir = 'C:\Users\amarkel\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
data_dir = 'D:\Andrew\Preeclampsia Model';
animal = [36]; %[34,36,37,43,44,46,56,57,58]; %[11,34,36,37,43,44];
day = [18]; %[14,16,18];
animals = length(animal);
days = length(day);
placentas = [3];

%Initialize cell arrays
fid_cell_array = {};
id_cell_array = {};
qus_fid_array = {};
qus_frames = [];
%date_str = datestr(datetime,'yyyy-mm-dd');
date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
%qus_fid = [convertCharsToStrings(dir('ag_qus_results*').name)]
qus_fid = ["ag_qus_results_2024-03-28_001"]
%qus_fid = [convertCharsToStrings(['ag_]us_results_',date_str])];
%qus_fid = "test_qus_results_2025-03-11";
%qus_fid = ["qus_results_2023-07-21.mat","qus_results_2023-12-22.mat"];
%qus_fid = ["qus_results_2023-07-21.mat"];
%qus_fid = ["qus_results_2023-07-21.mat"];
%2023-05-08
%2023-03-27
%qus_fid = ["qus_results_2023-06-30.mat"];
%qus_fid = ["qus_results_2023-03-27.mat","qus_results_2023-05-08.mat",...
%     "qus_results_2023-05-25.mat","qus_results_2023-05-30.mat"];
%qus_fid_array = qus_fid ;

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
                % id = strcat("RTG",num2str(animal(a)),num2str(p),"_",...
                %     num2str(day(d)),"_",num2str(Nframes))
                id = strcat("ag_RTG",num2str(animal(a)),"_GD",...
                num2str(day(d)),"_P",num2str(p));
                
                
                %Skip if there is alex data already
                % rf_files = dir("ag_RTG*");
                % if ~isempty(rf_files)
                %     %Add to cell array index
                %     qus_files = dir("ag_qus*");
                %     qus_fid =  convertCharsToStrings(qus_files(1).name);
                %     qus_fid_array = [qus_fid_array, ...
                %        qus_fid];
                %     fid = rf_files(1).name;
                %     fid_cell_array(count) = {strcat(placenta_dir,"\",fid)};
                %     id_cell_array(count) = {id};
                % else
                %Add to cell array index
                %fid = strcat(id,'_RF.mat');

                % end
                
                if ProcessIQ
                    %Compile RF data and save name of .mat file
                    fid = placenta.iq2rf(id,Nframes);
                else
                    fid = strcat(id,'_rf_data.mat');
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
                        placenta.qus_processing(fid,frames,qus_fid);
                    end
                end

                qus_files = dir('ag_qus_results_*');
                Nfiles = length(qus_files);
                this_qus_fid_array = {};
                this_fid_cell_array = {};
                this_id_cell_array = {};
                this_qus_fid_array(1:Nfiles) = {qus_files.name};
                this_fid_cell_array(1:Nfiles) = {strcat(placenta_dir,"\",fid)};
                this_id_cell_array(1:Nfiles) = {id};


                if CompileOne
                    placenta.compile_qus_results(this_qus_fid_array,this_fid_cell_array,this_id_cell_array,frames);
                end

                if CompileMultiple
                    qus_i = length(qus_fid_array);
                    qus_fid_array(qus_i+1:qus_i+Nfiles) = this_qus_fid_array;
                    fid_cell_array(qus_i+1:qus_i+Nfiles) = this_fid_cell_array;
                    id_cell_array(qus_i+1:qus_i+Nfiles) = this_id_cell_array;
                    qus_frames(qus_i+1:qus_i+Nfiles) = frames;
                end
                
                if OverlayQUS
                    for f = frames
                        placenta.plot_bmode_qus_overlay(day(d),qus_fid,f);
                    end
                end   
            end
        end
    end
end

%Compile the results
if CompileMultiple
    cd(data_dir);
    placenta.compile_qus_results(qus_fid_array,fid_cell_array,id_cell_array,qus_frames);
end

if Morphology
    cd(data_dir);
    compile_roi_morphology(qus_fid_array,fid_cell_array,id_cell_array,qus_frames);
end
%Save cell arrays?