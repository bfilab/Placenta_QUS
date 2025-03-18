function [isIn] = checkROI(x1,x2,y1,y2,polyShape)
    %Function checking whether a box with specified coordinates is in the
    %specificed polygon called "polyShape".
    %Defining a box with x and y coordinates "x1", "x2", "y1", and "y2".
    c1 = inpolygon(x1,y1,polyShape.Vertices(:,1),polyShape.Vertices(:,2));
    c2 = inpolygon(x2,y1,polyShape.Vertices(:,1),polyShape.Vertices(:,2));
    c3 = inpolygon(x1,y2,polyShape.Vertices(:,1),polyShape.Vertices(:,2));
    c4 = inpolygon(x2,y2,polyShape.Vertices(:,1),polyShape.Vertices(:,2));
    
    if c1 && c2 && c3 && c4
        isIn = true;
    else
        isIn = false;
    end
end