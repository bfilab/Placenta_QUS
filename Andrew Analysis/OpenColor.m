% Feb. 8, 2010.
% A. Needles
% Copyright VisualSonics 1999-2010
% A function to open RAW files from data export on the Vevo 2100
% and read selected parameters


function [Rawdata, WidthAxis, DepthAxis] = OpenColor(fnameBase, iframe)

% Set up file names
ModeName = '.color';
fname = [fnameBase ModeName];
fnameXml = [fnameBase '.xml'];

% Parse the XML parameter file - DO NOT CHANGE
param = VsiParseXml(fnameXml, ModeName);
samples = param.BmodeNumSamples;
%FocalZones = param.BmodeNumFocalZones;
lines = param.BmodeNumLines;
DepthOffset = param.BmodeDepthOffset; %mm
Depth =  param.BmodeDepth; %mm
Width =  param.BmodeWidth; %mm
%Quad2x = param.BmodeQuad2x;
%fs = param.BmodeRxFrequency; %Hz
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% This is to strip the header data in the files - DO NOT CHANGE
size = 1; % 4 bytes
file_header = 40; % 40bytes
line_header = 0; % 4bytes
frame_header = 56; % bytes  
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            
fid = fopen(fname,'r');

DepthAxis = [DepthOffset:(Depth-DepthOffset)/(samples-1):Depth];
WidthAxis = [0:Width/(lines-1):Width];

BmodeDepth =  param.BmodeDepth; %mm
BmodeWidth =  param.BmodeWidth; %mm
     
% Initialize data
Rawdata = zeros(samples, lines);


header = file_header + frame_header*iframe + (size*samples*lines + lines*line_header)*(iframe-1);
for i=1:lines
    fseek(fid, header + (size*samples + line_header)*(i-1),-1);
    fseek(fid, line_header, 'cof');
    [Rawdata(:,i),count]=fread(fid, samples, 'uchar');
end
fclose(fid);