%% Questionnaires 

mx_AHI      = {15.083,14.483;12.553,14.699};
mx_ISI      = {8.929,5.156;8.148,7.190};
mx_psqi     = {8.025,5.176;7.442,6.259};
mx_EDS      = {7.259,5.847;7.069,6.520};
mx_facit    = {38.190,45.028;38.677,40.454};

vt_errAHI   = 1.96*[2.012,1.804,1.527,2.249];
vt_errISI   = 1.96*[0.766,0.687,0.581,0.856];
vt_errpsqi  = 1.96*[0.474,0.425,0.360,0.529];
vt_errEDS   = 1.96*[0.588,0.524,0.444,0.653];
vt_errfacit = 1.96*[1.288,1.155,0.978,1.440];

vt_errX     = [1, 2, 4, 5];

%% ERRORBAR
close all
% Bar Plots
figure(1)
errorbar(vt_errX,reshape(cell2mat(mx_AHI).', 1, []),vt_errAHI,'ko')
set(gca, ...
    'Xlim',[0,6],...
    'Ylim',[5,25],...
    'Xtick',vt_errX,...
    'XTickLabel',{'HL','CC'})
set(gcf, ...
    'Units','centimeters', ...
    'Position',[5,10,6,8])
title('AHI')

figure(2)
errorbar(vt_errX,reshape(cell2mat(mx_ISI).', 1, []),vt_errISI,'ko')
set(gca, ...
    'Xlim',[0,6],...
    'Ylim',[2,12],...
    'Xtick',vt_errX,...
    'XTickLabel',{'HL','CC'})
set(gcf, ...
    'Units','centimeters', ...
    'Position',[10,10,6,8])
title('ISI')

figure(3)
errorbar(vt_errX,reshape(cell2mat(mx_psqi).', 1, []),vt_errpsqi,'ko')
set(gca, ...
    'Xlim',[0,6],...
    'Ylim',[2,12],...
    'Xtick',vt_errX,...
    'XTickLabel',{'HL','CC'})
set(gcf, ...
    'Units','centimeters', ...
    'Position',[15,10,6,8])
title('PSQI')

figure(4)
errorbar(vt_errX,reshape(cell2mat(mx_EDS).', 1, []),vt_errEDS,'ko')
set(gca, ...
    'Xlim',[0,6],...
    'Ylim',[2,12],...
    'Xtick',vt_errX,...
    'XTickLabel',{'HL','CC'})
set(gcf, ...
    'Units','centimeters', ...
    'Position',[20,10,6,8])
title('EDS')

figure(5)
errorbar(vt_errX,reshape(cell2mat(mx_facit).', 1, []),vt_errfacit,'ko')
set(gca, ...
    'Xlim',[0,6],...
    'Ylim',[30,50],...
    'Xtick',vt_errX,...
    'XTickLabel',{'HL','CC'})
set(gcf, ...
    'Units','centimeters', ...
    'Position',[25,10,6,8])
title('FACIT')


%return
%% INTERACTION PLOT

nm_scale = 16/32;
  
%% BSI Components 
vt_bsitickNames= {
            'GROUP        ';
            'Controls (High vs Low)';
            'Survivors (High vs Low)';
            ' ';
            'NEIGHBORHOOD DEPRIVATION        ';
            'Low (Survivors vs Controls)';
            'High (Survovors vs Controls)';
            ' '};

mx_bsivalues    =  [ NaN;
                2.50; 0.21; NaN;
                NaN;
                6.17; 0.52; NaN;
               ];

mx_bsiloCI     =  [ NaN;
                0.90; 0.09; NaN;
                NaN;
                2.59; 0.20; NaN;
                ];

mx_bsiupCI     =  [ NaN;
                6.95;  0.48; NaN;
                NaN;
                14.74; 1.37; NaN;
                ];


% vt_ytickbsi = 0:18; 
% vt_ytickbsi = [round(100*logspace(-1.21,1.21,7))/100]; 
vt_ytickbsi = [0.06,0.1,0.3,0.6,1,3,6,10,21]; 
vt_xbsi     = 1:8;

%% PLOT BSI FIGURE

nm_height = numel(mx_bsivalues) * nm_scale;
figure(7)
set(gcf,'Units','centimeter','position',[2,2,18,nm_height+2])
mx_color    = [0,0,0];

ob_ax1      = axes();

mx_values   = mx_bsivalues;
mx_loCI     = mx_bsiloCI;
mx_upCI     = mx_bsiupCI;
vt_x        = vt_xbsi;

vt_ytick    = vt_ytickbsi;
vt_tickNames= vt_bsitickNames;

for ii = 1:size(mx_values,2)
    vt_dat  = mx_values(:,ii);
    vt_eLo  = mx_values(:,ii) - mx_loCI(:,ii);
    vt_eHi  = mx_upCI(:,ii) - mx_values(:,ii);
    vt_col  = mx_color(ii,:);
    
    % SWAPPED: x is now vt_dat, y is now vt_x
    % ADDED: 'horizontal' flag
    er = errorbar(vt_dat, vt_x, vt_eLo, vt_eHi, 'horizontal', 'parent', ob_ax1);    
    
    er.Color            = vt_col;                            
    er.LineStyle        = 'none';  
    er.LineWidth        = 2.0;
    er.Marker           = "sq";
    er.MarkerFaceColor  = vt_col;
    er.MarkerSize       = 4;
end

% CHANGED: Updated axis settings from X to Y to match the rotation
set(ob_ax1,'YLim',[vt_x(1),vt_x(end)])
set(ob_ax1,'XLim',[vt_ytick(1),vt_ytick(end)])
set(ob_ax1,'ytick',vt_x)
set(ob_ax1,'xtick',vt_ytick)
set(ob_ax1,'yticklabel',vt_tickNames)

set(ob_ax1, 'YDir', 'reverse')
set(ob_ax1, 'TickDir', 'out')
set(ob_ax1, 'FontSize', 9)
set(ob_ax1,'Units','centimeter','position',[9.5,1,8,nm_height])

set(ob_ax1, 'XScale', 'log') 