 %Compile spreadsheets

main_dir = 'D:\Andrew\Human Placenta 3D Ultrasound';
cd(main_dir);
folders = dir('*_M'); %Find all RTG folders
new_table = table; %Start a new table to compile data

for i = 1:length(folders)
    this_id = folders(i).name; %Find animal ID
    cd(this_id); %Go to folder and save current directory
    csv_file = dir('2025-10-01.csv'); %Find csv files with QUS data
    if length(csv_file)~=0
        this_table = readtable(csv_file(1).name,'PreserveVariableNames',true); %Extract table
        this_table.ID(:) = {this_id}; %Ensure the correct ID
        new_table = [new_table; this_table]; %Add to compiled table
    end
    cd(main_dir);
end

save_str = strcat(char(datetime(datetime,'Format','yyyy-MM-dd')),...
    '.csv');
writetable(new_table,save_str); %Save compiled table