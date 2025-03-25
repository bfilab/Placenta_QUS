%Compile placenta histology tables

image_dir = "D:\Andrew\UMB 2025\Placenta Histology";
cd(image_dir);
%id_list = ["RTG34-1","RTG36-4","RTG37-6","RTG43-1","RTG44-2","RTG46-2",...
%    "RTG56-1","RTG57-1","RTG58-1"];
%id_list = ["RTG34-1","RTG36-4"];
id_list = dir('RTG*');
full_t = table;
csv_end ='_nucleus_dn_final.csv';

for i = 1:length(id_list)
    f_name = id_list(i).name;
    cd(f_name)
    f_dir = dir(strcat('*',csv_end));
    t = readtable(f_dir(1).name);
    full_t = [full_t; t];
    cd(image_dir);
end

date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
save_name = strcat(date_str,csv_end);
writetable(full_t,save_name);