// ============================================================
// 接水盘 v15   (v1~v14 全部保留, 不覆盖)
//
// v15 改动(只动一处): 出水嘴侧壁与唇边的过渡 —— 侧壁顶棱从唇边外表面直接下坡到嘴尖,
//      去掉原来在唇边外面先水平伸出 1.5mm 再下坡的台阶("水平生出再往下")
// v14 三处改动:
//  1) 内底左右两侧抬高、向中间倾斜: 腔内左右各一条导流坡, 边水先向中间汇,
//     再顺前坡流进出水口。(底面仍是水平平板)
//  2) 排水口最外缘圆角: 出水嘴最前端整圈倒圆(外缘内收 + 内缘外张), 端面变成
//     很薄的圆边, 最后一滴水不会因表面张力挂在口子上。
//  3) 前后排水坡度不再做在地面上, 改由"唇边倾斜"提供:
//     打印时底面水平贴床(地面是水平面, 零台阶); 使用时把唇边下表面水平架起,
//     整个盘体前倾 SLOPE 度 -> 后端抬高、前端(出水嘴)最低 -> 全盘向前排水。
//
// 坐标: 原点在底面中心; z=0 = 打印贴床的平底面(整个底面是一个平面); -Y = 正面(出水嘴)
//   打印姿态: 前高后低(唇边倾斜 SLOPE), 总高 = H + TOP_D/2*tan(SLOPE)
//   使用姿态: 唇边下表面水平 -> 盘体前倾, 地面向前 SLOPE 排水
// 单位: mm
// ============================================================

// ---------------- 2D 圆角矩形 / 薄片 ----------------
module rr(w, d, r) {
    if (r > 0.001) {
        offset(r = r) square([w - 2*r, d - 2*r], center = true);
    } else {
        square([w, d], center = true);
    }
}

// 水平薄片
module plate(w, d, r, z, h = 0.01) {
    translate([0, 0, z])
        linear_extrude(height = h, convexity = 20) rr(w, d, r);
}

// 唇边平面上的薄片: 中面 = z - tan(SLOPE)*y  (前端高、后端低)
module taper_plate(w, d, r, z, h = 0.01) {
    translate([0, 0, z]) rotate([-SLOPE, 0, 0]) translate([0, 0, -h/2])
        linear_extrude(height = h, convexity = 20) rr(w, d, r);
}

// ---------------- 倾斜半空间 ----------------
// z >= zc - tan(SLOPE)*y
module above_tilt(zc) {
    translate([0, 0, zc]) rotate([-SLOPE, 0, 0]) translate([-BIG, -BIG, 0])
        cube([2*BIG, 2*BIG, BIG]);
}
// z <= zc - tan(SLOPE)*y
module below_tilt(zc) {
    translate([0, 0, zc]) rotate([-SLOPE, 0, 0]) translate([-BIG, -BIG, -BIG])
        cube([2*BIG, 2*BIG, BIG]);
}

// ---------------- 地面(带左右导流坡)以上 ----------------
// 地面: z = FLOOR_T + VK*max(0, |x| - V_LAND_W/2)
// 中间 V_LAND_W 宽是平底(打印贴床、出水口也在这条平底上), 两侧向中间倾斜
module above_floor() {
    // {z >= FLOOR_T} ∩ {z >= FLOOR_T+VK*(x-VL)} ∩ {z >= FLOOR_T+VK*(-x-VL)}
    // = {z >= FLOOR_T + VK*max(0,|x|-VL)}  —— 中间平底 + 两侧导流坡
    intersection() {
        translate([-BIG, -BIG, FLOOR_T]) cube([2*BIG, 2*BIG, BIG]);
        translate([0, 0, FLOOR_T - VK*VL]) rotate([0,  VSLOPE, 0])
            translate([-BIG, -BIG, 0]) cube([2*BIG, 2*BIG, BIG]);
        translate([0, 0, FLOOR_T - VK*VL]) rotate([0, -VSLOPE, 0])
            translate([-BIG, -BIG, 0]) cube([2*BIG, 2*BIG, BIG]);
    }
}

// ---------------- 外壳: 平底 + 斜壁 + 倾斜唇边 ----------------
module tray_shell() {
    hull() {
        plate(BOT_W, BOT_D, BOT_R, 0);
        taper_plate(BODY_TOP_W, BODY_TOP_D, BODY_TOP_R, Z_LIP);
    }
    // 唇边: 外轮廓竖棱柱 ∩ 唇边厚度的倾斜板
    intersection() {
        translate([0, 0, -1])
            linear_extrude(height = H + 20, convexity = 20) rr(TOP_W, TOP_D, TOP_R);
        intersection() {
            above_tilt(Z_LIP);
            below_tilt(H);
        }
    }
}

// ---------------- 内腔 ----------------
module tray_cavity() {
    intersection() {
        union() {
            hull() {
                plate(BOT_W - 2*WALL, BOT_D - 2*WALL, BOT_R - WALL, 0);
                taper_plate(BODY_TOP_W - 2*WALL, BODY_TOP_D - 2*WALL, BODY_TOP_R - WALL, Z_LIP);
            }
            // 躯干顶面(倾斜)以上到唇边顶面: 开口
            // 必须用"倾斜平面以上"来封口, 不能用从某个固定 z 起拉伸的竖棱柱 ——
            // 否则会与倾斜的躯干顶面之间留下一条 0.05~0.3mm 的薄片天花板
            intersection() {
                translate([0, 0, -BIG])
                    linear_extrude(height = 2*BIG, convexity = 20)
                        rr(BODY_TOP_W - 2*WALL, BODY_TOP_D - 2*WALL, BODY_TOP_R - WALL);
                above_tilt(Z_LIP);
            }
        }
        above_floor();
    }
}

// ---------------- 梯形截面(沿 -Y 拉伸) ----------------
// 截面在 X-Z 面: 宽度 wb @ zref, 线性收到 wt @ zt; z0<zref 时按同斜率向下延伸到 z0
function sect_poly(wb, wt, zref, zt, ext = 0, z0 = 0) =
    let (SL = (wt - wb) / 2 / (zt - zref),
         W0 = wb - 2 * (zref - z0) * SL,
         V  = (zref - z0) > 0.001)
    concat(
        [[-W0/2, z0], [W0/2, z0]],
        V ? [[wb/2, zref]] : [],
        [[wt/2, zt]],
        ext > 0 ? [[wt/2, zt + ext], [-wt/2, zt + ext]] : [],
        [[-wt/2, zt]],
        V ? [[-wb/2, zref]] : []
    );

module sect(y0, wb, wt, zref, zt, th, ext = 0, z0 = 0) {
    translate([0, y0, 0]) rotate([90, 0, 0])
        linear_extrude(height = th, convexity = 20)
            polygon(sect_poly(wb, wt, zref, zt, ext, z0));
}

// ---------------- 嘴尖圆角: 沿 Y 分层的倒圆 ----------------
// y_tip = 最前端(设计值); 在 [y_tip, y_tip+R] 内逐层偏置(dir=-1 内收 / +1 外张),
// 偏置量按四分之一圆弧 d(t) = R - sqrt(R^2-(R-t)^2), t = 距最前端的距离。
// 注: 本文件的截面 prism 沿 -Y 拉伸, 所以截面 y0 处的材料落在 [y0-th, y0]
module tip_round(poly, y_tip, r, dir) {
    N = TIP_ROUND_STEPS;
    for (i = [0 : N-1]) {
        t0 = r * i / N;
        t1 = r * (i+1) / N;
        tm = (t0 + t1) / 2;
        d  = r - sqrt(max(0, r*r - (r - tm)*(r - tm)));   // 取该层中点: 台阶误差两侧均分
        translate([0, y_tip + t1 + 0.02, 0]) rotate([90, 0, 0])
            linear_extrude(height = (t1 - t0) + 0.02, convexity = 20)
                offset(delta = dir * d) polygon(poly);
    }
}

// ---------------- 出水嘴外壳 ----------------
// 三段一次 hull(靠壁直段 + 嘴尖), 再在嘴尖加整圈圆角
module spout() {
    // 出水嘴顶端压到唇边顶面以下 0.05mm:
    // 若正好齐平(或整体再用唇边顶面裁一刀), 会与唇边顶面共面相切 -> STL 里留下非流形边
    intersection() {
    union() {
        hull() {
            sect(Y_MOUTH_BACK,  DRAIN_W + 2*SPOUT_WALL, DRAIN_TOP_W + 2*SPOUT_WALL,
                 FLOOR_T, Z_RIM_FRONT, 0.2, 0, 0);
            sect(Y_MOUTH_FRONT, DRAIN_W + 2*SPOUT_WALL, DRAIN_TOP_W + 2*SPOUT_WALL,
                 FLOOR_T, Z_RIM_FRONT, 0.2, 0, 0);
            sect(TIP_Y_HULL, SPOUT_TIP_WB + 2*SPOUT_WALL, SPOUT_TIP_WT + 2*SPOUT_WALL,
                 FLOOR_T, SPOUT_TIP_TOP, 0.2, 0, 0);
        }
        if (SPOUT_EDGE_R > 0.01)
            tip_round(sect_poly(SPOUT_TIP_WB + 2*SPOUT_WALL, SPOUT_TIP_WT + 2*SPOUT_WALL,
                                FLOOR_T, SPOUT_TIP_TOP, 0, 0),
                      SPOUT_TIP_Y, SPOUT_EDGE_R, -1);
    }
    below_tilt(H - 0.05);
    }
}

// ---------------- 排水通道 ----------------
// 通道底面 = 地面(同一张面), 再在嘴尖把内缘外张倒圆
module drain_channel() {
    E = SPOUT_EDGE_R > 0.01 ? SPOUT_EDGE_R : 0;
    union() {
        // 主通道: 底面 = 地面(同一张面), 保证与盘内地面零台阶
        intersection() {
            hull() {
                sect(Y_MOUTH_BACK,  DRAIN_W, DRAIN_TOP_W, FLOOR_T, Z_RIM_FRONT, 0.2, 2.5, 0);
                sect(Y_MOUTH_FRONT, DRAIN_W, DRAIN_TOP_W, FLOOR_T, Z_RIM_FRONT, 0.2, 2.5, 0);
                sect(TIP_Y_HULL, SPOUT_TIP_WB, SPOUT_TIP_WT,
                     FLOOR_T, SPOUT_TIP_TOP, 0.2, 0, 0);
            }
            above_floor();
        }
        // 嘴尖内缘外张: 故意不再用地板面裁剪, 让最前端的内底略降,
        // 与外侧内收合成"薄圆边"(最后一滴水不会挂在口子上)
        // 注意截面必须从 FLOOR_T 起(z0=FLOOR_T): 若从 z=0 起, 外张后会把
        // 嘴尖底板的中间整条挖穿(出洞), 只降 0.4mm 才是"倒圆"
        if (E > 0.01)
            tip_round(sect_poly(SPOUT_TIP_WB, SPOUT_TIP_WT, FLOOR_T, SPOUT_TIP_TOP, 0, FLOOR_T),
                      SPOUT_TIP_Y, E, +1);
    }
}

// ---------------- 成品 ----------------
// 先盆体+出水嘴并起来, 再扣内腔(自动切掉伸进盘内的部分), 最后扣通道
module tray() {
    difference() {
        union() {
            tray_shell();
            spout();          // 出水嘴自带"唇边顶面以下"的裁剪
        }
        tray_cavity();
        drain_channel();
    }
}

// ============================================================
//                        参 数
// ============================================================
TOP_W = 160;      // 顶圈外宽
TOP_D = 110;      // 顶圈外深
TOP_R = 20;       // 顶圈圆角
H     = 17;       // 使用姿态下的内腔总高(唇边水平时顶面高度)
LIP_W = 5;        // 唇外翻宽度
LIP_H = 4;        // 唇厚

BOT_W = 140;
BOT_D = 90;
BOT_R = 10;

WALL    = 1;      // 盆壁厚(水平)
FLOOR_T = 1.0;    // ★底面等厚: 平底面到内底(中间平底区)的厚度

SLOPE   = 3;    // ★唇边倾斜角(度) = 使用时内底的前后排水坡度
VSLOPE  = 3;    // ★左右导流坡角(度): 两侧抬高、向中间倾斜
V_LAND_W = 40;    // ★中间平底宽度(左右对称)

// ---- 出水口(半个锥形管) ----
DRAIN_W      = 30;   // 靠盘体处"下宽"(地面高度处的开口宽)
DRAIN_TOP_W  = 38;   // 靠盘体处"上宽"(唇边顶面处的开口宽)
SPOUT_TIP_WB = 20;   // 嘴尖下宽
SPOUT_TIP_WT = 25;   // 嘴尖上宽
SPOUT_TIP_TOP = 4.0; // 嘴尖顶面高度(z)
SPOUT_WALL   = 1;    // 侧壁厚(水平)
SPOUT_LEN    = 20;   // 前伸长度(从地面高度处的前壁外表面算起)
SPOUT_EDGE_R = 0.4;  // ★排水口最外缘圆角半径(0=关闭)
TIP_ROUND_STEPS = 16;// 嘴尖圆角分层数

$fn = 64;

// ============================================================
//                    派生量 (勿改)
// ============================================================
BIG        = 400;
Z_LIP      = H - LIP_H;
TAN_S      = tan(SLOPE);
VK         = tan(VSLOPE);
VL         = V_LAND_W / 2;
TAPER_RUN  = (TOP_D - 2*LIP_W - BOT_D) / 2;        // 5
BODY_TOP_W = TOP_W - 2*LIP_W;                      // 150
BODY_TOP_D = TOP_D - 2*LIP_W;                      // 100
BODY_TOP_R = TOP_R - LIP_W;                        // 15

// 前壁外表面(唇边外缘)顶面高度 / 躯干顶面在前壁处的高度
Z_RIM_FRONT      = H + TAN_S * TOP_D/2;
Z_BODY_TOP_FRONT = Z_LIP + TAN_S * BODY_TOP_D/2;

// 前壁外表面在地面高度处的 y, 出水嘴从这里往前 SPOUT_LEN
WALL_Y_AT_FLOOR = -(BOT_D/2 + TAPER_RUN * FLOOR_T / Z_BODY_TOP_FRONT);
Y_MOUTH_BACK    = -40;                             // 通道后端(伸进盘体, 会被内腔切掉)
// 出水嘴侧壁的"下坡起点"就放在唇边外表面(y=-TOP_D/2):
// 这样侧壁顶棱从唇边直接往下坡到嘴尖, 不再先水平探出 1.5mm 再下坡(用户: "水平生出再往下")
Y_MOUTH_FRONT   = -TOP_D/2;                        // = 唇边外表面
SPOUT_TIP_Y     = WALL_Y_AT_FLOOR - SPOUT_LEN;     // ★最前端(设计值)
TIP_Y_HULL      = SPOUT_TIP_Y + SPOUT_EDGE_R + 0.2;// hull 末截面的 y0: 材料前端落在 +R 处

// ---------------- 参数合法性 ----------------
assert(H > LIP_H + 2, "H 必须大于 LIP_H");
assert(SPOUT_WALL > 0.2, "SPOUT_WALL 必须 > 0.2 mm");
assert(WALL > 0.3, "WALL 必须 > 0.3 mm");
assert(FLOOR_T > 0.4, "FLOOR_T 必须 > 0.4 mm");
assert(DRAIN_TOP_W > DRAIN_W, "DRAIN_TOP_W 必须大于 DRAIN_W");
assert(SPOUT_TIP_TOP > FLOOR_T + 0.5, "嘴尖顶面必须高于地面");
assert(SPOUT_EDGE_R < min(SPOUT_WALL, FLOOR_T) / 2 - 0.02,
       "SPOUT_EDGE_R 太大: 会吃掉嘴尖壁厚(需 < min(SPOUT_WALL,FLOOR_T)/2)");
assert(V_LAND_W < (BOT_W - 2*WALL) - 10, "V_LAND_W 太宽, 导流坡没了");

// ---------------- 生成 ----------------
tray();

echo(str("bbox X=", TOP_W, "  Y=", TOP_D/2 - SPOUT_TIP_Y, "  Z=", Z_RIM_FRONT));
echo(str("FLOOR_T=", FLOOR_T, "  Z_RIM_FRONT=", Z_RIM_FRONT,
         "  V rise@wall=", VK * ((BOT_W - 2*WALL)/2 - VL)));
