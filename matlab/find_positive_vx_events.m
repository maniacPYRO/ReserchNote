function [record_time, record_vx] = find_positive_vx_events(dateStr)

%% =========================
% 日期处理
%% =========================

dt0 = datetime(dateStr, 'InputFormat', 'yyyyMMdd');

tokens1 = regexp(dateStr, '^(\d{4})(\d{2})(\d{2})$', 'tokens');

yearStr  = tokens1{1}{1};
monthStr = tokens1{1}{2};
dayStr   = tokens1{1}{3};

yearNum = year(dt0);
doyNum  = day(dt0, 'dayofyear');

doyStr = sprintf('%03d', doyNum);

%% =========================
% 文件路径
%% =========================

filefolder1 = 'E:/maven/data/dataset/mag/l2/';
filename1 = [filefolder1, yearStr, '/', monthStr, ...
    '/mvn_mag_l2_', yearStr, doyStr, ...
    'ss1s_', yearStr, monthStr, dayStr, '_v01_r01.sts'];

filefolder2 = 'E:/maven/data/dataset/swi/';
filename2 = [filefolder2, yearStr, '/', monthStr, ...
    '/mvn_swi_l2_onboardsvymom_', ...
    yearStr, monthStr, dayStr, '_v02_r00.cdf'];

%% =========================
% MAG 数据读取
%% =========================

lastline = findLastEndObject(filename1);

data1 = readtable(filename1, ...
    "FileType", "text", ...
    "LeadingDelimitersRule", "ignore", ...
    "MultipleDelimsAsOne", true, ...
    "HeaderLines", lastline);

mag_year = table2array(data1(:,1));
doy  = table2array(data1(:,2));
hour = table2array(data1(:,3));
minu = table2array(data1(:,4));
sec  = table2array(data1(:,5));
msec = table2array(data1(:,6));

time_mag = datetime(mag_year,1,doy,hour,minu,sec,msec);

%% =========================
% 轨道位置
%% =========================

Rm = 3389.5;

pos_x = table2array(data1(:,12)./Rm);
pos_y = table2array(data1(:,13)./Rm);
pos_z = table2array(data1(:,14)./Rm);

rho = sqrt(pos_y.^2 + pos_z.^2);
r   = sqrt(pos_x.^2 + pos_y.^2 + pos_z.^2);

%% =========================
% 弓激波模型
%% =========================

nsw = 2;
vsw = 400;

f = @(a,b,c,d,n,v) a.*n.^b*(v/100).^c+d;

X0 = f(0.511,-0.37,-0.86,1.46,nsw,vsw);
e  = f(0.016,-0.73,-1.21,1.02,nsw,vsw);
alpha = 33.5;

x = -6:0.01:2;

RBS = alpha*sqrt(e^2-1) .* ...
    sqrt((x-X0-alpha).^2/alpha^2 - 1);

RBS_interp = interp1(x, RBS, pos_x, ...
    'linear', 'extrap');

%% =========================
% 磁鞘区域
%% =========================

inner_boundary_day   = r > (1 + 1000/Rm);
inner_boundary_night = rho > (1 + 1000/Rm);

inner_mask = ...
    (pos_x >= 0 & inner_boundary_day) | ...
    (pos_x <  0 & inner_boundary_night);

outer_mask = rho < RBS_interp;

idx = inner_mask & outer_mask;

time_ms = time_mag(idx);

%% =========================
% 连续时间段
%% =========================

dt = median(diff(time_mag));

gap_idx = find(diff(time_ms) > 1.5*dt);

start_idx = [1; gap_idx + 1];
end_idx   = [gap_idx; length(time_ms)];

start_time = time_ms(start_idx);
end_time   = time_ms(end_idx);

%% =========================
% SWIA 数据读取
%% =========================

data2 = cdfread(filename2, ...
    "Variables", ...
    {'time_unix','velocity_mso','density','telem_mode'});

time_swi = data2(:,1);
time_swi = cellfun(@(x) x(1), time_swi);
time_swi = datetime(time_swi, ...
    'ConvertFrom', 'posixtime');

%% =========================
% 输出变量
%% =========================
record_time = {};
record_vx   = {};

%% =========================
% 遍历事件
%% =========================

for i = 1:length(start_time)

    startDateTime = start_time(i);
    endDateTime   = end_time(i);

    timeIdx = ...
        (time_swi >= startDateTime) & ...
        (time_swi <= endDateTime);

    time_seg = time_swi(timeIdx);

    velocity_mso = data2(timeIdx,2);

    vx = cellfun(@(x) x(1), velocity_mso);

    % 条件
    pos_idx = vx > 0;

    if any(pos_idx)

        record_time{end+1} = time_seg(pos_idx);

        record_vx{end+1} = vx(pos_idx);

    end
end

end

%% =====================================================
% 子函数
%% =====================================================

function lastLine = findLastEndObject(filename)

lineNum = 0;
lastLine = 0;

fid = fopen(filename, 'r');

if fid == -1
    error('无法打开文件: %s', filename);
end

while ~feof(fid)

    line = fgetl(fid);

    lineNum = lineNum + 1;

    if contains(line, 'END_OBJECT')
        lastLine = lineNum;
    end
end

fclose(fid);

if lastLine == 0
    warning('未找到 END_OBJECT');
end

end