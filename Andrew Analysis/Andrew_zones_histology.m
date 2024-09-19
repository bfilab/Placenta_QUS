%Segment and compile histology results

%Options for script
Segment = true;
Compile = true;

%Define source directory of images and go to that folder
im_dir = 'C:\Users\acm4005\Box\Dabin So RPE\Zeiss Slide Scanner\08_08_2023 Placenta H&E\PNG';
cd(im_dir)

if Compile
    %Initialize full results table
    full_res_table = table;
end

if Segment
    %Find all the PNG files and loop through them.
    pngs = dir('*.png');
    for p = 1:length(pngs)
        %Segment this png file
        this_res_table = placenta.segment_histology(pngs(p).name);
        if Compile
            full_res_table = [full_res_table; this_res_table];
        end
    end

end

if Compile
    date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
    csv_save_fid = [date_str,'_histology.csv'];
    writetable(full_res_table,csv_save_fid);
end