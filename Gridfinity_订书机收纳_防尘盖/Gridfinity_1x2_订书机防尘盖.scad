// Gridfinity 1x2 订书机收纳盒 防尘盖
// 1x2 格（83.5 × 41.5），盖住高出盒口 35mm 的 Swingline Mini 订书机。
// 对齐方式：盖底一圈内唇落进盒口的 1mm/45° 斜坡，四周留 0.25mm 间隙——只做定位、不夹紧，
// 外壁与收纳盒外壁齐平；内腔底部再做 45° 外扩，盒里的订书机不会被唇口刮到。
// 基准尺寸来自 Gridfinity_1x2_Swingline_Mini_Stapler_Bin.stl 实测：
// 盒口 68.5×32.25 锐角矩形、盒口斜坡 1mm/45°、顶面平台 ±x 7.5 / ±y 4.625、
// 外廓 83.5×41.5、竖边 R3.75、盒顶 z=23。
// 打印：翻转 180° 顶面朝下，无需支撑（PRINT_ORIENT = true）。

/* [收纳盒基准（按实物测得，一般不用动）] */
// 收纳盒顶部外廓 X
BIN_X = 83.5;
// 收纳盒顶部外廓 Y
BIN_Y = 41.5;
// 收纳盒顶部外廓竖边圆角半径
BIN_R = 3.75;
// 盒口开口 X（盒口斜坡的上沿）
CAV_X = 68.5;
// 盒口开口 Y（盒口斜坡的上沿）
CAV_Y = 32.25;
// 盒口顶部斜坡高度（等于向内收的距离，45°）
BIN_SLOPE = 1; // [0.5:0.1:3]

/* [防尘盖] */
// 订书机高出盒口的高度
STAPLER_H = 35; // [0:1:80]
// 盖内顶面到订书机顶端的间隙
TOP_CLEAR = 1.5; // [0.5:0.5:5]
// 顶板厚度
TOP_T = 2.5; // [1.5:0.5:5]
// 内唇与盒口斜坡的单边配合间隙
LIP_CLEAR = 0.25; // [0.1:0.05:0.6]
// 内唇最薄处（水平方向）壁厚
LIP_T = 1; // [0.6:0.1:2]

/* [显示与导出] */
// 预览时半透明显示原收纳盒（不参与导出）
SHOW_BIN = true;
// 输出打印摆放姿态：翻转 180°、顶面朝下
PRINT_ORIENT = false;

/* [Hidden] */
$fs = 0.15;
$fa = 2;
// 原 STL 里盒体外廓的平移量与盒顶高度（仅用于预览摆位）
BIN_STL = "Gridfinity_1x2_Swingline_Mini_Stapler_Bin.stl";
BIN_STL_X = 45.75;
BIN_STL_Y = 66.75;
BIN_TOP_Z = 23;

// 内唇外壁：z=0（盒顶下 BIN_SLOPE）与 z=BIN_SLOPE 处的尺寸
LIP_W0 = CAV_X - 2*(BIN_SLOPE + LIP_CLEAR);
LIP_W1 = CAV_X - 2*LIP_CLEAR;
LIP_D0 = CAV_Y - 2*(BIN_SLOPE + LIP_CLEAR);
LIP_D1 = CAV_Y - 2*LIP_CLEAR;
// 内腔最下端（= 内唇内壁）尺寸
CAV_IN_X = LIP_W0 - 2*LIP_T;
CAV_IN_Y = LIP_D0 - 2*LIP_T;
// 内腔底部 45° 外扩高度
FLARE_H = (CAV_X - CAV_IN_X)/2;
// 内腔顶面高度（z=0 是内唇下沿，即盒顶下 BIN_SLOPE）
CEIL_Z = BIN_SLOPE + STAPLER_H + TOP_CLEAR;
TOTAL_H = CEIL_Z + TOP_T;

assert(CAV_IN_X > 10 && CAV_IN_Y > 10, "LIP_T 过大：内腔已经没有空间");
assert(FLARE_H > 0, "内唇壁厚或间隙过大，45° 外扩不成立");

// 收纳盒顶部外廓（2D，居中）
module bin_outline_2d() {
    offset(r = BIN_R) square([BIN_X - 2*BIN_R, BIN_Y - 2*BIN_R], center = true);
}

module lid() {
    difference() {
        union() {
            // 内唇：45° 外锥，高度正好落进盒口的 1mm 斜坡
            hull() {
                linear_extrude(0.002) square([LIP_W0, LIP_D0], center = true);
                translate([0, 0, BIN_SLOPE - 0.002])
                    linear_extrude(0.002) square([LIP_W1, LIP_D1], center = true);
            }
            // 盖体：外壁与收纳盒外壁齐平
            translate([0, 0, BIN_SLOPE])
                linear_extrude(TOTAL_H - BIN_SLOPE) bin_outline_2d();
        }
        union() {
            // 内腔最下段的直壁（就是内唇的内壁）
            translate([0, 0, -1])
                linear_extrude(BIN_SLOPE + 1)
                    square([CAV_IN_X, CAV_IN_Y], center = true);
            // 45° 外扩到盒口全宽
            hull() {
                translate([0, 0, BIN_SLOPE - 0.002])
                    linear_extrude(0.002)
                        square([CAV_IN_X, CAV_IN_Y], center = true);
                translate([0, 0, BIN_SLOPE + FLARE_H - 0.002])
                    linear_extrude(0.002)
                        square([CAV_X, CAV_Y], center = true);
            }
            // 主腔
            translate([0, 0, BIN_SLOPE + FLARE_H])
                linear_extrude(CEIL_Z - BIN_SLOPE - FLARE_H)
                    square([CAV_X, CAV_Y], center = true);
        }
    }
}

if (SHOW_BIN && !PRINT_ORIENT) {
    // 把原收纳盒挪到盖子下面（盒顶对齐 z=BIN_SLOPE），半透明预览
    % translate([-BIN_STL_X - BIN_X/2, -BIN_STL_Y - BIN_Y/2, BIN_SLOPE - BIN_TOP_Z])
        import(BIN_STL);
}

if (PRINT_ORIENT) {
    translate([0, 0, TOTAL_H]) rotate([180, 0, 0]) lid();
} else {
    lid();
}
