%Script to read in csv's of various measurements made in Zeiss Zen
%software.
%Row 1 is blank, Row 2 encodes placenta width, Row 3 junctional zone width
%Row 4 to the last row encode cells measured along the center of the
%placenta, starting in the Junctional Zone (JZ) and ending in the Labyrinth
%Zone (LZ). 
%Column 1 describes the order in which the measurement was taken, column 2
%describes which "scene" in the Zeiss software the measurement was acquired
%(ignore column 2), and column 3 describes each measurement in microns.
%Need to manually add 4th column describing whether the cell is in JZ or LZ
%and 5th column describing the animal group (RUPP/control) for each
%measurement.
%Properly edited csv files will end in "JL.csv"
%Created April 25th 2024 by Andrew C Markel 

%Find all appropriate files
files = dir('*JL.csv');
N_files = length(files);

%Number of columns in table data 
N_vars = 5;

%Initialize tables
%This will dynamically grow depending on how many measurements 
P = table;
J = table;
D = table; 

%Load data for each cell type into tables for measuring each property
for i = 1:N_files
    %Read in table values
    C = readtable(files(i).name);
    LC = size(C,1);
    
    %Compare thickness of placenta by compiling into table
    P(i,:) = C(2,[3,5]);

    %Compare thickness of JZ by compiling into table
    J(i,:) = C(3,[3,5]);
    
    %Add rest of measurements to diameter table
    D = [D;C(4:end,[1 3 4 5])];
    
    % figure;
    % plot((i_start:LC)*100/LC,C.Distance__Distance__R(i_start:LC));
    % hold on
    % xlabel('Distance (%)');
    % ylabel('Cell Diameter (\mum)');
    % %axis([0 100 0 50]);
    % 
    % plot((i_start:LR)*100/LR,R.Distance__Distance__R(i_start:LR));
    % % xlabel('Distance (%)');
    % % ylabel('Cell Diameter (\mum)');
    % % axis([0 100 0 50]);
    % legend({'Control','RUPP'})
    % 
    % %Separate groups to compare with ttest
    % CJ = C.Distance__Distance__R(string(C.Zone__Zone) == 'Junctional')
    % CL = C.Distance__Distance__R(string(C.Zone__Zone) == 'Labyrinth')
    % RJ = R.Distance__Distance__R(string(R.Zone__Zone) == 'Junctional')
    % RL = R.Distance__Distance__R(string(R.Zone__Zone) == 'Labyrinth')
    % 
    % [h,p] = ttest2(CJ,RJ)
    % [h,p] = ttest2(CL,RL)
    % [h,p] = ttest2(CJ,RL)
    % [h,p] = ttest2(CL,RJ)
    % 
    % [h,p] = ttest2([CJ;RJ],[CL;RL])
end

%Order types and zones in categoricals
Zorder = {'Junctional','Labyrinth'};
Torder = {'All','RUPP','Control'};

%Plot Placenta thicknesses
P.Type__Type = categorical(P.Type__Type,Torder);
figure;
boxchart(P.Type__Type,P.Distance__Distance__R,'Orientation','horizontal');
xlabel('Placenta Thickness (\mum)');

%Plot Junctional zone thicknesses
J.Type__Type = categorical(J.Type__Type,Torder);
figure;
boxchart(J.Type__Type,J.Distance__Distance__R,'Orientation','horizontal');
xlabel('JZ Thickness (\mum)');

%Plot Junctional zone fraction of placenta
figure;
boxchart(J.Type__Type,J.Distance__Distance__R./...
    P.Distance__Distance__R*100,'Orientation','horizontal');
xlabel('JZ fraction of placenta thickness (%)');

%Plot cell diameters
D.Zone__Zone = categorical(D.Zone__Zone,Zorder);
D.Type__Type = categorical(D.Type__Type,Torder);
figure;
boxchart(D.Zone__Zone,D.Distance__Distance__R);
ylabel('Cell Diameters (\mum)');



