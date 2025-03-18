%Convert regions defined on 20X images to display on 4X images
clear all

%Define image data
image_dir = "D:\Andrew\Placenta Histology";
%id_list = ["RTG34-2","RTG36-9","RTG37-7","RTG43-2",...
%     "RTG44-3","RTG46-4","RTG56-3","RTG57-2","RTG58-2"];
id_list = ["RTG43-2"];
%id_list = ["RTG46-4"];
%cond = "Control";
n_id = length(id_list);

%Pixel dimensions for 20x image
dx20 = 0.220; %microns/pixel
dy20 = 0.220; %microns/pixel

%ROI dimensions for 20x image
rx20 = 200/dx20; %200 microns
ry20 = 200/dx20;

%Pixel dimensions for 4x image
dx4 = 0.879; %microns/pixel
dy4 = 0.879; %microns/pixel

%ROI dimensions for 4x image
rx4 = 200/dx4; %200 microns
ry4 = 200/dx4;

%Define colors
cj = hex2rgb("#E6AB24");
cl = hex2rgb("#009E73");
cc = hex2rgb("#8856A9");
%cc = hex2rgb("#AD6FD6");
% cc = [0,0,0];
% cl = [0.5,0.5,0.5];
% cj = [1,1,1];
% C1 = [1,1,1];
% CC = hex2rgb("#1f77b4");
% C0 = [0,0,0];
% cj = 0.5*C1 + 0.5*CC;
% cl = CC;
% cc = 0.5*C0 + 0.5*CC;

for i = 1:length(id_list)
    %Go to image directory
    id = id_list(i);
    id_dir = strcat(image_dir,"\",id);
    cd(id_dir);
    
    %Load segments
    seg_save_name = strcat(id,"_seg.mat");
    load(seg_save_name);

    %Load ROIs
    rois_save_name = strcat(id,'_rois_200um.mat');
    load(rois_save_name);
    
    %% 20X image
    %Load half of 20X image
    im_dir_20 = strcat(id_dir,"\",id,".tif");
    im_info_20 = imfinfo(im_dir_20);
    im_H_20 = im_info_20.Height;
    im_W_20 = im_info_20.Width;
    read_start = datetime;
    im_20 = imread(im_dir_20,"PixelRegion",{[1 im_H_20],[1 im_W_20/2]});
    read_end = datetime;
    read_time_20 = read_end - read_start
    im_m_20 = size(im_20,1);
    im_n_20 = size(im_20,2);

    %Display segments on 20X image
    seg_fig = figure;
    imshow(im_20);
    title(id);
    hold on
    plot(junctional_roi,'FaceColor',cj,'FaceAlpha',0.75);
    %plot(labyrinth_roi,'FaceColor',cl,'FaceAlpha',0.75);
    %plot(chorion_roi,'FaceColor',cc,'FaceAlpha',0.75,'LineWidth',1.0);
    hold off

    %Display ROIs on 20X image
    roi_fig = figure;
    imshow(im_20);
    title(id);
    hold on
    for p = 1:length(P)
        %Randomly select an x and y dimension
        j1_20 = P(p,2);
        i1_20 = P(p,1);

        %Add the length of the roi in x and y dimensions to get coordinates
        j2_20 = round(j1_20 + ry20 - 1);
        i2_20 = round(i1_20 + rx20 - 1);

        %Polyshape to plot positions
        roi = polyshape([i1_20,i2_20,i2_20,i1_20],[j1_20,j1_20,j2_20,j2_20]);

        %Check which segment the point lies within
        inJunctional = checkROI(i1_20,i2_20,j1_20,j2_20,junctional_roi);
        inLabyrinth = checkROI(i1_20,i2_20,j1_20,j2_20,labyrinth_roi);
        inChorion = checkROI(i1_20,i2_20,j1_20,j2_20,chorion_roi);

        if inJunctional
            %Plot box
            figure(roi_fig)
            rp = plot(roi,'FaceColor',cj,'FaceAlpha',1.0,'LineWidth',1.0);
            % figure(seg_fig)
            % rp = plot(roi,'FaceColor','k','FaceAlpha',1.0,'LineWidth',1.0);
            % p
            % break
        elseif inLabyrinth
            %Plot box
            figure(roi_fig)
            rp = plot(roi,'FaceColor',cl,'FaceAlpha',1.0,'LineWidth',1.0);
        elseif inChorion
            %Plot box
            figure(roi_fig)
            rp = plot(roi,'FaceColor',cc,'FaceAlpha',1.0,'LineWidth',1.0);
        else
            fprintf('ERROR');
        end

    end
    hold off

    % %% 4X image
    % %Load half of 4X image
    % im_dir_4 = strcat(id_dir,"\",id,"-4X.tif");
    % im_info_4 = imfinfo(im_dir_4);
    % im_H_4 = im_info_4.Height;
    % im_W_4 = im_info_4.Width;
    % read_start = datetime;
    % im_4 = imread(im_dir_4,"PixelRegion",{[1 im_H_4],[1 im_W_4/2]});
    % read_end = datetime;
    % read_time_4 = read_end - read_start
    % im_m_4 = size(im_4,1);
    % im_n_4 = size(im_4,2);
    % 
    % %Convert segments from 20X to 4X
    % V = junctional_roi.Vertices;
    % V(:,1) = V(:,1)*dx20/dx4;
    % V(:,2) = V(:,2)*dx20/dx4;
    % junctional_roi_4X = polyshape(V);
    % 
    % V = labyrinth_roi.Vertices;
    % V(:,1) = V(:,1)*dx20/dx4;
    % V(:,2) = V(:,2)*dx20/dx4;
    % labyrinth_roi_4X = polyshape(V);
    % 
    % V = chorion_roi.Vertices;
    % V(:,1) = V(:,1)*dx20/dx4;
    % V(:,2) = V(:,2)*dx20/dx4;
    % chorion_roi_4X = polyshape(V);
    % 
    % 
    % %Display segments on 4X image
    % seg_fig = figure;
    % imshow(im_4);
    % title(id);
    % hold on
    % plot(junctional_roi_4X,'FaceColor',cj);
    % plot(labyrinth_roi_4X,'FaceColor',cl);
    % plot(chorion_roi_4X,'FaceColor',cc);
    % hold off
    % 
    % %Display ROIs on 4X image
    % roi_fig = figure;
    % imshow(im_4);
    % title(id);
    % hold on
    % for p = 1:length(P)
    %     %Randomly select an x and y dimension
    %     j1_20 = P(p,2);
    %     i1_20 = P(p,1);
    % 
    %     %Add the length of the roi in x and y dimensions to get coordinates
    %     j2_20 = round(j1_20 + ry20 - 1);
    %     i2_20 = round(i1_20 + rx20 - 1);
    % 
    %     %Polyshape to plot positions
    %     roi = polyshape([i1_20,i2_20,i2_20,i1_20],[j1_20,j1_20,j2_20,j2_20]);
    % 
    %     %Check which segment the point lies within
    %     inJunctional = checkROI(i1_20,i2_20,j1_20,j2_20,junctional_roi);
    %     inLabyrinth = checkROI(i1_20,i2_20,j1_20,j2_20,labyrinth_roi);
    %     inChorion = checkROI(i1_20,i2_20,j1_20,j2_20,chorion_roi);
    % 
    %     if inJunctional
    %         %Plot box
    %         figure(roi_fig)
    %         rp = plot(roi,'FaceColor',cj,'FaceAlpha',0.5);
    %     elseif inLabyrinth
    %         %Plot box
    %         figure(roi_fig)
    %         rp = plot(roi,'FaceColor',cl,'FaceAlpha',0.5);
    %     elseif inChorion
    %         %Plot box
    %         figure(roi_fig)
    %         rp = plot(roi,'FaceColor',cc,'FaceAlpha',0.5);
    %     else
    %         fprintf('ERROR');
    %     end
    % 
    % end
    % hold off

end