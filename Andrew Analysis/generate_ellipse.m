%Create an ellipse arc using the ellipse parameters
function [ellipse_r] = generate_ellipse(ellipse_t,theta_r)
% Input:
% ellipse_t - a struct containing data from fit_ellipse.mat
% theta_r - an array containing a list of radian angles to sample
% Output:
% ellipse_r - coordinates for resulting ellipse arc

     a = ellipse_t.a;
     b = ellipse_t.b;
     phi = ellipse_t.phi;
     X0 = ellipse_t.X0;
     Y0 = ellipse_t.Y0;

    % rotation matrix to rotate the axes with respect to an angle phi
    cos_phi = cos( phi );
    sin_phi = sin( phi );
    R = [ cos_phi sin_phi; -sin_phi cos_phi ];
    
    % the ellipse
    %theta_r         = linspace(0,2*pi);
    ellipse_x_r     = X0 + a*cos( theta_r );
    ellipse_y_r     = Y0 + b*sin( theta_r );
    ellipse_r = R * [ellipse_x_r;ellipse_y_r];
end
