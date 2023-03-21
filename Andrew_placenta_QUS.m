%Andrew Markel
%2/28/2023
%Run QUS code to process placenta data

%Runtime variables
frame = 1;
ProcessIQ = true;
Segment = false;
ProcessQUS = false;
Compile = false;

%Go to folder where IQ data is
data_dir = 'C:\Users\andre\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
animal = ["RTG13"];
day = [14];
animals = length(animal);
days = length(day);
placentas = 6;

%Initialize cell arrays
%fid_cell_array = cell(animals*days*placentas,1);
%id_cell_array = cell(animals*days*placentas,1);
date_str = datestr(datetime,'yyyy-mm-dd');
qus_fid = ['qus_results_',date_str,'.mat'];

%Counter for number of id's
count = 0

for a = 1:animals
    animal_dir = strcat(data_dir,"\",animal(a));
    cd(animal_dir);
    
    for d = 1:days
        day_dir = strcat(animal_dir,"\GD",num2str(day(d)));
        cd(day_dir)
        
        for p = 1:placentas
            placenta_dir = strcat(day_dir,"\P",num2str(p)) ;
            
            if ~exist(placenta_dir,'dir')
                continue
            else
                %Count and ID the sample
                count = count + 1
                id = strcat(animal(a),num2str(p),"_",num2str(day(d)),...
                    "_",num2str(frame))
                fid = strcat(id,'_RF.mat')
                
                if ProcessIQ
                    %Compile RF data and save name of .mat file
                    placenta.iq2rf(id);
                end
                
                if Segmentation
                    %Segment frame 1
                    placenta.segment_placenta_frames(fid,frame);
                end
                
                if ProcessQUS
                    %Run the QUS
                    placenta.qus_processing(fid,frame);
                end
            
                %Add to cell array index
                fid_cell_array(count) = {strcat(placenta_dir,"\",fid)};
                id_cell_array(count) = {id};
            end
        end
    end
end

%Compile the results
if Compile
    placenta.compile_qus_results(qus_fid,fid_cell_array,id_cell_array);
end
%Save cell arrays?