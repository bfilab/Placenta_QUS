%Load and display images with ROIs

%Define source directory of images and go to that folder
im_dir = 'C:\Users\acm4005\Box\Dabin So RPE\Zeiss Slide Scanner\08_08_2023 Placenta H&E\PNG';
cd(im_dir)

%Run through all the PNGs or define a list of desired PNGs
%pngs = dir('*.png');
pngs = dir()

%Define save folder
f_dir = 'Overlay';
mkdir(f_dir);

for p = 1:length(pngs)
    im = pngs(p).name;

    %Save the name for later 
    id = im(1:end-4);
    mat_id = strcat(id,'.mat');
    
    %Read and display histology image
    P = imread(im);
    figure('Name',id,'NumberTitle','off')
    imshow(P);

    %Load matlab
    load(mat_id);

    %Plot labyrinth ROI
    l_poly = seg_zones.l_roi.Position;
    placenta.plot_roi_color(gca,l_poly,'w');

    %Generate and plot placenta ROI
    j_poly = seg_zones.j_roi.Position;
    l_pshape = polyshape(l_poly);
    j_pshape = polyshape(j_poly);
    p_pshape = union(l_pshape,j_pshape);
    p_roi = drawpolygon('Position',p_pshape.Vertices,'Visible','off');
    p_poly = p_roi.Position;
    placenta.plot_roi_color(gca,p_poly,'r');

    %Save overlaid image
    save_id = strcat(f_dir,'\',id,'-overlay.png');
    saveas(gcf,save_id);
end