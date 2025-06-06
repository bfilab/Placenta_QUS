%Andrew Markel
%2/28/2023
%Run QUS code to process placenta data
 
clear all

%Runtime variables
frames = [1:105];
frame = 1;
Nframes = length(frames);
ProcessIQ = true;
Segment = false;
ProcessQUS = false; 
Burr = false;
OverlayQUS = false;
BinaryESD = false;
Compile = false;
Morphology = false;


%Go to folder where IQ data is
data_dir = 'D:\Andrew\Ex vivo placenta';
cd(data_dir); 
placentas = {dir('P2_C3*'),dir('P2_C4*'),dir('P2_C5*'),dir('P2_C6*')};
%placentas = {dir('P1*'),dir('N5*'),dir('N6*'),dir('N7*'),dir('N8*')};

%Initialize cell arrays
%date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
%qus_fid = [convertCharsToStrings(['qus_results_',date_str])];
qus_fid = ["qus_results_2025-04-22.mat","qus_results_2025-05-15_001.mat"];
qus_fid_array = qus_fid;

%Counter for number of id's
count = 0

for p = 1:length(placentas)
    cotyledons = placentas{p};
    for c = 1:length(cotyledons)
        id = cotyledons(c).name
        placenta_dir = strcat(data_dir,'\',id) ;
        
        if ~exist(placenta_dir,'dir')
            %Skip this directory if it doesn't exist
            continue
        else
            %Go to the directory if it does
            cd(placenta_dir)
            
            %Count and ID the sample
            count = count + 1
            fid = strcat(id,'_RF.mat');
            
            if ProcessIQ
                %Compile RF data and save name of .mat file
                try
                    placenta.iq2rf(id,Nframes);
                 catch
                     continue;
                 end
            end
            
            if Segment
                %Segment frame 1
                placenta.segment_placenta_frames(fid,frames);
                %seg = placenta.segment_placenta_frames(fid,frame);
            end
            
            if ProcessQUS
                %Run the QUS
                if Burr
                    placenta.qus_processing_Burr(fid,frames,qus_fid);
                else
                     try
                         placenta.qus_processing(fid,frames,qus_fid);
                     catch
                         continue;
                     end
                end
                
            end
    
            if OverlayQUS
                for f = frames
                    placenta.plot_bmode_qus_overlay(18,qus_fid,f);
                end
            end        
        
            %Add to cell array index
            fid_cell_array(count) = {strcat(placenta_dir,"\",fid)};
            id_cell_array(count) = {id};
        end
    end
end


%Compile the results
if Compile
    cd(data_dir);
    placenta.compile_qus_results(qus_fid_array,fid_cell_array,id_cell_array,frame);
end

if Morphology
    cd(data_dir);
    compile_roi_morphology(qus_fid_array,fid_cell_array,id_cell_array,frame);
end
%Save cell arrays?