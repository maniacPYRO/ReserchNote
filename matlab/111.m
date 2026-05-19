%% 保存所有结果
all_record_time = {};
all_record_vx   = {};

event_count = 0;

%% 年循环
for y = 2014:2015

    % 月循环
    if y == 2014
        mon_list = 10:12;
    else
        mon_list = 1:12;
    end

    for m = mon_list

        % 当月天数
        nday = eomday(y, m);

        % 日循环
        for d = 1:nday

            % 日期字符串
            dateStr = sprintf('%04d%02d%02d', y, m, d);

            fprintf('Processing %s ...\n', dateStr);

            try

                % 调用函数
                [record_time, record_vx] = ...
                    find_positive_vx_events(dateStr);

                % 若当天存在事件
                if ~isempty(record_time)

                    for k = 1:length(record_time)

                        event_count = event_count + 1;

                        all_record_time{event_count} = ...
                            record_time{k};

                        all_record_vx{event_count} = ...
                            record_vx{k};

                    end
                end

            catch ME

                fprintf('Skip %s : %s\n', ...
                    dateStr, ME.message);

            end

        end
    end
end

fprintf('\nTotal events = %d\n', event_count);
