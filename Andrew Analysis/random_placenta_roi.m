%Segment placenta into different regions and sample 5 random ROIs for
%measurement.
clear
close all

%Options
NewSeg = false; 
NewROIs = false;

%Define pixel dimensions in microns
px = 0.220;
py = 0.220;

%Define region dimensions in microns
%rd = 200; 
rx = 200/px; %100 microns = 0.1mm
ry = 200/py; 

%Define number of regions to collect 
n_roi = 5;

%Define image data
image_dir = "D:\Andrew\Placenta Histology";
% id_list = ["RTG34-1","RTG36-4","RTG37-6","RTG43-1","RTG44-2","RTG46-2",...
%     "RTG56-1","RTG57-1","RTG58-1"];
id_list = ["RTG80-1"];
%cond = "Control";
n_id = length(id_list);


%Read in table contRTG34-1aining information on each animal's condition
cd(image_dir)
cond_table = readtable('sample_list.csv');
save_suffix = '_nucleus_dn';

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
    im = imread(im_dir,"PixelRegion",{[1 im_H],[1 im_W/2]});
    read_end = datetime;
    read_time = read_end - read_start
    im_m = size(im,1);
    im_n = size(im,2);

    %Determine condition from table
    id_char = convertStringsToChars(id);
    id_mom = convertCharsToStrings(id_char(1:5));
    cond = cond_table.Type{cond_table.ID == id_mom};


    %Define name for file storing the ROIs
    seg_save_name = strcat(id,"_seg.mat");

    if NewSeg
        %Display
        figure(1);
        imshow(im);
        title(id);
        
        %Draw Placenta Boundary
        fprintf('Please draw placenta boundary.\n');
        placenta_draw = drawpolygon(gca);
        placenta_roi = polyshape(placenta_draw.Position);
        
        %Draw Junctional zone area
        fprintf('Please draw junctional zone boundary.\n');
        junctional_draw = drawpolygon(gca);
        junctional_shape = polyshape(junctional_draw.Position);
        
        %Draw Chorionic plate area
        fprintf('Please draw chorionic plate boundary.\n');
        chorion_draw = drawpolygon(gca);
        chorion_shape = polyshape(chorion_draw.Position);
        
        %Chorionic region = Placenta draw & Chorionic draw
        chorion_roi = intersect(placenta_roi,chorion_shape);
        figure;
        imshow(im);
        hold on;
        plot(chorion_roi);
        hold off;
        
        %Junctional region = Placenta draw & Junctional draw
        junctional_roi = intersect(placenta_roi,junctional_shape);
        figure;
        imshow(im);
        hold on;
        plot(junctional_roi);
        hold off;
        
        %Labyrinth region = Plancenta draw & ~Junctional draw & ~Chorionic draw
        labyrinth_roi = xor(xor(placenta_roi,chorion_roi),junctional_roi);
        figure;
        imshow(im);
        hold on;
        plot(labyrinth_roi);
        hold off;
    
        %Save ROI
        save(seg_save_name,"placenta_roi","junctional_roi","labyrinth_roi","chorion_roi");
    else
        %Load the prexisting ROI
        load(seg_save_name);
    end

    %Define name for file containing ROI coordinates
    rois_save_name = strcat(id,'_rois_200um.mat');
    
    if NewROIs
        %Pre allocate variables to count the number of ROIs selected in each
        %region
        j = 0; %number of ROIs in junctional zone
        l = 0; %number of ROIs in labyrinth zone
        c = 0; %number of ROIs in the chorionic plate
        P = [];
        %Open a new figure to visualize where the ROI is
        figure(1);
        imshow(im);
        title(id);
        hold on
    
        %Keep selecting until 5 points have been saved
        while j < n_roi || l < n_roi || c < n_roi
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
            
            %For each corner, check to make sure it is within the placenta ROI
            inPlacenta = checkROI(rand_j,rand_j2,rand_i,rand_i2,placenta_roi);
    
            if inPlacenta
                %If all the corners are in the placenta, check the different
                %regions of the placenta
                inJunctional = checkROI(rand_j,rand_j2,rand_i,rand_i2,junctional_roi);
                inLabyrinth = checkROI(rand_j,rand_j2,rand_i,rand_i2,labyrinth_roi);
                inChorion = checkROI(rand_j,rand_j2,rand_i,rand_i2,chorion_roi);
    
                %Only display and measure the ROI if there are not enough ROIs
                %for that region yet. If not, remove the ROI and continue.
                if inJunctional
                    if j == n_roi
                        delete(rp);
                        continue
                    else
                        %Extract data
                        im_roi = im(rand_i:rand_i2,rand_j:rand_j2,:);

                        %Diplay region of image
                        figure;
                        imshow(im_roi);
                        title(['Junctional Zone ',num2str(j+1)]);

                        %Verify the region matches the label
                        prompt = "Does this region match the label?\n" +...
                            "If yes, input any value. If no, leave \n" +...
                            "blank. Press enter to respond.";
                        txt = input(prompt,"s");
                        if isempty(txt)
                            delete(rp);
                            continue; 
                        end

                        %If it looks good, add to the list and measure!
                        j = j + 1;
                        P = [P; rand_j, rand_i];
                        % tempTable = measureDist(im_roi, "Junctional Zone",id,cond);
                        % resultsTable = [resultsTable; tempTable];
                        figure(1)
                        delete(rp);
                        rp = plot(roi,'FaceColor',"b",'FaceAlpha',0.5);
                    end
                elseif inLabyrinth
                    if l == n_roi
                        delete(rp);
                        continue
                    else
                        %Extract data
                        im_roi = im(rand_i:rand_i2,rand_j:rand_j2,:);

                        %Diplay region of image
                        figure;
                        imshow(im_roi);
                        title(['Labyrinth Zone ',num2str(l+1)]);

                        %Verify the region matches the label
                        prompt = "Does this region match the label?\n" +...
                            "If yes, input any value. If no, leave \n" +...
                            "blank. Press enter to respond.";
                        txt = input(prompt,"s");
                        if isempty(txt)
                            delete(rp);
                            continue; 
                        end

                        %If it looks good, add to the list and measure!
                        l = l + 1;
                        P = [P; rand_j, rand_i];
                        % tempTable = measureDist(im_roi, "Labyrinth Zone",id,cond);
                        % resultsTable = [resultsTable; tempTable];
                        figure(1)
                        delete(rp);
                        rp = plot(roi,'FaceColor',"g",'FaceAlpha',0.5);
                    end
                elseif inChorion
                    if c == n_roi
                        delete(rp);
                        continue
                    else
                        %Extract data
                        im_roi = im(rand_i:rand_i2,rand_j:rand_j2,:);

                        %Diplay region of image
                        figure;
                        imshow(im_roi);
                        title(['Chorionic Plate ',num2str(c+1)]);

                        %Verify the region matches the label
                        prompt = "Does this region match the label?\n" +...
                            "If yes, input any value. If no, leave \n" +...
                            "blank. Press enter to respond.";
                        txt = input(prompt,"s");
                        if isempty(txt)
                           delete(rp);
                           continue; 
                        end

                        %If it looks good, add to the list and measure!
                        c = c + 1;
                        P = [P; rand_j, rand_i];
                        % tempTable = measureDist(im_roi, "Chorionic Plate",id,cond);                
                        % resultsTable = [resultsTable; tempTable];
                        figure(1)
                        delete(rp);
                        rp = plot(roi,'FaceColor',"y",'FaceAlpha',0.5);
                    end
                else
                    %If the ROI doesn't fit completely in any of the regions 
                    delete(rp);
                    continue            
                end
    
            else
                 %If not, delete the box and try another random point
                 delete(rp);
            end
           
        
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

    j = 0; %number of ROIs in junctional zone
    l = 0; %number of ROIs in labyrinth zone
    c = 0; %number of ROIs in the chorionic plate

    for p = 1:N_rois

        %Randomly select an x and y dimension
        rand_i = P(p,2);
        rand_j = P(p,1);

        %Add the length of the roi in x and y dimensions to get coordinates
        rand_i2 = round(rand_i + ry - 1);
        rand_j2 = round(rand_j + rx - 1);

        %Optional: plot to check position
        roi = polyshape([rand_j,rand_j2,rand_j2, rand_j],[rand_i,rand_i,rand_i2,rand_i2]);

        % inJunctional = areaCheck(junctional_roi,roi);
        % inLabyrinth = checkROI(rand_j,rand_j2,rand_i,rand_i2,labyrinth_roi);
        % inChorion = areaCheck(chorion_roi,roi);
        inJunctional = checkROI(rand_j,rand_j2,rand_i,rand_i2,junctional_roi);
        inLabyrinth = checkROI(rand_j,rand_j2,rand_i,rand_i2,labyrinth_roi);
        inChorion = checkROI(rand_j,rand_j2,rand_i,rand_i2,chorion_roi);
        %Only display and measure the ROI if there are not enough ROIs
        %for that region yet. If not, remove the R OI and continue.

        %Extract data
        im_roi = im(rand_i:rand_i2,rand_j:rand_j2,:);
        if inJunctional
            j=j+1;
            %Plot box
            figure(1)
            rp = plot(roi,'FaceColor',"b",'FaceAlpha',0.5);

            %Measure and record data
            tempTable = measureDist(im_roi,"Junctional Zone",j,id,cond,...
                px,py);
            resultsTable = [resultsTable; tempTable];
        elseif inLabyrinth
            l=l+1;
            %Plot box
            figure(1)
            rp = plot(roi,'FaceColor',"g",'FaceAlpha',0.5);

            %Measure and record data
            tempTable = measureDist(im_roi, "Labyrinth Zone",l,id,cond,...
                px,py);
            resultsTable = [resultsTable; tempTable];
        elseif inChorion
            c=c+1;
            %Plot box
            figure(1)
            rp = plot(roi,'FaceColor',"y",'FaceAlpha',0.5);

            %Measure and record data
            tempTable = measureDist(im_roi, "Chorionic Plate",c,id,cond,...
                px,py);                
            resultsTable = [resultsTable; tempTable];
        else
            fprintf('ERROR');
        end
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
region_order = {'Junctional Zone', 'Labyrinth Zone', 'Chorionic Plate'};
type_order = {'Control','RUPP'};
% bigTable.Type = categorical(bigTable.Type,type_order);
% bigTable.Region = categorical(bigTable.Region,region_order);
% bigTable.Measurement = bigTable.Measurement * px;

%Plot average measurement from table
% figure; 
% boxchart(bigTable.Region,bigTable.Measurement,'GroupByColor',bigTable.Type);
% legend;
% ylabel('Nuclei Diameter (\mum)');


%After all 5 regions of data have been collected, compute average.
% c_avg = sum(P,'all')/(rx*ry*n_roi);

function [isIn] = checkROI(x1,x2,y1,y2,polyShape)
    %Function checking whether a box with specified coordinates is in the
    %specificed polygon.
    c1 = inpolygon(x1,y1,polyShape.Vertices(:,1),polyShape.Vertices(:,2));
    c2 = inpolygon(x2,y1,polyShape.Vertices(:,1),polyShape.Vertices(:,2));
    c3 = inpolygon(x1,y2,polyShape.Vertices(:,1),polyShape.Vertices(:,2));
    c4 = inpolygon(x2,y2,polyShape.Vertices(:,1),polyShape.Vertices(:,2));
    
    if c1 && c2 && c3 && c4
        isIn = true;
    else
        isIn = false;
    end
end

function [isIn] = areaCheck(polySeg,polyROI)
    polyInt = intersect(polySeg,polyROI);
    if area(polyInt) > area(polyROI)*0.5
        isIn = true;
    else
        isIn = false;
    end
end

function [ind] = find_index(arr,val)
    [~,ind] = min(abs(arr-val));
end

function [distTable] = measureDist(imData, region, n, id, cond, dx, dy)
    Measurement = [];
    Number = [];
    Region = strings(0);
    ID = strings(0);
    Type = strings(0);

    title_str = strcat(region,' ',num2str(n));

    %Diplay region of image
    figure;
    imshow(imData);
    title(title_str);

    %Save clean image
    save_str = strcat(id,'_',title_str,'.png');
    saveas(gcf,save_str);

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
end

function [distTable] = measureFft(imData, region, id, cond)
    
    ShowROIs = true;

    %Function to begin measuring lines on the specified image
    %The number of pixes in one dimension
    dy = size(imData,1);
    dx = size(imData,2);
    %Spatial sampling frequency
    fs=1/0.22;
    %Spatial vector
    sy = 0:(1/fs):((dy-1)/fs);
    sx = 0:(1/fs):((dx-1)/fs);
    G = rgb2gray(imData);

    %Generate fourier transform
    F = fft2(G);
    F_shift = fftshift(F);
    %frequency vector
    fy = (0:dy-1)*(fs/dy);
    fx = (0:dx-1)*(fs/dx);
    %Centered frequency vector
    fyshift = (-dy/2:dy/2-1)*fs/dy;
    fxshift = (-dx/2:dx/2-1)*fs/dx;

    % %Compute padded example
    % %The number of pixels to pad
    % d_pad = d*10;
    % %New spatial vector
    % s_pad = 0:(1/fs):((d_pad-1)/fs);
    % %Pad array
    % Gpad = padarray(G,[d_pad,d_pad],0,'both');
    % %Fourier transform
    % Fpad = fft2(Gpad);
    % %Compute axes
    % f_pad = (0:d_pad-1)*(fs/d_pad);
    % fshift_pad = (-d_pad/2:d_pad/2-1)*fs/d_pad;
    % 
    % %Compute zero padded box of same size to negate effects of zero padding
    % B = ones(d).*double(max(G,[],'all'));
    % Bpad = padarray(B,[d_pad,d_pad],0,'both');
    % FBpad = fft2(Bpad);
    % Fdiff = Fpad - FBpad;

    if ShowROIs
        %Show original
        figure;  
        imagesc(sx,sy,G);
        colormap gray
        axis image
        xlabel('(\mum)');
        ylabel('(\mum)');

        figure;
        imagesc(fxshift,fyshift,abs(F_shift)); 
        clim([0 max(abs(F),[],'all')/100]);
        xlabel('Spatial Frequency (\mum^{-1})');
        ylabel('Spatial Frequency (\mum^{-1})');
        
        % %Show padded
        % figure; 
        % imagesc(s_pad,s_pad,Gpad);
        % colormap gray
        % xlabel('(\mum)');
        % ylabel('(\mum)');
        % 
        % figure;
        % imagesc(fshift_pad,fshift_pad,fftshift(abs(Fpad))); 
        % clim([0 max(abs(Fpad),[],'all')/100]);
        % xlabel('Spatial Frequency (\mum^{-1})');
        % ylabel('Spatial Frequency (\mum^{-1})');
        % 
        % %Show padded box
        % figure; 
        % imagesc(s_pad,s_pad,Bpad);
        % colormap gray
        % xlabel('(\mum)');
        % ylabel('(\mum)');
        % 
        % figure;
        % imagesc(fshift_pad,fshift_pad,fftshift(abs(FBpad))); 
        % clim([0 max(abs(FBpad),[],'all')/1000]);
        % xlabel('Spatial Frequency (\mum^{-1})');
        % ylabel('Spatial Frequency (\mum^{-1})');
        % 
        % %Plot difference of spectra
        % figure;
        % imagesc(s_pad,s_pad,ifft2(Fdiff));
        % colormap gray
        % xlabel('(\mum)');
        % ylabel('(\mum)');
        % 
        % figure; 
        % imagesc(fshift_pad,fshift_pad,fftshift(abs(Fdiff))); 
        % clim([0 max(abs(FBpad),[],'all')/1000]);
        % xlabel('Spatial Frequency (\mum^{-1})');
        % ylabel('Spatial Frequency (\mum^{-1})');

    end

    %Minimum scatterer diameter
    d_min = 20;
    d_max = 30;
    %Index of corresponding spatial frequency
    ix_min = find_index(fx,1/d_min);
    iy_min = find_index(fy,1/d_min);
    ix_max = find_index(fx,1/d_max);
    iy_max = find_index(fy,1/d_max);
    %[~,ind] = min(abs(f-1/a_min));
    
    %Plot range of fourier transform within the corresponding frequency
    fx_range = fx(ix_max:ix_min);
    fy_range = fy(iy_max:iy_min);
    F_range = fft_freq_avg(F,ix_min,ix_max);
    % F1_range = abs(F(1,2:ind)); %Horizontal axis
    % F2_range = abs(F(2:ind,1)); %Vertical axis
    %Excluding the DC value represented at frequency = 0 (index = 1),
    ind_max = islocalmax(F_range);
    

    %Calculate local maxima within this range to identify key sizes

    %Remove local max if it is below a threshold
    %thresh = abs(F(1,1))*0.01
    % for i = 1:length(ind_max)
    %     if ~ind_max(i)
    %         continue
    %     else
    %         if F_range(i) < thresh
    %             ind_max(i) = 0;
    %         end
    %     end
    % end

    % %Calculate local maxima within this range to identify key sizes
    % ind_max1 = islocalmax(F1_range);
    % 
    % %Remove local max if it is below a threshold
    % thresh = abs(F(1,1))*0.01;
    % for i = 1:length(ind_max1)
    %     if ~ind_max1(i)
    %         continue
    %     else
    %         if F1_range(i) < thresh
    %             ind_max1(i) = 0;
    %         end
    %     end
    % end

    % %Calculate local maxima within this range to identify key sizes
    % ind_max2 = islocalmax(F2_range);
    % %Remove local max if it is below a threshold
    % thresh = abs(F(1,1))*0.01;
    % for i = 1:length(ind_max2)
    %     if ~ind_max2(i)
    %         continue
    %     else
    %         if F2_range(i) < thresh
    %             ind_max2(i) = 0;
    %         end
    %     end
    % end
    % 
    % 
    % %Average value of local maxima
    % val = mean([f_range(ind_max1).^-1, f_range(ind_max2).^-1])
    val = mean(fx_range(ind_max).^-1);

    if ShowROIs
        % figure;
        % plot(f_range,20*log10(F_range/F(1,1)));
        % title('Normalized Frequency Average');
        % xlabel('Spatial Frequency (\mum^{-1})');
        % ylabel('Power (db)')
        % 
        % figure;
        % plot(f_range,20*log10(F_range/F(1,1)).*f_range);
        % title('Normalized Frequency Average');
        % xlabel('Spatial Frequency (\mum^{-1})');
        % ylabel('Power * Spatial Frequency (db/\mum)')
        % % 
        figure;
        plot(fx_range,F_range);
        hold on
        plot(fx_range(ind_max),F_range(ind_max),'r*');
        title('Spatial Frequency Average');
        xlabel('Spatial Frequency (\mum^{-1})');
        ylabel('Average Amplitude of 2D Fourier Transform')
                
        
        figure;
        plot(fx_range.^-1,F_range);
        hold on
        plot(fx_range(ind_max).^-1,F_range(ind_max),'r*');
        set(gca,'XDir','reverse');
        title('Spatial Frequency Average');
        xlabel('Spatial Wavelength (\mum)');
        ylabel('Average Amplitude of 2D Fourier Transform')
    
    
        % figure;
        % plot(f_range,F1_range);
        % hold on
        % plot(f_range(ind_max1),F1_range(ind_max1),'r*');
        % title('Horizontal Axis');
        % 
        % figure;
        % plot(f_range,F2_range);
        % hold on
        % plot(f_range(ind_max2),F2_range(ind_max2),'r*');
        % title('Vertical Axis');
    end

    % w_max = 40;
    % w_min = 10;
    % w_bin = 5;
    % bin_res = group_bins(F_range,f_range,w_max,w_min,w_bin);
    % 
    % bins = categorical({'40-35','35-30','30-25','25-20','20-15','15-10'}...
    %     ,{'40-35','35-30','30-25','25-20','20-15','15-10'});
    % figure;
    % bar(bins,bin_res);
    % xlabel('Wavelength Range (\mum)');
    % ylabel('Number of Peaks');
    % title('Peaks per wavelength bin');
    %clim([0 max(abs(F),[],'all')/100])
    %Initialize a list of lines
    % Bin_40x35 = [];
    % Bin_35x30 = [];
    % Bin_30x25 = [];
    % Bin_25x20 = [];
    % Bin_20x15 = [];
    % Bin_15x10 = [];
    % Peaks = [];
    % Bin = [];
    Measurement = [];
    Region = strings(0);
    ID = strings(0);
    Type = strings(0);
    % %Initialize boolean to draw lines
    % drawLine = true;
    % 
    % while drawLine
    %     L = drawline;
    %     prompt = "To draw another line, leave prompt blank. To stop\n" +...
    %         "drawing lines, input any key into the prompt. Once you\n" +...
    %         "have decided your answer to the prompt, press enter to\n" +...
    %         "respond and record the value of the current line.";
    %     txt = input(prompt,"s");
    %         dist = norm(L.Position(1,:) - L.Position(2,:));
            %Measurement = [Measurement; dist];
            Measurement = [Measurement; val];
    % for b = 1:length(bin_res)
            % Bin_40x35 = [Bin_40x35; bin_res(1)];
            % Bin_35x30 = [Bin_35x30; bin_res(2)];
            % Bin_30x25 = [Bin_30x25; bin_res(3)];
            % Bin_25x20 = [Bin_25x20; bin_res(4)];
            % Bin_20x15 = [Bin_20x15; bin_res(5)];
            % Bin_15x10 = [Bin_15x10; bin_res(6)];
            % Bin = [Bin; strcat(num2str(w_max-w_bin*(b-1)),'-',...
            %     num2str(w_max-w_bin*b))];
            % Peaks = [Peaks; bin_res(b)];
            Region = [Region; region];
            ID = [ID; id];
            Type = [Type; cond];
    % end
    %     if isempty(txt)
    % 
    %     else
    %         drawLine = false;
    %     end
    % end
    % 
    distTable = table(ID, Type, Region, Measurement);
    % distTable = table(ID, Type, Region, Bin_40x35,Bin_35x30,Bin_30x25,...
    %     Bin_25x20,Bin_20x15,Bin_15x10);
    % distTable = table(ID, Type, Region, Bin, Peaks);
end

function [freq_avg] = fft_freq_avg(FT,f_max,f_min)
%Find all of the coordinates associated with a particular spatial frequency
%and average them.
%FT = fourier transform. For image im: FT = fft2(im)
%i_max is the index of the maximum frequency wanted to analyze. For
%frequency vector f and frequency f_max:  [~,i_max] = min(abs(f-f_max));
    %initialize result
    freq_avg = zeros(1,f_max-f_min+1);
    
    %Loop through all the relevant frequencies (except for the DC value at 0)
    %to generate the result vector
    %Only need one side since the fourier transform is symmetric!
    for i = f_min:f_max
        f_sum = sum(abs(FT(i,1:i)));
        f_sum = f_sum + sum(abs(FT(1:i-1,i)));
        f_count = 2*i - 1;
        freq_avg(i-f_min+1) = f_sum/f_count;
    end
end

function [bins] = group_bins(F_range,f_range,w_max,w_min,w_step)
%Group frequency average results into bins
%For each range of bins
%Sum the peaks within that range

    %Find peaks in desired range
    ind_max = islocalmax(F_range);
    %Define the number of bins based on step sizes and range
    N_steps = round(w_max - w_min)/w_step;
    bins = zeros(1,N_steps);
    %initialize low index
    i_low = find_index(f_range,1/w_max)
    1/f_range(i_low)
    for i = 1:N_steps
        %Find high index
        w_i = w_max - i*w_step;
        i_high = find_index(f_range,1/w_i)
        1/f_range(i_high)
        %Include maxima less than or equal to the max value and greater
        %than the lower value
        bins(i) = sum(ind_max(i_low:i_high-1));
        %Replace low index with old high index for next iteration
        i_low = i_high;
    end

end


