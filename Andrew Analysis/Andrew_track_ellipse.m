%Andrew Track Ellipse
%9/20/24

NewAnnotation = false;
frame = 1; %Frame for B mode data annotation
Nframes = 40; %Number of frames of data to track
Nsamp = 100; %Number of distances sampled from maternal to fetal side
qus_params = {'HKStructureParam',...
    'HKScattererClusteringParam',...
    'NakShapeParam',...
    'NakScaleFactor',...
    'SpectralSlope',...
    'Intercept',...
    'MidbandFit', ...
    'EffectiveScattererDiameter', ...
    'EffectiveAcousticConcentration', ...
    };

main_dir = 'D:\Andrew Markel\RUPP Model';
cd(main_dir);
folders = ["RTG58_GD18_P1"]; %Create list of folders

new_table = table; %Start a new table to compile data

for i = 1:length(folders)
    cd(main_dir);
    this_id = folders(i); %Find animal ID
    cd(this_id); %Go to folder
    rf_files = dir("ag_RTG*"); %Find RF data file
    if isempty(rf_files)
        cd(main_dir);
        continue;
    else
        fid = rf_files(1).name; %If there's a file, grab the name
        csv_file = dir('RTG*.csv'); %Find csv files with QUS data
        csv_id = csv_file(1).name; %Extract table
        placenta.sample_ellipse(this_id,fid,frame,Nframes,Nsamp,csv_id,...
            qus_params,NewAnnotation); %Ellipse computation
        cd(main_dir);
    end
end

