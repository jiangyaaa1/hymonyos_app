"""Draw reviewable UI design boards, not screenshots or an alternative web app."""
from pathlib import Path
import subprocess
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'docs'
FONT = subprocess.check_output(['fc-match', '-f', '%{file}', 'sans:lang=zh-cn'], text=True)
BOLD = subprocess.check_output(['fc-match', '-f', '%{file}', 'sans:lang=zh-cn:weight=bold'], text=True)
BG, PAPER, INK, MUTED = '#F8F6F0', '#FFFFFF', '#303A35', '#888D83'
GREEN, PALE, ORANGE, PEACH = '#426555', '#EAF0E6', '#D97557', '#F8E9DF'

def font(size, bold=False):
    return ImageFont.truetype(BOLD if bold else FONT, size)

def board(caption):
    im = Image.new('RGB', (1476, 1130), '#EAE7DF')
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((52, 48, 103, 99), 15, fill=ORANGE)
    d.text((64, 52), '笺', font=font(30, True), fill='#FFF8EA')
    d.text((123, 40), '轻笺', font=font(43, True), fill=INK)
    d.text((245, 59), '让每一天，有条不紊。', font=font(18), fill=GREEN)
    d.text((52, 119), caption, font=font(15), fill=MUTED)
    d.text((1098, 63), 'HARMONYOS / NATIVE', font=font(14), fill=GREEN)
    d.line((52, 159, 1424, 159), fill='#DAD8CD', width=1)
    d.text((52, 1075), '界面设计示意 · 示例数据 · 非真机截图', font=font(13), fill=MUTED)
    d.text((1110, 1075), 'ArkTS  /  ArkUI  /  Stage', font=font(13), fill=GREEN)
    return im, d

class Screen:
    def __init__(self, im, d, x, index, title, subtitle):
        self.im, self.d, self.x, self.y, self.index = im, d, x, 192, index
        d.rounded_rectangle((x-5, self.y-5, x+395, self.y+849), 36, fill='#D8D6CD')
        self.box(0, 0, 390, 844, BG, 32)
        self.text(22, 12, '9:41', 12, INK, True)
        for i in range(3):
            self.box(320+i*4, 21-i*3, 2, 3+i*3, INK, 0)
        self.d.arc((x+339, self.y+13, x+352, self.y+26), 215, 325, fill=INK, width=2)
        self.box(359, 15, 14, 8, INK, 2)
        self.text(22, 54, 'QINGJIAN / 每一天，都值得认真', 9, MUTED)
        self.text(22, 77, title, 26, INK, True)
        self.box(326, 77, 42, 42, '#EEEDE5', 15)
        self.text(339, 78, '+', 24)
        self.text(22, 119, subtitle, 11, MUTED)
        self.nav()

    def text(self, x, y, text, size=13, color=INK, bold=False):
        self.d.text((self.x+x, self.y+y), text, font=font(size, bold), fill=color)

    def box(self, x, y, w, h, color=PAPER, radius=20, outline=None):
        self.d.rounded_rectangle((self.x+x, self.y+y, self.x+x+w, self.y+y+h), radius, fill=color, outline=outline)

    def line(self, x1, y1, x2, y2, color, width=1):
        self.d.line((self.x+x1, self.y+y1, self.x+x2, self.y+y2), fill=color, width=width)

    def pill(self, x, y, title, active=False, w=None, color=None):
        w = w or len(title)*12+24
        self.box(x, y, w, 29, GREEN if active else color or '#EEEDE5', 14)
        self.text(x+12, y+6, title, 11, PAPER if active else MUTED)

    def section(self, y, title, caption=''):
        self.text(22, y, title, 17, INK, True)
        if caption:
            width = self.d.textlength(caption, font=font(10))
            self.text(368-width, y+4, caption, 10, MUTED)

    def icon(self, cx, cy, kind, color=GREEN):
        ox, oy = self.x+cx, self.y+cy
        d = self.d
        if kind == 0:
            d.rounded_rectangle((ox-10, oy-8, ox+10, oy+10), 4, outline=color, width=2)
            d.line((ox-10, oy-3, ox+10, oy-3), fill=color, width=2)
            d.line((ox-5, oy-12, ox-5, oy-6), fill=color, width=2)
            d.line((ox+5, oy-12, ox+5, oy-6), fill=color, width=2)
        elif kind == 1:
            d.line((ox-11, oy-9, ox-11, oy+9, ox, oy+11, ox+11, oy+9, ox+11, oy-9, ox, oy-7, ox-11, oy-9), fill=color, width=2)
            d.line((ox, oy-7, ox, oy+11), fill=color, width=2)
        elif kind == 2:
            d.ellipse((ox-9, oy-11, ox-1, oy-3), outline=color, width=2)
            d.ellipse((ox+3, oy-10, ox+9, oy-4), outline=color, width=2)
            d.arc((ox-13, oy, ox+3, oy+18), 180, 350, fill=color, width=2)
            d.arc((ox-1, oy, ox+13, oy+16), 180, 350, fill=color, width=2)
        elif kind == 3:
            self.text(cx-12, cy-18, '♡', 29, color)
        else:
            d.ellipse((ox-5, oy-11, ox+5, oy-1), outline=color, width=2)
            d.arc((ox-11, oy+1, ox+11, oy+23), 180, 360, fill=color, width=2)

    def nav(self):
        self.box(0, 766, 390, 78, BG, 0)
        self.line(0, 766, 390, 766, '#E8E8DF')
        for i, label in enumerate(['今日', '学习', '小组', '生活', '我的']):
            x = 39+78*i
            self.icon(x, 791, i, GREEN if self.index == i else '#B2B5A8')
            self.text(x-11, 810, label, 10, GREEN if self.index == i else MUTED, self.index == i)
            if self.index == i:
                self.box(x-7, 832, 14, 3, ORANGE, 1)

    def task(self, y, title, label, time, done=False):
        self.box(22, y, 346, 85)
        self.box(39, y+27, 22, 22, GREEN if done else PAPER, 7, None if done else '#D8DDCF')
        if done: self.text(43, y+25, '✓', 16, PAPER)
        self.text(75, y+15, title, 14, MUTED if done else INK, True)
        self.box(75, y+46, 43, 21, PALE, 5)
        self.text(83, y+49, label, 9, GREEN)
        self.text(128, y+49, time, 10, MUTED)
        if not done:
            self.box(324, y+29, 27, 27, PEACH, 13)
            self.text(334, y+34, '›', 13, ORANGE)

    def books(self, x, y):
        self.box(x, y+61, 73, 18, ORANGE, 6)
        self.box(x+7, y+66, 62, 8, '#FFF8EA', 3)
        self.box(x-9, y+41, 74, 18, '#789070', 6)
        self.box(x-2, y+46, 62, 8, '#FFF8EA', 3)
        self.box(x+3, y+22, 68, 17, '#D9BB83', 5)
        self.line(x+23, y+24, x+23, y-5, GREEN, 3)
        self.d.ellipse((self.x+x+23, self.y+y-17, self.x+x+40, self.y+y+2), fill=GREEN)
        self.d.ellipse((self.x+x+5, self.y+y-10, self.x+x+24, self.y+y+4), fill='#93A582')
        self.box(x+14, y+7, 20, 18, '#CA9D7D', 3)

def today(s):
    s.box(22, 156, 346, 156, '#EAF0E3', 24)
    s.text(43, 180, '把日子写成', 21, GREEN, True)
    s.text(43, 210, '喜欢的样子', 21, GREEN, True)
    s.text(43, 250, '一件件完成，一点点靠近。', 11, '#70836D')
    s.text(43, 274, '2 / 5 项今日任务已完成', 11, GREEN)
    s.books(264, 193)
    s.box(22, 327, 167, 72); s.box(201, 327, 167, 72)
    s.d.ellipse((s.x+39, s.y+348, s.x+60, s.y+369), outline=GREEN, width=2)
    s.line(50, 352, 50, 359, GREEN, 2); s.line(50, 359, 55, 362, GREEN, 2)
    s.text(73, 341, '进入专注', 13, INK, True)
    s.text(73, 365, '今天已专注 50 分钟', 9, MUTED)
    s.text(215, 344, '☀', 25, ORANGE); s.text(251, 341, '记录心情', 13, INK, True)
    s.text(251, 365, '留住今天的小确幸', 9, MUTED)
    s.section(425, '我的待办', '3 项未完成')
    s.pill(22, 461, '今天', True); s.pill(99, 461, '全部'); s.pill(176, 461, '小组')
    s.task(506, '整理数据库实验报告', '作业', '今天 · 18:00')
    s.task(602, '完成小组报告的结果分析', '小组', '课程报告项目')
    s.text(95, 719, '不用一下子做好所有事。', 11, MUTED)

def study(s):
    s.box(22, 156, 346, 130, '#EEEAF4', 24)
    s.text(43, 182, '一点积累，', 21, INK, True)
    s.text(43, 211, '很多可能', 21, INK, True)
    s.text(43, 253, '3 门课程 · 12 份笔记与卡片', 10, MUTED)
    s.books(266, 183)
    s.section(311, '我的课程', '点击筛选课程')
    s.pill(22, 347, '全部课程', True); s.pill(121, 347, '数据库原理', w=103, color=PALE); s.pill(234, 347, '高等数学', w=95, color=PEACH)
    s.box(22, 397, 167, 43, PALE, 15); s.text(62, 408, '＋ 写笔记', 12, GREEN)
    s.box(201, 397, 167, 43, PEACH, 15); s.text(236, 408, '＋ 知识卡片', 12, ORANGE)
    s.section(465, '我的学习桌', '自己的节奏，也很好')
    s.pill(22, 502, '笔记'); s.pill(99, 502, '知识卡片', True); s.pill(198, 502, '待复习')
    s.box(22, 552, 346, 174)
    s.box(43, 570, 68, 22, PEACH, 6); s.text(52, 573, '知识卡片', 10, ORANGE)
    s.text(43, 611, '什么是数据库事务？', 17, INK, True)
    s.text(43, 644, '先试着回忆，再翻看自己的答案。', 11, MUTED)
    s.pill(43, 678, '想一想，再看答案', color=PALE, w=151)

def group(s):
    s.box(22, 156, 346, 106, PALE, 24)
    s.icon(54, 199, 2)
    s.text(82, 179, '碰一碰，邀请同行的人', 16, GREEN, True)
    s.text(82, 209, '对方确认后加入，共享选中的内容', 10, '#70836D')
    s.text(22, 277, '本机项目空间 · 多人同步尚未连接', 9, MUTED)
    s.section(312, '我的项目', '2 个进行中的约定')
    for y, title, desc, count, progress in [
        (349, '数据库课程报告', '一起完成，从每一个小步骤开始。', '2 / 5 项已完成', 40),
        (573, '校园创新设计', '让灵感落地，让想法有一个答案。', '1 / 4 项已完成', 25)]:
        s.box(22, y, 346, 206)
        s.box(43, y+18, 62, 21, '#EEEAF4', 6); s.text(51, y+21, '本地项目', 9, GREEN)
        s.text(283, y+21, '12.12 截止', 9, MUTED)
        s.text(43, y+52, title, 20, INK, True)
        s.text(43, y+88, desc, 11, MUTED)
        s.box(43, y+120, 304, 5, '#EEEEE6', 2); s.box(43, y+120, 304*progress/100, 5, GREEN, 2)
        s.text(43, y+137, count, 10, MUTED); s.text(317, y+137, f'{progress}%', 11, GREEN, True)
        s.pill(43, y+165, '查看任务', color=PALE); s.pill(145, y+165, '＋ 添加任务', True, w=118)

def life(s):
    s.box(22, 156, 346, 159, '#F5E9DB', 24)
    s.text(43, 179, '今天的你，是什么天气？', 20, INK, True)
    s.text(43, 216, '晴朗也好，下雨也好，都值得被接住。', 11, '#9B7E69')
    s.text(51, 254, '☀      ☁      ☂      ✿', 27, ORANGE)
    s.pill(22, 338, '心情日记', True); s.pill(133, 338, '想去的地方', w=116)
    s.section(396, '写给自己的小笺', '仅自己可见')
    s.box(22, 438, 346, 236)
    s.text(43, 458, '12月4日 · 星期五', 11, MUTED); s.pill(286, 452, '平静', color=PEACH, w=61)
    s.text(43, 501, '忙碌里，也有小小的美好', 18, INK, True)
    s.text(43, 541, '和同学把报告的分工定下来了，', 13, '#7E8075')
    s.text(43, 568, '回宿舍的路上，晚霞刚刚好。', 13, '#7E8075')
    s.text(43, 595, '今天不算完美，但也很喜欢。', 13, '#7E8075')
    s.text(43, 645, '私密日记 · 点击编辑', 10, MUTED)
    s.text(62, 709, '你的日记和照片，只留在自己的手机里。', 10, MUTED)

def profile(s):
    s.box(22, 156, 346, 126)
    s.box(43, 184, 64, 64, ORANGE, 21); s.text(60, 190, '笺', 33, '#FFF8EA', True)
    s.text(126, 180, '轻笺同学', 23, INK, True); s.text(126, 216, '我的日常，由自己慢慢书写。', 11, MUTED)
    s.text(126, 243, '本地个人空间', 9, GREEN)
    s.box(22, 300, 346, 105, PALE)
    for x, val, label in [(60, '12', '完成任务'), (167, '180', '专注分钟'), (284, '7', '生活小笺')]:
        s.text(x, 318, val, 25, GREEN, True); s.text(x-4, 363, label, 10, MUTED)
    s.section(435, '我的偏好', '安心，才自在')
    s.box(22, 475, 346, 218)
    for y, title, desc in [(496, '桌面卡片', '把今日待办，放在看得见的地方'), (565, '隐私与数据', '日记私密，资料按需分享'), (634, '备份与恢复', '了解当前版本的数据保存方式')]:
        s.icon(52, y+15, 0 if y == 496 else 1)
        s.text(78, y, title, 14); s.text(78, y+26, desc, 9, MUTED); s.text(342, y+4, '›', 23, MUTED)
    s.text(128, 722, '轻笺 QINGJIAN', 13, GREEN)

def focus(s):
    s.box(0, 42, 390, 723, BG, 0)
    s.text(22, 56, '‹ 返回', 12, GREEN); s.text(220, 57, 'QINGJIAN / FOCUS', 10, MUTED)
    s.text(52, 133, '把这一刻，交给眼前的事', 23, INK, True)
    s.text(105, 180, '整理数据库实验报告', 13, MUTED)
    bbox = (s.x+68, s.y+245, s.x+322, s.y+499)
    s.d.arc(bbox, 0, 360, fill='#E6E8DC', width=7); s.d.arc(bbox, -90, 28, fill=GREEN, width=7)
    s.text(111, 323, '18:42', 53, GREEN); s.text(157, 403, '专注进行中', 12, MUTED)
    for x, title, active in [(51, '25 分钟', True), (151, '45 分钟', False), (251, '60 分钟', False)]:
        s.pill(x, 537, title, active, w=88)
    s.box(43, 606, 304, 52, GREEN, 26); s.text(165, 622, '暂停一下', 14, PAPER)
    s.text(158, 681, '结束并记录', 12, MUTED)
    s.text(73, 740, '离开后继续计时，返回时恢复进度。', 11, MUTED)
    s.box(0, 766, 390, 78, BG, 0)

im, d = board('今日安排、课程学习、小组项目，在同一个日常里自然衔接。')
screens = [Screen(im, d, 52, 0, '今天，也从容一点', '12月4日 · 星期五'),
           Screen(im, d, 543, 1, '学有所获', '让零散的知识，慢慢连成一片。'),
           Screen(im, d, 1034, 2, '一起，做成一件事', '共同的目标，让每一份努力都有回响。')]
for painter, screen in zip([today, study, group], screens):
    painter(screen)
    screen.nav()
im.save(OUT / 'design-preview.png')
im, d = board('记下生活里的回声，也为自己留一段安静的专注时间。')
for painter, screen in [(life, Screen(im, d, 52, 3, '生活，也有回声', '学习以外，也别忘了好好生活。')),
                        (profile, Screen(im, d, 543, 4, '和自己，好好相处', '每一份小小的坚持，都算数。'))]:
    painter(screen)
    screen.nav()
focus(Screen(im, d, 1034, 0, '专注', ''))
im.save(OUT / 'design-life-preview.png')
print('Saved two design boards (illustrations, not device screenshots).')
