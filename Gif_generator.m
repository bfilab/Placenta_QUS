%%Compile QUS images into gifs

%Matrix of parameter names


data_dir = 'C:\Users\acm4005\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
gif_dir = ['C:\Users\acm4005\Box\WCM_Tulane_Shared_Folder\Preeclampsia '...
    'Model\GIFs\With Lines'];

if ~exist(gif_dir)
    mkdir(gif_dir);
end

for parameter = {'HK-alpha'...
    'HK-k','Naka-m','log10(Naka-Omega)','SS','I0','MBF','ESD','EAC'}
        
    
    %Extract parameter name as a string
    param_str = char(parameter)
    
    %Set up gif file writing
    cd(gif_dir);
    param_gif = strcat(param_str,'.gif');
    
    for day = [14,16,18]
        
        for animal = [11,34,36,37,43,44]
            
            for placenta = 1:6
                data_id = strcat('RTG',num2str(animal*10+placenta),'\_',...
                    num2str(day));
                image_dir = strcat(data_dir,'\RTG',num2str(animal),...
                    '\GD',num2str(day),'\P',num2str(placenta),...
                    '\Line_Bmode_with_QUS_Overlay');
                
                if ~exist(image_dir,'dir')
                    continue
                else
                    cd(image_dir);
                end
                
                %Append image to gif
                im = strcat('bmode_with_qus_overlay_',param_str,'.fig');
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