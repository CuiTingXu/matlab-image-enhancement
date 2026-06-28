%% ============================================
% 数字图像处理实验二：生成Word版实验报告
% 创建时间：2024-10-30
% 说明：生成包含所有实验结果的Word报告
%% ============================================

clear; clc; close all;

%% 1. 检查Word支持
fprintf('检查MATLAB的Word报告生成功能...\n');

% 检查是否安装了Report Generator工具箱
if ~exist('mlreportgen.dom.Document', 'class')
    error('请先安装MATLAB Report Generator工具箱');
end

%% 2. 创建Word文档
fprintf('创建Word实验报告...\n');

% 创建报告文件名
reportFile = '数字图像处理_实验二_空间域图像增强_实验报告.docx';

% 创建Word文档对象
import mlreportgen.dom.*
import mlreportgen.report.*

% 如果文件已存在，删除
if exist(reportFile, 'file')
    delete(reportFile);
end

% 创建文档
doc = Document(reportFile, 'docx');

%% 3. 添加封面页
fprintf('添加封面页...\n');

% 添加标题
title = Paragraph('南通大学 电气与自动化学院');
title.Style = {HAlign('center'), Bold(true), FontSize('16pt')};
append(doc, title);

append(doc, Paragraph(' '));
append(doc, Paragraph(' '));

title2 = Paragraph('数字图像处理实验报告');
title2.Style = {HAlign('center'), Bold(true), FontSize('20pt')};
append(doc, title2);

append(doc, Paragraph(' '));
append(doc, Paragraph(' '));

subtitle = Paragraph('实验二：空间域图像增强');
subtitle.Style = {HAlign('center'), Bold(true), FontSize('16pt')};
append(doc, subtitle);

append(doc, Paragraph(' '));
append(doc, Paragraph(' '));
append(doc, Paragraph(' '));

% 添加信息表格
infoTable = Table(4);
infoTable.Style = {HAlign('center'), Width('80%')};

% 第一行
row1 = TableRow();
cell11 = TableEntry('课程名称：');
cell11.Style = {Bold(true), Width('20%')};
cell12 = TableEntry('数字图像处理');
cell12.Style = {Width('30%')};
cell13 = TableEntry('实验日期：');
cell13.Style = {Bold(true), Width('20%')};
cell14 = TableEntry(datestr(now, 'yyyy-mm-dd'));
cell14.Style = {Width('30%')};
append(row1, cell11);
append(row1, cell12);
append(row1, cell13);
append(row1, cell14);

% 第二行
row2 = TableRow();
cell21 = TableEntry('学生姓名：');
cell21.Style = {Bold(true)};
cell22 = TableEntry('__________');
cell22.Style = {};
cell23 = TableEntry('学号：');
cell23.Style = {Bold(true)};
cell24 = TableEntry('__________');
cell24.Style = {};
append(row2, cell21);
append(row2, cell22);
append(row2, cell23);
append(row2, cell24);

% 第三行
row3 = TableRow();
cell31 = TableEntry('专业班级：');
cell31.Style = {Bold(true)};
cell32 = TableEntry('__________');
cell32.Style = {};
cell33 = TableEntry('指导教师：');
cell33.Style = {Bold(true)};
cell34 = TableEntry('史珉');
cell34.Style = {};
append(row3, cell31);
append(row3, cell32);
append(row3, cell33);
append(row3, cell34);

% 第四行
row4 = TableRow();
cell41 = TableEntry('实验地点：');
cell41.Style = {Bold(true)};
cell42 = TableEntry('南通大学电气与自动化学院实验室');
cell42.ColSpan = 3; % 修复：使用直接属性设置
append(row4, cell41);
append(row4, cell42);

append(infoTable, row1);
append(infoTable, row2);
append(infoTable, row3);
append(infoTable, row4);

append(doc, infoTable);

% 添加空行
for i = 1:8
    append(doc, Paragraph(' '));
end

% 添加日期
dateStr = Paragraph(['南通 • ', datestr(now, 'yyyy年mm月dd日')]);
dateStr.Style = {HAlign('center'), FontSize('12pt')};
append(doc, dateStr);

% 添加分页符
append(doc, PageBreak());

%% 4. 添加实验目的与要求
fprintf('添加实验目的与要求...\n');

titleSec1 = Paragraph('一、实验目的与要求');
titleSec1.Style = {Bold(true), FontSize('14pt'), HAlign('left')};
append(doc, titleSec1);

append(doc, Paragraph(' '));

% 实验要求列表
requirements = {
    '掌握灰度变换的方法；'
    '理解并掌握点运算的实现方法；'
    '理解并掌握空间域平滑和锐化的方法；'
    '理解点运算与邻域运算的差别与联系。'
};

for i = 1:length(requirements)
    p = Paragraph(['（', num2str(i), '）', requirements{i}]);
    p.Style = {FontSize('12pt'), HAlign('left'), Outdent('0.5in')};
    append(doc, p);
end

append(doc, Paragraph(' '));

%% 5. 添加实验原理
fprintf('添加实验原理...\n');

titleSec2 = Paragraph('二、实验原理');
titleSec2.Style = {Bold(true), FontSize('14pt'), HAlign('left')};
append(doc, titleSec2);

append(doc, Paragraph(' '));

% 实验原理内容
theoryContent = {
    '空间域图像增强是在图像空间中直接对像素灰度值进行运算，主要包括点操作和区域操作两大类。'
    ' '
    '1. 点操作：直接对每个像素的灰度值进行变换'
    '   • 灰度变换：线性变换、分段线性变换、非线性变换（对数变换、幂律变换）'
    '   • 直方图变换：直方图均衡化'
    ' '
    '2. 区域操作：基于像素邻域的运算'
    '   • 空间滤波：'
    '     - 低通空间滤波器（平滑）：消除或减少噪声，模糊图像'
    '     - 高通空间滤波器（锐化）：加强细节和边缘信息'
    ' '
    '3. MATLAB主要函数：'
    '   • imadjust：灰度调整'
    '   • histeq：直方图均衡化'
    '   • imfilter：空间滤波'
    '   • fspecial：创建预定义滤波器'
    '   • imgaussfilt：高斯滤波'
};

for i = 1:length(theoryContent)
    p = Paragraph(theoryContent{i});
    p.Style = {FontSize('12pt'), HAlign('left')};
    append(doc, p);
end

append(doc, Paragraph(' '));
append(doc, PageBreak());

%% 6. 添加实验内容与步骤
fprintf('添加实验内容与步骤...\n');

titleSec3 = Paragraph('三、实验内容与步骤');
titleSec3.Style = {Bold(true), FontSize('14pt'), HAlign('left')};
append(doc, titleSec3);

append(doc, Paragraph(' '));

steps = {
    '1. 实验环境准备'
    '   使用MATLAB R2020b及以上版本，加载数字图像处理工具箱。'
    ' '
    '2. 读取测试图像'
    '   使用内置标准测试图像：cameraman.tif, pout.tif, rice.png, peppers.png。'
    ' '
    '3. 灰度变换实验'
    '   （1）线性变换：使用6组不同参数进行变换'
    '   （2）图像反转：使用imadjust函数实现'
    '   （3）分段线性变换：实现对比度拉伸'
    '   （4）非线性变换：对数变换和幂律变换'
    ' '
    '4. 直方图均衡化'
    '   使用histeq函数对图像进行直方图均衡化处理。'
    ' '
    '5. 空间滤波实验'
    '   （1）平滑处理：Box模板和高斯模板'
    '   （2）锐化处理：Sobel算子和Laplacian算子'
    ' '
    '6. 低对比度图像增强'
    '   对pout.tif图像进行线性对比度拉伸和直方图均衡化。'
    ' '
    '7. 结果保存与分析'
    '   所有处理结果保存为图像文件，并进行对比分析。'
};

for i = 1:length(steps)
    p = Paragraph(steps{i});
    p.Style = {FontSize('12pt'), HAlign('left')};
    append(doc, p);
end

append(doc, Paragraph(' '));

%% 7. 添加主要MATLAB代码
fprintf('添加主要MATLAB代码...\n');

titleSec4 = Paragraph('四、主要MATLAB代码');
titleSec4.Style = {Bold(true), FontSize('14pt'), HAlign('left')};
append(doc, titleSec4);

append(doc, Paragraph(' '));

% 读取代码文件（假设当前文件夹有experiment2.m）
codeFile = 'experiment2.m';
if exist(codeFile, 'file')
    codeContent = fileread(codeFile);
    
    % 添加代码标题
    codeTitle = Paragraph('实验二完整MATLAB代码：');
    codeTitle.Style = {Bold(true), FontSize('12pt')};
    append(doc, codeTitle);
    
    append(doc, Paragraph(' '));
    
    % 将代码添加到文档
    codePara = Paragraph(codeContent);
    codePara.Style = {...
        FontFamily('Courier New'), ...
        FontSize('10pt'), ...
        BackgroundColor([0.95 0.95 0.95]), ...
        WhiteSpace('preserve'), ...
        OuterMargin('0.5in') ...
    };
    append(doc, codePara);
else
    warning('未找到代码文件，请确保experiment2.m在当前目录');
    % 添加代码示例
    codeTitle = Paragraph('实验二主要代码（示例）：');
    codeTitle.Style = {Bold(true), FontSize('12pt')};
    append(doc, codeTitle);
    
    exampleCode = [
        '%% 1. 线性变换\n' ...
        'I = imread(''cameraman.tif'');\n' ...
        'J = imadjust(I, [0.3 0.7], []);\n' ...
        '\n' ...
        '%% 2. 直方图均衡化\n' ...
        'J_eq = histeq(I);\n' ...
        '\n' ...
        '%% 3. 高斯滤波\n' ...
        'J_gauss = imgaussfilt(I, 2);\n' ...
        '\n' ...
        '%% 4. Sobel锐化\n' ...
        'h = fspecial(''sobel'');\n' ...
        'J_sobel = imfilter(I, h);'
    ];
    
    codePara = Paragraph(exampleCode);
    codePara.Style = {FontFamily('Courier New'), FontSize('10pt'), ...
        BackgroundColor([0.95 0.95 0.95]), WhiteSpace('preserve')};
    append(doc, codePara);
end

append(doc, Paragraph(' '));
append(doc, PageBreak());

%% 8. 添加实验结果与分析
fprintf('添加实验结果与分析...\n');

titleSec5 = Paragraph('五、实验结果与分析');
titleSec5.Style = {Bold(true), FontSize('14pt'), HAlign('left')};
append(doc, titleSec5);

append(doc, Paragraph(' '));

%% 8.1 灰度变换结果
fprintf('添加灰度变换结果...\n');

subtitle1 = Paragraph('1. 灰度变换结果');
subtitle1.Style = {Bold(true), FontSize('13pt'), HAlign('left')};
append(doc, subtitle1);

append(doc, Paragraph(' '));

% 加载部分结果图像
resultDir = '实验二结果图';
if exist(resultDir, 'dir')
    % 线性变换结果
    linearImg = fullfile(resultDir, '线性变换.png');
    if exist(linearImg, 'file')
        imgTitle = Paragraph('（1）线性变换结果（6组不同参数）');
        imgTitle.Style = {Bold(true), FontSize('12pt')};
        append(doc, imgTitle);
        
        img = Image(linearImg);
        img.Style = {HAlign('center'), Width('6in')};
        append(doc, img);
        
        analysis = Paragraph('分析：线性变换g=af+b中，a控制对比度（a>1增强，0<a<1减弱，a<0反转），b控制亮度（b>0变亮，b<0变暗）。');
        analysis.Style = {FontSize('12pt'), Italic(true)};
        append(doc, analysis);
        
        append(doc, Paragraph(' '));
    else
        warning('未找到图像文件: %s', linearImg);
    end
    
    % Gamma变换结果
    gammaImg = fullfile(resultDir, 'Gamma变换.png');
    if exist(gammaImg, 'file')
        imgTitle = Paragraph('（2）Gamma变换结果（6个不同gamma值）');
        imgTitle.Style = {Bold(true), FontSize('12pt')};
        append(doc, imgTitle);
        
        img = Image(gammaImg);
        img.Style = {HAlign('center'), Width('6in')};
        append(doc, img);
        
        analysis = Paragraph('分析：Gamma变换是非线性变换，γ<1增强低灰度区域，γ>1增强高灰度区域，γ=1为原图。');
        analysis.Style = {FontSize('12pt'), Italic(true)};
        append(doc, analysis);
        
        append(doc, Paragraph(' '));
    else
        warning('未找到图像文件: %s', gammaImg);
    end
    
    % 直方图均衡化结果
    histeqImg = fullfile(resultDir, '直方图均衡化.png');
    if exist(histeqImg, 'file')
        imgTitle = Paragraph('（3）直方图均衡化结果');
        imgTitle.Style = {Bold(true), FontSize('12pt')};
        append(doc, imgTitle);
        
        img = Image(histeqImg);
        img.Style = {HAlign('center'), Width('5in')};
        append(doc, img);
        
        analysis = Paragraph('分析：直方图均衡化将原图的直方图分布变为均匀分布，增强了图像的整体对比度。');
        analysis.Style = {FontSize('12pt'), Italic(true)};
        append(doc, analysis);
        
        append(doc, Paragraph(' '));
    else
        warning('未找到图像文件: %s', histeqImg);
    end
else
    warning('未找到结果图文件夹: %s', resultDir);
end

append(doc, Paragraph(' '));
append(doc, PageBreak());

%% 8.2 空间滤波结果
fprintf('添加空间滤波结果...\n');

subtitle2 = Paragraph('2. 空间滤波结果');
subtitle2.Style = {Bold(true), FontSize('13pt'), HAlign('left')};
append(doc, subtitle2);

append(doc, Paragraph(' '));

if exist(resultDir, 'dir')
    % Box模板平滑结果
    boxImg = fullfile(resultDir, 'Box模板平滑.png');
    if exist(boxImg, 'file')
        imgTitle = Paragraph('（1）Box模板平滑（均值滤波）');
        imgTitle.Style = {Bold(true), FontSize('12pt')};
        append(doc, imgTitle);
        
        img = Image(boxImg);
        img.Style = {HAlign('center'), Width('5in')};
        append(doc, img);
        
        analysis = Paragraph('分析：Box模板是简单的均值滤波器，核尺寸越大，平滑效果越强，但图像越模糊。');
        analysis.Style = {FontSize('12pt'), Italic(true)};
        append(doc, analysis);
        
        append(doc, Paragraph(' '));
    else
        warning('未找到图像文件: %s', boxImg);
    end
    
    % 高斯平滑结果
    gaussImg = fullfile(resultDir, '高斯平滑.png');
    if exist(gaussImg, 'file')
        imgTitle = Paragraph('（2）高斯模板平滑');
        imgTitle.Style = {Bold(true), FontSize('12pt')};
        append(doc, imgTitle);
        
        img = Image(gaussImg);
        img.Style = {HAlign('center'), Width('5in')};
        append(doc, img);
        
        analysis = Paragraph('分析：高斯滤波使用高斯函数作为权值，σ越大平滑效果越强，能更好地保留边缘信息。');
        analysis.Style = {FontSize('12pt'), Italic(true)};
        append(doc, analysis);
        
        append(doc, Paragraph(' '));
    else
        warning('未找到图像文件: %s', gaussImg);
    end
    
    % Sobel锐化结果
    sobelImg = fullfile(resultDir, 'Sobel锐化.png');
    if exist(sobelImg, 'file')
        imgTitle = Paragraph('（3）Sobel算子锐化');
        imgTitle.Style = {Bold(true), FontSize('12pt')};
        append(doc, imgTitle);
        
        img = Image(sobelImg);
        img.Style = {HAlign('center'), Width('5in')};
        append(doc, img);
        
        analysis = Paragraph('分析：Sobel算子计算水平和垂直方向梯度，梯度幅度图能突出图像的边缘信息。');
        analysis.Style = {FontSize('12pt'), Italic(true)};
        append(doc, analysis);
        
        append(doc, Paragraph(' '));
    else
        warning('未找到图像文件: %s', sobelImg);
    end
end

%% 8.3 综合结果
fprintf('添加综合结果...\n');

subtitle3 = Paragraph('3. 综合实验结果');
subtitle3.Style = {Bold(true), FontSize('13pt'), HAlign('left')};
append(doc, subtitle3);

append(doc, Paragraph(' '));

if exist(resultDir, 'dir')
    % 低对比度图像增强
    enhanceImg = fullfile(resultDir, '低对比度图像增强.png');
    if exist(enhanceImg, 'file')
        imgTitle = Paragraph('（1）低对比度图像增强（pout.tif）');
        imgTitle.Style = {Bold(true), FontSize('12pt')};
        append(doc, imgTitle);
        
        img = Image(enhanceImg);
        img.Style = {HAlign('center'), Width('6in')};
        append(doc, img);
        
        analysis = Paragraph('分析：对于低对比度图像，线性对比度拉伸和直方图均衡化都能有效增强图像对比度。');
        analysis.Style = {FontSize('12pt'), Italic(true)};
        append(doc, analysis);
        
        append(doc, Paragraph(' '));
    else
        warning('未找到图像文件: %s', enhanceImg);
    end
    
    % 综合对比
    compareImg = fullfile(resultDir, '综合对比.png');
    if exist(compareImg, 'file')
        imgTitle = Paragraph('（2）空间域图像增强方法综合对比');
        imgTitle.Style = {Bold(true), FontSize('12pt')};
        append(doc, imgTitle);
        
        img = Image(compareImg);
        img.Style = {HAlign('center'), Width('7in')};
        append(doc, img);
        
        analysis = Paragraph('分析：不同增强方法各有特点，线性变换调整亮度和对比度，平滑滤波去噪但模糊，锐化滤波突出边缘但增强噪声。');
        analysis.Style = {FontSize('12pt'), Italic(true)};
        append(doc, analysis);
        
        append(doc, Paragraph(' '));
    else
        warning('未找到图像文件: %s', compareImg);
    end
end

append(doc, Paragraph(' '));
append(doc, PageBreak());

%% 9. 添加实验总结
fprintf('添加实验总结...\n');

titleSec6 = Paragraph('六、实验总结与体会');
titleSec6.Style = {Bold(true), FontSize('14pt'), HAlign('left')};
append(doc, titleSec6);

append(doc, Paragraph(' '));

summaryContent = {
    '1. 实验完成情况'
    '   本实验完成了所有要求的图像处理任务，包括灰度变换、直方图均衡化、空间滤波（平滑和锐化）等。'
    ' '
    '2. 实验结果分析'
    '   （1）灰度变换：线性变换简单有效，适合调整图像的整体亮度和对比度；非线性变换如Gamma变换能针对特定灰度范围进行增强。'
    '   （2）直方图均衡化：能有效增强低对比度图像，但可能过度增强噪声。'
    '   （3）空间滤波：平滑滤波能有效去除噪声但会模糊图像细节；锐化滤波能突出边缘但也会增强噪声。'
    ' '
    '3. 点运算与邻域运算比较'
    '   • 点运算：每个像素独立处理，计算简单快速，适合全局调整。'
    '   • 邻域运算：考虑像素间的空间关系，能实现平滑、锐化等复杂处理。'
    ' '
    '4. 实验体会'
    '   通过本次实验，深入理解了空间域图像增强的基本原理和实现方法，掌握了MATLAB图像处理工具箱的使用，'
    '   能够根据实际需求选择合适的增强方法，为后续图像处理学习打下坚实基础。'
    ' '
    '5. 存在的问题与改进'
    '   • 某些增强方法（如直方图均衡化）可能过度增强噪声'
    '   • 空间滤波的核参数需要根据图像特点手动调整'
    '   • 未来可以尝试结合多种增强方法，或使用自适应参数调整'
};

for i = 1:length(summaryContent)
    p = Paragraph(summaryContent{i});
    p.Style = {FontSize('12pt'), HAlign('left')};
    append(doc, p);
end

append(doc, Paragraph(' '));

%% 10. 添加参考文献
fprintf('添加参考文献...\n');

titleSec7 = Paragraph('七、参考文献');
titleSec7.Style = {Bold(true), FontSize('14pt'), HAlign('left')};
append(doc, titleSec7);

append(doc, Paragraph(' '));

references = {
    '[1] 冈萨雷斯. 数字图像处理（第四版）[M]. 电子工业出版社, 2020.'
    '[2] MATLAB Documentation. Image Processing Toolbox User''s Guide.'
    '[3] 史珉. 数字图像处理实验指导书. 南通大学, 2024.'
    '[4] OpenCV Documentation. https://docs.opencv.org/'
};

for i = 1:length(references)
    p = Paragraph(references{i});
    p.Style = {FontSize('12pt'), HAlign('left')};
    append(doc, p);
end

%% 11. 添加附录（处理参数）
fprintf('添加附录...\n');
append(doc, PageBreak());

titleSec8 = Paragraph('附录：实验处理参数');
titleSec8.Style = {Bold(true), FontSize('14pt'), HAlign('left')};
append(doc, titleSec8);

append(doc, Paragraph(' '));

% 创建参数表格
paramTable = Table(3);
paramTable.Style = {Width('90%'), Border('single'), HAlign('center')};
paramTable.TableEntriesStyle = {HAlign('center'), VAlign('middle')};

% 表头
headerRow = TableRow();
header1 = TableEntry('处理类型');
header1.Style = {Bold(true), BackgroundColor([0.9 0.9 0.9])};
header2 = TableEntry('参数');
header2.Style = {Bold(true), BackgroundColor([0.9 0.9 0.9])};
header3 = TableEntry('说明');
header3.Style = {Bold(true), BackgroundColor([0.9 0.9 0.9])};
append(headerRow, header1);
append(headerRow, header2);
append(headerRow, header3);
append(paramTable, headerRow);

% 线性变换参数
row1 = TableRow();
cell11 = TableEntry('线性变换');
cell12 = TableEntry('a=[1,1,1.5,0.8,-0.5,-1]\nb=[50,-50,0,0,0,255]');
cell13 = TableEntry('6组不同参数');
append(row1, cell11);
append(row1, cell12);
append(row1, cell13);
append(paramTable, row1);

% Gamma变换参数
row2 = TableRow();
cell21 = TableEntry('Gamma变换');
cell22 = TableEntry('γ=[0.25,0.5,1.0,1.5,2.0,4.0]');
cell23 = TableEntry('6个不同gamma值');
append(row2, cell21);
append(row2, cell22);
append(row2, cell23);
append(paramTable, row2);

% Box滤波参数
row3 = TableRow();
cell31 = TableEntry('Box模板平滑');
cell32 = TableEntry('核尺寸=[3,5,7]');
cell33 = TableEntry('3种不同尺寸');
append(row3, cell31);
append(row3, cell32);
append(row3, cell33);
append(paramTable, row3);

% 高斯滤波参数
row4 = TableRow();
cell41 = TableEntry('高斯模板平滑');
cell42 = TableEntry('σ=[1,2,3]');
cell43 = TableEntry('3种不同sigma值');
append(row4, cell41);
append(row4, cell42);
append(row4, cell43);
append(paramTable, row4);

% 测试图像
row5 = TableRow();
cell51 = TableEntry('测试图像');
cell52 = TableEntry('cameraman.tif, pout.tif,\nrice.png, peppers.png');
cell53 = TableEntry('MATLAB内置标准图');
append(row5, cell51);
append(row5, cell52);
append(row5, cell53);
append(paramTable, row5);

append(doc, paramTable);

%% 12. 关闭文档并保存
fprintf('保存Word文档...\n');
close(doc);

%% 13. 显示完成信息
fprintf('\n============================================\n');
fprintf('Word版实验报告生成完成！\n');
fprintf('报告文件：%s\n', reportFile);
if exist(reportFile, 'file')
    fileInfo = dir(reportFile);
    fprintf('文件大小：%.2f MB\n', fileInfo.bytes/1024/1024);
else
    fprintf('警告：报告文件可能未正确生成\n');
end

fprintf('报告包含：\n');
fprintf('  • 封面页\n');
fprintf('  • 实验目的与要求\n');
fprintf('  • 实验原理\n');
fprintf('  • 实验内容与步骤\n');
fprintf('  • 主要MATLAB代码\n');
fprintf('  • 实验结果与分析（包含图像）\n');
fprintf('  • 实验总结与体会\n');
fprintf('  • 参考文献\n');
fprintf('  • 附录\n');
fprintf('============================================\n');

%% 14. 尝试打开Word文档（如果系统支持）
fprintf('尝试打开生成的Word文档...\n');
try
    if ispc
        winopen(reportFile);
    elseif ismac
        system(['open "', reportFile, '"']);
    else
        fprintf('请在文件管理器中打开：%s\n', reportFile);
    end
catch
    fprintf('无法自动打开文档，请手动打开：%s\n', reportFile);
end