// ============================================================
// Gridfinity 参数化底板
// ------------------------------------------------------------
// 尺寸遵循 Gridfinity 标准：
//   节距 42，半格 21；格内凹槽深 4.65（底倒角 0.7、直段 1.8、顶倒角 2.15，
//   每侧内缩 2.85，角 R4），底板地板厚 0.8，总厚 5.45。
//   单元格顶开口 42（相邻格刀口相接），bin 41.5，每侧 0.25 间隙。
//
// 分解规则（每个方向独立，分两级对齐）：
//   ① 半格对齐（HALF_ALIGN，4 向、无居中）：整格块 = 42×n，n = floor(L/42)，
//      余量 r = L − 42n。r ≥ 21 → 取 21 做半格，半格紧贴整格块（可用区连成一片）；
//      r < 21 → 该方向没有半格，余量全做白板。
//      因此半格只出现在一个方向的一侧，不会左右（或前后）两边同时有半格。
//   ② 白板对齐（BLANK_ALIGN，9 向）：把“整格+半格”这个可用区整体摆进去——
//      贴前/后/左/右 → 可用区靠该边，白板全留在对面；
//      选“中”       → 可用区整体居中，白板在两侧均分（环绕四周）。
//
// 分块与连接（白板按“在哪一侧”区别对待）：
//   · 半格侧的白板：填缝用，并进半格条，看上去就是那一边的边框变粗。
//     半格条本身单独出件（不含在计件里），所以中间整格区可以随时拿下来换。
//   · 整格侧的白板：单独成一条，这样整格块永远是干净的 n×42 标准网格——
//     拆下来就是一块正常的 Gridfinity 底板（例如 5×3 / 5×4）。
//     白板条要能放 X 销（宽度 ≥ PIN_EDGE≈2.9），否则自动并到对面半格侧。
//   · 没有半格的方向：两侧白板都算整格侧；若任一侧太窄就合成一条、
//     还窄到放不下销就直接并进整格块（控制台会提示）。
//   每块再按 BED_X / BED_Y 切到床上：件数取最少 ceil(跨度/床)，
//   并把各段宽度尽量分匀，避免一片过大、一片过长而翘边。
//   接缝处的单元格角点（网格交点）下方开 X 形半槽，相邻两块各占 X 的一半；
//   装配后从底面插入单独打印的 X 形销。接缝离板边小于 PIN_EDGE（约 2.9）时不放销
//   （否则槽会开出板边）。
//
// 装配方法：把两块底板翻过来（底面朝上）拼好，把 X 销压进槽里，再整体翻回。
//   间隙只做在槽上：槽比销单边大 PIN_CLEAR（默认 0.05，即总间隙 0.1），销本身按设计尺寸出
//   （跨度 4.4、臂宽 1.6），所以量销永远是设计值；嫌松可点胶，想靠摩擦固定把 PIN_CLEAR
//   改到 0 或 -0.02 做过盈，太紧可砂纸修配。
//   X 销跨度 4.4、臂宽 1.6、销高 2.4（比 2.5 的槽浅 0.1），装好不露底面；对应的 X 槽臂尖跨度
//   4.5（= 4.4 + 2×PIN_CLEAR），即装配后 0.1mm 总间隙。
//   销头/槽形由两个 Hidden 开关控制，且必须一致：
//     PIN_T_HEAD    = false → 原始 X 销（平直四臂，已打印验证、槽口干净）
//                   = true  → 四个 T 头（端头 2.2×0.7，理论上防侧滑）
//     GROOVE_T_HEAD = false → 平 X 槽（默认，与原始 X 销配对）
//                   = true  → T 头槽（只有 T 头销才塞得进去）
//   之前打印发现 T 头槽的台阶在 FDM 上容易塌边变形，所以默认回到平 X 槽 + 原始 X 销。
//
// 输出（这份是 PMM 多盘版）：
//   · MakerWorld 的 Parametric Model Maker 会在跑 OpenSCAD **之前**静态扫描源码里的
//     `mw_plate_1()` … `mw_plate_32()`，每个模块渲染成 3MF 里的一盘；渲染为空的模块
//     会被平台当成空盘丢掉。所以这里写死 MAX_PLATES=32 个盘位，实际用几盘由装箱决定。
//   · 盘内怎么摆：把每块底板（和销阵列）当成矩形件，按**热床 BED_X × BED_Y** 做
//     “首次适配货架装箱”（大件先放、窄件塞空隙），目标是**盘数尽量少**。
//     所以一盘里通常有好几块，不再是“一块一盘”。
//   · `mw_assembly_view()` 用作定制页的整板装配预览（不进 3MF）：底板按块配色拼好、
//     按 BED_X / BED_Y 居中在热床中央；X 销先塞床面余量、再落进轻量框架空格，不出床。
//   · 代价（官方说明）：多盘脚本在 MW 上**不能下载 STL**，只能出多盘 3MF。
//     想在本机拿 STL：用同目录的 `导出分盘.sh`（按盘渲染成 盘1_…stl、盘2_…stl）。
//   · 本机看效果：把文件末尾 `[分盘版专用]` 里的 `LOCAL_VIEW` 设为 99（装配预览）或 1..32（单盘）。
//     保持 0 就是“什么都不渲染”，这样上传 PMM 不会多出几何。
//
// 让“切下来的块”也能当独立板用（两个开关，默认都关，关着就是严丝合缝的整板）：
//   · EDGE_SLOTS —— 只在**整格与板边相接的边**上按格角开 X 槽（槽心正好在板边上，只切板内那半）；
//     完整板（整格块）自己的四个角也算槽位：即使整格块缩在板中间，也只在**整格件**上切 1/4 槽。
//     两块同样的板对着拼起来，两半合成一个完整 X 槽、插销就能连成更大的板。
//     白板条和半格是填缝用的，不参与对接：整条边是白板/半格时那条边不开槽，
//     白板/半格与整格的分界处也不开，避免在填充条上留下多余的半槽。
//     代价是单独用时板底一圈有半槽印。只开槽、不额外配销：销数始终按本板实际接缝数出，
//     echo 会报“四边通用槽另开 N 个、不配销”，要拼接时自己按需多印几个。
//   · SEAM_ROUND —— 切割边（接缝）两端的角也做圆角，统一用 SEAM_R（默认 4，规范里底板
//     外轮廓圆角就是 4.0）。它和四个板角 R 是两码事：板角 R 只管拼好后整板的四个外角。
//     这样每一块单独拿出来都是四角带圆的对称底板；代价是拼成整板时，
//     接缝两端和四块交汇处会出现 1/4 圆缺口（要不要用取决于你更常用整板还是单块）。
//
// 局部细节：
//   · 半格按整格的同一套倒角/内缩参数做（21×42 或 21×21），bin 照样落得进去。
//   · 白板不带凹槽、全厚实心，只用来补齐余量；n = floor(L/42) 取最多整格，
//     所以余量 0~20 出不了半格（例如 300 → 7 整格，315 → 7 整格+半格）。
//   · 白板永远不单独出件，所以居中时哪怕每侧只剩 2~3mm 也照常对半分。
//   · 轻量化：整板高度降到 LW_T（默认 3.5），不再生成实心底板，底面全开，
//     只留网格框架（相邻格的墙 + 外圈边），bin 的脚直接落到桌面上、框架只做定位。
//     网格墙自下而上收窄（格与格之间 4.3 → 0.65），没有悬垂，可以直接平打；
//     底面是 X 销槽开口（槽深 2.5，需 LW_T ≥ 2.9）。
//   · 相邻两格之间不留刀口尖脊：顶开口每侧内缩 RIDGE_EFF/2，两格之间就是一条 RIDGE_EFF 宽的平脊。
//     默认 RIDGE_W=0.65 就是标准 bin 的兼容上限（bin 的脚在板顶面 z=5.45 处宽 41.25mm，
//     脊再宽会顶住 45° 脚撑、把 bin 整块抬起）；想更宽就把 RIDGE_W 调大，RIDGE_FIT=true
//     会自动收到 0.65 并 echo 说明，设 RIDGE_FIT=false 可强行做更宽、代价是 bin 悬空约 (RIDGE_W-0.65)×1.4mm。
//   · 四角 R 四个角各自独立，规范值是 4.0mm；允许做成非标准值（比如为匹配抽屉圆角做到 8）。
//     圆角是整块拼好后从板角减出来的，所以任何 R 都做得出来；但如果这个角是**格角**、
//     四周又没有白边缓冲，R>4 就会啃掉格子顶面的边缘（R≳7 开始碰到凹槽边），
//     该格角变成非标准、bin 在那里少一块支撑——这种情况控制台会 echo 警告，但**照样按你给的值生成**。
//     有白边时则看白边够不够：白边比 R 窄也会警告（圆角会切进相邻格子）。
//   · 每个方向至少要有一整格（42mm），否则该方向无法分块，会 assert 报错。
// ------------------------------------------------------------
// PMM 多盘（mw_plate_N）与单盘版的区别：
//   · 单盘版（Gridfinity-baseplate-with-half-and-padding.scad）：F5 直接看装配，
//     可导 STL/3MF，用 `导出分件.sh` 分件；上 MW 只能当“单盘 + 让用户自己分割”。
//   · 本文件：只负责 PMM 的**多盘 3MF**；盘位固定 mw_plate_1..32，盘内按热床装箱（盘数最少）。
//     超过 10 块的尺寸会 echo 警告（超出的块不会出盘），需要时再扩模块。
// ============================================================

/* [底板尺寸] */
// 底板总宽 X（mm）
PLATE_X = 158;
// 底板总深 Y（mm）
PLATE_Y = 234;
// 轻量化。开启后不生成实心底板，只剩网格框架。
LIGHTWEIGHT = true;

/* [圆角] */
// 前左圆角R（mm）
R_FL = 4;
// 前右圆角R（mm）
R_FR = 4;
// 后左圆角R（mm）
R_BL = 4;
// 后右圆角R（mm）
R_BR = 4;

/* [布局] */
// 半格贴着整格块的哪条边（余量够 21 时才有半格；半格只会生成在一侧边缘）
HALF_ALIGN = "FL"; // [FL:左+前, FR:右+前, BL:左+后, BR:右+后]
// 网格（整格+半格）处于整个布局的哪个位置；选“中”则可用区整体居中、白板两侧均分
BLANK_ALIGN = "CC"; // [FL:前左, FC:前中, FR:前右, CL:左中, CC:正中, CR:右中, BL:后左, BC:后中, BR:后右]

/* [连接件] */
// 完整网格底板的四边也开连接槽（这让完整网格板可通用互换互联）
EDGE_SLOTS = false;
// 切割边（接缝）上的两个角也做圆角（这让完整网格板每一块独立拿出来都是四角带 R 的标准）
SEAM_ROUND = false;

/* [输出] */
// 打印床 X 尺寸（mm）
BED_X = 250;
// 打印床 Y 尺寸（mm）
BED_Y = 250;

// 部件摆在哪：true = 底板按装配位置拼好、X 销单独排在右侧；false = 导出排布（底板平铺到床上、销排成阵列）。销始终是原尺寸。
ASSEMBLY_PREVIEW = true;

/* [Hidden] */
// ---- 标准尺寸 ----
PITCH = 42;
HALF_W = 21;
POCKET_D = 4.65;
FLOOR_T = 0.8;
PLATE_T = POCKET_D + FLOOR_T; // 5.45
POCKET_INSET = 2.85;          // 凹槽地板每侧内缩
POCKET_BOT_CHAM = 0.7;        // 凹槽底倒角
POCKET_MID = 1.8;             // 凹槽直段
POCKET_R = 4.0;               // 凹槽角 R

// 相邻两格之间顶面的平脊宽度（mm）：把 0.04 的刀口尖脊削成一条平脊，好打印也不刮手
// 0.65 = 标准 bin 的兼容上限；想要 1.4 这类更宽的平台，把下面 RIDGE_FIT 设为 false
RIDGE_W = 0.65;
// 强制兼容标准 bin：脊太宽会顶住 bin 的脚，需要时自动收到上限（RIDGE_MAX=0.65）
// 关掉它就能做任意宽（geometry 上能做，但标准 bin 会卡住、悬空）
RIDGE_FIT = true;

// 接缝圆角半径（mm）。与上面四个板角 R **无关**：板角 R 只管整板（拼好后）的四个外角，
//   接缝角统一用这个值，这样某一边把 R 调大时不会把接缝处也带歪。
//   规范里底板外轮廓圆角是 4.0mm，所以默认 4。
SEAM_R = 4;

// ---- 顶面格脊（相邻两格之间的平脊）----
// 标准 bin 的脚在板顶面（z=5.45）处宽 41.25（实测 STL：脚底 35.55 → z2.6 处 37.15 → 顶 41.5），
// 顶开口一旦小于 41.25+间隙，bin 的 45° 脚撑就会卡在脊上、整块 bin 被顶起来。
BIN_FOOT_TOP = 41.25;
RIDGE_MAX = PITCH - BIN_FOOT_TOP - 0.10;   // 0.65，板顶面每侧仍留 0.05 间隙
RIDGE_EFF = RIDGE_FIT ? min(RIDGE_W, RIDGE_MAX) : RIDGE_W;
TOP_GAP = RIDGE_EFF / 2;      // 顶开口每侧内缩 = 半条平脊

// ---- 轻量化 ----
// 轻量版总高（mm）：必须大于 X 销槽深 2.5，否则槽会开穿顶面
LW_T = 3.5;
// 轻量版只有网格框架
PLATE_T_EFF = LIGHTWEIGHT ? LW_T : PLATE_T;
// 口袋整体下移量：轻量版保住顶面剖面
POCKET_DZ = PLATE_T - PLATE_T_EFF;

// ---- X 形销 ----
// 用户定的外形：X 销“长/宽”= 4.4、臂宽 1.6、端头加粗到 2.2×0.7，量的是**臂尖到臂尖的跨度**（就是把它平放时
// 能卡尺量到的最长尺寸）。实现为一个加号旋转 45°：加号臂长即该跨度，所以 PIN_XLEN = PIN_SPAN。
// 旋转 45° 后的轴对齐外接方框是 (PIN_SPAN + PIN_ARM)/√2 ≈ 4.24 —— 这只是副产物，不是设定尺寸。
PIN_SPAN = 4.4;               // X 销长/宽 = 臂尖到臂尖跨度
PIN_ARM = 1.6;                // 臂宽
PIN_TIP_W = 2.2;              // 端头加粗段宽（仅 T 头版使用；比臂宽 1.6 宽 0.6，形成“4 个 T 拼成 X”）
PIN_TIP_L = 0.7;              // 端头加粗段沿臂长（仅 T 头版使用）
PIN_T_HEAD = false;           // 销头：false = 原始 X 销（已打印验证，推荐）；true = 四个 T 头（理论上更防滑出）
GROOVE_T_HEAD = false;        // 槽形：必须与销一致（T 头销塞不进平槽；平销在 T 槽里会活动）
PIN_TIP_PIN = PIN_T_HEAD ? PIN_TIP_W : 0;
PIN_TIP_GRV = GROOVE_T_HEAD ? PIN_TIP_W : 0;
PIN_TIP_EFF = max(PIN_ARM, PIN_TIP_PIN, PIN_TIP_GRV);   // 端部最大宽度（臂宽与钩头取大）
PIN_XLEN = PIN_SPAN;          // 加号臂长 = 跨度（= 4.4）
PIN_DEPTH = 2.5;              // 槽深（从底面往上）
PIN_CLEAR = 0.05;             // 槽相对销的单边放大（销本身不缩，量出来就是设计尺寸）
PIN_R_MAX = sqrt(PIN_XLEN * PIN_XLEN / 4 + PIN_TIP_EFF * PIN_TIP_EFF / 4) + PIN_CLEAR; // 槽最远处（臂角）到销心
PIN_REACH = PIN_R_MAX + 0.3;  // 判断某块要不要开这个槽的外扩距离
PIN_HEIGHT = PIN_DEPTH - 0.1; // 销高
PIN_END = 6;                  // 销位沿缝距板外边界的最小距离
PIN_EDGE = PIN_R_MAX + 0.5;   // 接缝距板外边界的最小距离（槽外伸后仍留 0.5）
PIN_GAP = 12;                 // 同一条缝上销的最小间距
// 填充件（白板条 / 半格条）是否也开 X 槽：
//   true  = 内部接缝全开（每块都被销固定；填充件底面会有半 X 槽）
//   false = 只在完整板之间开（填充件完全无槽，只能点胶/胶带固定）
GROOVE_FILLER = true;

// ---- 其它 ----
// 组装/导出时各块之间错开多少。0 = 严丝合缝（好看，但切片软件会把相邻块的
// 重合顶点焊成一个整体、"分割成对象"失效）；>0 = 整块沿行列方向微量错开，
// 每道缝留这么宽的空隙，切片器就能干净地拆成多个对象。
EXPORT_GAP = 0.05;
// 所有部件（底板分块 + X 销）总是全部生成，没有“只出某几种”的开关。
ARC_SEG = 16;                 // 圆角每 90° 分段数
LAYOUT_GAP = 4;               // 分块排布间距
$fa = 5;
$fs = 0.35;

// ---- 分盘版专用 ----
// 本机预览看哪一部分：0 = 什么都不渲染（上传 PMM 保持 0）；99 = 装配预览；1..32 = 只看第 k 盘
LOCAL_VIEW = 99;
// PMM 盘位上限：模块名是静态扫描的，所以固定写死这么多个（多了的空盘会被平台丢弃）
MAX_PLATES = 32;
// 销阵列：每行个数 / 间距（mm）
PIN_ARR_COLS = 10;
PIN_ARR_GAP = 8;
// 单个 X 销旋转 45° 后的轴对齐半径（(跨度+臂宽)/√2/2 ≈ 2.12），销阵列按它留边
PIN_BBOX_HALF = (PIN_XLEN / 2 + PIN_TIP_EFF / 2) / sqrt(2);

// ============================================================
// 函数
// ============================================================

function clean(segs) = [for (s = segs) if (s[1] > 1e-6) s];

// 单方向分解，返回段列表 [[类型, 宽度], ...]，类型 grid / half / blank
//   half_at_min：半格贴在整格块的最小坐标一侧（true）还是最大坐标一侧（false）
//   blank_mode ：可用区贴边位置——MIN=贴小坐标边（白板全在大坐标侧）、
//                MAX=贴大坐标边、CENTER=可用区居中（白板两侧均分）
// 单个方向的布置。返回 [segs, fate_min, fate_max]，fate ∈ "half"/"own"/"grid"/"none"：
//   "half" = 白板与半格相邻 → 并进半格条（填充用，任意窄都行）
//   "own"  = 整格侧的白板 → 单独成条（宽 ≥ PIN_EDGE，缝上能开 X 销槽）
//   "grid" = 连单独成条都放不下销 → 并进整格块（控制台提示，整格块不再"纯净"）
//   "none" = 该侧没有白板
function layout_axis(T, half_at_min, blank_mode) =
    let(n = floor(T / PITCH + 1e-6),
        r = T - n * PITCH,
        has_half = (r >= HALF_W - 1e-6),
        m = max(0, has_half ? r - HALF_W : r),
        wl0 = (blank_mode == "MIN") ? 0 : (blank_mode == "CENTER") ? m / 2 : m,
        wr0 = (blank_mode == "MAX") ? 0 : (blank_mode == "CENTER") ? m / 2 : m,
        pl_half = has_half && wl0 > 1e-6 && half_at_min,
        pr_half = has_half && wr0 > 1e-6 && !half_at_min,
        ok_l = wl0 < 1e-6 || pl_half || wl0 >= PIN_EDGE - 1e-6,
        ok_r = wr0 < 1e-6 || pr_half || wr0 >= PIN_EDGE - 1e-6,
        // 整格侧的窄白板挪到半格侧；没有半格时两侧合成一条（放 MAX 侧）
        to_left = !ok_r && pl_half,
        to_both_right = (!ok_l || !ok_r) && !has_half,
        to_right = !ok_l && !to_both_right,
        wl = to_left ? wl0 + wr0 : to_both_right ? 0 : to_right ? 0 : wl0,
        wr = to_left ? 0 : to_both_right ? wl0 + wr0 : to_right ? wr0 + wl0 : wr0,
        into_grid = !has_half && (wl + wr) > 1e-6 && (wl + wr) < PIN_EDGE - 1e-6,
        fate_l = into_grid ? "grid" : (wl > 1e-6 ? (pl_half ? "half" : "own") : "none"),
        fate_r = into_grid ? "grid" : (wr > 1e-6 ? (pr_half ? "half" : "own") : "none"),
        grid = [for (i = [0 : n - 1]) ["grid", PITCH]],
        block = !has_half ? grid
              : half_at_min ? concat([["half", HALF_W]], grid)
                            : concat(grid, [["half", HALF_W]]),
        segs = concat(wl > 1e-6 ? [["blank", wl]] : [], block,
                      wr > 1e-6 ? [["blank", wr]] : []))
    [clean(segs), fate_l, fate_r];

function prefix_sums(ws, i = 0, acc = 0) =
    (i >= len(ws)) ? [acc] : concat([acc], prefix_sums(ws, i + 1, acc + ws[i]));

// 打印床分块：件数取最少（不够再逐步加），再在单元格边界上挑割点，
// 让各段宽度尽量相等（避免一片过大、一片过长；长条件最容易翘边）。
// best_cut：挑“本段 ≤ bed、剩余还放得进 parts-1 件、宽度最接近均值”的割点（按列索引），找不到返回 -1
function best_cut(pos, si, b, bed, parts, i, best) =
    (i > b - 1) ? best[1]
  : let(w = pos[i] - pos[si],
        rest = pos[b] - pos[i],
        ok = (w <= bed + 1e-6) && (rest <= bed * (parts - 1) + 1e-6),
        tgt = (pos[b] - pos[si]) / parts,
        sc = ok ? abs(w - tgt) : 1e9,
        nb = (sc < best[0] - 1e-9) ? [sc, i] : best)
    best_cut(pos, si, b, bed, parts, i + 1, nb);

function do_plan(pos, si, b, bed, parts) =
    (parts <= 1) ? []
  : let(c = best_cut(pos, si, b, bed, parts, si + 1, [1e9, -1]))
    (c < 0) ? [] : concat([c], do_plan(pos, c, b, bed, parts - 1));

// 步进加件：do_plan 失败（割点落不到单元格边界）就多切一刀，最多 40 件
function bed_cuts_from(pos, start, b, bed, parts = 1) =
    (start >= b) ? []
  : let(span = pos[b] - pos[start],
        p = max(parts, max(1, ceil(span / bed - 1e-9))),
        r = (p > 40) ? [] : do_plan(pos, start, b, bed, p))
    (p >= 40) ? r : (len(r) == p - 1) ? r : bed_cuts_from(pos, start, b, bed, p + 1);

function ranges(start, b, ks, i = 0, acc = []) =
    (i >= len(ks)) ? concat(acc, [[start, b]])
                   : ranges(ks[i], b, ks, i + 1, concat(acc, [[start, ks[i] - 1]]));

function seg_is_cell(s) = (s[0] == "grid" || s[0] == "half");

function sumv(v, i = 0) = (i >= len(v)) ? 0 : v[i] + sumv(v, i + 1);

function seg_sum(segs, t, i = 0, a = 0) =
    (i >= len(segs)) ? a : seg_sum(segs, t, i + 1, (segs[i][0] == t) ? a + segs[i][1] : a);

function is_cell(ci, rj) = seg_is_cell(COLS[ci]) && seg_is_cell(ROWS[rj]);

// 四角 R 不再做上限夹取：允许非标准值（比如为匹配抽屉圆角把某两个角做到 8）。
// 圆角是“整块拼完之后在板角减一个圆角”实现的（见 corner_cut），所以它本身总能做出来；
// 只是当这个角是格角、又没有白边缓冲时，R 超过规范 4.0 会啃掉格子顶面的圆环/凹槽边，
// 该格角就变成非标准（bin 在那里失去支撑）——这种情况会在下面 echo 警告，但**照样按你给的值生成**。
function clamp_corner(R, c = true) = max(R, 0);

function thin(lst, gap, i = 0, last = -1e9, out = []) =
    (i >= len(lst)) ? out
    : (lst[i] - last >= gap - 1e-6)
      ? thin(lst, gap, i + 1, lst[i], concat(out, [lst[i]]))
      : thin(lst, gap, i + 1, last, out);

// ---- 销位去重：先排序，再按最小间距稀疏化（避免两个 X 槽互相咬边） ----
function vless(a, b) =
    (abs(a[0] - b[0]) > 1e-6) ? (a[0] < b[0]) : (a[1] < b[1]);

function vins(v, lst, i = 0) =
    (i >= len(lst) || vless(v, lst[i]))
      ? concat([for (j = [0 : i - 1]) lst[j]], [v], [for (j = [i : len(lst) - 1]) lst[j]])
      : vins(v, lst, i + 1);

function vsort(lst, i = 0, out = []) =
    (i >= len(lst)) ? out : vsort(lst, i + 1, vins(lst[i], out));

function sparsify(lst, gap, i = 0, out = []) =
    (i >= len(lst)) ? out
  : (len([for (p = out) if (norm([p[0] - lst[i][0], p[1] - lst[i][1]]) < gap) p]) > 0)
    ? sparsify(lst, gap, i + 1, out)
    : sparsify(lst, gap, i + 1, concat(out, [lst[i]]));

function shared_seg(p, q) =
    (p[1] + 1 == q[0] && max(p[2], q[2]) <= min(p[3], q[3]))
      ? ["v", p[1] + 1, max(p[2], q[2]), min(p[3], q[3])]
  : (q[1] + 1 == p[0] && max(p[2], q[2]) <= min(p[3], q[3]))
      ? ["v", q[1] + 1, max(p[2], q[2]), min(p[3], q[3])]
  : (p[3] + 1 == q[2] && max(p[0], q[0]) <= min(p[1], q[1]))
      ? ["h", p[3] + 1, max(p[0], q[0]), min(p[1], q[1])]
  : (q[3] + 1 == p[2] && max(p[0], q[0]) <= min(p[1], q[1]))
      ? ["h", q[3] + 1, max(p[0], q[0]), min(p[1], q[1])]
  : [];

// 每条接缝上，所有离板边足够远的格角都放销；段端点（T/十字接缝处）也算，
// 相邻接缝共用同一格角时由最终 sparsify 去重。
function pins_for_seg(seg) =
    (len(seg) == 0) ? []
  : (seg[0] == "v" && (POSX[seg[1]] < PIN_EDGE - 1e-6 || POSX[seg[1]] > PLATE_X - PIN_EDGE + 1e-6)) ? []
  : (seg[0] == "h" && (POSY[seg[1]] < PIN_EDGE - 1e-6 || POSY[seg[1]] > PLATE_Y - PIN_EDGE + 1e-6)) ? []
  : (seg[0] == "v")
    ? [for (v = thin([for (v = YB)
                        if (v > POSY[seg[2]] - 1e-6 && v < POSY[seg[3] + 1] + 1e-6
                            && v >= PIN_END - 1e-6 && v <= PLATE_Y - PIN_END + 1e-6) v], PIN_GAP))
         [POSX[seg[1]], v]]
    : [for (v = thin([for (v = XB)
                        if (v > POSX[seg[2]] - 1e-6 && v < POSX[seg[3] + 1] + 1e-6
                            && v >= PIN_END - 1e-6 && v <= PLATE_X - PIN_END + 1e-6) v], PIN_GAP))
         [v, POSY[seg[1]]]];

function piece_slot_count(pi) =
    !GROOVE_FILLER && !is_grid_piece(pi) ? -1 :
    len([for (q = BASE_PINS)
            if (q[0] > POSX[PIECES[pi][0]] - PIN_REACH && q[0] < POSX[PIECES[pi][1] + 1] + PIN_REACH
             && q[1] > POSY[PIECES[pi][2]] - PIN_REACH && q[1] < POSY[PIECES[pi][3] + 1] + PIN_REACH) q]);

function piece_pins(pi) = [
    for (qi = [0 : len(PIECES) - 1])
        if (qi != pi)
            for (p = pins_for_seg(shared_seg(PIECES[pi], PIECES[qi]))) p
];

function dedupe(lst, i = 0, out = []) =
    (i >= len(lst)) ? out
  : (len([for (p = out) if (abs(p[0] - lst[i][0]) < 0.01 && abs(p[1] - lst[i][1]) < 0.01) p]) > 0)
    ? dedupe(lst, i + 1, out)
    : dedupe(lst, i + 1, concat(out, [lst[i]]));

function PW(p) = POSX[p[1] + 1] - POSX[p[0]];
function PH(p) = POSY[p[3] + 1] - POSY[p[2]];

// ------------------------------------------------------------
// 热床装箱：把「底板分块 + 销阵列」当成矩形件，按高度降序塞进
// BED_X × BED_Y 的盘里（货架式：先往当前层右排，排不下就开新层，
// 层再放不下就开新盘）。目标 = 用尽量少的盘装下全部件。
// 不旋转件：底板分块是带口袋的板，转了打印也没问题，但转了就不好对号入座，
// 所以这里只平移。所有件都保证 ≤ BED（切分时已保证）。
// ------------------------------------------------------------
function it_w(id) = (id < len(PIECES)) ? PW(PIECES[id]) : PINS_BW;
function it_h(id) = (id < len(PIECES)) ? PH(PIECES[id]) : PINS_BH;

// 插入排序：高者优先，同高者宽者优先（先放大件，盘数更少）
function ins_sorted(lst, v, i = 0) =
    (i >= len(lst)) ? concat(lst, [v])
  : (it_h(v) > it_h(lst[i]) + 1e-6
     || (abs(it_h(v) - it_h(lst[i])) <= 1e-6 && it_w(v) > it_w(lst[i]) + 1e-6))
    ? concat([for (k = [0 : i - 1]) lst[k]], [v], [for (k = [i : len(lst) - 1]) lst[k]])
    : ins_sorted(lst, v, i + 1);

function sort_items(v, i = 0, acc = []) =
    (i >= len(v)) ? acc : sort_items(v, i + 1, ins_sorted(acc, v[i]));

// 货架列表：每条 = [盘号, 层底y, 层高, 光标x]；pos = [[id, 盘号, x, y], ...]
// 首次适配（FFD）：新件先找任意一层能放下就放（层高固定为那层最高的件），
// 放不下再找任意一盘能开新层，最后才开新盘 —— 这样窄件能塞进大件旁边的空隙。
function sh_bottom(sh, k, i = 0, m = 0) =
    (i >= len(sh)) ? m : sh_bottom(sh, k, i + 1, (sh[i][0] == k) ? max(m, sh[i][1] + sh[i][2]) : m);
function has_shelf(sh, k) = len([for (x = sh) if (x[0] == k) x]) > 0;
function fit_j(sh, w, h, j = 0) =
    (j >= len(sh)) ? -1
  : ((sh[j][3] + w <= BED_X + 1e-6) && (h <= sh[j][2] + 1e-6)) ? j
  : fit_j(sh, w, h, j + 1);
function shelf_plate(sh, npl, h, p = 0) =
    (p >= npl) ? -1
  : let(b = has_shelf(sh, p) ? sh_bottom(sh, p) + LAYOUT_GAP : 0)
    (b + h <= BED_Y + 1e-6) ? p : shelf_plate(sh, npl, h, p + 1);

function ff(i, order, sh, npl, pos) =
    (i >= len(order)) ? [sh, npl, pos]
  : let(id = order[i], w = it_w(id), h = it_h(id),
        j = fit_j(sh, w, h),
        p = (j < 0) ? shelf_plate(sh, npl, h) : -1)
    (j >= 0)
      ? ff(i + 1, order,
           concat([for (k = [0 : j - 1]) sh[k]],
                  [[sh[j][0], sh[j][1], sh[j][2], sh[j][3] + w + LAYOUT_GAP]],
                  [for (k = [j + 1 : len(sh) - 1]) sh[k]]),
           npl, concat(pos, [[id, sh[j][0], sh[j][3], sh[j][1]]]))
      : (p >= 0)
        ? let(b = has_shelf(sh, p) ? sh_bottom(sh, p) + LAYOUT_GAP : 0)
          ff(i + 1, order, concat(sh, [[p, b, h, w + LAYOUT_GAP]]), npl,
             concat(pos, [[id, p, 0, b]]))
        : ff(i + 1, order, concat(sh, [[npl, 0, h, w + LAYOUT_GAP]]), npl + 1,
             concat(pos, [[id, npl, 0, 0]]));

function PW(p) = POSX[p[1] + 1] - POSX[p[0]];
function PH(p) = POSY[p[3] + 1] - POSY[p[2]];

// ------------------------------------------------------------
// 热床装箱：把「底板分块 + 销阵列」当成矩形件，按高度降序塞进
// BED_X × BED_Y 的盘里（货架式：先往当前层右排，排不下就开新层，
// 层再放不下就开新盘）。目标 = 用尽量少的盘装下全部件。
// 不旋转件：底板分块是带口袋的板，转了打印也没问题，但转了就不好对号入座，
// 所以这里只平移。所有件都保证 ≤ BED（切分时已保证）。
// ------------------------------------------------------------
function it_w(id) = (id < len(PIECES)) ? PW(PIECES[id]) : PINS_BW;
function it_h(id) = (id < len(PIECES)) ? PH(PIECES[id]) : PINS_BH;

// 插入排序：高者优先，同高者宽者优先（先放大件，盘数更少）
function ins_sorted(lst, v, i = 0) =
    (i >= len(lst)) ? concat(lst, [v])
  : (it_h(v) > it_h(lst[i]) + 1e-6
     || (abs(it_h(v) - it_h(lst[i])) <= 1e-6 && it_w(v) > it_w(lst[i]) + 1e-6))
    ? concat([for (k = [0 : i - 1]) lst[k]], [v], [for (k = [i : len(lst) - 1]) lst[k]])
    : ins_sorted(lst, v, i + 1);

function sort_items(v, i = 0, acc = []) =
    (i >= len(v)) ? acc : sort_items(v, i + 1, ins_sorted(acc, v[i]));

// plates: 每盘当前层的 [y, 层高, 光标x]；pos: [[id, 盘号, x, y], ...]
function pk(i, order, plates, pos) =
    (i >= len(order)) ? [plates, pos]
  : let(id = order[i], w = it_w(id), h = it_h(id),
        np = len(plates), cur = plates[np - 1],
        sy = cur[0], sh = cur[1], cx = cur[2],
        same = (cx + w <= BED_X + 1e-6) && (sy + max(sh, h) <= BED_Y + 1e-6),
        ny = sy + sh + LAYOUT_GAP,
        news = (cx > 0) && (ny + h <= BED_Y + 1e-6))
    pk(i + 1, order,
       same ? concat([for (k = [0 : np - 2]) plates[k]], [[sy, max(sh, h), cx + w + LAYOUT_GAP]])
     : news ? concat([for (k = [0 : np - 2]) plates[k]], [[ny, h, w + LAYOUT_GAP]])
     :        concat(plates, [[0, h, w + LAYOUT_GAP]]),
       same ? concat(pos, [[id, np - 1, cx, sy]])
     : news ? concat(pos, [[id, np - 1, 0, ny]])
     :        concat(pos, [[id, np, 0, 0]]));

// 圆角矩形点集（四角半径独立），逆时针
function arc_pts(cx, cy, r, a0, a1, n = ARC_SEG) =
    (r <= 1e-6) ? [[cx, cy]]
  : [for (i = [0 : n])
        [cx + r * cos(a0 + (a1 - a0) * i / n),
         cy + r * sin(a0 + (a1 - a0) * i / n)]];

function rrect_pts(x0, y0, x1, y1, rfl, rfr, rbr, rbl) =
    concat(
        arc_pts(x0 + rfl, y0 + rfl, rfl, 180, 270),
        arc_pts(x1 - rfr, y0 + rfr, rfr, 270, 360),
        arc_pts(x1 - rbr, y1 - rbr, rbr, 0, 90),
        arc_pts(x0 + rbl, y1 - rbl, rbl, 90, 180)
    );

// ============================================================
// 布局
// ============================================================

// 半格贴哪一边（没有居中：半格只在一侧）
X_HALF_MIN = (HALF_ALIGN == "FL" || HALF_ALIGN == "BL");
Y_HALF_MIN = (HALF_ALIGN == "FL" || HALF_ALIGN == "FR");
// 可用区（整格+半格）贴哪一边
X_BLANK_MODE = (BLANK_ALIGN == "FL" || BLANK_ALIGN == "CL" || BLANK_ALIGN == "BL") ? "MIN"
             : (BLANK_ALIGN == "FR" || BLANK_ALIGN == "CR" || BLANK_ALIGN == "BR") ? "MAX"
             : "CENTER";
Y_BLANK_MODE = (BLANK_ALIGN == "FL" || BLANK_ALIGN == "FC" || BLANK_ALIGN == "FR") ? "MIN"
             : (BLANK_ALIGN == "BL" || BLANK_ALIGN == "BC" || BLANK_ALIGN == "BR") ? "MAX"
             : "CENTER";

LAX = layout_axis(PLATE_X, X_HALF_MIN, X_BLANK_MODE);
LAY = layout_axis(PLATE_Y, Y_HALF_MIN, Y_BLANK_MODE);
COLS = LAX[0];
ROWS = LAY[0];
NCOL = len(COLS);
NROW = len(ROWS);
POSX = prefix_sums([for (c = COLS) c[1]]);
POSY = prefix_sums([for (r = ROWS) r[1]]);

GCI = [for (i = [0 : NCOL - 1]) if (COLS[i][0] == "grid") i];
GRI = [for (i = [0 : NROW - 1]) if (ROWS[i][0] == "grid") i];
assert(len(GCI) > 0, "X 方向不足 42mm，放不下完整单元格，请加大尺寸");
assert(len(GRI) > 0, "Y 方向不足 42mm，放不下完整单元格，请加大尺寸");
assert(!LIGHTWEIGHT || LW_T >= PIN_DEPTH + 0.4,
       "LW_T 太矮：X 销槽深 2.5，轻量版总高至少 2.9，否则槽会开穿顶面");
// 分块规则（用户 m01398 定案）：
//   · 半格侧的白板 = 填缝，并进半格条（那一边的边框变粗）；半格条自己单独出件、不计件数。
//   · 整格侧的白板 = 单独成条（能放销才成条），于是整格块永远是干净的 n×42 标准网格，
//     拆下来拿到别处就是一块正常 Gridfinity 底板（例如 5×3 / 5×4）。
//   · 放不下销的整格侧白板，在 layout_axis 里就被挪到半格侧（或并进整格块）。
HALFXI = [for (i = [0 : NCOL - 1]) if (COLS[i][0] == "half") i];
HALFYI = [for (j = [0 : NROW - 1]) if (ROWS[j][0] == "half") j];
XH = len(HALFXI) > 0 ? HALFXI[0] : -1;
YH = len(HALFYI) > 0 ? HALFYI[0] : -1;
XPL = COLS[0][0] == "blank";
XPR = COLS[NCOL - 1][0] == "blank";
YPL = ROWS[0][0] == "blank";
YPR = ROWS[NROW - 1][0] == "blank";
// 半格条吃掉相邻的半格侧白板
XH0 = (XH > 0 && COLS[XH - 1][0] == "blank") ? XH - 1 : XH;
XH1 = (XH >= 0 && XH < NCOL - 1 && COLS[XH + 1][0] == "blank") ? XH + 1 : XH;
YH0 = (YH > 0 && ROWS[YH - 1][0] == "blank") ? YH - 1 : YH;
YH1 = (YH >= 0 && YH < NROW - 1 && ROWS[YH + 1][0] == "blank") ? YH + 1 : YH;
// 整格块范围：默认只取整格列/行；只有“并进整格块”的白板才吃到板边
XGR0 = (XPL && LAX[1] == "grid") ? 0 : GCI[0];
XGR1 = (XPR && LAX[2] == "grid") ? NCOL - 1 : GCI[len(GCI) - 1];
YGR0 = (YPL && LAY[1] == "grid") ? 0 : GRI[0];
YGR1 = (YPR && LAY[2] == "grid") ? NROW - 1 : GRI[len(GRI) - 1];

MODULES = [
    [XGR0, XGR1, YGR0, YGR1],                                   // 整格块（纯网格，可独立替换）
    if (XH >= 0) [XH0, XH1, YGR0, YGR1],                        // X 半格条（含半格侧白板）
    if (YH >= 0) [0, NCOL - 1, YH0, YH1],                       // Y 半格条（全宽，吃掉四角）
    if (XPL && LAX[1] == "own") [0, 0, YGR0, YGR1],             // X 整格侧白板条
    if (XPR && LAX[2] == "own") [NCOL - 1, NCOL - 1, YGR0, YGR1],
    if (YPL && LAY[1] == "own") [0, NCOL - 1, 0, 0],            // Y 整格侧白板条
    if (YPR && LAY[2] == "own") [0, NCOL - 1, NROW - 1, NROW - 1]
];
// 自检：所有模块的面积必须正好铺满底板
MOD_AREA = sumv([for (m = MODULES) (POSX[m[1] + 1] - POSX[m[0]]) * (POSY[m[3] + 1] - POSY[m[2]])]);
assert(abs(MOD_AREA - PLATE_X * PLATE_Y) < 1e-3,
       str("内部错误：分块面积 ", MOD_AREA, " ≠ 底板面积 ", PLATE_X * PLATE_Y));

CUTX_MOD = [for (m = MODULES) bed_cuts_from(POSX, m[0], m[1] + 1, BED_X)];
CUTY_MOD = [for (m = MODULES) bed_cuts_from(POSY, m[2], m[3] + 1, BED_Y)];

PIECES = [
    for (mi = [0 : len(MODULES) - 1])
        for (xr = ranges(MODULES[mi][0], MODULES[mi][1], CUTX_MOD[mi]))
            for (yr = ranges(MODULES[mi][2], MODULES[mi][3], CUTY_MOD[mi]))
                [xr[0], xr[1], yr[0], yr[1]]
];
// 组装错开用：把“整块沿行列方向各错开 EXPORT_GAP”，使相邻块之间每道缝都留出空隙
// （严丝合缝时切片软件会把两侧重合的顶点焊成一个体，"分割成对象"就失效了）。
// 名次 = 比本块起始格线更小的、互不相同的起始格线个数；相邻块名次必差 1 → 缝必留空隙。
function first_start(i) =
    len([for (k = [0 : i - 1]) if (abs(POSX[PIECES[k][0]] - POSX[PIECES[i][0]]) < 1e-6) k]) == 0;
function first_start_y(i) =
    len([for (k = [0 : i - 1]) if (abs(POSY[PIECES[k][2]] - POSY[PIECES[i][2]]) < 1e-6) k]) == 0;
X_STARTS = [for (i = [0 : len(PIECES) - 1]) if (first_start(i)) POSX[PIECES[i][0]]];
Y_STARTS = [for (i = [0 : len(PIECES) - 1]) if (first_start_y(i)) POSY[PIECES[i][2]]];
function xrank(pi) = len([for (v = X_STARTS) if (v < POSX[PIECES[pi][0]] - 1e-6) v]);
function yrank(pi) = len([for (v = Y_STARTS) if (v < POSY[PIECES[pi][2]] - 1e-6) v]);
XRANK_MAX = len(X_STARTS) - 1;
YRANK_MAX = len(Y_STARTS) - 1;

XB = [for (i = [1 : NCOL - 1]) POSX[i]];
YB = [for (i = [1 : NROW - 1]) POSY[i]];

// 四角有效半径：按用户给的值（允许非标准，用来匹配抽屉圆角）；只有负值收到 0。
R_FL_EFF = clamp_corner(R_FL);
R_FR_EFF = clamp_corner(R_FR);
R_BL_EFF = clamp_corner(R_BL);
R_BR_EFF = clamp_corner(R_BR);

// 每个角位置上“能用来吸收圆角”的白边宽度（沿 X / Y；格/半格不算白边）
BLANK_W_L = (COLS[0][0] == "blank") ? COLS[0][1] : 0;
BLANK_W_R = (COLS[NCOL - 1][0] == "blank") ? COLS[NCOL - 1][1] : 0;
BLANK_W_F = (ROWS[0][0] == "blank") ? ROWS[0][1] : 0;
BLANK_W_B = (ROWS[NROW - 1][0] == "blank") ? ROWS[NROW - 1][1] : 0;

// 圆角超出规范、而角上又没空间时的警告（只警告，不改几何——仍按你给的值生成）
module warn_corner(nm, R, cell, bwx, bwy) {
    if (R > POCKET_R + 1e-6) {
        if (cell)
            echo(str("警告: ", nm, " = ", R, " 大于规范的 ", POCKET_R,
                     "，且该角落在一个格子上、四周没有白边缓冲：圆角会啃掉该格角顶面的边缘",
                     "（R 越大越多，约 R≥7 就开始碰到凹槽边），这个格角就变成非标准、bin 在那里少一块支撑。",
                     "要保持标准就只能用 ", POCKET_R, "、或者在该角留出白边；已按 ", R, " 生成。"));
        else if (R > min(bwx, bwy) + 1e-6)
            echo(str("警告: ", nm, " = ", R, " 大于该角的白边（X ", bwx, " / Y ", bwy,
                     "）：圆角会切进相邻格子、吃掉它们的边。要标准就得留出至少 ", R,
                     " 的白边，或把 R 调回 ", POCKET_R, "；已按 ", R, " 生成。"));
    }
}
warn_corner("R_FL", R_FL_EFF, is_cell(0, 0), BLANK_W_L, BLANK_W_F);
warn_corner("R_FR", R_FR_EFF, is_cell(NCOL - 1, 0), BLANK_W_R, BLANK_W_F);
warn_corner("R_BL", R_BL_EFF, is_cell(0, NROW - 1), BLANK_W_L, BLANK_W_B);
warn_corner("R_BR", R_BR_EFF, is_cell(NCOL - 1, NROW - 1), BLANK_W_R, BLANK_W_B);
if (RIDGE_W > RIDGE_EFF + 1e-6)
    echo(str("格脊宽由 ", RIDGE_W, " 限制为 ", RIDGE_EFF,
             "：标准 bin 的脚在板顶面处宽 ", BIN_FOOT_TOP,
             "mm，再宽会卡住 bin、整块被顶起（想强制请把 RIDGE_FIT 设为 false）"));

// 角落在哪个象限 → 取哪个板角的 R（用于接缝角：让每块独立时四角 R 与整板一致）
function corner_R_at(x, y) =
    (x < PLATE_X / 2 - 1e-6)
        ? ((y < PLATE_Y / 2 - 1e-6) ? R_FL_EFF : R_BL_EFF)
        : ((y < PLATE_Y / 2 - 1e-6) ? R_FR_EFF : R_BR_EFF);

ALLPINS_RAW = concat([for (pi = [0 : len(PIECES) - 1]) for (p = piece_pins(pi)) p]);
// 内部接缝上的销一律离板外边界留出 PIN_EDGE（> 槽的最大外伸），
//   否则缝一端的销会正好压在板的外沿上，在“边缘”切出半个槽（即使 EDGE_SLOTS=false 也会出现）。
//   外沿上的通用槽只由 EDGEPINS / GROOVECORNERS 显式生成，不受这里影响。
function inside_edge(q) =
    q[0] >= PIN_EDGE - 1e-6 && q[0] <= PLATE_X - PIN_EDGE + 1e-6
    && q[1] >= PIN_EDGE - 1e-6 && q[1] <= PLATE_Y - PIN_EDGE + 1e-6;

ALLPINS = sparsify(vsort(dedupe([for (q = ALLPINS_RAW) if (inside_edge(q)) q])), PIN_GAP);

// 通用型：只在**整格（42）与板边相接的那些边**上按格角开半槽，两块同样的板对接即可插销连起来。
// 槽心正好落在板边上，所以每块只切到板内的那一半；对接后两半合成一个完整 X 槽。
// 白板条和半格是填缝用的，不参与对接：整条边是白板/半格时这一边不开槽，
// 白板/半格与整格的分界处也不开（否则会在填充条上留下多余的半槽）。
//   判据：①这条边最外侧的段必须是 grid；②开槽位置两侧的段必须都是 grid；
//         ③四个板角单独判：角上两轴的端段都是 grid 时补一个角槽（拼 2×2 时四块各出 1/4）。
EDGEPINS_RAW = concat(
    // 四个板角：角上两轴的端段都是 grid 时也补一个角槽（槽心正好在板角，
    // 只切板内那一象限；拼 2×2 大板时四块各出 1/4，插一个销就能锁住四块）
    [for (sx = [0, 1]) for (sy = [0, 1])
        if (((sx == 0) ? COLS[0][0] : COLS[NCOL - 1][0]) == "grid"
            && ((sy == 0) ? ROWS[0][0] : ROWS[NROW - 1][0]) == "grid")
            [sx * PLATE_X, sy * PLATE_Y]],
    [for (k = [1 : NROW - 1])
        if ((COLS[0][0] == "grid") && ROWS[k - 1][0] == "grid" && ROWS[k][0] == "grid"
            && POSY[k] >= PIN_EDGE - 1e-6 && POSY[k] <= PLATE_Y - PIN_EDGE + 1e-6) [0, POSY[k]]],
    [for (k = [1 : NROW - 1])
        if ((COLS[NCOL - 1][0] == "grid") && ROWS[k - 1][0] == "grid" && ROWS[k][0] == "grid"
            && POSY[k] >= PIN_EDGE - 1e-6 && POSY[k] <= PLATE_Y - PIN_EDGE + 1e-6) [PLATE_X, POSY[k]]],
    [for (k = [1 : NCOL - 1])
        if ((ROWS[0][0] == "grid") && COLS[k - 1][0] == "grid" && COLS[k][0] == "grid"
            && POSX[k] >= PIN_EDGE - 1e-6 && POSX[k] <= PLATE_X - PIN_EDGE + 1e-6) [POSX[k], 0]],
    [for (k = [1 : NCOL - 1])
        if ((ROWS[NROW - 1][0] == "grid") && COLS[k - 1][0] == "grid" && COLS[k][0] == "grid"
            && POSX[k] >= PIN_EDGE - 1e-6 && POSX[k] <= PLATE_X - PIN_EDGE + 1e-6) [POSX[k], PLATE_Y]]);
EDGEPINS = EDGE_SLOTS ? sparsify(vsort(dedupe(EDGEPINS_RAW)), PIN_GAP) : [];
// 开槽用：内部接缝 + （可选）四边通用槽；但**打印的销只按实际接缝数出**，
// 四边通用槽不配销——需要把两块板拼起来时，再单独多印几个销即可。
// ---- 只给“完整板”开 X 槽 --------------------------------------------
// 白板条和半格条是填缝件，一律不开槽（用户 m03306：连接槽是给完整板用的）。
// 因此：①只有“本件行列全是 grid 段”的件才开槽；②槽心必须落在四邻都是整格的格角上，
// 这样槽才真正夹在两块完整板之间，不会跑到白板/半格的接缝上。
function segs_all_grid(segs, i0, i1) =
    len([for (i = [i0 : i1]) if (segs[i][0] != "grid") i]) == 0;

function is_grid_piece(pi) =
    segs_all_grid(COLS, PIECES[pi][0], PIECES[pi][1])
    && segs_all_grid(ROWS, PIECES[pi][2], PIECES[pi][3]);

function pos_index(vec, v) =
    len([for (i = [0 : len(vec) - 2]) if (vec[i] < v - 1e-6) i]);

function grid_cross(q) =
    let (ci = pos_index(POSX, q[0]), rj = pos_index(POSY, q[1]))
    ci >= 1 && ci <= NCOL - 1 && rj >= 1 && rj <= NROW - 1
    && COLS[ci - 1][0] == "grid" && COLS[ci][0] == "grid"
    && ROWS[rj - 1][0] == "grid" && ROWS[rj][0] == "grid";

GRIDPINS = [for (q = ALLPINS) if (grid_cross(q)) q];
// 实际要开的槽：默认内部接缝全开；关掉 GROOVE_FILLER 时只保留完整板之间的缝（+可选外沿通用槽）
BASE_PINS = GROOVE_FILLER ? ALLPINS : GRIDPINS;
GROOVEPINS = EDGE_SLOTS ? dedupe(vsort(concat(BASE_PINS, EDGEPINS))) : BASE_PINS;
// 完整板（整格块）自己的四个角：即使整格块缩在板中间（四周是白板/半格），这四个角也算“通用槽位”，
// 但只切整格件本身（填充件上不出槽）——这样任意一块完整板单独拿出来，四边+四角都有半个 X 槽。
GROOVECORNERS = EDGE_SLOTS
    ? [for (cx = [XGR0, XGR1 + 1]) for (cy = [YGR0, YGR1 + 1]) [POSX[cx], POSY[cy]]]
    : [];
EDGESLOTS_ALL = dedupe(vsort(concat(EDGEPINS, GROOVECORNERS)));

// ---- 热床装箱（目标：盘数最少）----
// 销阵列当一块矩形件参与装箱，这样它能塞进某块板剩下的空位，不用单独占一整盘。
N_PINS = len(BASE_PINS);               // 实际要打印的销数
PINS_BW = (N_PINS > 0) ? (min(N_PINS, PIN_ARR_COLS) - 1) * PIN_ARR_GAP + 2 * PIN_BBOX_HALF : 0;
PINS_BH = (N_PINS > 0) ? (ceil(N_PINS / PIN_ARR_COLS) - 1) * PIN_ARR_GAP + 2 * PIN_BBOX_HALF : 0;
N_ITEM = len(PIECES) + ((N_PINS > 0) ? 1 : 0);
PLATE_STRIDE = BED_X + 2 * LAYOUT_GAP;   // 只用于本机预览：把各盘沿 X 排开
ORDER = sort_items([for (id = [0 : N_ITEM - 1]) id]);
PK = ff(0, ORDER, [], 0, []);
PK_POS = PK[2];
NPLATES = PK[1];
function pk_index(id, j = 0) = (j >= len(PK_POS)) ? -1 : (PK_POS[j][0] == id ? j : pk_index(id, j + 1));
function p_num(id) = PK_POS[pk_index(id)][1];
function p_x(id) = PK_POS[pk_index(id)][2];
function p_y(id) = PK_POS[pk_index(id)][3];
function items_on(k) = len([for (p = PK_POS) if (p[1] == k) p]);
OFFS = [for (pi = [0 : len(PIECES) - 1]) [p_num(pi) * PLATE_STRIDE + p_x(pi), p_y(pi)]];

echo(str("底板 ", PLATE_X, " × ", PLATE_Y, "；X 段: ", [for (c = COLS) c], "；Y 段: ", [for (r = ROWS) r]));
echo(str("分块 ", len(PIECES), " 块，尺寸: ", [for (p = PIECES) [PW(p), PH(p)]]));
echo(str("半格: X ", (len([for (c = COLS) if (c[0] == "half") c]) > 0) ? "有" : "无（余量 < 21）",
         "；Y ", (len([for (r = ROWS) if (r[0] == "half") r]) > 0) ? "有" : "无（余量 < 21）",
         "；白板 X ", seg_sum(COLS, "blank"), " / Y ", seg_sum(ROWS, "blank")));
echo(str("X 形销 ", len(BASE_PINS), " 个（按实际接缝数）"));
echo(str("销/槽形状: ", PIN_T_HEAD ? "T 头销" : "原始 X 销", " / ", GROOVE_T_HEAD ? "T 头槽" : "平 X 槽",
         (PIN_T_HEAD != GROOVE_T_HEAD) ? "  ← 两者不一致：T 头销配平槽装不进去、平销在 T 槽里会晃，请改成一致" : ""));
echo(str("外沿通用槽: ", EDGE_SLOTS
         ? str(len(EDGESLOTS_ALL), " 个（整格边 + 完整板四角，只开槽不配销）")
         : "关（EDGE_SLOTS=false，板的外沿一条槽都不开）"));
if (GROOVE_FILLER && len([for (pi = [0 : len(PIECES) - 1]) if (piece_slot_count(pi) == 0) pi]) > 0)
    echo(str("注意: 有 ", len([for (pi = [0 : len(PIECES) - 1]) if (piece_slot_count(pi) == 0) pi]),
             " 块没有连接销（白板条太窄，X 销会破出板边）；需要时可加大尺寸或把白板并进整格块"));
echo(str("PMM 多盘: 共 ", NPLATES, " 盘（装 ", len(PIECES), " 块底板 + ", N_PINS, " 个 X 销，床 ",
         BED_X, " × ", BED_Y, "）：",
         [for (k = [0 : NPLATES - 1]) str("盘", k + 1, "=", items_on(k), "件")]));
if (NPLATES > MAX_PLATES)
    echo(str("警告: 需要 ", NPLATES, " 盘，超过固定的 mw_plate_1..", MAX_PLATES,
             "——请加大打印床（分块更少）或把 MAX_PLATES 调大并补模块"));
if (SEAM_ROUND)
    echo(str("提示: SEAM_ROUND 已开——接缝角统一 R=", SEAM_R, "（与四个板角 R 无关）"));
if (EDGE_SLOTS && len(EDGESLOTS_ALL) == 0)
    echo("提示: EDGE_SLOTS 已开，但四条边都是白板/半格（填充段），没有“整格边”可以对接——本次没有生成通用连接槽");
if (EDGE_SLOTS && len(EDGESLOTS_ALL) > 0)
    echo(str("提示: EDGE_SLOTS 已开——只在整格边/整格角开了 ", len(EDGESLOTS_ALL),
             " 个通用连接槽（白板/半格边不开），两块同样的板对接即可插销连成更大的板"));
// ============================================================
// 模块
// ============================================================

module rr2d(w, d, r) {
    rr = min(r, min(w, d) / 2 - 0.01);
    offset(r = rr) square([w - 2 * rr, d - 2 * rr], center = true);
}

module tile_slab(ci, rj) {
    x0 = POSX[ci]; x1 = POSX[ci + 1];
    y0 = POSY[rj]; y1 = POSY[rj + 1];
    // 只画直角块：四角的 R 在 piece() 里用 corner_cut 统一减掉，
    // 这样圆角不受“角块只有 2.5mm 宽”之类的尺寸限制（老的逐块圆角会被 rr2d 静默夹小）。
    linear_extrude(PLATE_T_EFF) translate([x0, y0]) square([x1 - x0, y1 - y0]);
}

// 在板角减一个 R 圆角：sx/sy 指角朝内的方向
module corner_cut(cx, cy, sx, sy, R) {
    if (R > 1e-6)
        translate([cx, cy]) scale([sx, sy]) translate([0, 0, -1])
            linear_extrude(PLATE_T_EFF + 2)
                difference() {
                    square([R + 0.05, R + 0.05]);
                    translate([R, R]) circle(r = R, $fn = 4 * ARC_SEG);
                }
}

module pocket_cell(ci, rj) {
    x0 = POSX[ci]; y0 = POSY[rj];
    w = POSX[ci + 1] - x0;
    d = POSY[rj + 1] - y0;
    w0 = w - 2 * POCKET_INSET;  d0 = d - 2 * POCKET_INSET;
    w1 = w0 + 2 * POCKET_BOT_CHAM; d1 = d0 + 2 * POCKET_BOT_CHAM;
    w2 = w - 2 * TOP_GAP; d2 = d - 2 * TOP_GAP;
    // 轻量版 = 标准底板“顶部 LW_T 厚”的那一层：口袋整体下移 POCKET_DZ，
    // 于是顶开口仍是 42-2×TOP_GAP，底部那段落在板外＝底面全开（无地板）。
    z0 = FLOOR_T - POCKET_DZ;
    z1 = z0 + POCKET_BOT_CHAM;
    z2 = z1 + POCKET_MID;
    z3 = PLATE_T - POCKET_DZ;
    translate([x0 + w / 2, y0 + d / 2, 0]) {
        hull() {
            translate([0, 0, z0]) linear_extrude(0.02) rr2d(w0, d0, POCKET_R);
            translate([0, 0, z1 - 0.01]) linear_extrude(0.02) rr2d(w1, d1, POCKET_R);
        }
        translate([0, 0, z1 - 0.01]) linear_extrude(z2 - z1 + 0.02) rr2d(w1, d1, POCKET_R);
        hull() {
            translate([0, 0, z2 - 0.01]) linear_extrude(0.02) rr2d(w1, d1, POCKET_R);
            translate([0, 0, z3 - 0.02]) linear_extrude(0.02) rr2d(w2, d2, POCKET_R);
        }
        translate([0, 0, z3 - 0.02]) linear_extrude(1.0) rr2d(w2, d2, POCKET_R);
    }
}

// 4 个 T 形臂拼成的 X：臂身宽 arm、端头加宽到 tipw、端头长 tipl。
// 端头比臂身宽，插进槽里以后被槽壁的台阶钩住，不能侧向滑出/转动。
module x_shape(span, arm, tipw = 0, tipl = 0) {
    rotate(45) union() {
        square([span, arm], center = true);
        square([arm, span], center = true);
        if (tipw > arm + 1e-6)
            for (s = [[1, 0], [-1, 0], [0, 1], [0, -1]])
                translate([s[0] * (span / 2 - tipl / 2), s[1] * (span / 2 - tipl / 2)])
                    square([(s[0] != 0) ? tipl : tipw, (s[0] != 0) ? tipw : tipl], center = true);
    }
}

module x_groove(px, py) {
    translate([px, py, -0.5])
        linear_extrude(PIN_DEPTH + 0.5)
            offset(delta = PIN_CLEAR) x_shape(PIN_XLEN, PIN_ARM, PIN_TIP_GRV, PIN_TIP_L);
}

// 销按设计值原样出（跨度 4.4、臂宽 1.6；PIN_T_HEAD=true 时端头加粗到 2.2×0.7）；配合间隙全做在槽上（槽单边放大 PIN_CLEAR），
// 这样量出来的销永远是设计尺寸，不会因为配合间隙而“缩水”。
module x_pin() {
    linear_extrude(PIN_HEIGHT) x_shape(PIN_XLEN, PIN_ARM, PIN_TIP_PIN, PIN_TIP_L);
}

// 单个角的圆角：板角按该角自己的 R 无条件切；接缝角在 SEAM_ROUND 时统一用 SEAM_R；
//   窄条上把 R 收到短边一半以内
module corner_cut_at(c, pw, ph) {
    at_plate = (abs(c[0]) < 1e-6 || abs(c[0] - PLATE_X) < 1e-6)
               && (abs(c[1]) < 1e-6 || abs(c[1] - PLATE_Y) < 1e-6);
    R = at_plate
          ? corner_R_at(c[0], c[1])
          : min(SEAM_R, min(pw, ph) / 2 - 1e-6);
    if (R > 1e-6 && (at_plate || SEAM_ROUND)) corner_cut(c[0], c[1], c[2], c[3], R);
}

module piece(pi) {
    p = PIECES[pi];
    pw = POSX[p[1] + 1] - POSX[p[0]];
    ph = POSY[p[3] + 1] - POSY[p[2]];
    difference() {
        union() {
            for (ci = [p[0] : p[1]]) for (rj = [p[2] : p[3]]) tile_slab(ci, rj);
        }
        // 圆角：板角总是切（按该角自己的 R）；接缝角只有 SEAM_ROUND 时才切，
        // 让每块单独用时也是四角带 R 的对称板。R 按“角落在哪个象限”取对应的板角 R。
        for (c = [[POSX[p[0]], POSY[p[2]], 1, 1],
                  [POSX[p[1] + 1], POSY[p[2]], -1, 1],
                  [POSX[p[0]], POSY[p[3] + 1], 1, -1],
                  [POSX[p[1] + 1], POSY[p[3] + 1], -1, -1]])
            corner_cut_at(c, pw, ph);
        for (ci = [p[0] : p[1]]) for (rj = [p[2] : p[3]])
            if (is_cell(ci, rj)) pocket_cell(ci, rj);
        for (q = GROOVEPINS)
            if (q[0] > POSX[p[0]] - PIN_REACH && q[0] < POSX[p[1] + 1] + PIN_REACH
                && q[1] > POSY[p[2]] - PIN_REACH && q[1] < POSY[p[3] + 1] + PIN_REACH)
                x_groove(q[0], q[1]);
        // 完整板四角：只切整格件（非整格件一块都不切）
        if (is_grid_piece(pi))
            for (q = GROOVECORNERS)
                if (q[0] > POSX[p[0]] - PIN_REACH && q[0] < POSX[p[1] + 1] + PIN_REACH
                    && q[1] > POSY[p[2]] - PIN_REACH && q[1] < POSY[p[3] + 1] + PIN_REACH)
                    x_groove(q[0], q[1]);
    }
}

// ============================================================
// 输出
// ============================================================

COLORS = [[0.95, 0.80, 0.75], [0.78, 0.87, 0.80], [0.75, 0.83, 0.95],
          [0.95, 0.90, 0.70], [0.88, 0.78, 0.93], [0.80, 0.92, 0.92]];

// 组装态下单块的位置：按行列名次沿 EXPORT_GAP 微错开（0 时严格贴合）
module asm_piece(pi) {
    translate([EXPORT_GAP * (xrank(pi) - XRANK_MAX / 2),
               EXPORT_GAP * (yrank(pi) - YRANK_MAX / 2), 0]) piece(pi);
}
// 底板错开后，销要额外收缩这么多才保证不顶槽壁
PIN_COLOR = [0.98, 0.82, 0.20];

// 底板分块与 X 销总是全部生成，只有“摆在哪”一个维度：
//   ASSEMBLY_PREVIEW = true  → 底板按装配位置拼好居中，X 销塞进床面余量/轻量空格
//   ASSEMBLY_PREVIEW = false → 导出排布：底板按 LAYOUT_GAP 平铺，销阵列排在底板下方
// X 销在两种模式下都是原尺寸（跨度 4.4、臂宽 1.6、端头加粗到 2.2×0.7），绝不为了装配让位而缩放。
PIN_ARRAY_X = (N_PINS > 0) ? p_num(len(PIECES)) * PLATE_STRIDE + p_x(len(PIECES)) : 0;
PIN_ARRAY_Y = (N_PINS > 0) ? p_y(len(PIECES)) : 0;

// 销阵列（10 列、8mm 间距），x0/y0 是阵列原点
module pin_array(x0, y0) {
    color(PIN_COLOR)
        for (i = [0 : len(BASE_PINS) - 1])
            translate([x0 + (i % PIN_ARR_COLS) * PIN_ARR_GAP,
                       y0 + floor(i / PIN_ARR_COLS) * PIN_ARR_GAP, 0]) x_pin();
}

// ============================================================
// PMM 多盘输出
// ============================================================
// 第 k 盘（从 0 数）的全部件：底板按各自在盘内的位置摆，销阵列若被箱装到这一盘也一起摆。
// k 超出实际盘数时什么都不画 → 平台丢弃这个空盘。
module mw_put_plate(k) {
    its = [for (pi = [0 : len(PIECES)]) if (p_num(pi) == k) pi];
    x0  = len(its) > 0 ? min([for (pi = its) p_x(pi)]) : 0;
    x1  = len(its) > 0 ? max([for (pi = its) p_x(pi) + it_w(pi)]) : 0;
    y0  = len(its) > 0 ? min([for (pi = its) p_y(pi)]) : 0;
    y1  = len(its) > 0 ? max([for (pi = its) p_y(pi) + it_h(pi)]) : 0;
    // 每盘内容外接框居中到原点（盘心在原点）
    translate([-(x0 + x1) / 2, -(y0 + y1) / 2, 0]) {
        for (pi = [0 : len(PIECES) - 1])
            if (p_num(pi) == k)
                translate([p_x(pi) - POSX[PIECES[pi][0]], p_y(pi) - POSY[PIECES[pi][2]], 0]) piece(pi);
        if (N_PINS > 0 && p_num(len(PIECES)) == k)
            translate([p_x(len(PIECES)) + PIN_BBOX_HALF, p_y(len(PIECES)) + PIN_BBOX_HALF, 0])
                color(PIN_COLOR) pin_array(0, 0);
    }
}

module mw_plate_1() { mw_put_plate(0); }
module mw_plate_2() { mw_put_plate(1); }
module mw_plate_3() { mw_put_plate(2); }
module mw_plate_4() { mw_put_plate(3); }
module mw_plate_5() { mw_put_plate(4); }
module mw_plate_6() { mw_put_plate(5); }
module mw_plate_7() { mw_put_plate(6); }
module mw_plate_8() { mw_put_plate(7); }
module mw_plate_9() { mw_put_plate(8); }
module mw_plate_10() { mw_put_plate(9); }
module mw_plate_11() { mw_put_plate(10); }
module mw_plate_12() { mw_put_plate(11); }
module mw_plate_13() { mw_put_plate(12); }
module mw_plate_14() { mw_put_plate(13); }
module mw_plate_15() { mw_put_plate(14); }
module mw_plate_16() { mw_put_plate(15); }
module mw_plate_17() { mw_put_plate(16); }
module mw_plate_18() { mw_put_plate(17); }
module mw_plate_19() { mw_put_plate(18); }
module mw_plate_20() { mw_put_plate(19); }
module mw_plate_21() { mw_put_plate(20); }
module mw_plate_22() { mw_put_plate(21); }
module mw_plate_23() { mw_put_plate(22); }
module mw_plate_24() { mw_put_plate(23); }
module mw_plate_25() { mw_put_plate(24); }
module mw_plate_26() { mw_put_plate(25); }
module mw_plate_27() { mw_put_plate(26); }
module mw_plate_28() { mw_put_plate(27); }
module mw_plate_29() { mw_put_plate(28); }
module mw_plate_30() { mw_put_plate(29); }
module mw_plate_31() { mw_put_plate(30); }
module mw_plate_32() { mw_put_plate(31); }

// 定制页装配预览（不进 3MF）：底板按 BED_X / BED_Y 居中；X 销体形小，
// 就近塞进床面余量（右→左→下→上），余量不够再落进轻量框架的中空网格。
PIN_BB    = 2 * PIN_BBOX_HALF;             // 销的轴对齐包围（≈4.67）
PIN_PITCH = PIN_BB + 1.2;                  // 摆销节距
ASM_DX    = -PLATE_X / 2;                  // 底板左下角（盘心在原点）
ASM_DY    = -PLATE_Y / 2;

function rc_cols(r) = (r[2] >= PIN_BB - 1e-6) ? floor((r[2] - PIN_BB) / PIN_PITCH + 1e-6) + 1 : 0;
function rc_rows(r) = (r[3] >= PIN_BB - 1e-6) ? floor((r[3] - PIN_BB) / PIN_PITCH + 1e-6) + 1 : 0;
function rc_cap(r)  = rc_cols(r) * rc_rows(r);
ASM_RECTS = [
    [PLATE_X / 2 + LAYOUT_GAP, -PLATE_Y / 2, BED_X / 2 - PLATE_X / 2 - LAYOUT_GAP, PLATE_Y],
    [-BED_X / 2,               -PLATE_Y / 2, BED_X / 2 - PLATE_X / 2 - LAYOUT_GAP, PLATE_Y],
    [-PLATE_X / 2, -BED_Y / 2,              PLATE_X, BED_Y / 2 - PLATE_Y / 2 - LAYOUT_GAP],
    [-PLATE_X / 2,  PLATE_Y / 2 + LAYOUT_GAP, PLATE_X, BED_Y / 2 - PLATE_Y / 2 - LAYOUT_GAP]
];
ASM_CAP   = rc_cap(ASM_RECTS[0]) + rc_cap(ASM_RECTS[1]) + rc_cap(ASM_RECTS[2]) + rc_cap(ASM_RECTS[3]);
ASM_HOLES = LIGHTWEIGHT
    ? [for (ci = [0 : len(COLS) - 1]) for (rj = [0 : len(ROWS) - 1]) if (is_cell(ci, rj))
           [ASM_DX + (POSX[ci] + POSX[ci + 1]) / 2, ASM_DY + (POSY[rj] + POSY[rj + 1]) / 2]]
    : [];
ASM_FREE  = ASM_CAP + len(ASM_HOLES);
ASM_OVER  = max(0, N_PINS - ASM_FREE);

function rc_pin(i, k = 0, base = 0) =
    (k >= len(ASM_RECTS)) ? [0, 0] :
    (i < base + rc_cap(ASM_RECTS[k]))
        ? let(r = ASM_RECTS[k], c = rc_cols(r), j = i - base)
              [r[0] + PIN_BB / 2 + (j % c) * PIN_PITCH,
               r[1] + PIN_BB / 2 + floor(j / c) * PIN_PITCH]
        : rc_pin(i, k + 1, base + rc_cap(ASM_RECTS[k]));
function pin_xy(i) =
    (i < ASM_CAP) ? rc_pin(i) :
    (i - ASM_CAP < len(ASM_HOLES)) ? ASM_HOLES[i - ASM_CAP] :
    [BED_X / 2 + LAYOUT_GAP + (i - ASM_CAP - len(ASM_HOLES)) * PIN_PITCH, ASM_DY + PIN_BB / 2];

module mw_assembly_view() {
    translate([ASM_DX, ASM_DY, 0])
        for (pi = [0 : len(PIECES) - 1])
            color(COLORS[pi % len(COLORS)]) asm_piece(pi);
    color(PIN_COLOR)
        for (i = [0 : N_PINS - 1]) translate(pin_xy(i)) x_pin();
}

// 本机预览（LOCAL_VIEW = 0 时什么都不渲染，上传 PMM 不会多出几何）
if (LOCAL_VIEW == 99) mw_assembly_view();
else if (LOCAL_VIEW == 1) mw_plate_1();
else if (LOCAL_VIEW == 2) mw_plate_2();
else if (LOCAL_VIEW == 3) mw_plate_3();
else if (LOCAL_VIEW == 4) mw_plate_4();
else if (LOCAL_VIEW == 5) mw_plate_5();
else if (LOCAL_VIEW == 6) mw_plate_6();
else if (LOCAL_VIEW == 7) mw_plate_7();
else if (LOCAL_VIEW == 8) mw_plate_8();
else if (LOCAL_VIEW == 9) mw_plate_9();
else if (LOCAL_VIEW == 10) mw_plate_10();
else if (LOCAL_VIEW == 11) mw_plate_11();
else if (LOCAL_VIEW == 12) mw_plate_12();
else if (LOCAL_VIEW == 13) mw_plate_13();
else if (LOCAL_VIEW == 14) mw_plate_14();
else if (LOCAL_VIEW == 15) mw_plate_15();
else if (LOCAL_VIEW == 16) mw_plate_16();
else if (LOCAL_VIEW == 17) mw_plate_17();
else if (LOCAL_VIEW == 18) mw_plate_18();
else if (LOCAL_VIEW == 19) mw_plate_19();
else if (LOCAL_VIEW == 20) mw_plate_20();
else if (LOCAL_VIEW == 21) mw_plate_21();
else if (LOCAL_VIEW == 22) mw_plate_22();
else if (LOCAL_VIEW == 23) mw_plate_23();
else if (LOCAL_VIEW == 24) mw_plate_24();
else if (LOCAL_VIEW == 25) mw_plate_25();
else if (LOCAL_VIEW == 26) mw_plate_26();
else if (LOCAL_VIEW == 27) mw_plate_27();
else if (LOCAL_VIEW == 28) mw_plate_28();
else if (LOCAL_VIEW == 29) mw_plate_29();
else if (LOCAL_VIEW == 30) mw_plate_30();
else if (LOCAL_VIEW == 31) mw_plate_31();
else if (LOCAL_VIEW == 32) mw_plate_32();
