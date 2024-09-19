%ROC curve analysis for thresholding analysis
%Andrew Markel
%7/14/2023

clear all
close all

data_dir = "C:\Users\acm4005\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model";

%Load labels and scores for RUPP
RUPP_table = readtable(strcat(data_dir,"\RUPP_jl.xlsx"));
%Ignore the last two values that indicate the mean and stdev
RUPP_jl = RUPP_table.JZ_LZ(1:end-2); 
RUPP_jz = RUPP_table.JZ(1:end-2);

%Load labels and scores for Control
control_table = readtable(strcat(data_dir,"\control_jl.xlsx"));
%Ignore the last two values that indicate the mean and stdev
control_jl = control_table.JZ_LZ(1:end-2); 
control_jz = control_table.JZ(1:end-2);

%ROC analysis 
scores_jl = [RUPP_jl;control_jl];
scores_jz = [RUPP_jz;control_jz];
labels = [ones(length(RUPP_jl),1);zeros(length(control_jl),1)];
posclass = 0;
[X_jl,Y_jl,T_jl,AUC_jl] = perfcurve(labels,scores_jl,posclass);
[X_jz,Y_jz,T_jz,AUC_jz] = perfcurve(labels,scores_jz,posclass);

%Plot results
figure;
subplot(1,2,1)
plot(X_jz,Y_jz);
title('ROC for JZ area')
subplot(1,2,2)
plot(X_jl,Y_jl);
title('ROC for JZ/LZ')

%Display a table of the results
Metric = {'JZ';'JZ/LZ'};
AUC = [AUC_jz;AUC_jl];
T = table(Metric, AUC);

