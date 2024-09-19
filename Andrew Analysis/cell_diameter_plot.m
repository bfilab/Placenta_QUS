%Analyze cell diameters
T = readtable('Cell Diameters RTG34-3.csv');
L = size(T,1);

figure;
plot((1:L)*100/L,T.Distance__Distance__R);
xlabel('Distance (%)');
ylabel('Cell Diameter (\mum)');
axis([0 100 0 50]);