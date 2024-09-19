%Analyze cell diameters
C = readtable('Cell Diameters RTG36-4 JL.csv');
LC = size(C,1);

figure;
plot((3:LC)*100/LC,C.Distance__Distance__R(3:LC));
hold on
xlabel('Distance (%)');
ylabel('Cell Diameter (\mum)');
%axis([0 100 0 50]);

R = readtable('Cell Diameters RTG34-1 JL.csv');
LR = size(R,1);


plot((3:LR)*100/LR,R.Distance__Distance__R(3:LR));
% xlabel('Distance (%)');
% ylabel('Cell Diameter (\mum)');
% axis([0 100 0 50]);
legend({'Control','RUPP'})

%Separate groups to compare with ttest
CJ = C.Distance__Distance__R(string(C.Zone__Zone) == 'Junctional')
CL = C.Distance__Distance__R(string(C.Zone__Zone) == 'Labyrinth')
RJ = R.Distance__Distance__R(string(R.Zone__Zone) == 'Junctional')
RL = R.Distance__Distance__R(string(R.Zone__Zone) == 'Labyrinth')

[h,p] = ttest2(CJ,RJ)
[h,p] = ttest2(CL,RL)
[h,p] = ttest2(CJ,RL)
[h,p] = ttest2(CL,RJ)

[h,p] = ttest2([CJ;RJ],[CL;RL])


%Combine tables to generate box plot of difference between the two zones
T = [C(3:LC,[1 3 4 5]);R(3:LR,[1 3 4 5])];
Zorder = {'Junctional','Labyrinth'}
T.Zone__Zone = categorical(T.Zone__Zone,Zorder)
Torder = {'Control','RUPP'}
T.Type__Type = categorical(T.Type__Type,Torder)

figure;
boxchart(T.Zone__Zone,T.Distance__Distance__R);
ylabel('Cell Diameters (\mum)');


