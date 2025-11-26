%Segment placenta into different regions and sample 5 random ROIs for
%measurement.
clear
close all

%Options
NewROIs = true;

%Define pixel dimensions in microns
px = 0.220;
py = 0.220;

%Define region dimensions in microns
%rd = 200; 
rx = 1000/px; %100 microns = 0.1mm
ry = 1750/py; 

%Define number of regions to collect 
n_roi = 5;

%Define image data
image_dir = "D:\Andrew\Human Placenta Histology";
% id_list = ["RTG34-1","RTG36-4","RTG37-6","RTG43-1","RTG44-2","RTG46-2",...
%     "RTG56-1","RTG57-1","RTG58-1"];
%id_list = ["N5_C2","N5_C3","N6_C3","N7_C2","N7_C3","N8_C3","P1_C3","P1_C4","P1_C6"];
id_list = ["P3_C2"]
%cond = "Control";
n_id = length(id_list);


%Read in table contRTG34-1aining information on each animal's condition
cd(image_dir)
%cond_table = readtable('sample_list.csv');
save_suffix = '_villi';

% %Preallocate results table
% ID Type X Y Region Object Measurement

% bigTable = table;
%res.ID = id_list;

for i = 1:n_id

    %Preallocate results table
    resultsTable = table;

    %Load image
    id = id_list(i);
    id_dir = strcat(image_dir,"\",id);
    cd(id_dir);
    im_dir = strcat(id_dir,"\",id,".tif");
    im_info = imfinfo(im_dir);
    im_H = im_info.Height;
    im_W = im_info.Width;
    read_start = datetime;
    %im = imread(im_dir,"PixelRegion",{[im_H/4 im_H*3/4],[im_W/4 im_W*3/4]});
    im = imread(im_dir);
    read_end = datetime;
    read_time = read_end - read_start
    im_m = size(im,1);
    im_n = size(im,2);

    %Determine condition from table
    id_char = convertStringsToChars(id);
    %id_p = convertCharsToStrings(id_char(1:2));
    %cond = cond_table.Type{cond_table.ID == id_mom};
    if id_char(1) == 'P'
        cond = "Preeclamptic";
    else
        cond = "Normal";
    end

    % 
    % %Define name for file storing the ROIs
    % seg_save_name = strcat(id,"_seg.mat");
    % 
    % if NewSeg
    %     %Display
    %     figure(1);
    %     imshow(im);
    %     title(id);
    % 
    %     %Draw Placenta Boundary
    %     fprintf('Please draw placenta boundary.\n');
    %     placenta_draw = drawpolygon(gca);
    %     placenta_roi = polyshape(placenta_draw.Position);
    % 
    %     %Draw Junctional zone area
    %     fprintf('Please draw junctional zone boundary.\n');
    %     junctional_draw = drawpolygon(gca);
    %     junctional_shape = polyshape(junctional_draw.Position);
    % 
    %     %Draw Chorionic plate area
    %     fprintf('Please draw chorionic plate boundary.\n');
    %     chorion_draw = drawpolygon(gca);
    %     chorion_shape = polyshape(chorion_draw.Position);
    % 
    %     %Chorionic region = Placenta draw & Chorionic draw
    %     chorion_roi = intersect(placenta_roi,chorion_shape);
    %     figure(2);
    %     imshow(im);
    %     hold on;
    %     plot(chorion_roi);
    %     hold off;
    % 
    %     %Junctional region = Placenta draw & Junctional draw
    %     junctional_roi = intersect(placenta_roi,junctional_shape);
    %     figure(3);
    %     imshow(im);
    %     hold on;
    %     plot(junctional_roi);
    %     hold off;
    % 
    %     %Labyrinth region = Plancenta draw & ~Junctional draw & ~Chorionic draw
    %     labyrinth_roi = xor(xor(placenta_roi,chorion_roi),junctional_roi);
    %     figure(4);
    %     imshow(im);
    %     hold on;
    %     plot(labyrinth_roi);
    %     hold off;
    % 
    %     %Save ROI
    %     save(seg_save_name,"placenta_roi","junctional_roi","labyrinth_roi","chorion_roi");
    %     close(2:4)
    % else
    %     %Load the prexisting ROI
    %     load(seg_save_name);
    % end

    %Define name for file containing ROI coordinates
    rois_save_name = strcat(id,'_rois_200um.mat');
    
    if NewROIs
        %Pre allocate variables to count the number of ROIs selected in each
        %region
        l = 0; %number of ROIs in labyrinth
        P = [];
        %Open a new figure to visualize where the ROI is
        figure(1);
        imshow(im);
        title(id);
        hold on
    
        %Keep selecting until 5 points have been saved
        while  l < n_roi 
            %Randomly select an x and y dimension
            rand_i = round(rand * (im_m - ry));
            rand_j = round(rand * (im_n - rx));
    
            %Add the length of the roi in x and y dimensions to get coordinates
            rand_i2 = round(rand_i + ry - 1);
            rand_j2 = round(rand_j + rx - 1);
            
            %Reset boolean indicating the boxes are too close to each other
            tooClose = false;
    
            %Check to see if this box falls within the other selected ROIs
            if ~isempty(P)
                for r = 1:size(P,1)
                    if abs(rand_i-P(r,2))<ry && abs(rand_j-P(r,1))<rx
                        %If too close to the other boxes, trigger the logical
                        tooClose = true;
                        break;
                    end
                end
            end

            if tooClose
                continue
            end

            %Optional: plot to check position
            roi = polyshape([rand_j,rand_j2,rand_j2, rand_j],[rand_i,rand_i,rand_i2,rand_i2]);
            figure(1)
            rp = plot(roi,'FaceColor',"r",'FaceAlpha',0.5);
            
            %Extract data
            im_roi = im(rand_i:rand_i2,rand_j:rand_j2,:);

            %Diplay region of image
            figure(2);
            imshow(im_roi);
            title(['Labyrinth ',num2str(l+1)]);

            %Verify the region matches the label
            prompt = "Does this region match the label?\n" +...
                "If yes, input any value. If no, leave \n" +...
                "blank. Press enter to respond.";
            txt = input(prompt,"s");
            if isempty(txt)
                delete(rp);
                continue; 
            end

            %If it looks good save clean image
            title_str = strcat('Labyrinth ',num2str(l+1));
            save_str = strcat(id,'_',title_str,'.png');
            imwrite(im_roi,save_str);
            %And add to the list to measure!
            l = l + 1;
            P = [P; rand_j, rand_i];
            figure(1)
            delete(rp);
            rp = plot(roi,'FaceColor',"g",'FaceAlpha',0.5);
            close(2);           
        
        end
        %Save ROI coordinates
        save(rois_save_name,'P');
    else
        %Load old ROIs
        load(rois_save_name);
    end
    N_rois = size(P,1);

    %Open a new figure to visualize where the ROI is
    figure(1);
    imshow(im);
    title(id);
    hold on

    j = n_roi; %number of ROIs in junctional zone
    l = 0; %number of ROIs in labyrinth zone
    c = n_roi; %number of ROIs in the chorionic plate

    for p = 1:N_rois

        %Randomly select an x and y dimension
        rand_i = P(p,2);
        rand_j = P(p,1);

        %Add the length of the roi in x and y dimensions to get coordinates
        rand_i2 = round(rand_i + ry - 1);
        rand_j2 = round(rand_j + rx - 1);

        %Optional: plot to check position
        roi = polyshape([rand_j,rand_j2,rand_j2, rand_j],[rand_i,rand_i,rand_i2,rand_i2]);

        %Extract data
        im_roi = im(rand_i:rand_i2,rand_j:rand_j2,:);

        l=l+1;
        %Plot box
        figure(1)
        rp = plot(roi,'FaceColor',"g",'FaceAlpha',0.5);

        %Measure and record data
        tempTable = measureDist(im_roi, "Labyrinth",l,id,cond,...
            px,py);
        resultsTable = [resultsTable; tempTable];

    end
    
    %Save image for later
    figure(1)
    saveas(gcf,strcat(id,'_ROIs.png'));

    %Plot concentration of measurements per region
    %Save table for later
    table_save_name = strcat(id,save_suffix,'.csv');
    writetable(resultsTable,table_save_name);

    %bigTable = [bigTable; resultsTable]
    cd(image_dir);

    % clear memory for next sample
    close all
    clear im im_info im_H im_W
end

%Format table for plotting

function [distTable] = measureDist(imData, region, n, id, cond, dx, dy)
    Measurement = [];
    Number = [];
    Region = strings(0);
    ID = strings(0);
    Type = strings(0);

    title_str = strcat(region,' ',num2str(n));

    %Diplay region of image
    figure(2);
    imshow(imData);

    %Add title
    title(title_str);

    %Initialize boolean to draw lines
    drawLine = true;

    while drawLine
        L = drawline;
        prompt = "To draw another line, leave prompt blank. To stop\n" +...
            "drawing lines, input any key into the prompt. Once you\n" +...
            "have decided your answer to the prompt, press enter to\n" +...
            "respond and record the value of the current line.";
        txt = input(prompt,"s");
        %Calculate the distance given the pixel sizing
        dist = norm(L.Position(1,:)*dx - L.Position(2,:)*dy);
        Measurement = [Measurement; dist];
        Number = [Number; n];
        Region = [Region; region];
        ID = [ID; id];
        Type = [Type; cond];

        if ~isempty(txt)
            drawLine = false;
        end
    end

    %Save line image
    save_str = strcat(id,'_',title_str,'_lines.fig');
    saveas(gcf,save_str);

    distTable = table(ID, Type, Region, Number, Measurement);
    close(2);
end

