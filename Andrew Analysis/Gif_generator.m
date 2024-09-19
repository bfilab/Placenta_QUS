%%Compile QUS images into gifs
Zones = true; %Indicate whether to use qus data with segmented zones

%Define directory to save files
%date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
date_str = '2023-07-21';
data_dir = 'C:\Users\acm4005\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
if Zones
    gif_dir = strcat(data_dir,'\GIFs\',date_str,'_Zones_QUS_GIFs');
else
    gif_dir = strcat(data_dir,'\GIFs\',date_str,'_QUS_GIFs');
end

if ~exist(gif_dir)
    mkdir(gif_dir);
end

%Matrix of parameter names
params = {'HK-alpha','log10(HK-k)','Naka-m','log10(Naka-Omega)',...
    'SS','I0','MBF','ESD','EAC','Burr-b','Burr-lambda'}


for parameter = params
    %
        
    
    %Extract parameter name as a string
    param_str = char(parameter)
    
    %Set up gif file writing
    cd(gif_dir);
    param_gif = strcat(param_str,'.gif');
    
    for day = [18] %[14,16,18]
        
        for animal = [56,57,58]
            
            for placenta = 1:6
                data_id = strcat('RTG',num2str(animal*10+placenta),'\_',...
                    num2str(day));

                if Zones
                    image_dir = strcat(data_dir,'\RTG',num2str(animal),...
                        '\GD',num2str(day),'\P',num2str(placenta),...
                        '\',date_str,'_Bmode_with_Zone_Overlay');
                else
                        image_dir = strcat(data_dir,'\RTG',num2str(animal),...
                        '\GD',num2str(day),'\P',num2str(placenta),...
                        '\',date_str,'_Bmode_with_QUS_Overlay');
                end
                
                if ~exist(image_dir,'dir')
                    
                    continue
                else
                    cd(image_dir);
                end
                
                %Append image to gif
                if Zones
                    im = strcat('bmode_with_zone_overlay_',param_str,'.fig');
                else
                    im = strcat('bmode_with_qus_overlay_',param_str,'.fig');
                end

                fig_im = openfig(im,'invisible');
                fig_im.Children(4).Title.String = data_id;
                title(data_id,'Interpreter','none');
                

                %Go to gif directory to append gif
                cd(gif_dir)
                exportgraphics(fig_im,param_gif,'Append',true);
                %close(fig_im)
            end
            
        end
        
    end
    
end