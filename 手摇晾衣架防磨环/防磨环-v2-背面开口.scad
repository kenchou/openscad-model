// ============================================================
// 手摇升降晾衣架 · 防磨塑料环（替换件）  v2 —— 背面开口
//
// v2 = v1 + 在 +Y（背面）开一条纵向通缝：环变成 C 形，可以不拆钢丝、
//      把钢丝从缝口侧向推进环孔里，再把环按进板孔。
//      缝做成喇叭口：外侧宽（好挂线）、靠孔处窄（卡住，钢丝不跑）。
//      缝只在 +Y 正中、沿 X 居中，落在法兰/腰部的直段上，两侧壁是平行面。
//
// 顶视（图一）= 跑道形（长圆）环：
//   外法兰 12×8 / 腰部 11×7 / 内孔 9×5（两端半圆 R2.5，直段长 4）
//   "环宽度 3" = 12 - 9，即左右各 1.5
// 正视（图二）= 工字形，三层各 1mm：
//   下法兰 1 / 腰部 1（= 板厚，卡在板孔里）/ 上法兰 1，总高 3
//   左端腰部有一块阴影方块 = 卡进板孔缺口（凹槽）的定位键，防止环转动
//
// 坐标：原点 = 环中心；X = 长轴，左端为 -X；Z = 高度，z=0 = 打印贴床面
// 单位：mm
// ============================================================

/* [Ring] */
// 内孔（穿钢丝绳的长圆孔）长度
HOLE_L = 9; // [7:0.5:13]
// 内孔宽度（两端半圆 R = 宽度/2 = 2.5）
HOLE_W = 5; // [3:0.5:9]
// 腰部（卡在板孔里的那一层）长度
WAIST_L = 11; // [9:0.5:15]
// 腰部宽度（两端半圆 R = 宽度/2 = 3.5）
WAIST_W = 7; // [5:0.5:11]
// 上/下法兰长度
FLANGE_L = 12; // [10:0.5:16]
// 上/下法兰宽度
FLANGE_W = 8; // [6:0.5:12]

/* [Thickness] */
// 板厚（= 腰部这一层的高度，板孔边缘卡在这里）
PLATE_T = 1.0; // [0.6:0.1:2.0]
// 上/下法兰厚度
LIP_T = 1.0; // [0.6:0.1:2.0]

/* [Back Slit] */
// 背面开口：靠孔那一端的宽度（建议略小于钢丝直径，钢丝要"掰一下"才卡得进去，之后不易跑出来）
SLIT_W_IN = 1.0; // [0:0.2:4]
// 背面开口：外缘那一端的宽度（喇叭口，方便把钢丝挂进来）
SLIT_W_OUT = 2.0; // [0:0.2:6]
// 背面开口在 X 方向的位置（0 = 环的正中，允许 ±2 内偏置）
SLIT_X = -1; // [-2:0.2:2]

/* [Key] */
// 左端定位键宽度（沿 Y，要塞进板孔左端缺口的宽度）
KEY_W = 1.0; // [0:0.2:5]
// 左端定位键伸进缺口的深度（沿 -X，从腰部左顶点算起）
KEY_D = 1.0; // [0:0.1:3]
// 定位键通高（true = 3mm 全高；false = 只做到板厚这一层，上下法兰盖住它）
KEY_FULL_H = false;

/* [Hidden] */
FACETS = 96;
$fn = FACETS;

H_TOTAL   = 2 * LIP_T + PLATE_T;
Z_MID     = LIP_T;
Z_TOP     = LIP_T + PLATE_T;
KX        = WAIST_L / 2;
BIG       = 200;

// 开口的颈在哪、嘴在哪（颈 = 孔的内壁 y，嘴 = 法兰外缘 y）
Y_THROAT  = HOLE_W / 2;
Y_MOUTH   = FLANGE_W / 2;
Y_IN      = Y_THROAT - 1.5;   // 往孔里多切 1.5，保证切透
Y_OUT     = Y_MOUTH + 1.0;    // 往法兰外多切 1.0，保证切透

assert(HOLE_W < WAIST_W, "内孔宽度必须小于腰部宽度");
assert(HOLE_L < WAIST_L, "内孔长度必须小于腰部长度");
assert(WAIST_W < FLANGE_W, "腰部宽度必须小于法兰宽度（否则卡不住）");
assert(WAIST_L < FLANGE_L, "腰部长度必须小于法兰长度（否则卡不住）");
assert(KEY_W > 0, "定位键宽度必须大于 0");
assert(KEY_D > 0, "定位键深度必须大于 0");
assert(SLIT_W_OUT >= SLIT_W_IN, "背面开口外缘宽度不能小于颈部宽度");
assert(SLIT_X + SLIT_W_OUT / 2 < (FLANGE_L - FLANGE_W) / 2, "背面开口要落在法兰的直段上（|x| ≤ 2）");

// ---------------- 跑道形（长圆）截面 ----------------
// l = 总长（含两端半圆），w = 总宽 = 直径
module stadium(l, w) {
    hull() {
        translate([-(l - w) / 2, 0]) circle(d = w);
        translate([ (l - w) / 2, 0]) circle(d = w);
    }
}

// ---------------- 一层（沿 Z 挤出） ----------------
module slab_2d(z0, h) {
    translate([0, 0, z0]) linear_extrude(height = h, convexity = 10) children();
}

// ---------------- 左端定位键（2D） ----------------
// 从腰部左顶点 (-KX, 0) 向 -X 伸 KEY_D，宽 KEY_W，端头半圆
module key_2d() {
    hull() {
        translate([-KX + 0.01, -KEY_W / 2]) square([0.02, KEY_W]);
        translate([-KX - KEY_D + KEY_W / 2, 0]) circle(d = KEY_W);
    }
}

// ---------------- 背面开口（2D）：颈窄嘴宽的喇叭缝 ----------------
module slit_2d() {
    polygon([
        [SLIT_X - SLIT_W_IN / 2,  Y_IN],
        [SLIT_X + SLIT_W_IN / 2,  Y_IN],
        [SLIT_X + SLIT_W_IN / 2,  Y_THROAT],
        [SLIT_X + SLIT_W_OUT / 2, Y_OUT],
        [SLIT_X - SLIT_W_OUT / 2, Y_OUT],
        [SLIT_X - SLIT_W_IN / 2,  Y_THROAT],
    ]);
}

// ---------------- 环 ----------------
module ring() {
    difference() {
        union() {
            // 下法兰
            slab_2d(0, LIP_T) stadium(FLANGE_L, FLANGE_W);
            // 腰部（板厚层）
            slab_2d(Z_MID, PLATE_T) stadium(WAIST_L, WAIST_W);
            // 上法兰
            slab_2d(Z_TOP, LIP_T) stadium(FLANGE_L, FLANGE_W);
            // 左端定位键
            if (KEY_FULL_H) {
                slab_2d(0, H_TOTAL) key_2d();
            } else {
                slab_2d(Z_MID, PLATE_T) key_2d();
            }
        }
        // 内孔（钢丝绳穿过的长圆孔），上下贯通
        slab_2d(-1, H_TOTAL + 2) stadium(HOLE_L, HOLE_W);
        // 背面开口：上下贯通整圈，环成了 C 形
        if (SLIT_W_IN > 0) {
            slab_2d(-1, H_TOTAL + 2) slit_2d();
        }
    }
}

ring();

echo(str("总高 = ", H_TOTAL, " mm；外法兰 ", FLANGE_L, "×", FLANGE_W,
         "；腰部 ", WAIST_L, "×", WAIST_W, "；内孔 ", HOLE_L, "×", HOLE_W,
         "；背面开口 颈 ", SLIT_W_IN, " / 嘴 ", SLIT_W_OUT));
