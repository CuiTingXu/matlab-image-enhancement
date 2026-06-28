#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
数字图像处理实验二报告生成脚本
基于main.m代码和实验结果图生成Word实验报告
"""

from docx import Document
from docx.shared import Pt, Inches, RGBColor, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
import os
from datetime import datetime


def set_cell_border(cell, **kwargs):
    """设置表格单元格边框"""
    tc = cell._tc
    tcPr = tc.get_or_add_tcPr()
    tcBorders = tcPr.first_child_found_in('w:tcBorders')
    if tcBorders is None:
        tcBorders = parse_xml(r'<w:tcBorders %s/>' % nsdecls('w'))
        tcPr.append(tcBorders)
    
    for edge in ('start', 'top', 'end', 'bottom', 'insideH', 'insideV'):
        edge_data = kwargs.get(edge)
        if edge_data:
            tag = 'w:{}'.format(edge)
            element = tcBorders.find(qn(tag))
            if element is None:
                element = parse_xml(r'<w:{} {}/>'.format(edge, nsdecls('w')))
                tcBorders.append(element)
            for key in ["sz", "val", "color", "space", "shadow"]:
                if key in edge_data:
                    element.set(qn('w:{}'.format(key)), str(edge_data[key]))


def add_heading_custom(doc, text, level=1):
    """添加自定义标题"""
    heading = doc.add_heading(level=level)
    run = heading.add_run(text)
    run.font.name = '黑体'
    run._element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')
    if level == 1:
        run.font.size = Pt(16)
    elif level == 2:
        run.font.size = Pt(14)
    else:
        run.font.size = Pt(12)
    run.font.bold = True
    return heading


def add_paragraph_custom(doc, text, alignment='left', bold=False, font_size=12):
    """添加自定义段落"""
    para = doc.add_paragraph()
    run = para.add_run(text)
    run.font.name = '宋体'
    run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
    run.font.size = Pt(font_size)
    run.font.bold = bold
    
    if alignment == 'center':
        para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    elif alignment == 'right':
        para.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    else:
        para.alignment = WD_ALIGN_PARAGRAPH.LEFT
    
    return para


def add_image_with_caption(doc, image_path, caption, width=6.0):
    """添加图片及其标题"""
    if os.path.exists(image_path):
        # 添加图片
        para = doc.add_paragraph()
        para.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = para.add_run()
        run.add_picture(image_path, width=Inches(width))
        
        # 添加图片说明
        caption_para = doc.add_paragraph()
        caption_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = caption_para.add_run(caption)
        run.font.name = '宋体'
        run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
        run.font.size = Pt(10)
        run.italic = True
    else:
        print(f"警告: 图片文件不存在 - {image_path}")


def generate_report():
    """生成实验报告主函数"""
    
    # 创建Word文档
    doc = Document()
    
    # 设置默认字体
    doc.styles['Normal'].font.name = '宋体'
    doc.styles['Normal']._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
    doc.styles['Normal'].font.size = Pt(12)
    
    # 结果图文件夹路径
    result_dir = '实验二结果图'
    
    # ==================== 封面页 ====================
    # 添加标题
    title = doc.add_paragraph()
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = title.add_run('南通大学 电气与自动化学院')
    run.font.name = '黑体'
    run._element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')
    run.font.size = Pt(16)
    run.font.bold = True
    
    doc.add_paragraph()
    doc.add_paragraph()
    
    title2 = doc.add_paragraph()
    title2.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = title2.add_run('数字图像处理实验报告')
    run.font.name = '黑体'
    run._element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')
    run.font.size = Pt(20)
    run.font.bold = True
    
    doc.add_paragraph()
    doc.add_paragraph()
    
    subtitle = doc.add_paragraph()
    subtitle.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = subtitle.add_run('实验二：空间域图像增强')
    run.font.name = '黑体'
    run._element.rPr.rFonts.set(qn('w:eastAsia'), '黑体')
    run.font.size = Pt(16)
    run.font.bold = True
    
    doc.add_paragraph()
    doc.add_paragraph()
    
    # 添加信息表格
    table = doc.add_table(rows=4, cols=4)
    table.style = 'Table Grid'
    table.alignment = WD_ALIGN_PARAGRAPH.CENTER
    
    # 表格内容
    table_data = [
        ['课程名称:', '数字图像处理', '实验日期:', datetime.now().strftime('%Y-%m-%d')],
        ['学生姓名:', '__________', '学号:', '__________'],
        ['专业班级:', '__________', '指导教师:', '史珉'],
        ['实验地点:', '南通大学电气与自动化学院实验室', '', '']
    ]
    
    for i, row_data in enumerate(table_data):
        row = table.rows[i]
        for j, cell_text in enumerate(row_data):
            cell = row.cells[j]
            cell.text = cell_text
            # 设置字体
            for paragraph in cell.paragraphs:
                for run in paragraph.runs:
                    run.font.name = '宋体'
                    run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
                    run.font.size = Pt(11)
    
    # 合并最后一行的后三列
    table.rows[3].cells[1].merge(table.rows[3].cells[3])
    
    for _ in range(8):
        doc.add_paragraph()
    
    date_para = doc.add_paragraph()
    date_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = date_para.add_run(f'南通 • {datetime.now().strftime("%Y年%m月%d日")}')
    run.font.name = '宋体'
    run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
    run.font.size = Pt(12)
    
    # 分页
    doc.add_page_break()
    
    # ==================== 一、实验目的与要求 ====================
    add_heading_custom(doc, '一、实验目的与要求', level=1)
    doc.add_paragraph()
    
    requirements = [
        '掌握灰度变换的方法；',
        '理解并掌握点运算的实现方法；',
        '理解并掌握空间域平滑和锐化的方法；',
        '理解点运算与邻域运算的差别与联系。'
    ]
    
    for i, req in enumerate(requirements, 1):
        add_paragraph_custom(doc, f'（{i}）{req}')
    
    doc.add_paragraph()
    
    # ==================== 二、实验原理 ====================
    add_heading_custom(doc, '二、实验原理', level=1)
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '空间域图像增强是在图像空间中直接对像素灰度值进行运算，主要包括点操作和区域操作两大类。')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '1. 点操作：直接对每个像素的灰度值进行变换', bold=True)
    add_paragraph_custom(doc, '   • 灰度变换：线性变换、分段线性变换、非线性变换（对数变换、幂律变换）')
    add_paragraph_custom(doc, '   • 直方图变换：直方图均衡化')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '2. 区域操作：基于像素邻域的运算', bold=True)
    add_paragraph_custom(doc, '   • 空间滤波：')
    add_paragraph_custom(doc, '     - 低通空间滤波器（平滑）：消除或减少噪声，模糊图像')
    add_paragraph_custom(doc, '     - 高通空间滤波器（锐化）：加强细节和边缘信息')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '3. MATLAB主要函数：', bold=True)
    add_paragraph_custom(doc, '   • imadjust：灰度调整')
    add_paragraph_custom(doc, '   • histeq：直方图均衡化')
    add_paragraph_custom(doc, '   • imfilter：空间滤波')
    add_paragraph_custom(doc, '   • fspecial：创建预定义滤波器')
    add_paragraph_custom(doc, '   • imgaussfilt：高斯滤波')
    
    doc.add_paragraph()
    doc.add_page_break()
    
    # ==================== 三、实验内容与步骤 ====================
    add_heading_custom(doc, '三、实验内容与步骤', level=1)
    doc.add_paragraph()
    
    steps = [
        ('1. 实验环境准备', '使用MATLAB R2020b及以上版本，加载数字图像处理工具箱。'),
        ('2. 读取测试图像', '使用内置标准测试图像：cameraman.tif, pout.tif, rice.png, peppers.png。'),
        ('3. 灰度变换实验', 
         '（1）线性变换：使用6组不同参数进行变换\n'
         '（2）图像反转：使用imadjust函数实现\n'
         '（3）分段线性变换：实现对比度拉伸\n'
         '（4）非线性变换：对数变换和幂律变换'),
        ('4. 直方图均衡化', '使用histeq函数对图像进行直方图均衡化处理。'),
        ('5. 空间滤波实验', 
         '（1）平滑处理：Box模板和高斯模板\n'
         '（2）锐化处理：Sobel算子和Laplacian算子'),
        ('6. 低对比度图像增强', '对pout.tif图像进行线性对比度拉伸和直方图均衡化。'),
        ('7. 结果保存与分析', '所有处理结果保存为图像文件，并进行对比分析。')
    ]
    
    for title, content in steps:
        add_paragraph_custom(doc, title, bold=True)
        for line in content.split('\n'):
            add_paragraph_custom(doc, f'   {line}')
        doc.add_paragraph()
    
    doc.add_page_break()
    
    # ==================== 四、实验结果与分析 ====================
    add_heading_custom(doc, '四、实验结果与分析', level=1)
    doc.add_paragraph()
    
    # 1. 原始测试图像
    add_heading_custom(doc, '1. 原始测试图像', level=2)
    doc.add_paragraph()
    img_path = os.path.join(result_dir, '原始测试图像.png')
    add_image_with_caption(doc, img_path, '图1 原始测试图像', width=6.5)
    add_paragraph_custom(doc, '实验使用MATLAB内置标准图像进行处理，包括灰度图像和彩色图像。')
    doc.add_paragraph()
    
    # 2. 灰度变换结果
    add_heading_custom(doc, '2. 灰度变换结果', level=2)
    doc.add_paragraph()
    
    # 线性变换
    add_paragraph_custom(doc, '（1）线性变换', bold=True)
    img_path = os.path.join(result_dir, '线性变换.png')
    add_image_with_caption(doc, img_path, '图2 线性变换结果（6组不同参数）', width=6.5)
    add_paragraph_custom(doc, 
        '分析：线性变换 g=a×f+b 中，参数a控制对比度（a>1增强对比度，0<a<1减弱对比度，a<0反转），'
        '参数b控制亮度（b>0图像变亮，b<0图像变暗）。实验结果显示了不同参数组合对图像的影响。')
    doc.add_paragraph()
    
    # 图像反转
    add_paragraph_custom(doc, '（2）图像反转', bold=True)
    img_path = os.path.join(result_dir, '图像反转.png')
    add_image_with_caption(doc, img_path, '图3 图像反转结果', width=5.5)
    add_paragraph_custom(doc, '分析：图像反转实现了负片效果，暗区变亮、亮区变暗。')
    doc.add_paragraph()
    
    # 分段线性变换
    add_paragraph_custom(doc, '（3）分段线性变换', bold=True)
    img_path = os.path.join(result_dir, '分段线性变换.png')
    add_image_with_caption(doc, img_path, '图4 分段线性变换结果', width=5.5)
    add_paragraph_custom(doc, '分析：分段线性变换实现了对比度拉伸，能够有效增强特定灰度范围的对比度。')
    doc.add_paragraph()
    
    doc.add_page_break()
    
    # 对数变换
    add_paragraph_custom(doc, '（4）对数变换', bold=True)
    img_path = os.path.join(result_dir, '对数变换.png')
    add_image_with_caption(doc, img_path, '图5 对数变换结果', width=5.5)
    add_paragraph_custom(doc, '分析：对数变换能够增强图像的暗部细节，压缩高灰度值范围。')
    doc.add_paragraph()
    
    # Gamma变换
    add_paragraph_custom(doc, '（5）幂律变换（Gamma变换）', bold=True)
    img_path = os.path.join(result_dir, 'Gamma变换.png')
    add_image_with_caption(doc, img_path, '图6 Gamma变换结果（6个不同gamma值）', width=6.5)
    add_paragraph_custom(doc, 
        '分析：Gamma变换是非线性变换，γ<1能增强低灰度区域、提亮暗部细节，'
        'γ>1能增强高灰度区域、压暗亮部，γ=1时为原图。实验展示了不同gamma值对图像的影响。')
    doc.add_paragraph()
    
    # 直方图均衡化
    add_paragraph_custom(doc, '（6）直方图均衡化', bold=True)
    img_path = os.path.join(result_dir, '直方图均衡化.png')
    add_image_with_caption(doc, img_path, '图7 直方图均衡化结果', width=6.0)
    add_paragraph_custom(doc, 
        '分析：直方图均衡化将原图的直方图分布变为近似均匀分布，有效增强了图像的整体对比度，'
        '从直方图可以看出像素分布更加均匀。')
    doc.add_paragraph()
    
    doc.add_page_break()
    
    # 3. 空间滤波结果
    add_heading_custom(doc, '3. 空间滤波结果', level=2)
    doc.add_paragraph()
    
    # Box模板平滑
    add_paragraph_custom(doc, '（1）Box模板平滑（均值滤波）', bold=True)
    img_path = os.path.join(result_dir, 'Box模板平滑.png')
    add_image_with_caption(doc, img_path, '图8 Box模板平滑结果', width=6.0)
    add_paragraph_custom(doc, 
        '分析：Box模板是简单的均值滤波器，所有权值相等。核尺寸越大，平滑效果越强，'
        '但同时图像细节模糊程度也越严重。适合去除椒盐噪声。')
    doc.add_paragraph()
    
    # 高斯平滑
    add_paragraph_custom(doc, '（2）高斯模板平滑', bold=True)
    img_path = os.path.join(result_dir, '高斯平滑.png')
    add_image_with_caption(doc, img_path, '图9 高斯模板平滑结果', width=6.0)
    add_paragraph_custom(doc, 
        '分析：高斯滤波使用高斯函数作为权值，越靠近中心权值越大。'
        'σ值越大平滑效果越强，相比Box滤波能更好地保留边缘信息。')
    doc.add_paragraph()
    
    # Sobel锐化
    add_paragraph_custom(doc, '（3）Sobel算子锐化', bold=True)
    img_path = os.path.join(result_dir, 'Sobel锐化.png')
    add_image_with_caption(doc, img_path, '图10 Sobel算子锐化结果', width=6.0)
    add_paragraph_custom(doc, 
        '分析：Sobel算子分别计算水平方向和垂直方向的梯度，梯度幅度图能够有效突出图像的边缘信息。'
        '从结果可以看出，人物轮廓和衣服纹理等边缘特征被清晰地提取出来。')
    doc.add_paragraph()
    
    doc.add_page_break()
    
    # Laplacian锐化
    add_paragraph_custom(doc, '（4）Laplacian算子锐化', bold=True)
    img_path = os.path.join(result_dir, 'Laplacian锐化.png')
    add_image_with_caption(doc, img_path, '图11 Laplacian算子锐化结果', width=5.5)
    add_paragraph_custom(doc, 
        '分析：Laplacian算子是二阶微分算子，对图像细节和边缘敏感，'
        '能够同时检测各个方向的边缘，但也容易增强噪声。')
    doc.add_paragraph()
    
    # 4. 综合实验结果
    add_heading_custom(doc, '4. 综合实验结果', level=2)
    doc.add_paragraph()
    
    # 低对比度图像增强
    add_paragraph_custom(doc, '（1）低对比度图像增强', bold=True)
    img_path = os.path.join(result_dir, '低对比度图像增强.png')
    add_image_with_caption(doc, img_path, '图12 低对比度图像增强结果（pout.tif）', width=6.5)
    add_paragraph_custom(doc, 
        '分析：对于低对比度图像，线性对比度拉伸和直方图均衡化都能有效增强图像对比度。'
        '从直方图可以看出，原图像素集中在窄范围内，经过处理后像素分布范围扩大，图像层次更加丰富。')
    doc.add_paragraph()
    
    # 点运算与邻域运算对比
    add_paragraph_custom(doc, '（2）点运算与邻域运算对比', bold=True)
    img_path = os.path.join(result_dir, '点运算与邻域运算对比.png')
    add_image_with_caption(doc, img_path, '图13 点运算与邻域运算对比', width=6.0)
    add_paragraph_custom(doc, 
        '分析：点运算（Gamma变换）每个像素独立处理，改变灰度分布；'
        '邻域运算（均值滤波）考虑像素间的空间关系，使图像平滑。两者处理机制和效果完全不同。')
    doc.add_paragraph()
    
    # 综合对比
    add_paragraph_custom(doc, '（3）空间域图像增强方法综合对比', bold=True)
    img_path = os.path.join(result_dir, '综合对比.png')
    add_image_with_caption(doc, img_path, '图14 空间域图像增强方法综合对比', width=7.0)
    add_paragraph_custom(doc, 
        '分析：不同增强方法各有特点。线性变换调整亮度和对比度；Gamma变换针对特定灰度范围增强；'
        '直方图均衡化提升整体对比度；平滑滤波去噪但会模糊细节；锐化滤波突出边缘但会增强噪声。'
        '实际应用中需要根据图像特点和处理目标选择合适的方法。')
    doc.add_paragraph()
    
    doc.add_page_break()
    
    # ==================== 五、实验总结与体会 ====================
    add_heading_custom(doc, '五、实验总结与体会', level=1)
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '1. 实验完成情况', bold=True)
    add_paragraph_custom(doc, 
        '本实验完成了所有要求的图像处理任务，包括多种灰度变换方法（线性变换、图像反转、'
        '分段线性变换、对数变换、幂律变换）、直方图均衡化、空间滤波（平滑和锐化）等，'
        '共生成14张结果图像，全面展示了空间域图像增强的各种方法及其效果。')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '2. 实验结果分析', bold=True)
    add_paragraph_custom(doc, 
        '（1）灰度变换：线性变换简单有效，适合调整图像的整体亮度和对比度；'
        '非线性变换如Gamma变换能够针对特定灰度范围进行增强，更加灵活。')
    add_paragraph_custom(doc, 
        '（2）直方图均衡化：能够有效增强低对比度图像，使图像层次更加丰富，'
        '但可能过度增强噪声，需要根据实际情况选择使用。')
    add_paragraph_custom(doc, 
        '（3）空间滤波：平滑滤波能够有效去除噪声但会模糊图像细节，高斯滤波相比Box滤波能更好地保留边缘；'
        '锐化滤波能够突出边缘和细节，但也会增强噪声。')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '3. 点运算与邻域运算比较', bold=True)
    add_paragraph_custom(doc, '• 点运算：每个像素独立处理，计算简单快速，适合全局调整（如亮度、对比度调整）。')
    add_paragraph_custom(doc, '• 邻域运算：考虑像素间的空间关系，能够实现平滑、锐化等复杂处理，但计算量较大。')
    add_paragraph_custom(doc, '• 两者的结合：实际应用中常常先用点运算调整整体效果，再用邻域运算优化细节。')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '4. 实验体会', bold=True)
    add_paragraph_custom(doc, 
        '通过本次实验，深入理解了空间域图像增强的基本原理和实现方法，掌握了MATLAB图像处理工具箱的使用。'
        '在实验过程中，通过对比不同方法的处理效果，认识到不同增强方法的适用场景和优缺点，'
        '能够根据实际需求选择合适的增强方法。这为后续的图像处理学习打下了坚实基础。')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '5. 存在的问题与改进方向', bold=True)
    add_paragraph_custom(doc, '• 某些增强方法（如直方图均衡化）可能过度增强噪声，影响图像质量；')
    add_paragraph_custom(doc, '• 空间滤波的核参数需要根据图像特点手动调整，缺乏自适应性；')
    add_paragraph_custom(doc, '• 未来可以尝试结合多种增强方法，或使用自适应参数调整，以获得更好的处理效果。')
    
    doc.add_paragraph()
    doc.add_page_break()
    
    # ==================== 六、参考文献 ====================
    add_heading_custom(doc, '六、参考文献', level=1)
    doc.add_paragraph()
    
    references = [
        '[1] 冈萨雷斯. 数字图像处理（第四版）[M]. 电子工业出版社, 2020.',
        '[2] MATLAB Documentation. Image Processing Toolbox User\'s Guide.',
        '[3] 史珉. 数字图像处理实验指导书. 南通大学, 2024.',
        '[4] OpenCV Documentation. https://docs.opencv.org/'
    ]
    
    for ref in references:
        add_paragraph_custom(doc, ref)
    
    doc.add_paragraph()
    doc.add_page_break()
    
    # ==================== 附录：处理参数 ====================
    add_heading_custom(doc, '附录：实验处理参数', level=1)
    doc.add_paragraph()
    
    # 创建参数表格
    param_table = doc.add_table(rows=6, cols=3)
    param_table.style = 'Table Grid'
    
    # 表头
    header_cells = param_table.rows[0].cells
    header_cells[0].text = '处理类型'
    header_cells[1].text = '参数'
    header_cells[2].text = '说明'
    
    # 设置表头格式
    for cell in header_cells:
        cell.paragraphs[0].runs[0].font.bold = True
        cell.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        # 设置背景色为浅灰色
        shading_elm = parse_xml(r'<w:shd {} w:fill="E0E0E0"/>'.format(nsdecls('w')))
        cell._element.get_or_add_tcPr().append(shading_elm)
    
    # 填充数据
    param_data = [
        ['线性变换', 'a=[1, 1, 1.5, 0.8, -0.5, -1]\nb=[50, -50, 0, 0, 0, 255]', '6组不同参数组合'],
        ['Gamma变换', 'γ=[0.25, 0.5, 1.0, 1.5, 2.0, 4.0]', '6个不同gamma值'],
        ['Box模板平滑', '核尺寸=[3, 5, 7]', '3种不同核尺寸'],
        ['高斯模板平滑', 'σ=[1, 2, 3]', '3种不同sigma值'],
        ['测试图像', 'cameraman.tif, pout.tif,\nrice.png, peppers.png', 'MATLAB内置标准测试图像']
    ]
    
    for i, row_data in enumerate(param_data, 1):
        row = param_table.rows[i]
        for j, text in enumerate(row_data):
            row.cells[j].text = text
            row.cells[j].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
    
    # 保存文档
    output_file = '数字图像处理_实验二_空间域图像增强_实验报告.docx'
    doc.save(output_file)
    
    print(f'\n{"="*50}')
    print(f'实验报告生成成功！')
    print(f'报告文件: {output_file}')
    print(f'文件大小: {os.path.getsize(output_file) / 1024 / 1024:.2f} MB')
    print(f'\n报告包含内容:')
    print(f'  • 封面页')
    print(f'  • 实验目的与要求')
    print(f'  • 实验原理')
    print(f'  • 实验内容与步骤')
    print(f'  • 实验结果与分析（包含14张结果图）')
    print(f'  • 实验总结与体会')
    print(f'  • 参考文献')
    print(f'  • 附录（处理参数表）')
    print(f'{"="*50}\n')


if __name__ == '__main__':
    from docx.oxml import parse_xml
    from docx.oxml.ns import nsdecls
    
    generate_report()
