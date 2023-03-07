%Andrew Markel
%2/28/2023
%Run QUS code to process placenta data

%Runtime variables
frame = 1;
ProcessQUS = false;

%Go to folder where IQ data is
data_dir = 'C:\Users\andre\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
animal = ["RTG11"];
day = [14,18];
animals = length(animal);
days = length(day);
placentas = 5;

%Initialize cell arrays
%fid_cell_array = cell(animals*days*placentas,1);
%id_cell_array = cell(animals*days*placentas,1);
date_str = datestr(datetime,'yyyy-mm-dd');
qus_fid = ['qus_results_',date_str,'.mat'];

for a = 1:animals
    animal_dir = strcat(data_dir,"\",animal(a));
    cd(animal_dir);
    
    for d = 1:days
        day_dir = strcat(animal_dir,"\GD",num2str(day(d)));
        cd(day_dir)
        
        for p = 1:placentas
            placenta_dir = strcat(day_dir,"\P",num2str(p)) ;
            cd(placenta_dir);
            cd
            
            if ProcessQUS
                %Compile RF data and save name of .mat file
                fid = placenta.iq2rf();

                %Segment frame 1
                placenta.segment_placenta_frames(fid,frame);

                %Run the QUS
                placenta.qus_processing(fid,frame);
                
                %Complete file name
                fname = strcat(fid,'.mat');
            else
                files = dir('*RF_Data.mat');
                fname = files(1).name;
            end
            
            %Add to cell array index
            i = days*placentas*(a-1) + placentas*(d - 1) + p;
            fid_cell_array(i) = {strcat(placenta_dir,"\",fname)};
            id_cell_array(i) = {strcat(animal(a),num2str(p),"_",...
                num2str(day(d)),"_",num2str(frame))};

        end
    end
end

%Compile the results
placenta.compile_qus_results(qus_fid,fid_cell_array,id_cell_array);

%Save cell arrays?