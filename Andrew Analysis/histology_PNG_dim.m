%Extracting PNG dimensions from each sample and adding to the excel.

%Define source directory of images and go to that folder
im_dir = 'C:\Users\acm4005\Box\Dabin So RPE\Zeiss Slide Scanner\08_08_2023 Placenta H&E\PNG';
cd(im_dir)

%Run through all the PNGs or define a list of desired PNGs
pngs = dir('*.png');

%Create a table to refer back to later
full_tbl = table;

for p = 1:length(pngs)
    im = pngs(p).name;

    %Save the name for later 
    id = im(1:end-4);
    mat_id = strcat(id,'.mat');
    
    %Read and display histology image
    P = imread(im);

    %Input table values
    tbl = table;
    tbl.Animal = id;
    tbl.Pixel_Height = size(P,1);
    tbl.Pixel_Width = size(P,2);

    %Concatenate with old table
    full_tbl = [full_tbl; tbl];
end

%date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
date_str = '2023-08-15'
csv_save_fid = [date_str,'_png_dim.csv'];
writetable(full_tbl,csv_save_fid);
