%Segment PNGs of labyrinth zone placenta histology sections and quantify
%tissue composition as an area percentage.
clear all
close all

%Define image data
image_dir = "D:\Andrew\Human Placenta Histology";
cd(image_dir);
dir_list = {dir("N*"),dir("P*")};

%Read in table contRTG34-1aining information on each animal's condition
cd(image_dir)
%cond_table = readtable('sample_list.csv');
save_suffix = '_labyrinth.csv';
date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));

% Preallocate variables for table
resultsTable = table;

for d = 1:length(dir_list)
    cotyledons = dir_list{d};
    for i = 1:length(cotyledons)
        %Define the cotyledon properties
        id = cotyledons(i).name; 
        if id(1) == 'P'
            cond = "Preeclamptic";
        else
            cond = "Normal";
        end

        %Go to cotyledon folder
        cd(id);

        %Find all the PNGs for that folder
        dir_png = dir('*.png');


        %Preallocate some variables
        Measurement = [];
        Number = [];
        Region = strings(0);
        ID = strings(0);
        Type = strings(0);
        %Cotyledon = strings(0);

        for p = 1:length(dir_png)
            %Check that this is the right type of PNG, otherwise skip
            fid = dir_png(p).name;
            name_split = strsplit(fid,'_');
            %id = name_split{1};
            %cot = name_split{2};
            if  name_split{3}(1) == 'R'
                continue;
            end

            %Load each png
            im = imread(fid);
            %imshow(im);
            imG = rgb2gray(im);
            
            %Segmentation
            im_thresh = ~imbinarize(imG);
            %imshow(im_thresh);
            %imshow(imbinarize(imG));
    
            %Quantification
            A_percent = sum(im_thresh,'all') / numel(imG);
    
            %Table 
            Measurement = [Measurement; A_percent];
            Number = [Number; fid(end-4)];
            Region = [Region; 'Labyrinth'];
            ID = [ID; id];
            Type = [Type; cond];
            %Cotyledon = [Cotyledon; cot];
        end
        
        %Generate table for the cotyledon and save
        thisTable = table(ID, Type, Region, Number, Measurement);
        table_save_name = strcat(date_str,'_',id,save_suffix);
        writetable(thisTable,table_save_name);

        %Add to results table for later
        resultsTable = [resultsTable; thisTable];
        clear thisTable

        %Go back to main directory
        cd(image_dir)
    end
end

%Save total results
table_save_name = strcat(date_str,save_suffix);
writetable(resultsTable,table_save_name);
