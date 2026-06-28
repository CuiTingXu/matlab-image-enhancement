%% ============================================
% 数字图像处理 实验二：空间域图像增强
% 完成时间：2024-10-30
% 说明：本代码完成实验二所有图像处理任务
% 结果保存至"实验二结果图"文件夹
%% ============================================

clear; clc; close all;

%% 1. 创建保存结果的文件夹
resultDir = '实验二结果图';
if ~exist(resultDir, 'dir')
    mkdir(resultDir);
    fprintf('创建文件夹: %s\n', resultDir);
else
    fprintf('文件夹已存在: %s\n', resultDir);
end

%% 2. 读取内置测试图像
fprintf('读取内置测试图像...\n');
img1 = imread('cameraman.tif');      % 灰度图像
img2 = imread('pout.tif');           % 灰度图像，动态范围较低
img3 = imread('rice.png');           % 灰度图像
img4 = imread('peppers.png');        % 彩色图像
img5 = rgb2gray(img4);               % 转为灰度图像

% 显示原始图像
figure('Name', '原始测试图像', 'NumberTitle', 'off', 'Position', [100, 100, 1200, 600]);
subplot(2, 3, 1); imshow(img1); title('cameraman.tif');
subplot(2, 3, 2); imshow(img2); title('pout.tif');
subplot(2, 3, 3); imshow(img3); title('rice.png');
subplot(2, 3, 4); imshow(img4); title('peppers.png (彩色)');
subplot(2, 3, 5); imshow(img5); title('peppers.png (灰度)');
text(0.5, 0.1, '原始测试图像', 'Units', 'normalized', 'FontSize', 12, ...
    'FontWeight', 'bold', 'HorizontalAlignment', 'center');
saveas(gcf, fullfile(resultDir, '原始测试图像.png'));

%% 3. 灰度变换（点操作）
fprintf('开始灰度变换处理...\n');

%% 3.1 线性变换：g = a * f + b (使用6组参数)
I = img1; % 使用cameraman作为主要处理图像
a_values = [1, 1, 1.5, 0.8, -0.5, -1];
b_values = [50, -50, 0, 0, 0, 255];

figure('Name', '线性变换', 'NumberTitle', 'off', 'Position', [100, 100, 1200, 800]);
for i = 1:6
    J = a_values(i) * double(I) + b_values(i);
    J = uint8(max(0, min(255, J))); % 限制在0-255范围内
    subplot(2, 3, i);
    imshow(J);
    title(sprintf('a=%.1f, b=%d', a_values(i), b_values(i)), 'FontSize', 10);
end
sgtitle('线性变换: g = a*f + b', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '线性变换.png'));

%% 3.2 图像反转（使用imadjust）
fprintf('执行图像反转...\n');
I_rev = imadjust(I, [0 1], [1 0]); % 或使用 imcomplement(I)

figure('Name', '图像反转', 'NumberTitle', 'off', 'Position', [100, 100, 800, 400]);
subplot(1, 2, 1); imshow(I); title('原图');
subplot(1, 2, 2); imshow(I_rev); title('图像反转');
sgtitle('图像反转: J = imadjust(I, [0 1], [1 0])', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '图像反转.png'));

%% 3.3 分段线性变换（对比度拉伸）
fprintf('执行分段线性变换...\n');
% 分段点设置
r1 = 0.3 * 255; s1 = 0.1 * 255;  % 第一段
r2 = 0.7 * 255; s2 = 0.9 * 255;  % 第二段

J = double(I);
% 三段线性变换
mask1 = J <= r1;
mask2 = (J > r1) & (J <= r2);
mask3 = J > r2;

J(mask1) = s1 / r1 * J(mask1);
J(mask2) = (s2 - s1) / (r2 - r1) * (J(mask2) - r1) + s1;
J(mask3) = (255 - s2) / (255 - r2) * (J(mask3) - r2) + s2;

J = uint8(max(0, min(255, J)));

figure('Name', '分段线性变换', 'NumberTitle', 'off', 'Position', [100, 100, 800, 400]);
subplot(1, 2, 1); imshow(I); title('原图');
subplot(1, 2, 2); imshow(J); title('分段线性变换');
sgtitle(sprintf('分段线性变换: r1=%.1f, s1=%.1f; r2=%.1f, s2=%.1f', ...
    r1, s1, r2, s2), 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '分段线性变换.png'));

%% 3.4 非线性变换：对数变换
fprintf('执行对数变换...\n');
c_log = 30; % 常数c
J_log = c_log * log(1 + double(I));
J_log = uint8(255 * mat2gray(J_log)); % 归一化并转为uint8

figure('Name', '对数变换', 'NumberTitle', 'off', 'Position', [100, 100, 800, 400]);
subplot(1, 2, 1); imshow(I); title('原图');
subplot(1, 2, 2); imshow(J_log); title(sprintf('对数变换 c=%.1f', c_log));
sgtitle('对数变换: g = c * log(1 + f)', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '对数变换.png'));

%% 3.5 非线性变换：幂律变换（Gamma变换）
fprintf('执行Gamma变换...\n');
c_gamma = 1;
gamma_values = [0.25, 0.5, 1.0, 1.5, 2.0, 4.0];

figure('Name', 'Gamma变换', 'NumberTitle', 'off', 'Position', [100, 100, 1200, 800]);
for i = 1:6
    J_gamma = c_gamma * (double(I) .^ gamma_values(i));
    J_gamma = uint8(255 * mat2gray(J_gamma)); % 归一化
    subplot(2, 3, i);
    imshow(J_gamma);
    if gamma_values(i) == 1.0
        title(sprintf('原图 (gamma=%.2f)', gamma_values(i)), 'FontSize', 10);
    else
        title(sprintf('gamma=%.2f', gamma_values(i)), 'FontSize', 10);
    end
end
sgtitle('幂律变换 (Gamma变换): g = c * f^{\gamma}', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, 'Gamma变换.png'));

%% 4. 直方图均衡化
fprintf('执行直方图均衡化...\n');
J_eq = histeq(I);

figure('Name', '直方图均衡化', 'NumberTitle', 'off', 'Position', [100, 100, 1000, 800]);
subplot(2, 2, 1); imshow(I); title('原图');
subplot(2, 2, 2); imshow(J_eq); title('直方图均衡化后');
subplot(2, 2, 3); imhist(I); title('原图直方图'); grid on;
subplot(2, 2, 4); imhist(J_eq); title('均衡化后直方图'); grid on;
sgtitle('直方图均衡化', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '直方图均衡化.png'));

%% 5. 空间滤波（平滑）
fprintf('开始空间滤波处理...\n');

%% 5.1 Box模板（均值滤波）
k_sizes = [3, 5, 7]; % 不同核尺寸

figure('Name', 'Box模板平滑', 'NumberTitle', 'off', 'Position', [100, 100, 1000, 800]);
subplot(2, 2, 1); imshow(I); title('原图');

for i = 1:3
    % 方法1: 使用imfilter和fspecial
    h_box = fspecial('average', k_sizes(i));
    J_box = imfilter(I, h_box, 'replicate');
    
    subplot(2, 2, i+1);
    imshow(J_box);
    title(sprintf('Box滤波核尺寸 %d×%d', k_sizes(i), k_sizes(i)), 'FontSize', 10);
end
sgtitle('Box模板平滑 (均值滤波)', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, 'Box模板平滑.png'));

%% 5.2 高斯模板平滑
sigma_values = [1, 2, 3]; % 不同sigma值

figure('Name', '高斯平滑', 'NumberTitle', 'off', 'Position', [100, 100, 1000, 800]);
subplot(2, 2, 1); imshow(I); title('原图');

for i = 1:3
    J_gauss = imgaussfilt(I, sigma_values(i));
    subplot(2, 2, i+1);
    imshow(J_gauss);
    title(sprintf('高斯滤波 σ=%.1f', sigma_values(i)), 'FontSize', 10);
end
sgtitle('高斯模板平滑', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '高斯平滑.png'));

%% 6. 空间滤波（锐化）
fprintf('开始图像锐化处理...\n');

%% 6.1 Sobel算子锐化
% 计算水平方向和垂直方向梯度
J_sobel_x = imfilter(double(I), fspecial('sobel')', 'replicate');
J_sobel_y = imfilter(double(I), fspecial('sobel'), 'replicate');
J_sobel_combined = sqrt(J_sobel_x.^2 + J_sobel_y.^2);
J_sobel_combined = uint8(255 * mat2gray(J_sobel_combined));

figure('Name', 'Sobel锐化', 'NumberTitle', 'off', 'Position', [100, 100, 1000, 800]);
subplot(2, 2, 1); imshow(I); title('原图');
subplot(2, 2, 2); imshow(J_sobel_x, []); title('Sobel水平方向梯度');
subplot(2, 2, 3); imshow(J_sobel_y, []); title('Sobel垂直方向梯度');
subplot(2, 2, 4); imshow(J_sobel_combined); title('Sobel梯度幅度');
sgtitle('Sobel算子锐化', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, 'Sobel锐化.png'));

%% 6.2 Laplacian算子锐化
% Laplacian滤波
h_lap = fspecial('laplacian', 0);
J_laplacian = imfilter(double(I), h_lap, 'replicate');
% 取绝对值并归一化
J_laplacian = uint8(255 * mat2gray(abs(J_laplacian)));

figure('Name', 'Laplacian锐化', 'NumberTitle', 'off', 'Position', [100, 100, 800, 400]);
subplot(1, 2, 1); imshow(I); title('原图');
subplot(1, 2, 2); imshow(J_laplacian); title('Laplacian锐化');
sgtitle('Laplacian算子锐化', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, 'Laplacian锐化.png'));

%% 7. 综合示例：低对比度图像增强（使用pout.tif）
fprintf('处理低对比度图像...\n');
I_low = img2; % pout.tif

% 方法1: 线性对比度拉伸
J_low_linear = imadjust(I_low, stretchlim(I_low), []);

% 方法2: 直方图均衡化
J_low_eq = histeq(I_low);

figure('Name', '低对比度图像增强', 'NumberTitle', 'off', 'Position', [100, 100, 1200, 800]);

% 第一行：图像显示
subplot(2, 3, 1); imshow(I_low); title('原图 (pout.tif)');
subplot(2, 3, 2); imshow(J_low_linear); title('线性对比度拉伸');
subplot(2, 3, 3); imshow(J_low_eq); title('直方图均衡化');

% 第二行：直方图显示
subplot(2, 3, 4); imhist(I_low); title('原图直方图'); grid on;
xlim([0 255]); ylabel('像素数量');
subplot(2, 3, 5); imhist(J_low_linear); title('拉伸后直方图'); grid on;
xlim([0 255]); ylabel('像素数量');
subplot(2, 3, 6); imhist(J_low_eq); title('均衡化后直方图'); grid on;
xlim([0 255]); ylabel('像素数量');

sgtitle('低对比度图像增强', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '低对比度图像增强.png'));

%% 8. 点运算与邻域运算对比示例
fprintf('生成点运算与邻域运算对比...\n');
% 选择一个小区域进行对比
I_roi = I(100:150, 100:150); % 50×50的区域

% 点运算示例：Gamma变换
J_point = imadjust(I_roi, [], [], 0.5); % Gamma=0.5

% 邻域运算示例：3×3均值滤波
J_neighbor = imfilter(I_roi, fspecial('average', 3), 'replicate');

figure('Name', '点运算与邻域运算对比', 'NumberTitle', 'off', 'Position', [100, 100, 1000, 400]);
subplot(1, 3, 1); imshow(I_roi); title('原始区域');
subplot(1, 3, 2); imshow(J_point); title('点运算 (Gamma=0.5)');
subplot(1, 3, 3); imshow(J_neighbor); title('邻域运算 (3×3均值滤波)');
sgtitle('点运算与邻域运算对比', 'FontSize', 12, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '点运算与邻域运算对比.png'));

%% 9. 总结：生成所有处理方法的综合对比
fprintf('生成综合对比图...\n');
methods = {'原图', '线性变换', 'Gamma变换', '直方图均衡化', 'Box平滑', '高斯平滑', 'Sobel锐化'};
images = cell(1, 7);

% 准备各方法的结果
images{1} = I; % 原图
images{2} = uint8(1.5 * double(I)); % 线性变换示例
images{3} = uint8(255 * mat2gray(double(I) .^ 0.5)); % Gamma变换示例
images{4} = histeq(I); % 直方图均衡化
images{5} = imfilter(I, fspecial('average', 5), 'replicate'); % Box平滑
images{6} = imgaussfilt(I, 2); % 高斯平滑
% Sobel锐化
sobel_result = imfilter(double(I), fspecial('sobel')', 'replicate');
images{7} = uint8(255 * mat2gray(abs(sobel_result))); % Sobel水平方向

figure('Name', '综合对比', 'NumberTitle', 'off', 'Position', [100, 100, 1400, 600]);
for i = 1:7
    subplot(2, 4, i);
    imshow(images{i});
    title(methods{i}, 'FontSize', 10, 'FontWeight', 'bold');
end
sgtitle('空间域图像增强方法综合对比', 'FontSize', 14, 'FontWeight', 'bold');
saveas(gcf, fullfile(resultDir, '综合对比.png'));

%% 10. 保存所有处理参数到文本文件
fprintf('保存处理参数...\n');
paramFile = fullfile(resultDir, '实验二处理参数.txt');
fid = fopen(paramFile, 'w');
fprintf(fid, '数字图像处理实验二 - 处理参数\n');
fprintf(fid, '生成时间: %s\n\n', datestr(now));

fprintf(fid, '=== 线性变换参数 ===\n');
for i = 1:6
    fprintf(fid, '参数组%d: a=%.1f, b=%d\n', i, a_values(i), b_values(i));
end

fprintf(fid, '\n=== Gamma变换参数 ===\n');
for i = 1:6
    fprintf(fid, 'gamma=%.2f\n', gamma_values(i));
end

fprintf(fid, '\n=== 空间滤波参数 ===\n');
fprintf(fid, 'Box滤波核尺寸: %s\n', mat2str(k_sizes));
fprintf(fid, '高斯滤波sigma值: %s\n', mat2str(sigma_values));

fprintf(fid, '\n=== 使用图像 ===\n');
fprintf(fid, '主要处理图像: cameraman.tif\n');
fprintf(fid, '低对比度图像: pout.tif\n');
fprintf(fid, '其他测试图像: rice.png, peppers.png\n');

fclose(fid);

%% 完成提示
fprintf('\n============================================\n');
fprintf('实验二处理完成！\n');
fprintf('所有结果图像已保存至文件夹: %s\n', resultDir);
fprintf('处理参数已保存至: %s\n', paramFile);
fprintf('共生成 %d 张结果图像\n', length(dir(fullfile(resultDir, '*.png'))));
fprintf('============================================\n');