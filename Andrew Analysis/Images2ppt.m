
%Code that imports QUS images to powerpoint slide automatically

%Import the corresponding images from all the cases
photo_folder = '2023-07-21_Bmode_with_QUS_Overlay';
%photo_folder = '2023-07-21_Bmode_with_Zone_Overlay';

% params = {'HK-alpha','log10(HK-k)','Naka-m','log10(Naka-Omega)',...
%     'SS','I0','MBF','ESD','EAC','Burr-b','Burr-lambda'}

params = {'ESD'}

%photo_prefix = 'bmode_with_zone_overlay_';
photo_prefix = 'bmode_with_qus_overlay_';

import mlreportgen.ppt.*
file_dir = 'C:\Users\andre\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
%ppt_file = [date_str,'_RUPP.pptx'];
%ppt_file = [date_str,'_Control.pptx'];
ppt_file = [date_str,'_ESD.pptx'];
ppt_dir = [file_dir,'\',ppt_file];
temp_dir = [file_dir,'\qus_template.potx'];
slides = Presentation(ppt_file);       % use pp just opened as new master
slides.OutputPath = ppt_dir;    % where to place new Presentation
slides.TemplatePath = temp_dir;  %Where to get the template

%For each parameter
%Add a new slide

D = [18]; %Gestational Days
%A = [34,44,46,56,57]; %RUPP Animals
%A = [36,37,43,58]; %Control Animals
A = [34,36,37,43,44,46];
P = [1:6]; %Placentas

for d = 1:length(D)

    for parameter = params
            
        %Extract parameter name as a string
        param_str = char(parameter)
    
        %Create photo file name
        photo_fname = strcat(photo_prefix,param_str,'.png')

        %Create a new slide for each parameter for every gestational day
        slide = add(slides,'QUS_Images');
    
        for a = 1:length(A)

            data_id = strcat('RTG',num2str(A(a)),'_',...
                num2str(D(d)));
            
            %Add the name for each animal as a title
            replace(slide,slide.Children(1,(a-1)*7+1).Name,data_id)

            for p = 1:length(P)

                image_dir = strcat(file_dir,'\RTG',num2str(A(a)),...
                    '\GD',num2str(D(d)),'\P',num2str(P(p)),...
                    '\',photo_folder)
                
                %Skip if the placenta directory doesn't exist
                if ~exist(image_dir,'dir')
                    continue
                else
                    cd(image_dir);
                end

                %Otherwise import the corresponding photo
                replace(slide,slide.Children(1,(a-1)*7+1+p).Name,...
                    Picture(strcat(image_dir,'\',photo_fname)));               
                
            end
            
        end
        
    end
    
end

close(slides);