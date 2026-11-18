// 车载 CD 收纳架 v12
// v10：① 隔板顶端正好到平顶顶面（LOADED_H=119），与顶面齐平；
//      ② 所有斜板/左板深度改为 D，后边缘与右墙、平顶齐平。
// v11：三块内部斜隔板前缘中点、半高处各开 D25 半圆凹槽，方便取 CD；
//      凹槽圆柱轴线垂直于隔板板面（不是平行于底面），切口为 90°，不形成锐边。
// v12：后挡板右边缘沿最右斜隔板右侧面切斜，和隔板体积融合；
//      后挡板可用 ENABLE_BACK_WALL 开关；斜边止于隔板右侧面以内，不侵入右侧大三角收纳腔。
//      参数区沿用用户值（GLOVEBOX_H=120、CASE_T=12、CD_COUNT=3），不要覆盖。
// 书立式：CD 侧立、像书一样沿手套箱【宽度】并排；
// 24mm 厚度沿宽度，125mm 盒盖深度沿前后，142mm 高度斜放。
// 每张 CD 的侧面（142×24 的书脊面）朝前，从前方抽出。
// v8：底部整块实心填充；右侧垂直墙 + 三角收纳腔；顶部平顶。
//     所有斜隔板全高并插入平顶 1.5mm，与顶面融合；
//     左侧沿斜面板平面切齐，并在左下做垂直切角，消除尖角；
//     底板保持 3mm；填充前面/右侧后退 3mm，露出 3mm 底板边；
//     右三角收纳腔的底面即 3mm 底板，不再由填充抬高。
// v9：斜隔板改为全深度 y=0..后挡墙+0.5，前端与平顶/底板齐平并体积融合；
//     消除隔板前端 4mm 后退造成的顶部/底部“缝隙/缺口”。
// 注意：参数区沿用用户当前值（GLOVEBOX_H=120、CASE_T=12 等），不要重置。
// 参数在文件末尾；改 GLOVEBOX_H / CD_COUNT 即可。

$fn = 32;

// 一块竖直放置、绕 Y 轴倾斜的板。
// t = 板厚（沿法向/宽度），d = 深度，l = 沿斜面的长度。
// x0 = 板左下角（t=0, s=0）的 X 坐标。
module tilted_panel(t, d, l, x0, y0, embed = EMBED) {
    translate([x0, y0, BASE_T - embed + t * sin(PHI)])
        rotate([0, PHI, 0])
            cube([t, d, l]);
}

// 隔板：底部用水平面切平，完全坐进底板 0.3mm，
// 不再以一条斜棱接触底板。
module divider_panel(t, d, l, x0, y0, notch = false) {
    difference() {
        intersection() {
            tilted_panel(t, d, l, x0, y0, embed = EMBED + 2);
            translate([-1, -1, BASE_T - EMBED])
                cube([W + 2, D + 2, 300]);
        }
        if (notch) {
            // 半圆缺口：圆柱轴线沿隔板法向（局部 X），不是竖直方向。
            // 圆心在隔板前缘 y=0、高度 NOTCH_Z，半径 NOTCH_R；
            // 切口与板面成 90°，避免斜切形成薄刃。
            translate([x0, y0, BASE_T - (EMBED + 2) + t * sin(PHI)])
                rotate([0, PHI, 0])
                    translate([t / 2, 0,
                        (NOTCH_Z - (BASE_T - (EMBED + 2) + t * sin(PHI))) / cos(PHI)])
                        rotate([0, 90, 0])
                            cylinder(h = NOTCH_H, r = NOTCH_R,
                                     center = true, $fn = 48);
        }
    }
}

// 底部整块实心填充：从左侧到右墙，顶面 17.96，
// 再用 CD 外形 +0.3mm 间隙挖出槽；槽底就是 CD 底面。
module cd_fill() {
    difference() {
        // 填充前面后退 BASE_T，让 3mm 底板边露出来；
        // 右三角收纳腔单独挖空，腔底就是 3mm 底板。
        translate([FILL_X0, BASE_FRONT + BASE_T, BASE_T - EMBED])
            cube([W - WALL_T + 0.5 - FILL_X0,
                  CASE_W, FILL_TOP - (BASE_T - EMBED)]);
        for (i = [0 : CD_COUNT - 1]) {
            translate([case_x0(i) - 0.3 / cos(PHI), BASE_FRONT - 0.3,
                       BASE_T + CASE_T * sin(PHI)])
                rotate([0, PHI, 0])
                    cube([CASE_T + 0.6, CASE_W + 0.6, CASE_L + 10]);
        }

        // 右三角收纳腔：底面为 3mm 底板，左壁为最右全高隔板右面
        if (CAV_MEET_Z <= TOP_Z0) {
            translate([0, D, 0])
                rotate([90, 0, 0])
                    linear_extrude(height = D)
                        polygon([
                            [cavity_x0(CAV_BOTTOM), CAV_BOTTOM],
                            [W - WALL_T + 0.5, CAV_MEET_Z],
                            [W - WALL_T + 0.5, CAV_BOTTOM]
                        ]);
        } else {
            translate([0, D, 0])
                rotate([90, 0, 0])
                    linear_extrude(height = D)
                        polygon([
                            [cavity_x0(CAV_BOTTOM), CAV_BOTTOM],
                            [cavity_x0(TOP_Z0), TOP_Z0],
                            [W - WALL_T + 0.5, TOP_Z0],
                            [W - WALL_T + 0.5, CAV_BOTTOM]
                        ]);
        }
    }
}

// v9：右收纳腔左前下角的实体填角。
// 斜隔板前端已到 y=0，而填充前端在 y=5；若不加这个填角，
// 从右前方能看到隔板与填充之间的一个 5mm 深小缺口。
// 它只填 3mm 宽、5mm 深、8.1mm 高的一小块，不改变右腔的
// 三角空腔和 3mm 腔底，只是把隔板根部与底板/填充连成实体。
// v6：右侧不再填实大三角；该空腔用于收纳。
// 右墙与最右全高斜隔板之间只是一个空的三角棱柱。

// 第 i 块隔板/侧板的法向起点
function divider_n(i) = i * (DIV_T + CASE_T + 2 * CASE_CLEAR);

// 第 i 张 CD 的法向起点
function case_n(i) = divider_n(i) + DIV_T + CASE_CLEAR;

// 所有板共用一个“法向坐标” u；u 与 x 的关系 x = u + z*tan(PHI)。
// 这样不同高度起步的板才能在同一个 z 上保持正确间隙。
function divider_u(i) = SIDE_MARGIN + i * PITCH;
function case_u(i)    = divider_u(i) + (DIV_T + CASE_CLEAR) / cos(PHI);
function divider_x0(i) = divider_u(i) + (BASE_T - EMBED) * tan(PHI);
function case_x0(i)    = case_u(i) + (BASE_T + CASE_T * sin(PHI)) * tan(PHI);

// 右三角收纳腔的左边界（最右隔板右面）在高度 z 处的 X 坐标
// 右腔左壁 = 最右隔板右面；隔板从 z0=(BASE_T-EMBED) 起斜，
// 因此必须用 (z-z0)，不能直接用 z，否则会多留 2.5mm 填充台阶。
function cavity_x0(z) = divider_x0(CD_COUNT) + DIV_T / cos(PHI)
                      + (z - (BASE_T - EMBED)) * tan(PHI);

// 倾斜书立：N+1 块平行板，N 张 CD 夹在中间
module rack_body() {
    // 底板
    cube([W, D, BASE_T]);

    // 所有斜隔板全高、全深度：前端到 y=0，与平顶/底板前缘齐平；
    // 顶端插进平顶 1.5mm、底部坐进底板 0.3mm、后端进后挡墙 0.5mm。
    for (i = [1 : CD_COUNT]) {
        divider_panel(
            DIV_T,
            DIV_D,
            DIV_L,
            divider_x0(i),
            DIV_Y0,
            notch = true
        );
    }
    // 最左全高斜面板：左侧外轮廓的斜边
    divider_panel(
        DIV_T,
        D,
        LEFT_PANEL_L,
        LEFT_PANEL_X0,
        0
    );

    // 底部整块实心填充，填平所有三角形空腔
    cd_fill();


    // 后挡墙：只挡 CD 区，不伸进右侧收纳腔。
    // 右边缘沿最右斜隔板的右侧面切斜，与隔板体积融合；
    // 末端始终在隔板右侧面以内 0.5mm，不进入大三角收纳腔。
    if (ENABLE_BACK_WALL) {
        translate([0, D, 0])
            rotate([90, 0, 0])
                linear_extrude(height = BACK_T)
                    polygon([
                        [0, BASE_T - EMBED],
                        [BACK_W, BASE_T - EMBED],
                        [BACK_W + BACK_H * tan(PHI),
                         BASE_T - EMBED + BACK_H],
                        [0, BASE_T - EMBED + BACK_H]
                    ]);
    }

    // 右侧垂直墙：从底板到平顶
    translate([W - WALL_T, 0, BASE_T - EMBED])
        cube([WALL_T, D, LOADED_H - (BASE_T - EMBED)]);

    // 平顶：从最左斜面板顶到右墙，正视图形成直角梯形的水平顶边
    translate([TOP_LEFT_X, 0, TOP_Z0])
        cube([W - TOP_LEFT_X, D, TOP_T]);
}

module rack() {
    // 沿最左斜面板的外侧面整体切齐：底板和填充都不再凸出到斜边左侧
    intersection() {
            rack_body();
            // 沿最左斜面板外侧面整体切齐
            translate([0, -1, 0])
                rotate([0, PHI, 0])
                    cube([1000, D + 2, 1000]);
            // 左下尖角切掉：在首张 CD 左侧留 4mm 实体后做垂直切面，
            // 前端从尖点变成一段清晰的垂直边，再斜向上接左斜板。
            translate([LEFT_CUT_X, -1, 0])
                cube([1000, D + 2, LOADED_H + 1]);
    }

    // 预览：CD 盒；STL 自动忽略
    if (SHOW_CASES && $preview) {
        for (i = [0 : CD_COUNT - 1]) {
            color([0.45, 0.72, 0.50, CASE_ALPHA])
            tilted_panel(
                CASE_T,
                CASE_W,
                CASE_L,
                case_x0(i),
                BASE_FRONT,
                embed = 0
            );
        }
    }
}

rack();

// ---------------- 参数（改这里） ----------------
/* [手套箱与 CD] */
GLOVEBOX_H      = 120;   // 手套箱净高（整体高度上限）
CD_COUNT        = 3;     // CD 数量
CASE_L          = 142;   // 双碟盒高度
CASE_W          = 125;   // 双碟盒盖宽/深度
CASE_T          = 12;    // 双碟盒厚度（沿宽度）

/* [架体] */
CASE_CLEAR      = 0.3;   // 每侧取放间隙
DIV_T           = 3.0;   // 隔板/侧板厚
NOTCH_R         = 12.5;  // 前缘半圆缺口半径（直径 25）
NOTCH_H         = 10.0;  // 缺口切割圆柱长度（> 板厚）
DIV_FRONT_CLEAR = 4.0;   // 隔板前端比 CD 书脊后退，露出书脊便于抽出
BASE_T          = 3.0;   // 底板厚
BASE_FRONT      = 2.0;   // 底板在 CD 书脊前伸出的手指台
EMBED           = 0.3;   // 板/墙嵌入底板；隔板底部再水平切平
BACK_CLEAR      = 1.0;   // CD 后缘与后挡墙间隙
BACK_T          = 3.0;   // 后挡墙厚
BACK_H          = 15.0;  // 后挡墙高
ENABLE_BACK_WALL = true; // 是否启用后部挡板
WALL_T          = 3.0;   // 右侧垂直墙厚
SIDE_MARGIN     = 0.3;   // 底板左右让边
TOP_MARGIN      = 1.0;   // 平顶顶面到手套箱顶
TOP_T           = 3.0;   // 平顶厚
TOP_CLEAR       = 0.3;   // CD 顶到平顶底面
SHOW_CASES      = true;  // 预览显示 CD 盒
CASE_ALPHA      = 1.0;   // 预览 CD 透明度：正视 1.0，等轴 0.3

/* [派生尺寸，不要改] */
R       = sqrt(CASE_L * CASE_L + CASE_T * CASE_T);
LOADED_H = GLOVEBOX_H - TOP_MARGIN;          // 平顶顶面
NOTCH_Z  = LOADED_H / 2;                     // 前缘半圆缺口圆心高度（整个高度一半）
TOP_Z0  = LOADED_H - TOP_T;                  // 平顶底面
H_CASE  = TOP_Z0 - BASE_T - TOP_CLEAR;       // CD 盒占用的高度
CD_TOP  = BASE_T + H_CASE;                   // CD 最高点
PHI     = atan(CASE_T / CASE_L) + acos(H_CASE / R);   // 相对竖直的倾角
PITCH   = (DIV_T + CASE_T + 2 * CASE_CLEAR) / cos(PHI);
D       = BASE_FRONT + CASE_W + BACK_CLEAR + BACK_T;
DIV_L   = (LOADED_H - (BASE_T - EMBED)) / cos(PHI);  // 全高隔板，顶端与平顶顶面齐平
// v9：隔板贯穿全深度，前端 y=0，后端进后挡墙 0.5；
// 不再使用 DIV_FRONT_CLEAR（保留旧参数，避免改动用户参数区）。
DIV_Y0  = 0;
DIV_D   = D;  // 隔板全深度到后边缘，侧视与右墙/平顶齐平
LEFT_PANEL_L = (LOADED_H - (BASE_T - EMBED)) / cos(PHI);
LEFT_PANEL_X0 = (BASE_T - EMBED) * tan(PHI);
// 左下垂直切角的位置：离首张 CD 左面 4mm，避免切薄 CD 槽壁
LEFT_CUT_X = case_x0(0) - 4.0;
FILL_X0 = divider_x0(0) + DIV_T / cos(PHI) - 0.5;
FILL_TOP = BASE_T + CASE_T * sin(PHI);
// 后挡墙只做到最右隔板，避免在右收纳腔里形成一堵 15mm 高的“厚底板”
BACK_W = divider_x0(CD_COUNT) + DIV_T / cos(PHI) - 0.5;
// 最右全高斜隔板的右上角与右墙重叠 0.5，墙外皮为 W。
W       = divider_x0(CD_COUNT) + DIV_T * cos(PHI)
        + DIV_L * sin(PHI) + WALL_T - 0.5;
// 腔左壁与右墙内表面相交的高度；当前参数下腔是一个三角形
CAV_BOTTOM = BASE_T - 0.5;
CAV_MEET_Z = (BASE_T - EMBED)
           + (W - WALL_T - (divider_x0(CD_COUNT) + DIV_T / cos(PHI))) / tan(PHI);
TOP_LEFT_X = LOADED_H * tan(PHI);
RACK_H  = LOADED_H;

assert(CD_COUNT >= 1, "CD_COUNT 至少为 1");
assert(NOTCH_R > 0, "缺口半径必须为正");
assert(NOTCH_Z - NOTCH_R > BASE_T, "缺口下缘侵入底板");
assert(NOTCH_Z + NOTCH_R < LOADED_H, "缺口上缘超出顶面");
assert(H_CASE > 0 && H_CASE < R, "手套箱净高超出可解范围");
assert(PHI > 0 && PHI < 45, "倾角超出设计范围");
assert(CD_TOP + TOP_CLEAR <= TOP_Z0 + 1e-6, "CD 顶部与平顶冲突");
assert(LOADED_H <= GLOVEBOX_H + 1e-6, "平顶超过手套箱净高");
assert(W > TOP_LEFT_X, "平顶宽度无效");
assert(LEFT_CUT_X > LEFT_PANEL_X0, "左侧垂直切角位置无效");
assert(LEFT_CUT_X < case_x0(0) - 0.3, "左侧切角侵入 CD 槽");
assert(CAV_MEET_Z > BASE_T, "右收纳腔无有效空间");
assert(BACK_W > 0, "后挡墙宽度无效");

echo(str("PHI = ", PHI, " deg (from vertical)"));
echo(str("H_CASE = ", H_CASE, "  CD_TOP = ", CD_TOP, "  TOP_Z0 = ", TOP_Z0, "  LOADED_H = ", LOADED_H));
echo(str("W = ", W, "  D = ", D, "  rack_H = ", RACK_H, "  (limit ", GLOVEBOX_H, ")"));
echo(str("PITCH = ", PITCH, "  DIV_L = ", DIV_L, "  TOP_LEFT_X = ", TOP_LEFT_X, "  LEFT_PANEL_X0 = ", LEFT_PANEL_X0));
echo(str("DIV_L = ", DIV_L, "  LEFT_PANEL_L = ", LEFT_PANEL_L));
echo(str("FILL_TOP = ", FILL_TOP, "  WALL_T = ", WALL_T));
echo(str("single case footprint = ", CASE_L * sin(PHI) + CASE_T * cos(PHI)));
