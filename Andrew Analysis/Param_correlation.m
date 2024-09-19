%QUS correlation coefficient matrix


small_bw = load('qus_results_2023-06-30.mat','result','params');
large_bw = load('qus_results_2023-03-27.mat','result','params');

esd_small = small_bw.result{param2idx(small_bw.params,'Effective Scatterer Size')};
esd_large = large_bw.result{param2idx(large_bw.params,'Effective Scatterer Size')};

[I,J] = size(esd_small);
i = round(I/3);
j = round(J/4);

small_ROI = real(esd_small(i:end-i,j:end-j));
large_ROI = real(esd_large(i:end-i,j:end-j));
x = small_ROI(:);
y = large_ROI(:);
N = length(x);

figure;
scatter(x,y);
hold on
xlabel('9-19 MHz');
ylabel('9-29 MHz');
title('Correlation of ESD in different fitting bandwidths');

%Linear regression calculation
B = [ones(N,1),x]\y;
Y = B(2)*x + B(1);
plot(x,Y);

%Compute R squared
R = 1 - sum( ((y-Y).^2)/sum((y-mean(y)).^2));
