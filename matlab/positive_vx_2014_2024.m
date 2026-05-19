clear;  clc;

%% 输出根目录
outRoot = 'D:/project/SunwordFlow/vx_positive_events/';

%% 年循环
for y = 2014:2020

    % 月循环
    if y == 2014
        mon_list = 10:12;
    else
        mon_list = 1:12;
    end

    for m = mon_list

        fprintf('\n============================\n');
        fprintf('Processing %04d-%02d\n', y, m);
        fprintf('============================\n');

        %% 当月结果
        month_start_time = {};
        month_end_time   = {};
        month_vx         = {};

        event_count = 0;

        %% 当月天数
        nday = eomday(y, m);

        %% 日循环
        for d = 1:nday

            dateStr = sprintf('%04d%02d%02d', y, m, d);

            fprintf('  %s\n', dateStr);

            try

                % 调用函数
                [record_time, record_vx] = ...
                    find_positive_vx_events(dateStr);

                %% 若存在事件
                if ~isempty(record_time)

                    for k = 1:length(record_time)

                        t = record_time{k};
                        vx = record_vx{k};

                        if isempty(t)
                            continue;
                        end

                        event_count = event_count + 1;

                        %% 开始结束时间
                        t_start = t(1);

                        if isscalar(t)
                            t_end = t_start + seconds(4);
                        else
                            t_end = t(end);
                        end

                        %% 保存
                        month_start_time{event_count,1} = t_start;
                        month_end_time{event_count,1}   = t_end;
                        month_vx{event_count,1}         = vx;

                    end
                end

            catch ME

                fprintf('  Skip %s : %s\n', ...
                    dateStr, ME.message);

            end
        end

        %% =========================
        % 建立文件夹
        %% =========================

        yearFolder = fullfile(outRoot, ...
            sprintf('%04d', y));

        monthFolder = fullfile(yearFolder, ...
            sprintf('%02d', m));

        if ~exist(yearFolder, 'dir')
            mkdir(yearFolder);
        end

        if ~exist(monthFolder, 'dir')
            mkdir(monthFolder);
        end

        %% =========================
        % 保存 MAT
        %% =========================

        saveFile = fullfile(monthFolder, ...
            sprintf('%04d_%02d_events.mat', y, m));

        save(saveFile, ...
            'month_start_time', ...
            'month_end_time', ...
            'month_vx');

        %% =========================
        % 保存 TXT catalog
        %% =========================
        
        txtFile = fullfile(monthFolder, ...
            sprintf('%04d_%02d_events.txt', y, m));
        
        fid = fopen(txtFile, 'w');
        
        % 表头
        fprintf(fid, ...
            'Start_Time\tEnd_Time\tMean_VX\n');
        
        for i = 1:event_count
        
            % 平均 vx
            vx_mean = mean(month_vx{i});
        
            % 写入
            fprintf(fid, ...
                '%s\t%s\t%.2f\n', ...
                datestr(month_start_time{i}, ...
                'yyyy-mm-dd HH:MM:SS'), ...
                datestr(month_end_time{i}, ...
                'yyyy-mm-dd HH:MM:SS'), ...
                vx_mean);
        
        end
        
        fclose(fid);

        %% =========================
        % 月度输出
        %% =========================

        fprintf('\nSaved %d events\n', event_count);

        fprintf('MAT : %s\n', saveFile);
        fprintf('TXT : %s\n', txtFile);

    end
end