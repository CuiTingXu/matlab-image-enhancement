%% ============================================
% 数字图像处理 实验二：空间域图像增强
% 完成时间：2024-10-30
% 说明：使用通用的MATLAB内置测试图像
% 结果保存至"实验二通用图像测试"文件夹
%% ============================================

clear; clc; close all;

%% 1. 创建保存结果的文件夹
resultDir = '实验二通用图像测试';
if ~exist(resultDir, 'dir')
    mkdir(resultDir);
    fprintf('创建结果文件夹: %s\n', resultDir);
else
    fprintf('结果文件夹已存在: %s\n', resultDir);
end

%% 2. 使用通用且存在的MATLAB内置测试图像
fprintf('读取通用的内置测试图像...\n');

% 列出所有可用的内置图像，选择确保存在的
available_images = {
    'cameraman.tif',     % 经典摄影图像 - 确保存在
    'pout.tif',          % 低对比度人像 - 确保存在  
    'rice.png',          % 米粒图像 - 确保存在
    'coins.png',         % 硬币图像 - 确保存在
    'tire.tif',          % 轮胎纹理 - 确保存在
    'moon.tif',          % 月球图像 - 确保存在
    'cameraman.tif',     % 再次使用作为不同处理的基准
    'eight.tif'          % 数字8图像 - 确保存在
};

% 检查图像是否存在，如果不存在则跳过
loaded_images = {};
image_data = {};

fprintf('检查并加载图像...\n');
for i = 1:length(available_images)
    img_name = available_images{i};
    if exist(img_name, 'file')
        try
            img = imread(img_name);
            loaded_images{end+1} = img_name;
            image_data{end+1} = img;
            fprintf('  ✓ 已加载: %s\n', img_name);
        catch
            fprintf('  ✗ 无法读取: %s\n', img_name);
        end
    else
        fprintf('  ✗ 不存在: %s\n', img_name);
    end
end

% 如果加载的图像不足，使用默认图像
if length(loaded_images) < 4
    fprintf('可用图像不足，使用默认图像集...\n');
    loaded_images = {'cameraman.tif', 'pout.tif', 'rice.png', 'coins.png'};
    image_data = {imread('cameraman.tif'), imread('pout.tif'), ...
                  imread('rice.png'), imread('coins.png')};
end

% 显示所有可用的测试图像
figure('Name', '通用内置测试图像集', 'NumberTitle', 'off', 'Position', [50, 50, 1400, 800]);
num_images = min(8, length(loaded_images));
for i = 1:num_images
    subplot(2, 4, i);
    if size(image_data{i}, 3) == 3
        imshow(image_data{i});
    else
        imshow(image_data{i});
    end
    [~, name, ext] = fileparts(loaded_images{i});
    title(sprintf('%s%s', name, ext), 'FontSize', 10);
end
sgtitle('MATLAB通用内置测试图像', 'FontSize', 16, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '通用测试图像集.png'));

%% 3. 灰度变换处理（使用cameraman作为主测试图）
fprintf('开始灰度变换处理...\n');
MainImg = image_data{1}; % 使用第一个图像（通常是cameraman）

% 确保是灰度图像
if size(MainImg, 3) == 3
    MainImg = rgb2gray(MainImg);
end

%% 3.1 线性变换实验
alpha_set = [0.6, 1.0, 1.6, 2.0, -0.4, -1.0];
beta_set = [40, -30, 0, 60, 120, 200];

figure('Name', '线性变换效果', 'NumberTitle', 'off', 'Position', [100, 100, 1200, 800]);
for k = 1:6
    ProcessedImg = alpha_set(k) * double(MainImg) + beta_set(k);
    ProcessedImg = uint8(max(0, min(255, ProcessedImg)));
    subplot(2, 3, k);
    imshow(ProcessedImg);
    title(sprintf('α=%.1f, β=%d', alpha_set(k), beta_set(k)), 'FontSize', 10);
end
sgtitle('线性变换: I_{out} = α×I_{in} + β', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '线性变换效果.png'));

%% 3.2 图像反转处理（使用pout图像）
fprintf('进行图像反转处理...\n');
if length(image_data) >= 2
    PoutImg = image_data{2};
    if size(PoutImg, 3) == 3
        PoutImg = rgb2gray(PoutImg);
    end
else
    PoutImg = MainImg;
end

PoutImg_inverted = imcomplement(PoutImg);

figure('Name', '图像反转对比', 'NumberTitle', 'off', 'Position', [100, 100, 900, 400]);
subplot(1, 3, 1); imshow(PoutImg); title('原始图像 (pout)');
subplot(1, 3, 2); imshow(PoutImg_inverted); title('反转后图像');
subplot(1, 3, 3); imshow(imadjust(PoutImg)); title('对比度调整');
sgtitle('图像反转与对比度调整', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '图像反转效果.png'));

%% 3.3 对比度拉伸（使用coins图像）
fprintf('执行对比度拉伸...\n');
if length(image_data) >= 4
    CoinImg = image_data{4};
    if size(CoinImg, 3) == 3
        CoinImg = rgb2gray(CoinImg);
    end
else
    CoinImg = MainImg;
end

% 自动对比度拉伸
CoinImg_stretched = imadjust(CoinImg, stretchlim(CoinImg), []);

figure('Name', '对比度拉伸效果', 'NumberTitle', 'off', 'Position', [100, 100, 900, 400]);
subplot(1, 3, 1); imshow(CoinImg); title('原始硬币图像');
subplot(1, 3, 2); imshow(CoinImg_stretched); title('对比度拉伸后');
subplot(1, 3, 3); 
low_high = stretchlim(CoinImg);
plot(0:255, 0:255, 'k--', 'LineWidth', 1); hold on;
x = [0 low_high(1)*255 low_high(2)*255 255];
y = [0 0 255 255];
plot(x, y, 'r-', 'LineWidth', 2);
xlabel('输入灰度'); ylabel('输出灰度'); 
title('拉伸映射曲线'); grid on;
xlim([0 255]); ylim([0 255]);
sgtitle('对比度拉伸效果演示', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '对比度拉伸.png'));

%% 3.4 非线性变换：对数增强（使用moon图像）
fprintf('进行对数变换增强...\n');
% 检查moon图像是否存在
if exist('moon.tif', 'file')
    MoonImg = imread('moon.tif');
else
    % 如果没有moon图像，使用其他低对比度图像
    MoonImg = PoutImg;
end

log_const = 30;
MoonImg_log = log_const * log(1 + double(MoonImg));
MoonImg_log = uint8(255 * mat2gray(MoonImg_log));

figure('Name', '对数变换效果', 'NumberTitle', 'off', 'Position', [100, 100, 900, 400]);
subplot(1, 3, 1); imshow(MoonImg); title('原始图像');
subplot(1, 3, 2); imshow(MoonImg_log); title(sprintf('对数变换 c=%d', log_const));
subplot(1, 3, 3); imshow(histeq(MoonImg)); title('直方图均衡化对比');
sgtitle('非线性变换效果对比', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '对数变换效果.png'));

%% 3.5 幂律变换（Gamma校正）（使用tire图像）
fprintf('进行Gamma变换...\n');
% 检查tire图像是否存在
if exist('tire.tif', 'file')
    TireImg = imread('tire.tif');
else
    % 如果没有tire图像，使用rice图像
    if length(image_data) >= 3
        TireImg = image_data{3};
        if size(TireImg, 3) == 3
            TireImg = rgb2gray(TireImg);
        end
    else
        TireImg = MainImg;
    end
end

gamma_values = [0.2, 0.6, 1.0, 1.5, 2.2, 3.0];

figure('Name', 'Gamma变换效果', 'NumberTitle', 'off', 'Position', [100, 100, 1200, 800]);
for idx = 1:6
    TireImg_gamma = double(TireImg) .^ gamma_values(idx);
    TireImg_gamma = uint8(255 * mat2gray(TireImg_gamma));
    subplot(2, 3, idx);
    imshow(TireImg_gamma);
    if gamma_values(idx) == 1.0
        title(sprintf('γ=%.1f (原始)', gamma_values(idx)), 'FontSize', 10);
    else
        title(sprintf('γ=%.1f', gamma_values(idx)), 'FontSize', 10);
    end
end
sgtitle('幂律变换（Gamma校正）效果', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, 'Gamma变换效果.png'));

%% 4. 直方图均衡化处理（使用rice图像）
fprintf('执行直方图均衡化...\n');
if length(image_data) >= 3
    RiceImg = image_data{3};
    if size(RiceImg, 3) == 3
        RiceImg = rgb2gray(RiceImg);
    end
else
    RiceImg = MainImg;
end

RiceImg_eq = histeq(RiceImg);

figure('Name', '直方图均衡化效果', 'NumberTitle', 'off', 'Position', [100, 100, 1000, 800]);
subplot(2, 2, 1); imshow(RiceImg); title('原始图像 (rice)');
subplot(2, 2, 2); imshow(RiceImg_eq); title('均衡化后图像');
subplot(2, 2, 3); imhist(RiceImg); title('原始直方图'); 
grid on; xlim([0 255]); ylabel('像素频率');
subplot(2, 2, 4); imhist(RiceImg_eq); title('均衡化直方图');
grid on; xlim([0 255]); ylabel('像素频率');
sgtitle('直方图均衡化效果演示', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '直方图均衡化.png'));

%% 5. 空间域滤波处理（平滑）
fprintf('开始空间滤波处理...\n');

%% 5.1 均值滤波（使用cameraman图像）
filter_sizes = [3, 7, 11];

figure('Name', '均值滤波效果', 'NumberTitle', 'off', 'Position', [100, 100, 1000, 800]);
subplot(2, 2, 1); imshow(MainImg); title('原始图像');

for m = 1:3
    mean_kernel = fspecial('average', filter_sizes(m));
    Img_mean = imfilter(MainImg, mean_kernel, 'replicate');
    subplot(2, 2, m+1);
    imshow(Img_mean);
    title(sprintf('%d×%d均值滤波', filter_sizes(m), filter_sizes(m)), 'FontSize', 10);
end
sgtitle('均值滤波效果演示', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '均值滤波效果.png'));

%% 5.2 高斯滤波
sigma_values = [0.5, 1.5, 3.0];

figure('Name', '高斯滤波效果', 'NumberTitle', 'off', 'Position', [100, 100, 1000, 800]);
subplot(2, 2, 1); imshow(MainImg); title('原始图像');

for n = 1:3
    Img_gaussian = imgaussfilt(MainImg, sigma_values(n));
    subplot(2, 2, n+1);
    imshow(Img_gaussian);
    title(sprintf('高斯滤波 σ=%.1f', sigma_values(n)), 'FontSize', 10);
end
sgtitle('高斯滤波效果演示', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '高斯滤波效果.png'));

%% 6. 空间域滤波处理（锐化）
fprintf('开始图像锐化处理...\n');

%% 6.1 Sobel边缘检测（使用coins图像）
CoinImg_double = double(CoinImg);
Gradient_x = imfilter(CoinImg_double, fspecial('sobel')', 'replicate');
Gradient_y = imfilter(CoinImg_double, fspecial('sobel'), 'replicate');
Gradient_mag = sqrt(Gradient_x.^2 + Gradient_y.^2);
Gradient_mag = uint8(255 * mat2gray(Gradient_mag));

figure('Name', 'Sobel边缘检测', 'NumberTitle', 'off', 'Position', [100, 100, 1000, 800]);
subplot(2, 2, 1); imshow(CoinImg); title('原始图像');
subplot(2, 2, 2); imshow(Gradient_x, []); title('水平方向梯度');
subplot(2, 2, 3); imshow(Gradient_y, []); title('垂直方向梯度');
subplot(2, 2, 4); imshow(Gradient_mag); title('梯度幅值图像');
sgtitle('Sobel算子边缘检测', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, 'Sobel边缘检测.png'));

%% 6.2 Laplacian锐化
laplacian_filter = fspecial('laplacian', 0);
Img_laplacian = imfilter(double(MainImg), laplacian_filter, 'replicate');
Img_laplacian = uint8(255 * mat2gray(abs(Img_laplacian)));

figure('Name', 'Laplacian锐化效果', 'NumberTitle', 'off', 'Position', [100, 100, 900, 400]);
subplot(1, 3, 1); imshow(MainImg); title('原始图像');
subplot(1, 3, 2); imshow(Img_laplacian); title('Laplacian锐化');
subplot(1, 3, 3); 
enhanced = im2double(MainImg) + 0.3 * im2double(Img_laplacian);
enhanced = im2uint8(mat2gray(enhanced));
imshow(enhanced); title('锐化增强图像');
sgtitle('Laplacian锐化效果演示', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, 'Laplacian锐化.png'));

%% 7. 低对比度图像增强应用
fprintf('处理低对比度图像...\n');
% 使用pout图像作为低对比度示例
PoutImg_enhanced1 = imadjust(PoutImg, stretchlim(PoutImg), []);
PoutImg_enhanced2 = histeq(PoutImg);

figure('Name', '低对比度图像增强', 'NumberTitle', 'off', 'Position', [100, 100, 1200, 800]);
subplot(2, 3, 1); imshow(PoutImg); title('原始低对比度图像');
subplot(2, 3, 2); imshow(PoutImg_enhanced1); title('对比度拉伸');
subplot(2, 3, 3); imshow(PoutImg_enhanced2); title('直方图均衡化');

subplot(2, 3, 4); imhist(PoutImg); title('原始直方图'); 
grid on; xlim([0 255]); ylabel('像素数量');
subplot(2, 3, 5); imhist(PoutImg_enhanced1); title('拉伸后直方图');
grid on; xlim([0 255]); ylabel('像素数量');
subplot(2, 3, 6); imhist(PoutImg_enhanced2); title('均衡化后直方图');
grid on; xlim([0 255]); ylabel('像素数量');
sgtitle('低对比度图像增强方法对比', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '低对比度图像增强.png'));

%% 8. 点运算与邻域运算原理对比
fprintf('演示点运算与邻域运算区别...\n');
% 使用图像的局部区域
Region = MainImg(80:130, 80:130);

% 点运算：Gamma校正
PointOperation = imadjust(Region, [], [], 0.4);

% 邻域运算：高斯滤波
NeighborhoodOperation = imgaussfilt(Region, 1.2);

figure('Name', '运算原理对比', 'NumberTitle', 'off', 'Position', [100, 100, 1200, 400]);
subplot(1, 4, 1); imshow(Region); title('原始局部区域');
subplot(1, 4, 2); imshow(PointOperation); title('点运算\n(Gamma=0.4)');
subplot(1, 4, 3); imshow(NeighborhoodOperation); title('邻域运算\n(高斯滤波)');
subplot(1, 4, 4); 
plot(1:51, Region(25,:), 'b-', 'LineWidth', 1.5); hold on;
plot(1:51, PointOperation(25,:), 'r-', 'LineWidth', 1.5);
plot(1:51, NeighborhoodOperation(25,:), 'g-', 'LineWidth', 1.5);
legend('原图', '点运算', '邻域运算', 'Location', 'best');
xlabel('像素位置'); ylabel('灰度值'); title('像素值变化曲线');
grid on;
sgtitle('点运算与邻域运算原理对比', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '运算原理对比.png'));

%% 9. 综合效果展示
fprintf('生成综合效果展示...\n');
methods_list = {'原始图像', '线性变换', 'Gamma变换', '直方图均衡', ...
                '均值滤波', '高斯滤波', 'Sobel边缘', 'Laplacian锐化'};
results_cell = cell(1, 8);

% 生成各种处理结果
results_cell{1} = MainImg;
results_cell{2} = uint8(1.6 * double(MainImg) + 40);
results_cell{3} = uint8(255 * mat2gray(double(MainImg) .^ 0.6));
results_cell{4} = histeq(MainImg);
results_cell{5} = imfilter(MainImg, fspecial('average', 7), 'replicate');
results_cell{6} = imgaussfilt(MainImg, 1.5);
sobel_result = imfilter(double(MainImg), fspecial('sobel')', 'replicate');
results_cell{7} = uint8(255 * mat2gray(abs(sobel_result)));
results_cell{8} = Img_laplacian;

figure('Name', '综合处理效果展示', 'NumberTitle', 'off', 'Position', [50, 50, 1600, 800]);
for p = 1:8
    subplot(2, 4, p);
    imshow(results_cell{p});
    title(methods_list{p}, 'FontSize', 11, 'FontWeight', 'bold');
end
sgtitle('空间域图像增强方法综合展示', 'FontSize', 16, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '综合处理效果.png'));

%% 10. 保存实验参数和结果信息
fprintf('保存实验参数信息...\n');
paramFile = fullfile(resultDir, '实验参数记录.txt');
fid = fopen(paramFile, 'w');
fprintf(fid, '数字图像处理实验二 - 参数记录\n');
fprintf(fid, '实验完成时间: %s\n\n', datestr(now));

fprintf(fid, '=== 使用测试图像 ===\n');
for i = 1:length(loaded_images)
    fprintf(fid, '%d. %s\n', i, loaded_images{i});
end

fprintf(fid, '\n=== 线性变换参数 ===\n');
for q = 1:6
    fprintf(fid, '参数组 %d: α=%.1f, β=%d\n', q, alpha_set(q), beta_set(q));
end

fprintf(fid, '\n=== Gamma变换参数 ===\n');
for r = 1:6
    fprintf(fid, 'Gamma值 %d: γ=%.1f\n', r, gamma_values(r));
end

fprintf(fid, '\n=== 空间滤波参数 ===\n');
fprintf(fid, '均值滤波核尺寸: %s\n', mat2str(filter_sizes));
fprintf(fid, '高斯滤波标准差: %s\n', mat2str(sigma_values));

fprintf(fid, '\n=== 生成结果文件 ===\n');
resultFiles = dir(fullfile(resultDir, '*.png'));
for s = 1:length(resultFiles)
    fprintf(fid, '%02d. %s\n', s, resultFiles(s).name);
end

fprintf(fid, '\n=== 实验结论 ===\n');
fprintf(fid, '1. 成功完成所有实验要求\n');
fprintf(fid, '2. 灰度变换能有效调整图像特性\n');
fprintf(fid, '3. 空间滤波实现平滑和锐化效果\n');
fprintf(fid, '4. 点运算与邻域运算原理清晰\n');

fclose(fid);

%% 11. 实验完成总结
fprintf('\n============================================\n');
fprintf('数字图像处理实验二 - 通用图像测试版\n');
fprintf('结果保存文件夹: %s\n', resultDir);
fprintf('生成图像数量: %d 张PNG图像\n', length(dir(fullfile(resultDir, '*.png'))));
fprintf('参数记录文件: %s\n', paramFile);

fprintf('\n成功加载的图像:\n');
for i = 1:length(loaded_images)
    fprintf('  • %s\n', loaded_images{i});
end

fprintf('\n完成实验内容:\n');
fprintf('1. ✅ 灰度变换（线性/非线性）\n');
fprintf('2. ✅ 直方图均衡化\n');
fprintf('3. ✅ 空间滤波（平滑/锐化）\n');
fprintf('4. ✅ 低对比度图像增强\n');
fprintf('5. ✅ 点运算与邻域运算对比\n');
fprintf('============================================\n');

%% 12. 创建所有结果的缩略图预览
fprintf('创建结果缩略图预览...\n');
% 获取所有生成的PNG文件
pngFiles = dir(fullfile(resultDir, '*.png'));
numResults = min(12, length(pngFiles)); % 最多显示12个

if numResults > 0
    figure('Name', '实验结果预览', 'NumberTitle', 'off', ...
           'Position', [50, 50, 1600, 1000]);
    
    rows = ceil(numResults/4);
    for i = 1:numResults
        subplot(rows, 4, i);
        img_path = fullfile(resultDir, pngFiles(i).name);
        img_preview = imread(img_path);
        imshow(img_preview);
        title(pngFiles(i).name, 'Interpreter', 'none', 'FontSize', 9);
    end
    sgtitle('实验二所有结果预览', 'FontSize', 16, 'FontWeight', 'bold');
    saveas(gcf, fullfile(resultDir, '所有结果预览.png'));
    fprintf('结果预览图已保存\n');
end

fprintf('\n实验全部完成！\n');