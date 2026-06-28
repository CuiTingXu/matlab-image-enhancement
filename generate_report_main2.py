#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
基于main2.m的数字图像处理实验二报告生成脚本
使用通用MATLAB内置图像的实验报告
"""

from docx import Document
from docx.shared import Pt, Inches, RGBColor, Cm
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.oxml import parse_xml
from docx.oxml.ns import nsdecls
import os
from datetime import datetime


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
        para = doc.add_paragraph()
        para.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = para.add_run()
        run.add_picture(image_path, width=Inches(width))
        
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
    
    doc = Document()
    
    # 设置默认字体
    doc.styles['Normal'].font.name = '宋体'
    doc.styles['Normal']._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
    doc.styles['Normal'].font.size = Pt(12)
    
    result_dir = '实验二通用图像测试'
    
    # ==================== 封面页 ====================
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
    
    # 信息表格
    table = doc.add_table(rows=4, cols=4)
    table.style = 'Table Grid'
    table.alignment = WD_ALIGN_PARAGRAPH.CENTER
    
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
            for paragraph in cell.paragraphs:
                for run in paragraph.runs:
                    run.font.name = '宋体'
                    run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
                    run.font.size = Pt(11)
    
    table.rows[3].cells[1].merge(table.rows[3].cells[3])
    
    for _ in range(8):
        doc.add_paragraph()
    
    date_para = doc.add_paragraph()
    date_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = date_para.add_run(f'南通 • {datetime.now().strftime("%Y年%m月%d日")}')
    run.font.name = '宋体'
    run._element.rPr.rFonts.set(qn('w:eastAsia'), '宋体')
    run.font.size = Pt(12)
    
    doc.add_page_break()
    
    # ==================== 一、实验目的与要求 ====================
    add_heading_custom(doc, '一、实验目的与要求', level=1)
    doc.add_paragraph()
    
    requirements = [
        '掌握灰度变换的基本原理和方法；',
        '理解并掌握点运算的实现方法；',
        '理解并掌握空间域平滑和锐化的方法；',
        '理解点运算与邻域运算的差别与联系；',
        '掌握直方图均衡化和对比度拉伸的应用。'
    ]
    
    for i, req in enumerate(requirements, 1):
        add_paragraph_custom(doc, f'（{i}）{req}')
    
    doc.add_paragraph()
    
    # ==================== 二、实验原理 ====================
    add_heading_custom(doc, '二、实验原理', level=1)
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '空间域图像增强是在图像空间中直接对像素灰度值进行运算，主要包括点操作和邻域操作两大类。')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '1. 点操作（灰度变换）', bold=True)
    add_paragraph_custom(doc, '   点运算对每个像素独立进行处理，不考虑像素之间的空间关系。主要方法包括：')
    add_paragraph_custom(doc, '   • 线性变换：I_out = α×I_in + β，其中α控制对比度，β控制亮度')
    add_paragraph_custom(doc, '   • 对数变换：增强图像暗部细节，压缩高灰度范围')
    add_paragraph_custom(doc, '   • 幂律变换（Gamma校正）：s = r^γ，γ<1提亮暗部，γ>1压暗亮部')
    add_paragraph_custom(doc, '   • 分段线性变换：对比度拉伸，增强特定灰度范围的对比度')
    add_paragraph_custom(doc, '   • 直方图均衡化：使图像灰度分布均匀，提升整体对比度')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '2. 邻域操作（空间滤波）', bold=True)
    add_paragraph_custom(doc, '   邻域运算考虑像素与其周围像素的空间关系，通过卷积实现。主要方法包括：')
    add_paragraph_custom(doc, '   • 平滑滤波（低通滤波）：')
    add_paragraph_custom(doc, '     - 均值滤波：使用均值核，简单但可能过度模糊')
    add_paragraph_custom(doc, '     - 高斯滤波：使用高斯核，保边效果更好')
    add_paragraph_custom(doc, '   • 锐化滤波（高通滤波）：')
    add_paragraph_custom(doc, '     - Sobel算子：计算图像梯度，检测边缘')
    add_paragraph_custom(doc, '     - Laplacian算子：二阶微分算子，突出细节和边缘')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '3. MATLAB实现函数', bold=True)
    add_paragraph_custom(doc, '   • imadjust：灰度调整和对比度拉伸')
    add_paragraph_custom(doc, '   • histeq：直方图均衡化')
    add_paragraph_custom(doc, '   • imfilter：空间滤波通用函数')
    add_paragraph_custom(doc, '   • fspecial：创建预定义滤波器核')
    add_paragraph_custom(doc, '   • imgaussfilt：高斯滤波')
    add_paragraph_custom(doc, '   • imcomplement：图像反转')
    
    doc.add_paragraph()
    doc.add_page_break()
    
    # ==================== 三、实验内容与步骤 ====================
    add_heading_custom(doc, '三、实验内容与步骤', level=1)
    doc.add_paragraph()
    
    steps = [
        ('1. 实验环境准备', '使用MATLAB R2020b及以上版本，加载图像处理工具箱。'),
        ('2. 读取通用测试图像', 
         '使用MATLAB内置标准测试图像：cameraman.tif、pout.tif、rice.png、coins.png、\n'
         'tire.tif、moon.tif、eight.tif等，确保实验的通用性和可重复性。'),
        ('3. 灰度变换实验', 
         '（1）线性变换：使用6组不同的α和β参数进行变换\n'
         '（2）图像反转：使用imcomplement实现负片效果\n'
         '（3）对比度拉伸：自动对比度拉伸增强图像\n'
         '（4）对数变换：增强暗部细节\n'
         '（5）幂律变换（Gamma校正）：使用6个不同gamma值'),
        ('4. 直方图均衡化', '对rice图像进行直方图均衡化，观察直方图变化和图像效果。'),
        ('5. 空间滤波实验', 
         '（1）平滑处理：均值滤波（3×3、7×7、11×11）和高斯滤波（σ=0.5、1.5、3.0）\n'
         '（2）锐化处理：Sobel边缘检测和Laplacian锐化'),
        ('6. 低对比度图像增强应用', '对pout图像分别使用对比度拉伸和直方图均衡化，对比增强效果。'),
        ('7. 点运算与邻域运算对比', '通过局部区域演示点运算和邻域运算的原理差异和效果对比。'),
        ('8. 结果保存与综合展示', '保存所有处理结果，生成综合对比图和结果预览。')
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
    
    # 1. 通用测试图像集
    add_heading_custom(doc, '1. 通用测试图像集', level=2)
    doc.add_paragraph()
    img_path = os.path.join(result_dir, '通用测试图像集.png')
    add_image_with_caption(doc, img_path, '图1 MATLAB通用内置测试图像', width=6.5)
    add_paragraph_custom(doc, 
        '本实验使用MATLAB内置的通用标准测试图像，包括cameraman（摄影图像）、pout（低对比度人像）、'
        'rice（米粒图像）、coins（硬币图像）、tire（轮胎纹理）、moon（月球图像）等，'
        '保证了实验的可重复性和通用性。')
    doc.add_paragraph()
    
    # 2. 灰度变换结果
    add_heading_custom(doc, '2. 灰度变换结果', level=2)
    doc.add_paragraph()
    
    # 线性变换
    add_paragraph_custom(doc, '（1）线性变换', bold=True)
    img_path = os.path.join(result_dir, '线性变换效果.png')
    add_image_with_caption(doc, img_path, '图2 线性变换效果（6组参数）', width=6.5)
    add_paragraph_custom(doc, 
        '分析：线性变换 I_out = α×I_in + β 通过调整α和β参数实现不同效果。'
        'α>1时增强对比度，0<α<1时减弱对比度，α<0时实现反转效果；'
        'β>0时图像整体变亮，β<0时变暗。实验展示了6组不同参数组合的效果，'
        '验证了线性变换对图像亮度和对比度的灵活控制能力。')
    doc.add_paragraph()
    
    # 图像反转
    add_paragraph_custom(doc, '（2）图像反转与对比度调整', bold=True)
    img_path = os.path.join(result_dir, '图像反转效果.png')
    add_image_with_caption(doc, img_path, '图3 图像反转效果', width=6.0)
    add_paragraph_custom(doc, 
        '分析：使用imcomplement函数实现图像反转，产生负片效果。'
        '对于pout这样的低对比度图像，反转后暗部变亮、亮部变暗，'
        '同时对比度调整能够有效改善图像的视觉效果。')
    doc.add_paragraph()
    
    doc.add_page_break()
    
    # 对比度拉伸
    add_paragraph_custom(doc, '（3）对比度拉伸', bold=True)
    img_path = os.path.join(result_dir, '对比度拉伸.png')
    add_image_with_caption(doc, img_path, '图4 对比度拉伸效果与映射曲线', width=6.0)
    add_paragraph_custom(doc, 
        '分析：对比度拉伸通过分段线性变换将原图像的灰度范围扩展到0-255。'
        '使用stretchlim自动确定拉伸范围，映射曲线显示了输入输出灰度的对应关系。'
        '对于coins这样的图像，拉伸后硬币与背景的对比度明显增强，细节更加清晰。')
    doc.add_paragraph()
    
    # 对数变换
    add_paragraph_custom(doc, '（4）对数变换', bold=True)
    img_path = os.path.join(result_dir, '对数变换效果.png')
    add_image_with_caption(doc, img_path, '图5 对数变换效果对比', width=6.0)
    add_paragraph_custom(doc, 
        '分析：对数变换 s = c×log(1+r) 能够有效增强图像的暗部细节，同时压缩高灰度值范围。'
        '与直方图均衡化相比，对数变换对图像的改变更加自然，'
        '特别适合处理动态范围较大的图像（如月球图像）。')
    doc.add_paragraph()
    
    # Gamma变换
    add_paragraph_custom(doc, '（5）幂律变换（Gamma校正）', bold=True)
    img_path = os.path.join(result_dir, 'Gamma变换效果.png')
    add_image_with_caption(doc, img_path, '图6 Gamma变换效果（6个gamma值）', width=6.5)
    add_paragraph_custom(doc, 
        '分析：Gamma变换是重要的非线性变换，s = r^γ。当γ<1时，曲线向上凸，'
        '能够提亮图像暗部区域；当γ>1时，曲线向下凸，能够压暗亮部区域；'
        'γ=1时为原始图像。实验展示了从0.2到3.0的6个gamma值效果，'
        '可以看出gamma值对图像整体亮度和对比度的显著影响。')
    doc.add_paragraph()
    
    doc.add_page_break()
    
    # 3. 直方图均衡化
    add_heading_custom(doc, '3. 直方图均衡化', level=2)
    doc.add_paragraph()
    
    img_path = os.path.join(result_dir, '直方图均衡化.png')
    add_image_with_caption(doc, img_path, '图7 直方图均衡化效果', width=6.0)
    add_paragraph_custom(doc, 
        '分析：直方图均衡化是一种自动增强图像对比度的方法，通过变换使输出图像的直方图近似均匀分布。'
        '从结果可以看出，原始rice图像的直方图集中在较窄的灰度范围内，'
        '经过均衡化后，像素分布更加均匀地覆盖整个灰度范围，图像的对比度和细节都得到了显著增强。'
        '这种方法特别适合处理低对比度图像。')
    doc.add_paragraph()
    
    # 4. 空间滤波结果
    add_heading_custom(doc, '4. 空间滤波结果', level=2)
    doc.add_paragraph()
    
    # 均值滤波
    add_paragraph_custom(doc, '（1）均值滤波', bold=True)
    img_path = os.path.join(result_dir, '均值滤波效果.png')
    add_image_with_caption(doc, img_path, '图8 均值滤波效果（不同核尺寸）', width=6.0)
    add_paragraph_custom(doc, 
        '分析：均值滤波是最简单的空间域平滑滤波器，用邻域像素的平均值替代中心像素。'
        '实验使用了3×3、7×7、11×11三种核尺寸。可以看出，核尺寸越大，平滑效果越强，'
        '图像越模糊，但同时噪声抑制能力也越强。均值滤波计算简单，但会过度平滑边缘。')
    doc.add_paragraph()
    
    # 高斯滤波
    add_paragraph_custom(doc, '（2）高斯滤波', bold=True)
    img_path = os.path.join(result_dir, '高斯滤波效果.png')
    add_image_with_caption(doc, img_path, '图9 高斯滤波效果（不同sigma值）', width=6.0)
    add_paragraph_custom(doc, 
        '分析：高斯滤波使用高斯函数作为滤波器权值，越靠近中心权值越大。'
        'σ参数控制高斯函数的宽度，σ越大平滑效果越强。实验使用σ=0.5、1.5、3.0三个值。'
        '相比均值滤波，高斯滤波能更好地保留图像边缘，产生更自然的模糊效果，'
        '是实际应用中最常用的平滑滤波器。')
    doc.add_paragraph()
    
    doc.add_page_break()
    
    # Sobel边缘检测
    add_paragraph_custom(doc, '（3）Sobel边缘检测', bold=True)
    img_path = os.path.join(result_dir, 'Sobel边缘检测.png')
    add_image_with_caption(doc, img_path, '图10 Sobel算子边缘检测', width=6.0)
    add_paragraph_custom(doc, 
        '分析：Sobel算子通过计算图像的水平方向和垂直方向梯度来检测边缘。'
        '水平梯度突出垂直边缘，垂直梯度突出水平边缘，梯度幅值图综合了两个方向的信息。'
        '从coins图像的处理结果可以看出，Sobel算子能够有效提取硬币的轮廓和边缘特征，'
        '是常用的边缘检测方法。')
    doc.add_paragraph()
    
    # Laplacian锐化
    add_paragraph_custom(doc, '（4）Laplacian锐化', bold=True)
    img_path = os.path.join(result_dir, 'Laplacian锐化.png')
    add_image_with_caption(doc, img_path, '图11 Laplacian锐化效果', width=6.0)
    add_paragraph_custom(doc, 
        '分析：Laplacian是二阶微分算子，对图像的细节和噪声都很敏感。'
        '通过将Laplacian结果与原图像叠加，可以实现图像锐化增强。'
        '锐化增强图像展示了这种方法能够有效突出图像的边缘和细节，'
        '使图像看起来更加清晰，但同时也会放大噪声。')
    doc.add_paragraph()
    
    # 5. 综合应用结果
    add_heading_custom(doc, '5. 综合应用结果', level=2)
    doc.add_paragraph()
    
    # 低对比度图像增强
    add_paragraph_custom(doc, '（1）低对比度图像增强', bold=True)
    img_path = os.path.join(result_dir, '低对比度图像增强.png')
    add_image_with_caption(doc, img_path, '图12 低对比度图像增强方法对比', width=6.5)
    add_paragraph_custom(doc, 
        '分析：对于pout这样的低对比度图像，本实验对比了对比度拉伸和直方图均衡化两种方法。'
        '从图像效果和直方图可以看出：对比度拉伸通过线性映射扩展灰度范围，效果自然；'
        '直方图均衡化使灰度分布更均匀，对比度提升更明显，但可能产生过增强。'
        '两种方法都能有效改善低对比度图像的视觉效果，可根据实际需求选择。')
    doc.add_paragraph()
    
    doc.add_page_break()
    
    # 点运算与邻域运算对比
    add_paragraph_custom(doc, '（2）点运算与邻域运算原理对比', bold=True)
    img_path = os.path.join(result_dir, '运算原理对比.png')
    add_image_with_caption(doc, img_path, '图13 点运算与邻域运算原理对比', width=6.5)
    add_paragraph_custom(doc, 
        '分析：点运算（Gamma变换）对每个像素独立处理，只改变像素值的大小，不考虑空间关系，'
        '因此边缘保持清晰；邻域运算（高斯滤波）考虑像素与周围邻域的关系，'
        '通过加权平均使图像平滑，边缘会产生模糊。从像素值变化曲线可以清楚地看出两种运算的不同特性：'
        '点运算的变化是独立的，邻域运算的变化是连续平滑的。')
    doc.add_paragraph()
    
    # 综合处理效果展示
    add_paragraph_custom(doc, '（3）空间域图像增强方法综合展示', bold=True)
    img_path = os.path.join(result_dir, '综合处理效果.png')
    add_image_with_caption(doc, img_path, '图14 空间域图像增强方法综合展示', width=7.0)
    add_paragraph_custom(doc, 
        '分析：综合展示了8种主要的空间域图像增强方法及其效果。'
        '线性变换和Gamma变换属于点运算，调整图像的整体亮度和对比度；'
        '直方图均衡化通过统计方法增强对比度；均值滤波和高斯滤波实现图像平滑；'
        'Sobel和Laplacian算子提取边缘和细节。不同方法各有特点和适用场景，'
        '实际应用中往往需要组合使用多种方法以获得最佳效果。')
    doc.add_paragraph()
    
    doc.add_page_break()
    
    # ==================== 五、实验总结与体会 ====================
    add_heading_custom(doc, '五、实验总结与体会', level=1)
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '1. 实验完成情况', bold=True)
    add_paragraph_custom(doc, 
        '本实验圆满完成了所有要求的图像处理任务，使用MATLAB通用内置测试图像，'
        '系统地实现了多种灰度变换方法（线性变换、图像反转、对比度拉伸、对数变换、幂律变换）、'
        '直方图均衡化、空间滤波（均值滤波、高斯滤波、Sobel边缘检测、Laplacian锐化）等，'
        '共生成15张结果图像，全面展示了空间域图像增强的各种方法及其效果。')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '2. 主要实验结论', bold=True)
    add_paragraph_custom(doc, 
        '（1）灰度变换方面：线性变换简单直观，适合整体调整；非线性变换（对数、幂律）'
        '能够针对性地增强特定灰度范围，Gamma变换在显示器校正和图像增强中应用广泛。')
    add_paragraph_custom(doc, 
        '（2）直方图均衡化：对低对比度图像效果显著，但可能过度增强噪声，'
        '需要根据图像特点选择使用。对比度拉伸相对温和，效果更自然。')
    add_paragraph_custom(doc, 
        '（3）空间滤波方面：平滑滤波能有效去除噪声但会模糊细节，高斯滤波的保边效果优于均值滤波；'
        '锐化滤波能突出边缘和细节，但也会增强噪声，需要在去噪和保留细节之间权衡。')
    add_paragraph_custom(doc, 
        '（4）点运算与邻域运算的本质区别：点运算处理速度快、边缘保持好，适合全局调整；'
        '邻域运算能够实现更复杂的图像处理效果，但计算量较大。')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '3. 实验心得体会', bold=True)
    add_paragraph_custom(doc, 
        '通过本次实验，深入理解了空间域图像增强的基本原理和实现方法。'
        '在实验过程中，通过对比不同参数设置和不同方法的处理效果，'
        '认识到图像处理没有万能的方法，需要根据具体图像的特点和处理目标选择合适的技术。'
        '同时，掌握了MATLAB图像处理工具箱的常用函数，为后续的图像处理学习和研究打下了坚实基础。')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '4. 技术要点总结', bold=True)
    add_paragraph_custom(doc, '• 线性变换参数的选择直接影响图像的亮度和对比度；')
    add_paragraph_custom(doc, '• Gamma值的大小决定了对暗部或亮部的增强效果；')
    add_paragraph_custom(doc, '• 滤波器核尺寸和σ参数需要根据图像尺寸和噪声水平调整；')
    add_paragraph_custom(doc, '• 边缘检测算子的选择影响边缘提取的精度和抗噪性；')
    add_paragraph_custom(doc, '• 多种方法的组合使用往往能获得更好的处理效果。')
    doc.add_paragraph()
    
    add_paragraph_custom(doc, '5. 改进方向', bold=True)
    add_paragraph_custom(doc, '• 可以尝试自适应参数调整，根据图像统计特性自动选择最优参数；')
    add_paragraph_custom(doc, '• 探索多种方法的级联使用，如先平滑去噪再进行锐化增强；')
    add_paragraph_custom(doc, '• 研究彩色图像的增强方法，在不同色彩空间中进行处理；')
    add_paragraph_custom(doc, '• 可以引入图像质量评价指标，定量分析不同方法的增强效果。')
    
    doc.add_paragraph()
    doc.add_page_break()
    
    # ==================== 六、参考文献 ====================
    add_heading_custom(doc, '六、参考文献', level=1)
    doc.add_paragraph()
    
    references = [
        '[1] 冈萨雷斯, 伍兹. 数字图像处理（第四版）[M]. 电子工业出版社, 2020.',
        '[2] MATLAB Documentation. Image Processing Toolbox User\'s Guide.',
        '[3] 史珉. 数字图像处理实验指导书. 南通大学, 2024.',
        '[4] 章毓晋. 图像工程（上册）——图像处理[M]. 清华大学出版社, 2019.',
        '[5] OpenCV Documentation. Image Filtering. https://docs.opencv.org/'
    ]
    
    for ref in references:
        add_paragraph_custom(doc, ref)
    
    doc.add_paragraph()
    doc.add_page_break()
    
    # ==================== 附录：实验参数 ====================
    add_heading_custom(doc, '附录：实验处理参数', level=1)
    doc.add_paragraph()
    
    # 创建参数表格
    param_table = doc.add_table(rows=7, cols=3)
    param_table.style = 'Table Grid'
    
    # 表头
    header_cells = param_table.rows[0].cells
    header_cells[0].text = '处理类型'
    header_cells[1].text = '参数设置'
    header_cells[2].text = '说明'
    
    for cell in header_cells:
        cell.paragraphs[0].runs[0].font.bold = True
        cell.paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        shading_elm = parse_xml(r'<w:shd {} w:fill="E0E0E0"/>'.format(nsdecls('w')))
        cell._element.get_or_add_tcPr().append(shading_elm)
    
    # 填充数据
    param_data = [
        ['线性变换', 'α=[0.6, 1.0, 1.6, 2.0, -0.4, -1.0]\nβ=[40, -30, 0, 60, 120, 200]', '6组参数组合'],
        ['Gamma变换', 'γ=[0.2, 0.6, 1.0, 1.5, 2.2, 3.0]', '6个gamma值'],
        ['对数变换', 'c=30', '增强暗部细节'],
        ['均值滤波', '核尺寸=[3, 7, 11]', '3种核尺寸'],
        ['高斯滤波', 'σ=[0.5, 1.5, 3.0]', '3种标准差值'],
        ['测试图像', 'cameraman.tif, pout.tif, rice.png,\ncoins.png, tire.tif, moon.tif', 'MATLAB内置标准图像']
    ]
    
    for i, row_data in enumerate(param_data, 1):
        row = param_table.rows[i]
        for j, text in enumerate(row_data):
            row.cells[j].text = text
            row.cells[j].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
    
    # 保存文档
    output_file = '数字图像处理_实验二_通用图像测试_实验报告.docx'
    doc.save(output_file)
    
    print(f'\n{"="*50}')
    print(f'实验报告生成成功！')
    print(f'报告文件: {output_file}')
    print(f'文件大小: {os.path.getsize(output_file) / 1024 / 1024:.2f} MB')
    print(f'\n报告内容包括:')
    print(f'  • 封面页')
    print(f'  • 实验目的与要求')
    print(f'  • 实验原理')
    print(f'  • 实验内容与步骤')
    print(f'  • 实验结果与分析（包含15张结果图）')
    print(f'  • 实验总结与体会')
    print(f'  • 参考文献')
    print(f'  • 附录（处理参数表）')
    print(f'{"="*50}\n')


if __name__ == '__main__':
    generate_report()
