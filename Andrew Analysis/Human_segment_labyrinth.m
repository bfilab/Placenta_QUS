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
pixel_area = 0.22*0.22; %Square microns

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
            %figure; imshow(im);
            imG = im2gray(im);
           % figure(1);imshow(imG);
            %im_dilate = imdilate(imG,strel('square',7));
            
            %Segmentation
            %Define method for detecting blobs in the image
            hblob = vision.BlobAnalysis(...
                'MaximumCount',300, ...
                'MinimumBlobArea',2459, ...
                'ExcludeBorderBlobs',false);
            %Threshold the data
            im_thresh = ~imbinarize(imG);
           % figure(2); imshow(im_thresh);
            %Fill in holes
            im_fill = imfill(im_thresh,'holes');
           % figure(3); imshow(im_fill);
            %Remove blobs that are too small (blood cells)
            im_villi = bwareaopen(im_fill,2459);
           % figure(4); imshow(im_villi);
            %Calculate the area
            [areas,centroids,bboxes] = hblob(im_villi);

            %Check centroids
            hold on
            plot(centroids(:,1), centroids(:,2), 'r*');
            hold off

            %Save data
            roi_str = fid(end-4);
            roi_num = str2double(roi_str);
            save_name = strcat(id,'_',roi_str,'_villi.mat');
            save(save_name,'im_villi','areas','centroids','bboxes');

            %Table 
            for a = 1:length(areas)
                Measurement = [Measurement; areas(a)];
                Number = [Number; roi_num];
                Region = [Region; 'Labyrinth'];
                ID = [ID; id];
                Type = [Type; cond];
                %Cotyledon = [Cotyledon; cot];
            end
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
