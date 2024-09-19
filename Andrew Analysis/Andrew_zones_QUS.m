%Andrew Markel
%2/28/2023
%Run QUS code to process placenta data

clear all

%Runtime variables
frame = 1;
BinaryESD = false;
ManualSeg = false;
Compile = true;

if Compile
    full_res_table = table;
end


%Go to folder where IQ data is
data_dir = 'C:\Users\andre\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
animal = [34,36,37,43,44,46,56,57,58]; %[11,34,36,37,43,44];
day = [18]; %[14,16,18];
animals = length(animal);
days = length(day);
placentas = [1:6];

%Initialize cell arrays
%fid_cell_array = cell(animals*days*placentas,1);
%id_cell_array = cell(animals*days*placentas,1);
%date_str = datestr(datetime,'yyyy-mm-dd');
%date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
%qus_fid = [convertCharsToStrings(['qus_results_',date_str,'.mat'])];
qus_fid = ["qus_results_2023-07-21.mat","qus_results_2023-12-22.mat"];
%2023-05-08
%2023-03-27
%qus_fid = ["qus_results_2023-06-30.mat"];
%qus_fid = ["qus_results_2023-03-27.mat","qus_results_2023-05-08.mat",...
%     "qus_results_2023-05-25.mat","qus_results_2023-05-30.mat",""qus_results_2023-12-22.mat"];
qus_fid_array = qus_fid;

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
                    num2str(day(d)),"_",num2str(frame))
                fid = strcat(id,'_RF.mat')
                
                if ManualSeg
                    %Segment frame 1
                    placenta.ESD_segment_zones(qus_fid,frame);
                end

                if BinaryESD
                    placenta.ESD_binary_bmode_overlay(qus_fid,frame);
                end

                if Compile
                    [this_res_table] = placenta.JZ_LZ_roi_analysis(qus_fid,frame);
                    full_res_table = [full_res_table; this_res_table];
                end
                

                %Add to cell array index
%                 fid_cell_array(count) = {strcat(placenta_dir,"\",fid)};
%                 id_cell_array(count) = {id};
            end
        end
    end
end

%Compile the results
if Compile
    cd(data_dir);
    date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
    csv_save_fid = [date_str,'_segments.csv'];
    writetable(full_res_table,csv_save_fid);
end
