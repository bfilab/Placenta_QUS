%Linear regression plot for area comparison
data_dir = 'C:\Users\andre\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
cd(data_dir)

fid = 'qus_jz_area_2023-08-16.csv';
tbl = readtable(fid);
tbl = head(tbl,5) %Removing last row bc there is no H&E data for this one yet
mdl = fitlm(tbl,'QUS ~ H_E');
C_mdl = table2array(mdl.Coefficients);
b = C_mdl(1,1)
m = C_mdl(2,1)
str = sprintf('R^{2} = %.3f',mdl.Rsquared.Adjusted);
X = tbl.H_E;
Y = tbl.QUS;

X1 = [tbl.H_E(1),tbl.H_E(5)];
Y1 = [tbl.QUS(1),tbl.QUS(5)];
X2 = [tbl.H_E(2),tbl.H_E(3),tbl.H_E(4)];
Y2 = [tbl.QUS(2),tbl.QUS(3),tbl.QUS(4)];

figure;
Y_fit = X*m + b;
scatter(X2,Y2,'o');
hold on
scatter(X1,Y1,'x');
plot(X,Y_fit)
hold off
legend({'Control','RUPP','Regression'},"Location","northwest")
xlabel('H&E Area (mm^{2})');
ylabel(sprintf(sprintf('QUS Area (mm^{2})')));
% annotation('textbox',[.2 0.9 0 0],'string',str,'FitBoxToText','on') 