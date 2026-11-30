// 支架 160 × 50 × 30 ：后侧底部 45° 倒角 + 中间挖空只留四面墙
// 倒角截面是边长 20 的等腰直角三角形（20 沿长度 + 20 沿高度，45° 面）。
// 倒角没有贯通整条棱：沿宽度只切 40 mm，剩下 10 mm 直角残料。
// 挖空：中间挖掉一个纯矩形（没有斜壁），前/左/右各留 WALL_T 厚墙；
//       后端起倒角的那 KEEP_REAR 长一整段完全不切（默认 = 倒角边长 20），
//       所以底部倒角一点没动，挖空区在侧视面上就是一个干净的矩形。
//       默认 KEEP_BOTTOM = 0：上下打通成方管，四面墙 + 一端实心。
// 单位 mm；X = 总长，Y = 总宽，Z = 总高；原点在后下角，实体占 X+ / Y+ / Z+。

/* [Dimensions] */
// 总长 (mm)
BRACKET_L = 160;
// 总宽 (mm)
BRACKET_W = 50;
// 总高 (mm)
BRACKET_H = 30;

/* [Chamfer] */
// 倒角截面等腰直角边长 (mm)
CHAMFER_LEG = 20;
// 倒角沿宽度方向的长度 (mm)
CHAMFER_LEN = 40;
// 10 mm 残料留在 +Y 侧（false = 留在 Y=0 侧）
CHAMFER_KEEP_AT_MAX_Y = true;

/* [Hollow] */
// 中间挖空（false = 实心）
HOLLOW = true;
// 前/左/右墙厚 (mm)
WALL_T = 3;
// 后端保持实心、一点不切的长段 (mm)；默认 = 倒角边长，含倒角整块
KEEP_REAR = 20;
// 底部保持实心的高度 (mm)；0 = 挖到底（方管，四面墙）。要与倒角共存就用默认 0 + KEEP_REAR
KEEP_BOTTOM = 0;

/* [Hidden] */
// 以下不是用户参数

// 布尔过切余量：只加在材料外面，斜边本身严格过 (L-LEG,0) 与 (L,LEG)
OVERSHOOT = 0.5;

CH_Y0 = CHAMFER_KEEP_AT_MAX_Y ? 0 : BRACKET_W - CHAMFER_LEN;
CH_Y1 = CH_Y0 + CHAMFER_LEN;

// 矩形挖空区：前墙 x = WALL_T，后端 x = L - KEEP_REAR，
// 槽底 z = KEEP_BOTTOM（默认 0，即上下打通成方管），顶面一定开
CAV_X0 = WALL_T;
CAV_X1 = BRACKET_L - KEEP_REAR;
CAV_Y0 = WALL_T;
CAV_Y1 = BRACKET_W - WALL_T;
// 顶面一定过切 E 保证开口；底面只在 KEEP_BOTTOM = 0 时过切，
// 否则槽底平面必须精确停在 KEEP_BOTTOM，不许被余量吃掉（底部厚度是用户尺寸）
CAV_Z0 = KEEP_BOTTOM > 0 ? KEEP_BOTTOM : -OVERSHOOT;
CAV_Z1 = BRACKET_H + OVERSHOOT;

assert(CHAMFER_LEG > 0, "CHAMFER_LEG 必须为正");
assert(CHAMFER_LEG < BRACKET_L, "CHAMFER_LEG 超过总长");
assert(CHAMFER_LEG < BRACKET_H, "CHAMFER_LEG 超过总高：倒角会把后侧底部整块切穿");
assert(CHAMFER_LEN > 0, "CHAMFER_LEN 必须为正");
assert(CHAMFER_LEN < BRACKET_W, "CHAMFER_LEN 必须小于总宽：要留有直角残料");
assert(!HOLLOW || WALL_T > 0, "墙厚必须为正");
assert(!HOLLOW || 2 * WALL_T < BRACKET_W, "墙厚过大：宽方向已没有可挖的");
assert(!HOLLOW || KEEP_REAR >= CHAMFER_LEG || KEEP_BOTTOM >= CHAMFER_LEG,
       "挖空会切进底部倒角：KEEP_REAR 或 KEEP_BOTTOM 至少有一个要 >= CHAMFER_LEG");
assert(!HOLLOW || CAV_X1 > CAV_X0, "墙厚 + 后端实心段已经占满总长，没有可挖的");
assert(!HOLLOW || KEEP_BOTTOM >= 0 && KEEP_BOTTOM < BRACKET_H, "KEEP_BOTTOM 必须 >= 0 且小于总高");

module chamfer_cut() {
    translate([0, CH_Y1, 0])
        rotate([90, 0, 0])
            linear_extrude(height = CH_Y1 - CH_Y0)
                polygon(points = [
                    [BRACKET_L - CHAMFER_LEG - OVERSHOOT, -OVERSHOOT],
                    [BRACKET_L + OVERSHOOT, -OVERSHOOT],
                    [BRACKET_L + OVERSHOOT, CHAMFER_LEG + OVERSHOOT]
                ]);
}

module cavity() {
    translate([CAV_X0, CAV_Y0, CAV_Z0])
        cube([CAV_X1 - CAV_X0, CAV_Y1 - CAV_Y0, CAV_Z1 - CAV_Z0]);
}

module bracket() {
    difference() {
        difference() {
            cube([BRACKET_L, BRACKET_W, BRACKET_H]);
            chamfer_cut();
        }
        if (HOLLOW) cavity();
    }
}

bracket();
