%Circle fitting test
n = 1000;
Im = ones(1000);
ImX = linspace(5,15,n)
ImY = linspace(5,15,n)

im_fig = figure;
imagesc(ImX, ImY, Im);
A = drawpolyline; %draw the arc
D = drawline; %draw the radial direction
%Generate a vector describing the direction of the line from start to end
d_start = D.Position(1,:);
d_end = D.Position(2,:);
d_diff = d_end - d_start;
d_x = d_diff(1);
d_y = d_diff(2);

%Draw a new arc, moving every 10% of the line
X_arc = A.Position(:,1); Y_arc = A.Position(:,2);
%Convert to graph coordinates so that points can be fit with a circle
%if the vertical axis max is at the bottom, flip Y_arc coordinates
[Ymax_val, Ymax_i] = max(ImY);
[Ymin_val, Ymin_i] = min(ImY);
if Ymax_i>Ymin_i
    Y_arc_g = -Y_arc;
else
    Y_arc_g = Y_arc;
end
%if the horizontal axis max is at the left, flip X_arc coordinates
[Xmax_val, Xmax_i] = max(ImX);
[Xmin_val, Xmin_i] = min(ImX);
if Xmax_i<Xmin_i
    X_arc_g = -X_arc;
else
    X_arc_g = X_arc;
end
%Fit the points with a circle
[xc,yc,R_circ,a_circ] = Bucher.circfit(X_arc_g,Y_arc_g);
%Sample one angular revolution
th = linspace(0,2*pi,20)';
%Compute x and y coordinates of circle fit with trigonometry
X_circ_g = R_circ*cos(th)+xc; Y_circ_g = R_circ*sin(th)+yc;
%Convert to image coordinates to display on image
%if the vertical axis max is at the bottom, flip Y_arc coordinates
if Ymax_i>Ymin_i
    Y_circ = -Y_circ_g;
else
    Y_circ = Y_circ_g;
end
%if the horizontal axis max is at the left, flip X_arc coordinates
if Xmax_i<Xmin_i
    X_circ = -X_circ_g;
else
    X_circ = X_circ_g;
end

for i = 0:0.1:1
    %Move the original points by the desired shift along the radius
    X_shift = X_circ + d_x*i; Y_shift = Y_circ + d_y*i;
    %Draw on image
    A_i = drawpolyline('Position',[X_shift,Y_shift],'Color','b')
end

%Graphical sanity check!
%Convert to graph coordinates so that points can be fit with a circle
[X_g,Y_g] = im2graph(X_arc,Y_arc,Im);
%Plot manually drawn curve
plot_fig = figure;
plot(X_g,Y_g,'o');
hold on
%Fit the points with a circle
[xc,yc,Re,a] = Bucher.circfit(X_g,Y_g)
%Sample one angular revolution
th = linspace(0,2*pi,20)';
%Compute x and y coordinates of circle fit with trigonometry
xe = Re*cos(th)+xc; ye = Re*sin(th)+yc;
%Plot to confirm fit in graph coordinates
plot([xe;xe(1)],[ye;ye(1)],'-.');
hold off

%Convert to image coordinates to display on image
[xi,yi] = graph2im(xe,ye,Im);
figure(im_fig)
drawpolyline('Position',[xi,yi],'Color','r')


%Convert image coordinates to graph coordinates
function [Xg,Yg] = im2graph(Xi,Yi,Im)
    [Ylim,Xlim] = size(Im);
    Yg = -Yi;
    Xg = Xi;
end

%Convert graph coordinates to image coordinates
function [Xi,Yi] = graph2im(Xg,Yg,Im)
    [Ylim,Xlim] = size(Im);
    Yi = -Yg;
    Xi = Xg;
end