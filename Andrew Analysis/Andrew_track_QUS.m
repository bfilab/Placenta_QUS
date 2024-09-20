%Code to compile QUS data into csv files for individual placenta samples
%Then fit an ellipse to the data
%9/5/24 AM: Adapted code from Andrew_compile_ellipse.mat to use
%sample_curve.mat and generate figures in the desired format.

clear all

%Runtime variables
frame = 1;

Compute = true;
Compile = false;
Color = false;
Curve = false;
Ellipse = true;
NewAnnotation = false;

Plot = false;
PlotPlacenta = false;
PlotDay = false;
PlotCompare = true;
Alex = true;
Jonathan = false;

%Go to folder where IQ data is
%data_dir = 'C:\Users\amarkel\Box\WCM_Tulane_Shared_Folder\Preeclampsia Model';
data_dir = 'F:\Andrew Markel\RUPP Model';
animal = [36]%[34,36,37,43,44,46,56,57,58];
day = [18]; %[14,16,18];
animals = length(animal);
days = length(day);
placentas = [4] %[1:6];

%Initialize cell arrays
%fid_cell_array = cell(animals*days*placentas,1);
%id_cell_array = cell(animals*days*placentas,1);
%date_str = datestr(datetime,'yyyy-mm-dd');
date_str = char(datetime(datetime,'Format','yyyy-MM-dd'));
%date_str = strcat(date_str,'-v2');
%qus_fid = [convertCharsToStrings(['qus_results_',date_str,'.mat'])];
% if ~Alex
%     %qus_fid_array = ["qus_results_2023-07-21.mat","qus_results_2023-12-22.mat"];
%     qus_fid_array = ["am_qus_results_2024-06-26.mat"];
% end
%2023-05-08
%2023-03-27
%qus_fid = ["qus_results_2023-06-30.mat"];
%qus_fid = ["qus_results_2023-03-27.mat","qus_results_2023-05-08.mat",...
%     "qus_results_2023-05-25.mat","qus_results_2023-05-30.mat"];
%qus_fid_array = qus_fid;

%Counter for number of id's
%count = 0
%Table for saving ESD values
% ID = strings(0);
% Type = strings(0);
% Placenta = [];
% Day = [];
% ESD = [];
% Distance = [];
Nsamp = 100;
Nstep = Nsamp/Nsamp;
samp = 0:Nstep:Nsamp;
samp_curve = samp+1;
F = samp/Nsamp;

Nframes = 40;

%List of qus_params for plots
qus_params = {'HKStructureParam',...
    'HKScattererClusteringParam',...
    'NakShapeParam',...
    'NakScaleFactor',...
    'SpectralSlope',...
    'Intercept',...
    'MidbandFit', ...
    'EffectiveScattererDiameter', ...
    'EffectiveAcousticConcentration', ...
    };

qus_short = {'HK \kappa (dB)',...
    'HK \alpha (a.u.)',...
    'Naka m (a.u.)',...
    'Naka \Omega (log(V^{2}))',...
    'SS (dB/sr/m/MHz)',...
    'I0 (dB/sr/m)',...
    'MBF (dB/sr/m)', ...
    'ESD (m)', ...
    'EAC (dB/m^{3})', ...
    };

%Strings for saving table to Jonathan's format
if Jonathan
    Diagnosis = [];
    Animal_Number = [];
    Placenta_Number = [];
    ESD_10 = [];
    ESD_20 = [];
    ESD_30 = [];
    ESD_40 = [];
    ESD_50 = [];
    ESD_60 = [];
    ESD_70 = [];
    ESD_80 = [];
    ESD_90 = [];
    ESD_100 = [];
end

%Table containing all results
QUS_table = table;

for a = 1:animals
    animal_dir = strcat(data_dir,"\RTG",num2str(animal(a)));
    cd(animal_dir);
    
    for d = 1:days
        day_dir = strcat(animal_dir,"\GD",num2str(day(d)));
        
        if ~exist(day_dir,'dir')
            continue
        else
            %Go to the day directory 
            cd(day_dir);
            %Start a table to compile results from each placenta
            D_table = table;
        end
        
        for p = placentas
            placenta_dir = strcat(day_dir,"\P",num2str(p));
            
            if ~exist(placenta_dir,'dir')
                %Skip this directory if it doesn't exist
                continue
            else
                %Go to the placenta directory if it does
                cd(placenta_dir);
                
                id = strcat("RTG",num2str(animal(a)),num2str(p),"_",...
                    num2str(day(d)),"_",num2str(frame))
                
                if Compute
                    if Alex
                        qus_files = dir("ag_qus_results*");
                    else 
                        qus_files = dir("test_qus_results*");
                        %qus_fid_array = ["am_qus_results_2024-06-26.mat"];
                        %qus_files = dir("test_qus_results*");
                    end
    
                    if isempty(qus_files)
                        continue
                    else
                        qus_fid = qus_files(1).name;
                        
                    end
     
                    
                    if Alex
                        rf_files = dir("ag_RTG*");
                        fid = rf_files(1).name;
                    else
                        fid = strcat(id,"_RF.mat");
                    end
    
                    fid_cell = {strcat(placenta_dir,"\",fid)};
                    id_cell = {id};
                    
                    if Compile

                        if isempty(qus_files)
                            continue
                        else
                            qus_fid_array = [convertCharsToStrings(qus_fid)];
                        end
                        csv_id = placenta.compile_qus_results(qus_fid_array,...
                            fid_cell,id_cell,frame);
                    else
                        if Alex
                            csv_id = '2024-05-14.csv';
                            %csv_id = '2024-06-26.csv';
                        else
                            %csv_id = '2024-06-26.csv';
                            csv_id = '2024-07-01.csv';
                        end
                    end
    
                    if Color
                        color_files = dir("*.iq.color");
                        c_id = color_files(1).name;

                        VsiColorFlow_A(c_id,id,frame);
                    end

                    if Curve
                        placenta.sample_curve(fid,qus_fid,frame,Nsamp,...
                            csv_id,qus_params,NewAnnotation);
                    end

                    if Ellipse
                        placenta.sample_ellipse(fid,frame,...
                            Nframes,Nsamp,csv_id,qus_params,NewAnnotation);
                    end
                
                end


                if Plot
                    %Extract curve-sampled QUS tables
                    curve_file = dir('*_Curve_QUS.csv');
                    if isempty(curve_file)
                        fprintf('Curve Error\n');
                    else
                        if numel(curve_file) > 1
                            fprintf('Too many files!\n');
                        else
                            curve_table = readtable(curve_file.name);
                            samp_table = curve_table(samp_curve,:);
                        end
                    end

                    %Scatter plots for each parameter
                    if PlotPlacenta
                        figure;
                        sgtitle(['RTG',num2str(animal(a)),' P',num2str(p)]);
                        for q = 1:length(qus_params)
                            param_str = qus_params{q};
                            Q_l = samp_table.(param_str);
                            D_l = samp_table.Distance*100;
                            subplot(3,3,q);
                            plot(D_l,Q_l);
                            xlabel('Distance (%)');
                            ylabel(qus_short{q});
                        end
                        %Save plot
                        save_folder = strcat('Curve Plots');
                        if ~exist(save_folder,'dir')
                            mkdir(save_folder)
                        end
                        save_id = strcat(save_folder,'\',date_str,'-curve-plot.fig');
                        saveas(gcf,save_id);
                        save_id = strcat(save_folder,'\',date_str,'-curve-plot.png');
                        saveas(gcf,save_id);
                    end

                    % %Populate Jonathan arrays
                    if Jonathan
                        Animal_Number = [Animal_Number; animal(a)];
                        Placenta_Number = [Placenta_Number; p];
                        ESD_10 = [ESD_10; Y(samp(1))];
                        ESD_20 = [ESD_20; Y(samp(2))];
                        ESD_30 = [ESD_30; Y(samp(3))];
                        ESD_40 = [ESD_40; Y(samp(4))];
                        ESD_50 = [ESD_50; Y(samp(5))];
                        ESD_60 = [ESD_60; Y(samp(6))];
                        ESD_70 = [ESD_70; Y(samp(7))];
                        ESD_80 = [ESD_80; Y(samp(8))];
                        ESD_90 = [ESD_90; Y(samp(9))];
                        ESD_100 = [ESD_100; Y(samp(10))];
                    end

                    %initialize variables to populate table
                    ID = strings(0);
                    Type = strings(0);
                    Placenta = [];
                    Day = [];

                    if sum(animal(a)==[34,44,46,56,57])>0
                        % plot_p.Color = 'red';
                        % rupp = plot_p;
                        if Jonathan Diagnosis = [Diagnosis; 1]; end

                        for i = 1:length(samp_curve)
                            ID = [ID; num2str(animal(a))];
                            Type = [Type; "RUPP"];
                            Placenta = [Placenta; p];
                            Day = [Day; day(d)];
                        end
                    else
                        % plot_p.Color = 'blue';
                        % cont = plot_p;
                        if Jonathan Diagnosis = [Diagnosis; 0]; end

                        for i = 1:length(samp_curve)
                            ID = [ID; num2str(animal(a))];
                            Type = [Type; "Control"];
                            Placenta = [Placenta; p];
                            Day = [Day; day(d)];
                        end
                    end

                    ID_table = table(ID,Day,Placenta,Type);
                    P_table = [ID_table samp_table];

                    %Add to day table
                    D_table = [D_table; P_table];

                    %Add to big table
                    QUS_table = [QUS_table; P_table];

                end
            end
        end
        
        %Plot the average QUS parameter curve-sampled values for each 
        %placenta at each distance
        if PlotDay
            cd(day_dir);
            save_folder = strcat(date_str,'_Curve_Plot');
            if ~exist(save_folder,'dir')
                mkdir(save_folder)
            end

            %Find number of different groups in day table
            [G,results] = findgroups(D_table.Placenta);
            Nresults = length(results);
            qus_means = zeros(Nresults,length(samp));
            qus_stdev = zeros(Nresults,length(samp));

            %Scatter plots for each parameter
            for q = 1:length(qus_params)
                param_str = qus_params{q};

                %Plot each placenta
                for s = 1:length(samp)
                    S_table = D_table(D_table.Distance == F(s),:);
                    [G_s,results_s] = findgroups(S_table.Placenta);
                    qus_vals = splitapply(@mean,S_table.(param_str),G_s);
                    qus_err = splitapply(@std,S_table.(param_str),G_s);
                    qus_means(:,s) = qus_vals*1e6;
                    qus_stdev(:,s) = qus_err*1e6;
                end

                p_legend = cell(1,Nresults);

                for r = 1:Nresults
                    p_legend{r} = strcat('P',num2str(results(r)));
                    
                    R = qus_means(r,:);
                    E = qus_stdev(r,:);

                    if r == 1
                        figure(2);
                        errorbar(F*100,R,E);
                        hold on
                        xlabel('Distance (%)');
                        ylabel(param_str);
                        %legend(p_legend);
                        %title(strcat('RTG',num2str(animal(a))));
                    elseif r == Nresults
                        errorbar(F*100,R,E);
                        hold off
                    else
                        errorbar(F*100,R,E);
                    end
                end

                save_id = strcat(save_folder,'\',param_str,'-placenta-curve-plot.fig');
                saveas(gcf,save_id);
                save_id = strcat(save_folder,'\',param_str,'-placenta-curve-plot.png');
                saveas(gcf,save_id);
            end
        end
    end
end
if Plot
    table_name = strcat(date_str,'_curve_table.csv');
    table_path = strcat(data_dir,'\Curve Statistics\',table_name);
    writetable(QUS_table,table_path);
end
%Label plot at the end
if PlotCompare
    % hold off
    % xlabel('Fraction of distance from Maternal to Fetal side of placenta');
    % ylabel('ESD (\mum)');
    % legend([cont,rupp],{'Control','RUPP'})
    %Go to curve plot folder to save files
    cd(strcat(data_dir,'\Curve Plots'));
    fig_split = figure;
    fig_split.WindowState = 'maximized';
    sgtitle('Average QUS paraemeter values from maternal to fetal sides of Control and RUPP placentas');

    fig_all = figure;
    fig_all.WindowState = 'maximized';
    sgtitle('Average QUS paraemeter values from maternal to fetal sides of placentas');
    for q = 1:length(qus_params)
        param_str = qus_params{q}
        %Create table for boxplot operations
        order = {'Control','RUPP'};
        T = table;
        T.ID = QUS_table.ID;
        T.Day = QUS_table.Day;
        T.Placenta = QUS_table.Placenta;
        T.Type = categorical(QUS_table.Type,order);
        T.Distance = QUS_table.Distance;
        T.(param_str) = QUS_table.(param_str);      
    
        %Plot box chart with both RUPP and Control groups by placenta
        % figure;
        % boxchart(T.Distance/Nsamp*100,T.(param_str),'GroupByColor',...
        %     T.Type,'BoxWidth',10);
        % xlabel('Distance (%)')
        % ylabel(param_str)
        % legend(order);
        % %axis([5 105 0 50])
        % 
        % %Plot box chart with all groups
        % figure;
        % boxchart(T.Distance/Nsamp*100,T.(param_str),'BoxWidth',10);
        % xlabel('Distance (%)')
        % ylabel(param_str)
        % %axis([5 105 0 50])
    
        %T test at each locational distance
        for i = (samp-1/Nsamp)
            i
            D = T(T.Distance == i,:);
            R = D.(param_str)(D.Type == "RUPP");
            r = mean(R);
            C = D.(param_str)(D.Type == "Control");
            c = mean(C);
            [h,p] = ttest2(R,C)
        end
    
        %Average by animal for each distance fraction
        TA = table;
        g = 18;
        for a = 1:animals
            %Find all the animals in that table
            Ta = T(T.ID == num2str(animal(a)),:);
            Tag = Ta(Ta.Day == g,:);
    
            %Populate table with average ESD at each distance fraction
            for f = samp/Nsamp
                Tagf = Tag(Tag.Distance == f,:);
                TAi = Tagf(1,:);
                TAi.(param_str) = mean(Tagf.(param_str));
                TA = [TA;TAi];
            end
        end
    
        %Boxplots by animal
        %Plot box chart with both RUPP and Control groups
        figure(fig_split);
        subplot(3,3,q);
        boxchart(TA.Distance*100,TA.(param_str),'GroupByColor',...
            TA.Type,'BoxWidth',10)
        xlabel('Distance (%)')
        ylabel(qus_short{q});
        legend;

    
        %Plot box chart with all groups
        figure(fig_all);
        subplot(3,3,q);
        boxchart(TA.Distance*100,TA.(param_str),'BoxWidth',10)
        xlabel('Distance (%)')
        ylabel(qus_short{q});
    
        %P values by animal
        for i = samp/Nsamp
            i
            D = TA(TA.Distance == i,:);
            R = D.(param_str)(D.Type == "RUPP");
            r = mean(R);
            C = D.(param_str)(D.Type == "Control");
            c = mean(C);
            [h,p] = ttest2(R,C)
        end
    
        %Convert to Jonathan's format and save
        if Jonathan
            TJ = table(Diagnosis,Animal_Number,Placenta_Number,ESD_10,ESD_20,...
                ESD_30,ESD_40,ESD_50,ESD_60,ESD_70,ESD_80,ESD_90,ESD_100);
            writetable(TJ,'2024-05-01_ESD_table2.csv')
        end
    end

    %Save figures
    savename = strcat(date_str,'_group-split');
    saveas(fig_split,strcat(savename,'.fig'));
    saveas(fig_split,strcat(savename,'.png'));

    savename = strcat(date_str,'_all');
    saveas(fig_all,strcat(savename,'.fig'));
    saveas(fig_all,strcat(savename,'.png'));

end

