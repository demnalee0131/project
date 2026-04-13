% ============================================================
% plot_hysteresis.m — 8次Run滞回曲线绘图
% ============================================================
% 输入文件: 3d_base_shear_results.txt
% 格式: RunID Step BaseShearX(N) DispX(mm)
% ============================================================

clear; clc; close all;

%% 1. 读取数据
filename = '3d_base_shear_results.txt';
fid = fopen(filename, 'r');

% 跳过注释行（以 # 开头）
data = [];
while ~feof(fid)
    line = fgetl(fid);
    if ischar(line) && ~isempty(strtrim(line)) && line(1) ~= '#'
        vals = sscanf(line, '%f %f %f %f');
        if numel(vals) == 4
            data = [data; vals'];  %#ok<AGROW>
        end
    end
end
fclose(fid);

if isempty(data)
    error('未读取到有效数据，请检查文件 %s', filename);
end

runID    = data(:, 1);
% step   = data(:, 2);  % 未使用
baseShear = -data(:, 3);  % N
disp      = data(:, 4);  % mm

%% 2. 颜色与标签定义
colors = [
    0.00  0.45  0.74   % Run1 蓝
    0.85  0.33  0.10   % Run2 红橙
    0.93  0.69  0.13   % Run3 金黄
    0.49  0.18  0.56   % Run4 紫
    0.47  0.67  0.19   % Run5 绿
    0.30  0.75  0.93   % Run6 天蓝
    0.64  0.08  0.18   % Run7 深红
    0.00  0.00  0.00   % Run8 黑
];

labels = {
    'Run1: F=V/4'
    'Run2: F=V/2'
    'Run3: \Delta=2\Delta_{R2}'
    'Run4: \theta=0.05%'
    'Run5: \theta=0.10%'
    'Run6: \theta=0.15%'
    'Run7: \theta=0.20%'
    'Run8: \theta=0.25%'
};

%% 3. 绘图
figure('Position', [100, 100, 900, 600], 'Color', 'w');
hold on; grid on; box on;

hPlots = gobjects(8, 1);  % 图例句柄

for r = 1:8
    idx = (runID == r);
    if ~any(idx)
        continue;
    end
    hPlots(r) = plot(disp(idx), baseShear(idx) / 1000, ...
        '-', 'Color', colors(r, :), 'LineWidth', 1.2);
end

% 坐标轴
xlabel('顶部水平位移 (mm)', 'FontSize', 13);
ylabel('基底剪力 (kN)',      'FontSize', 13);
title('非配筋砌体墙低周往复加载滞回曲线', 'FontSize', 14);

% 图例（只显示有数据的 Run）
validIdx = arrayfun(@(h) isgraphics(h) && isvalid(h), hPlots);
legend(hPlots(validIdx), labels(validIdx), ...
    'Location', 'best', 'FontSize', 10);

% 零线
xLimits = get(gca, 'XLim');
plot(xLimits, [0 0], 'k-', 'LineWidth', 0.3, 'HandleVisibility', 'off');
yLimits = get(gca, 'YLim');
plot([0 0], yLimits, 'k-', 'LineWidth', 0.3, 'HandleVisibility', 'off');

set(gca, 'FontSize', 11, 'LineWidth', 0.8);
hold off;

%% 4. 保存
saveas(gcf, 'hysteresis_8runs.png');
saveas(gcf, 'hysteresis_8runs.fig');
fprintf('图片已保存: hysteresis_8runs.png / .fig\n');
