function [res_table] = segment_histology(im)
%Segment labyrinth and junctional zones in PNGs of histology slide scans.
% id : the animal-placenta ID number for the sample
% res_table : table of the resulting areas of the segmentations

%Naming convention for PNGs
% a = im(1:5);
% p = im(7);
% pid = strcat(num2str(a),'-',num2str(p),'.png');
% ploc = strcat(im_dir,'\',pid);
%ploc = strcat(id,'.png');

%Read and display histology image
P = imread(im);
imshow(P);

%Save the name for later 
id = im(1:end-4);
% id = strcat(a,p);
%Display name as title
title(id);

%Draw segmentation boundary around the placenta
p_manual = drawpolygon(gca,'Color','r');
%Draw segmentation boundary around the labyrinth
l_manual = drawpolygon(gca,'Color','k');

%Labyrinth zone is the area included in both p_roi and l_roi
%Find the intersection of the placenta roi and the labyrinth roi using
%Must convert to polyshapes to use intersect function
p_pshape = polyshape(p_manual.Position); 
l_pshape = polyshape(l_manual.Position);
l_pshape = intersect(l_pshape,p_pshape);

%Junctional zone is the area in p_roi that is not in l_roi
%Find which part of the placenta roi does not include the labyrinth,
j_pshape = xor(l_pshape,p_pshape);

%Save labyrinth and junctional zone rois as polygons instead of
%polyshapes to be consistent with the placenta roi datatype
seg_zones.p_roi = drawpolygon('Position',p_pshape.Vertices)
seg_zones.l_roi = drawpolygon('Position',l_pshape.Vertices)
seg_zones.j_roi = drawpolygon('Position',j_pshape.Vertices)

%Save seg zones to a mat file.
saveid = sprintf('%s.mat',id);
save(saveid, 'seg_zones');

%Convert polygons to masks to compute their area
lz_mask = poly2mask(l_pshape.Vertices(:,1)',l_pshape.Vertices(:,2)',size(P,1),size(P,2));
lz_sum = sum(lz_mask,'all');
jz_mask = poly2mask(j_pshape.Vertices(:,1)',j_pshape.Vertices(:,2)',size(P,1),size(P,2));
jz_sum = sum(jz_mask,'all');

%Create final table to output data
res_table = table;
res_table.Zone = {'Labyrinth';'Junctional'};
res_table.ID = {id; id};
res_table.Area = [lz_sum; jz_sum];
end