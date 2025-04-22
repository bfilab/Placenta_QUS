%Andrew Markel
%2/28/2023
%Run QUS code to process placenta data

clear all

%Runtime variables
frame = 1;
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
placentas = dir('N5*');

%Initialize cell arrays
date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
qus_fid = [convertCharsToStrings(['qus_results_',date_str,'.mat'])];
qus_fid_array = qus_fid;

%Counter for number of id's
count = 0

for p = 1:length(placentas)
    
    id = placentas(p).name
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
            placenta.iq2rf(id,105);
        end
        
        if Segment
            %Segment frame 1
            placenta.segment_placenta_frames(fid,frame);
            %seg = placenta.segment_placenta_frames(fid,frame);
        end
        
        if ProcessQUS
            %Run the QUS
            if Burr
                placenta.qus_processing_Burr(fid,frame,qus_fid);
            else
                placenta.qus_processing(fid,frame,qus_fid);
            end
            
        end
        
        if OverlayQUS
            placenta.plot_bmode_qus_overlay(day(d),qus_fid,frame);
        end
    
        if BinaryESD
            placenta.ESD_binary_bmode_overlay(qus_fid,frame);
        end
    
        %Add to cell array index
        fid_cell_array(count) = {strcat(placenta_dir,"\",fid)};
        id_cell_array(count) = {id};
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