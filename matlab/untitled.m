clear;  clc;  close all;

%% 获取数据
dateStr = '20200111';
start_time  = '1230';
end_time = '1255';
Bstruct = MAGstruct(dateStr, start_time, end_time);
Btime = Bstruct.time;
B = Bstruct.B;
Bx = B(:, 1);
By = B(:, 2);
Bz = B(:, 3);
Bt = B(:, 4);
pos = Bstruct.pos;
posx = pos(:,1);
posy = pos(:,2);
posz = pos(:,3);
Pstruct = SWIstruct(dateStr, start_time, end_time);


Ptime = Pstruct.time;
velocity = Pstruct.velocity;


Pdyn = Pstruct.Pdyn;
density = Pstruct.density;

% 重新解包
vx = velocity(:,1);
vy = velocity(:,2);
vz = velocity(:,3);
v  = velocity(:,4);


figure('Position', [703, 67, 794, 913]);

%% 布局参数
left = 0.09;      
width = 0.84;     
gap_ef = 0.06;    
width_ef = (width - gap_ef) / 2;  

bottom_af_top = 0.32;   
height_af = 0.1;      

% A 的底部位置
bottom_a = bottom_af_top + 5 * (height_af+0.012);
bottom_b = bottom_af_top + 4 * (height_af+0.012);
bottom_c = bottom_af_top + 3 * (height_af+0.012);
bottom_d = bottom_af_top + 2 * (height_af+0.012);
bottom_e = bottom_af_top + 1 * height_af+0.012;
bottom_f = bottom_af_top;


%% 画图
function panelA(ax, a, b)
axes(ax)
plot(a, b, 'k', 'LineWidth', 1);
hold on
grid on
plot([a(1), a(end)], [mean(b), mean(b)], 'LineWidth', 1)
ylabel('$p_{\textrm{dyn}}\textrm{(nPa)}$', 'Interpreter', 'latex');
xlim([a(1), a(end)])
end

function panelB(ax, a, b1, b2, b3, b4)
axes(ax)
plot(a, b1, 'r', 'LineWidth', 1);
hold on
grid on
plot(a, b2, 'g', 'LineWidth', 1);
plot(a, b3, 'b', 'LineWidth', 1);
plot(a, b4, 'k', 'LineWidth', 1);
ylabel('$B\textrm{(nT)}$', 'Interpreter', 'latex');
text(1.01,0.9,'B', ...
    'Units','normalized', ...
    'Color','k','FontAngle','italic')
a1 = 0.2;
text(1.01,0.9-a1,'B_x', ...
    'Units','normalized', ...
    'Color','r','FontAngle','italic')

text(1.01,0.9-2*a1,'B_y', ...
    'Units','normalized', ...
    'Color','g','FontAngle','italic')

text(1.01,0.9-3*a1,'B_z', ...
    'Units','normalized', ...
    'Color','b','FontAngle','italic')
xlim([a(1), a(end)])
end

function panelC(ax, a, b1)
axes(ax)
plot(a, b1, 'r', 'LineWidth', 1);
hold on
plot([a(1), a(end)], [0, 0], 'k', 'LineWidth', 1)
grid on
ylabel('$v\textrm{(km/s)}$', 'Interpreter', 'latex');
xlim([a(1), a(end)])
ylim([min(b1)-20, max(b1)+20])
end

function panelD(ax, a, b)
axes(ax)
plot(a, b, 'k', 'LineWidth', 1);
hold on
grid on
ylabel('$n\textrm{(cm}^{-3}\textrm{)}$', 'Interpreter', 'latex');
xlim([a(1), a(end)])
end

ax_a = axes('Position', [left, bottom_a, width, height_af]);
panelA(ax_a, Ptime, Pdyn);
set(gca, 'LineWidth', 1.2, 'FontSize', 11, 'Box', 'on', 'XTickLabel', []);
text(0.02, 0.95, '(a)', 'Units', 'normalized', ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', ...
    'FontSize', 12, 'FontWeight', 'bold');

ax_b = axes('Position', [left, bottom_b, width, height_af]);
panelB(ax_b, Btime, Bx, By, Bz, Bt);
set(gca, 'LineWidth', 1.2, 'FontSize', 11, 'Box', 'on', 'XTickLabel', []);
text(0.02, 0.95, '(b)', 'Units', 'normalized', ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', ...
    'FontSize', 12, 'FontWeight', 'bold');

ax_c = axes('Position', [left, bottom_c, width, height_af]);
panelC(ax_c, Ptime, vx);
set(gca, 'LineWidth', 1.2, 'FontSize', 11, 'Box', 'on', 'XTickLabel', []);
text(0.02, 0.95, '(c)', 'Units', 'normalized', ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', ...
    'FontSize', 12, 'FontWeight', 'bold');

ax_d = axes('Position', [left, bottom_d, width, height_af]);
panelD(ax_d, Ptime, density);
text(0.02, 0.95, '(d)', 'Units', 'normalized', ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', ...
    'FontSize', 12, 'FontWeight', 'bold');
set(gca, 'LineWidth', 1.2, 'FontSize', 11, 'Box', 'on');
xlabel('Time (UT)', 'Interpreter', 'latex');

% 公用时间轴
t1 = gca;
t1.XLabel.FontSize = 14;    % x轴标签
t1.XTickLabel = datestr(t1.XTick, 'HH:MM');
dateStr = datestr(Ptime(1), 'dd-mmm-yyyy');
text(1, -0.3, dateStr, 'Units', 'normalized', ...
'HorizontalAlignment', 'right', 'VerticalAlignment', 'top', 'FontSize', 12);

bottom_ef = 0.2;   % E-F 底部
height_ef = 0.32;   % E-F 高度

ax_g = axes('Position', [left, bottom_ef, width_ef, height_ef]);
hold on
% text(posx(1)-1, sqrt(posy(1).^2 + posz(1).^2)+0.2, '11:20', ...
%     'color', 'red', 'FontSize', 12, 'FontWeight', 'bold', ...
%     'BackgroundColor', 'white');
% text(posx(end)+.2, sqrt(posy(end).^2 + posz(end).^2)+0.2, '11:30', ...
%     'color', 'green', 'FontSize', 12, 'FontWeight', 'bold', ...
%     'BackgroundColor', 'white');
plot(posx, sqrt(posy.^2 + posz.^2), 'b', 'LineWidth', 1.5);
plot(posx(1), sqrt(posy(1).^2 + posz(1).^2), 'r.', 'MarkerSize', 20)
plot(posx(end), sqrt(posy(end).^2 + posz(end).^2), 'g.', 'MarkerSize', 20)

% 箭头
dx = posx(end) - posx(end-1);
dy = sqrt(posy(end).^2 + posz(end).^2) - sqrt(posy(end-1).^2 + posz(end-1).^2);
len = sqrt(dx^2 + dy^2);
ux = dx/len; uy = dy/len;
head_len = 0.2; head_angle = 25;
tip_x = posx(end); tip_y = sqrt(posy(end).^2 + posz(end).^2);
ca = cosd(head_angle); sa = sind(head_angle);
lx = tip_x - (ux*ca - uy*sa) * head_len;
ly = tip_y - (ux*sa + uy*ca) * head_len;
rx = tip_x - (ux*ca + uy*sa) * head_len;
ry = tip_y - (-ux*sa + uy*ca) * head_len;
plot([lx, tip_x], [ly, tip_y], 'b', 'LineWidth', 1.5);
plot([rx, tip_x], [ry, tip_y], 'b', 'LineWidth', 1.5);

% 火星示意图
plot(cosd(0:180), sind(0:180), LineWidth=1.5, Color='k')

    nsw = 2;
    vsw = 400;
    f = @(a,b,c,d,n,v) a.*n.^b*(v/100).^c+d;
    X0 = f(0.511,-0.37,-0.86,1.46,nsw,vsw);
    e  = f(0.016,-0.73,-1.21,1.02,nsw,vsw);
    alpha = 33.5;
    x = -3:0.01:3;
    RBS = real(alpha*sqrt(e^2-1)*sqrt((x-X0-alpha).^2/alpha^2-1)); 

plot(cosd(0:180), sind(0:180), 'LineWidth', 1.5, 'Color', 'k')
plot(x, RBS, 'k', 'LineWidth', 1.5)
axis equal
xlim([-3, 3]); ylim([0, 3]);
xlabel('$x [R_m]$', 'Interpreter', 'latex');
ylabel('$\sqrt{y^2 + z^2} [R_m]$', 'Interpreter', 'latex');
set(gca, 'LineWidth', 1.5, 'FontSize', 12, 'Box', 'on');
text(0.04, 0.98, '(g)', 'Units', 'normalized', ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', ...
    'FontSize', 14, 'FontWeight', 'bold');
