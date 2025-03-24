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

 main_dir = 'I:\Andrew Markel\Ultrasound Data';
%main_dir = 'C:\Users\amarkel\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
cd(main_dir);
folders = ["RTG80_GD18_P1","RTG80_GD18_P3","RTG80_GD18_P4","RTG81_GD18_P2","RTG81_GD18_P3"]; %Create list of folders

new_table = table; %Start a new table to compile data

for i = 1:length(folders)
    cd(main_dir);
    this_id = folders(i); %Find animal ID
    cd(this_id); %Go to folder
    rf_files = dir("ag_RTG*"); %Find RF data file
    qus_files = dir("ag_qus*"); %Find RF data file
    if isempty(rf_files)
        cd(main_dir);
        continue;
    else
        fid = rf_files(1).name; %If there's a file, grab the name
        qus_fid = qus_files(1).name; %Find RF data file
        csv_file = dir('RTG*.csv'); %Find csv files with QUS data
        csv_id = csv_file(1).name; %Extract table
        placenta.sample_ellipse(this_id,fid,qus_fid,frame,Nframes,Nsamp,csv_id,...
            qus_params,NewAnnotation); %Ellipse computation
        cd(main_dir);
    end
end

