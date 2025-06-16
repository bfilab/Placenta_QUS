 %Andrew Track Layers
%Track QUS parameter values across different tissue layers segmented using 
%6/12/25

NewAnnotation = true;
frame = 1; %Frame for B mode data annotation
Nframes = 1; %Number of frames of data to track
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

 main_dir = 'D:\Andrew\Ex vivo placenta';
%main_dir = 'C:\Users\amarkel\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
cd(main_dir);
placentas = {dir('*_F')};
%placentas = {dir('P1*'),dir('P2*'),dir('P5*'),dir('N6*'),dir('N7*'),dir('N8*')};

new_table = table; %Start a new table to compile data

for p = 1:length(placentas)
    cotyledons = placentas{p};
    for c = 1:length(cotyledons)
        cd(main_dir);
        this_id = cotyledons(c).name; %Find animal ID
        cd(this_id); %Go to folder
        rf_files = dir("*_RF.mat"); %Find RF data file
        qus_files = dir("qus_results*"); %Find qus data file
        if isempty(rf_files)
            cd(main_dir);
            continue;
        else
            fid = rf_files(1).name; %If there's a file, grab the name
            qus_fid = qus_files(1).name; %Find RF data file
            csv_file = dir('2025-06-12.csv'); %Find csv files with QUS data
            csv_id = csv_file(1).name; %Extract table
            placenta.sample_layers(this_id,fid,qus_fid,frame,Nframes,Nsamp,csv_id,...
                qus_params,NewAnnotation); %Ellipse computation
            cd(main_dir);
        end
    end
end

