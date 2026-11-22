// ============================================================
// X2D 废料盒 —— 墙脚踢脚线垫板（外挂式，v2）
// 用途：废料盒前脸贴墙，但踢脚线凸出 15mm 把盒体下部顶出去，
//       上部与墙之间于是留下 15mm 缝，上方受力时整盒会绕踢脚线
//       上沿前后摇晃甚至倾倒。本垫板把踢脚线上沿以上的那段缝
//       填满，让盒体前脸从上到下都抵住墙，盒子就站直了。
//       垫板靠顶部三个窄挂钩挂在盒体前壁 Z=155 的口沿上。
//
// v2 相对 v1 的改动：
//   ① 挂钩顶面与垫板顶面齐平（整件最高处是一整块平面），
//      倒过来（顶面朝下）打印时全部是竖直墙，无需任何支撑；
//   ② 挂钩拆成左/中/右三个窄的，省料；
//   ③ 前面（贴墙面）四条棱及所有外棱一律 45° 倒角，不留尖棱，
//      避免机器震动时棱角啃墙面；
//   ④ 唯一例外：背面顶棱（贴盒体那侧）保持直角，不倒角 —— 它整条
//      贴住盒体前脸，倒掉会在挂钩两侧留下 3×3 的小三角缺口。
//
// 尺寸参数：厚 = PAD_T，宽 = PAD_W，高 = PAD_H 三个直接给；
//   顶面固定 = 口沿 RIM_Z + 挂钩高 HOOK_H（必须与挂钩齐平），
//   所以高 PAD_H 一改，下沿 = 顶面 - PAD_H 跟着走，下沿不得低于
//   踢脚线高度 BOARD_H（assert 会拦）。水平位置只给中心 PAD_CX。
//   挂钩按垫板宽度自动均分（左端自动避开 X<68.3 的等高鳍），
//   改 PAD_W / HOOK_N / HOOK_W 都不会和垫板打架。
//
// 打印：顶面（Z=最大）朝下平放在热床上，挂钩朝上，无需支撑。
// ============================================================

include <BOSL2/std.scad>

// 垫板厚度（沿 Y，应与踢脚线凸出量一致）
PAD_T = 15;                 // [8:0.5:25]
// 垫板背面与盒体前脸之间的装配间隙
CLEAR = 0.15;               // [0:0.05:1]
// 踢脚线高度：垫板下沿停在此高度，低于它就会和踢脚线相撞
BOARD_H = 80;               // [30:5:130]
// 盒体口沿高度（前壁顶面 Z，实测 155.0）
RIM_Z = 155;
// 挂钩桥面厚度（垫板顶面 = RIM_Z + HOOK_H，与挂钩顶面齐平）
HOOK_H = 3;                 // [3:0.5:10]
// 单个挂钩宽度
HOOK_W = 15;                // [10:1:40]
// 挂钩个数
HOOK_N = 3;                 // [1:1:5]
// 挂钩外缘到垫板左右端部的边距（挂钩按垫板中心对称分布）
HOOK_EDGE = 15;             // [8:1:40]
// 挂钩内唇厚度
LIP_T = 2.1;                // [1.6:0.2:6]
// 内唇与盒体内壁的间隙
LIP_CLEAR = 0.3;            // [0.1:0.05:1]
// 内唇伸入口沿以下的深度
LIP_DROP = 10;              // [3:1:40]
// 垫板宽度（沿 X）
PAD_W = 100;                // [80:5:200]
// 垫板高度（沿 Z）；下沿 = 顶面 − PAD_H，顶面固定为 RIM_Z + HOOK_H
PAD_H = 50;                 // [20:1:120]
// 垫板中心 X（盒体最左端为 0；前脸平整区实测 37.5..195，其中心 116）
PAD_CX = 115;               // [40:1:170]
// 垫板及挂钩所有外棱的 45° 倒角尺寸
EDGE_C = 3;                 // [1:0.5:6]

/* [Hidden] */
WALL_T = 2.0;               // 盒体前壁厚（实测 Y 0..2）
FIN_X_MAX = 71.0;           // 高鳍根部实测 X 右端（口沿高度处 71.0；再往上 1mm 后才是 68.3）
FRONT_FLAT_X0 = 37.5;       // 前脸平整区左端（实测，再往左是斜面）
FRONT_FLAT_X1 = 195.0;      // 前脸平整区右端（实测，再往右是圆边）
FIN_GAP = 2;                // 最左挂钩与高鳍之间至少留的间隙
ROOT = 3;                   // 挂钩根部伸进垫板的深度（真实体积重叠，避免共面）
CH_HOOK = 0.9;              // 挂钩轮廓上的小倒角（必须 < LIP_T/2，否则轮廓自交）
Y_BACK = -CLEAR;            // 垫板背面（朝盒体，从盒体前脸 Y=0 退开 CLEAR）
Y_FRONT = CLEAR - PAD_T;    // 垫板外侧面（贴墙，离墙 CLEAR，净厚 PAD_T-2*CLEAR）
Y_ROOT = Y_BACK - ROOT;     // 挂钩根部最里侧
Y_LIP_IN = WALL_T + LIP_CLEAR;
Y_LIP_OUT = Y_LIP_IN + LIP_T;
PAD_TOP = RIM_Z + HOOK_H;   // 垫板顶面 = 挂钩顶面，一整块平面
PAD_Z0 = PAD_TOP - PAD_H;   // 垫板下沿 = 顶面 − 高
PAD_X0 = PAD_CX - PAD_W / 2;
PAD_X1 = PAD_CX + PAD_W / 2;
HOOK_HALF_PAD = PAD_CX - PAD_X0 - HOOK_EDGE - HOOK_W / 2;   // 受垫板端部边距限制的半跨
HOOK_HALF_FIN = PAD_CX - FIN_X_MAX - FIN_GAP - HOOK_W / 2;  // 受左侧高鳍限制的半跨
HOOK_PITCH = (HOOK_N <= 1) ? 0
           : min(HOOK_HALF_PAD, HOOK_HALF_FIN) / ((HOOK_N - 1) / 2);
HOOK_XS = (HOOK_N <= 1) ? [PAD_CX]
        : [for (i = [0 : HOOK_N - 1]) PAD_CX + (i - (HOOK_N - 1) / 2) * HOOK_PITCH];
HOOK_X0 = [for (x = HOOK_XS) x - HOOK_W / 2];
HOOK_X1 = [for (x = HOOK_XS) x + HOOK_W / 2];

assert(PAD_W >= 80, "垫板太窄，起不到支撑作用");
assert(PAD_X0 >= FRONT_FLAT_X0 + 1, "PAD_W/PAD_CX 让左端超出前脸平整区：左边是斜面，会悬空贴不住");
assert(PAD_X1 <= FRONT_FLAT_X1 - 1, "PAD_W/PAD_CX 让右端超出前脸平整区：右边是圆边");
assert(PAD_H >= 20, "垫板太矮，起不到支撑作用");
assert(PAD_Z0 >= BOARD_H, str("垫板下沿 ", PAD_Z0, " 低于踢脚线高度 BOARD_H=", BOARD_H,
       "：调小 PAD_H，或把 BOARD_H 改成你家真实的踢脚线高度"));
assert(HOOK_N <= 1 || HOOK_PITCH >= HOOK_W + 2,
       "挂钩间距太小：垫板太窄，或挂钩个数太多 / 单个太宽");
assert(min(HOOK_X0) >= PAD_X0 + 2 && max(HOOK_X1) <= PAD_X1 - 2,
       "挂钩超出垫板宽度");
assert(min(HOOK_X0) >= FIN_X_MAX + FIN_GAP,
       "最左侧挂钩会撞上口沿处的高鳍（X<68.3）");
assert(2 * EDGE_C < PAD_T - 2, "EDGE_C 太大，贴墙面留不出平面");
assert(2 * EDGE_C < PAD_H - 2, "EDGE_C 太大，垫板高度不够");
assert(2 * CH_HOOK < LIP_T, "CH_HOOK 太大：内唇下沿两处倒角会重叠，截面自交");

// 垫板主板：矩形平板，除"背面-顶面"这条棱外全部 45° 倒角。
// 背面（朝盒体、Y 最小）那条顶棱必须保持直角：它要整条贴住盒体前脸，
// 一旦倒角，挂钩根部（伸进垫板 3mm）就会把这条倒角填成方角，
// 倒角在挂钩两侧断掉，留下一个 3×3 的小三角缺口（v5 的问题）。
// 贴盒体那一侧在垫板的 +Y 端（Y_BACK=-0.15，比 Y_FRONT=-14.85 大），
// 即 BOSL2 的 BACK = +Y，所以这里 except 掉 TOP+BACK。
module plate() {
    translate([(PAD_X0 + PAD_X1) / 2, (Y_FRONT + Y_BACK) / 2, (PAD_Z0 + PAD_TOP) / 2])
        cuboid([PAD_X1 - PAD_X0, Y_BACK - Y_FRONT, PAD_H],
               chamfer = EDGE_C, edges = EDGES_ALL, except = [TOP + BACK],
               anchor = CENTER);
}

// 挂钩的 YZ 截面：桥面压在口沿顶面，内唇垂到口沿内侧，外棱全部倒角
function hook_profile() = [
    [Y_ROOT,              RIM_Z],
    [Y_ROOT,              PAD_TOP],
    [Y_LIP_OUT - CH_HOOK, PAD_TOP],
    [Y_LIP_OUT,           PAD_TOP - CH_HOOK],
    [Y_LIP_OUT,           RIM_Z - LIP_DROP + CH_HOOK],
    [Y_LIP_OUT - CH_HOOK, RIM_Z - LIP_DROP],
    [Y_LIP_IN + CH_HOOK,  RIM_Z - LIP_DROP],
    [Y_LIP_IN,            RIM_Z - LIP_DROP + CH_HOOK],
    [Y_LIP_IN,            RIM_Z],
];

// 2D 倒角矩形（左下角在原点）
module cham_rect(w, h, c) {
    polygon([[c, 0], [w - c, 0], [w, c], [w, h - c], [w - c, h], [c, h], [0, h - c], [0, c]]);
}

// 单个挂钩：YZ 截面沿 X 拉伸，再用带倒角的 XY 棱柱切掉两端竖棱
module hook(cx) {
    x0 = cx - HOOK_W / 2;
    intersection() {
        translate([x0, 0, 0])
            rotate([0, 0, 90]) rotate([90, 0, 0])
                linear_extrude(height = HOOK_W) polygon(hook_profile());
        translate([x0, Y_ROOT, PAD_Z0])
            linear_extrude(height = PAD_H + 1)
                cham_rect(HOOK_W, Y_LIP_OUT - Y_ROOT, CH_HOOK);
    }
}

union() {
    plate();
    for (x = HOOK_XS) hook(x);
}
