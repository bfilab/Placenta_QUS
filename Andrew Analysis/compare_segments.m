%Compare the size of different cross sections of placenta regions

%Pixel sizes in microns (1e-6 m)
px = 0.220;
py = 0.220;

%Go to image directory and account for samples and their conditions
image_dir = "D:\Andrew\Placenta Histology";
cd(image_dir);
cond_table = readtable('sample_list.csv');
id_list = dir('RTG*');

%initialize table and variables
Area = [];
Region = strings(0);
ID = strings(0);
Type = strings(0);

for i = 1:length(id_list)
    %Locate and load sample segments
    id = id_list(i).name;
    f_dir = strcat(image_dir,'\',id,'\',id,'_seg.mat');
    load(f_dir);

    %Find condition of animal
    id_char = convertStringsToChars(id);
    id_mom = convertCharsToStrings(id_char(1:5));
    cond = cond_table.Type{cond_table.ID == id_mom};

    %Add areas of each segment into the table
    aj = area(junctional_roi) * px * py * 1e-6; %(in mms squared)
    Area = [Area; aj];
    Region = [Region; "Junctional Zone"];
    ID = [ID; id];
    Type = [Type; cond];

    al = area(labyrinth_roi) * px * py * 1e-6; %(in mms squared)
    Area = [Area; al];
    Region = [Region; "Labyrinth Zone"];
    ID = [ID; id];
    Type = [Type; cond];

    ac = area(chorion_roi) * px * py * 1e-6; %(in mms squared)
    Area = [Area; ac];
    Region = [Region; "Chorionic Plate"];
    ID = [ID; id];
    Type = [Type; cond];

    ap = area(placenta_roi) * px * py * 1e-6; %(in mms squared)
    Area = [Area; ap];
    Region = [Region; "Whole Placenta"];
    ID = [ID; id];
    Type = [Type; cond];


    %Add areas of each segment into the table
    jp = aj/ap;
    Area = [Area; jp];
    Region = [Region; "Junctional/Placenta"];
    ID = [ID; id];
    Type = [Type; cond];

    lp = al/ap;
    Area = [Area; lp];
    Region = [Region; "Labyrinth/Placenta"];
    ID = [ID; id];
    Type = [Type; cond];

    jl = ac/ap;
    Area = [Area; jl];
    Region = [Region; "Chorion/Placenta"];
    ID = [ID; id];
    Type = [Type; cond];

    jl = aj/al;
    Area = [Area; jl];
    Region = [Region; "Junctional/Labyrinth"];
    ID = [ID; id];
    Type = [Type; cond];
end

full_t = table(ID,Type,Region,Area);
cd(image_dir);
date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
save_name = strcat(date_str,'_seg_stats.csv');
writetable(full_t,save_name);