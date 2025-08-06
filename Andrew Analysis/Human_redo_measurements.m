%Edit and add lines to ROI

%Define image data
image_dir = "D:\Andrew\Human Placenta Histology";
%id_list = ["RTG34-2","RTG36-9","RTG37-7","RTG43-2",...
%     "RTG44-3","RTG46-4","RTG56-3","RTG57-2","RTG58-2"];
%id_list = ["N5_C2","N5_C3","N6_C3","N7_C2","N7_C3","N8_C3","P1_C3","P1_C4","P1_C6"];
id_list = dir('*_C*');
%cond = "Control";
n_id = length(id_list);

%Pixel dimensions
dx = 0.220; %microns/pixel
dy = 0.220; %microns/pixel

%Read in table contRTG34-1aining information on each animal's condition
cd(image_dir)
%cond_table = readtable('sample_list.csv');
date_str = string(datetime(datetime,'Format','yyyy-MM-dd'));
save_suffix = '_villi_final';

for i = 1:n_id
    %Go to folder of id
    id = id_list(i).name;
    id_dir = strcat(image_dir,"\",id);
    cd(id_dir);
    
    %Find all of the fig files
    figs = dir('*_lines.fig');

    %Determine mother's condition from table
    id_char = convertStringsToChars(id);
    %id_p = convertCharsToStrings(id_char(1:2));
    %cond = cond_table.Type{cond_table.ID == id_mom};
    if id_char(1) == 'P'
        cond = "Preeclamptic";
    else
        cond = "Normal";
    end


    %Initialize table variables
    Measurement = [];
    Number = [];
    Region = strings(0);
    ID = strings(0);
    Type = strings(0);

    for f = 1:length(figs)
        %Open the figure
        f_name = figs(f).name;
        this_fig = openfig(f_name);

        %Grab the axes to be able to identify all of the lines
        this_ax = gca;

        %Obtain info about the region and ROI number
        str_split = split(f_name,'_');
        fig_info = str_split{3};
        region = fig_info(1:end-1);
        n = fig_info(end);

        %Make any new lines or edits to the figure
        drawLine = true;
        while drawLine
            prompt = "Does image need more lines?\nIf yes, press " + ...
                "Enter to proceed to add more measurements.\n" + ... 
                "Otherwise, make any desired edits to the lines, " + ...
                "press any key, then Enter to finish with the image.";
            txt = input(prompt,"s");
    
            if ~isempty(txt)
                drawLine = false;
                continue;
            else
                drawline;
            end
        end

        %Compile the data from all the lines in the figure
        for c = 1:length(this_ax.Children)
            child = this_ax.Children(c);
            if strcmp(child.Type,'images.roi.line')
                dist = norm(child.Position(1,:)*dx-child.Position(2,:)*dy);
                %fprintf('%f\n',dist);
                Measurement = [Measurement; dist];
                Number = [Number; n];
                Region = [Region; region];
                ID = [ID; id];
                Type = [Type; cond];
            end
        end

        %Save new figure
        saveas(this_fig,f_name);
        close(this_fig);
    end
    
    %Save new table
    resultsTable = table(ID, Type, Region, Number, Measurement);
    table_save_name = strcat(date_str,'_',id,save_suffix,'.csv');
    writetable(resultsTable,table_save_name);
    close all
end