%Compile spreadsheets

main_dir = 'D:\Andrew\Ex vivo placenta';
cd(main_dir);
folders = dir('*_C*'); %Find all RTG folders
new_table = table; %Start a new table to compile data

for i = 1:length(folders)
    this_id = folders(i).name; %Find animal ID
    main_dir = cd(this_id); %Go to folder and save current directory
    csv_file = dir('*_Line_QUS.csv'); %Find csv files with QUS data
    this_table = readtable(csv_file(1).name); %Extract table
    this_table.ID(:) = {this_id}; %Ensure the correct ID
    new_table = [new_table; this_table]; %Add to compiled table
    cd(main_dir);
end

save_str = strcat(char(datetime(datetime,'Format','yyyy-MM-dd')),...
    '-all-layers.csv');
writetable(new_table,save_str); %Save compiled table