%Rename variables

oldname = '2023-07-22_Bmode_with_QUS_Overlay';
newname = '2023-07-21_Bmode_with_QUS_Overlay';

isFolder = true;

%Go to folder where IQ data is
data_dir = 'C:\Users\acm4005\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
animal = [34,36,37,43,44,46];
day = [14,18];
animals = length(animal);
days = length(day);
placentas = [1:6];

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
                
                if ~exist(oldname,'dir')
                    %Skip this file or folder if it doesn't exist
                    fprintf('skip\n')
                    continue
                else
                    %Rename the current file or folder
                    movefile(oldname, newname)
                end
 
            end
        end
    end
end