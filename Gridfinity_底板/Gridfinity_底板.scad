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
//      例外：居中要对半分的白板若窄于 2×PIN_END（12mm），半条放不下 X 销
//      （槽会破出板边），此时把整条白板留在半格对侧、半格仍贴板边，
//      并在控制台提示；宁可略不对称也要保证每块都能连。
//
// 分块与连接：
//   半格与整格总是分开切缝（半格条单独出件，保证中间整格底板可以单独替换）；
//   白板是纯填充，永远跟着相邻件走、不单独切缝、也不单独出件（它不计入件数）。
//   所以每个方向只会出两块：整格块（贴边白板并进来）与半格条（若有半格）。
//   每块再按 BED_X / BED_Y 切到床上：件数取最少 ceil(跨度/床)，
//   并把各段宽度尽量分匀，避免一片过大、一片过长而翘边。
//   接缝处的单元格角点（网格交点）下方开 X 形半槽，相邻两块各占 X 的一半；
//   装配后从底面插入单独打印的 X 形销。接缝离板边小于 PIN_EDGE（约 4.3）时不放销
//   （否则槽会开出板边）。
//
// 装配方法：把两块底板翻过来（底面朝上）拼好，把 X 销压进槽里，再整体翻回。
//   销与槽留 0.1mm 总间隙（PIN_CLEAR=0.05/边，轻推即入）；嫌松可点胶，
//   想靠摩擦固定把 PIN_CLEAR 改到 0 或 -0.02 做过盈，太紧可砂纸修配。
//   销高 2.4，比槽浅 0.1，装好后销不露出底面，不会刮桌面。
//
// 输出（[输出] 分组）：
//   ASSEMBLY_PREVIEW 默认 true —— 打开文件/按 F5 就是装配好的整板，按块配色，
//     可以一眼看布局、半格与白板位置、接缝、四角 R、底面 X 槽（底面在下方，转一下视角）。
//   要导出 STL 时：把 ASSEMBLY_PREVIEW 设为 false，再用 PART 选
//     print（分块平铺，切片器用）/ pins（X 形销阵列）。
//
// 局部细节：
//   · 半格按整格的同一套倒角/内缩参数做（21×42 或 21×21），bin 照样落得进去。
//   · 白板不带凹槽、全厚实心，只用来补齐余量；n = floor(L/42) 取最多整格，
//     所以余量 0~20 出不了半格（例如 300 → 7 整格，315 → 7 整格+半格）。
//   · 白板条窄于 12mm 时不再对半切（道理同上），整条留在一侧。
//   · 轻量化：每格地板挖洞，只留 2mm 边框（LW_RIB），bin 的脚仍落在边框上。
//   · 四角 R 在“格角”处被自动限制到 ≤4（再大会把格角挖穿），
//     在白板角上受角块尺寸限制；被限制时控制台会 echo 提示。
//   · 每个方向至少要有一整格（42mm），否则该方向无法分块，会 assert 报错。
// ============================================================

/* [底板尺寸] */
// 底板总宽 X（mm）
PLATE_X = 300;
// 底板总深 Y（mm）
PLATE_Y = 258;

/* [半格对齐] */
// 半格贴着整格块的哪条边（余量够 21 时才有半格；没有居中，半格只会在一侧）
HALF_ALIGN = "FL"; // [FL:左+前, FR:右+前, BL:左+后, BR:右+后]

/* [白板对齐] */
// “整格+半格”的可用区贴向哪边；选“中”则可用区整体居中、白板两侧均分
BLANK_ALIGN = "CC"; // [FL:前左, FC:前中, FR:前右, CL:左中, CC:正中, CR:右中, BL:后左, BC:后中, BR:后右]

/* [轻量化] */
// 去掉每格底面的地板，只留 2mm 边框（省料，bin 仍落在边框上）
LIGHTWEIGHT = true;

/* [四角圆角 R] */
// 前左角半径（mm）
R_FL = 4;
// 前右角半径（mm）
R_FR = 4;
// 后左角半径（mm）
R_BL = 4;
// 后右角半径（mm）
R_BR = 4;

/* [打印床] */
// 打印床 X 尺寸（mm）
BED_X = 250;
// 打印床 Y 尺寸（mm）
BED_Y = 250;

/* [输出] */
// 组装预览（默认打开：一打开文件就是装配好的整板效果，方便看布局、接缝和圆角；导出 STL 时关掉）
ASSEMBLY_PREVIEW = true;
// 导出内容（仅在关闭上面“组装预览”后生效）
PART = "print"; // [print:底板(分块打印排布), pins:X形销]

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
TOP_GAP = 0.02;               // 顶开口每侧再内缩，避免相邻格共面布尔

// ---- 轻量化 ----
LW_RIB = 2.0;                 // 地板开洞后保留的边框宽度

// ---- X 形销 ----
PIN_SPAN = 7.5;               // X 总跨度
PIN_ARM = 2.2;                // 臂宽
PIN_DEPTH = 2.5;              // 槽深（从底面往上）
PIN_CLEAR = 0.05;             // 单边配合间隙（总间隙 2×）
PIN_REACH = PIN_SPAN / 2 + PIN_CLEAR + 0.3; // 槽最大外伸半径（含间隙余量）
PIN_HEIGHT = PIN_DEPTH - 0.1; // 销高
PIN_END = 6;                  // 销位沿缝距板外边界的最小距离
PIN_EDGE = PIN_SPAN / 2 + PIN_CLEAR + 0.5; // 接缝距板外边界的最小距离（槽外伸后仍留 0.5）
PIN_GAP = 16;                 // 同一条缝上销的最小间距

// ---- 其它 ----
ARC_SEG = 16;                 // 圆角每 90° 分段数
LAYOUT_GAP = 4;               // 分块排布间距
$fa = 5;
$fs = 0.35;

// ============================================================
// 函数
// ============================================================

function clean(segs) = [for (s = segs) if (s[1] > 1e-6) s];

// 单方向分解，返回段列表 [[类型, 宽度], ...]，类型 grid / half / blank
//   half_at_min：半格贴在整格块的最小坐标一侧（true）还是最大坐标一侧（false）
//   blank_mode ：可用区贴边位置——MIN=贴小坐标边（白板全在大坐标侧）、
//                MAX=贴大坐标边、CENTER=可用区居中（白板两侧均分）
function axis_layout(T, half_at_min, blank_mode) =
    let(n = floor(T / PITCH + 1e-6),
        r = T - n * PITCH,
        has_half = (r >= HALF_W - 1e-6),
        m = max(0, has_half ? r - HALF_W : r),
        grid = [for (i = [0 : n - 1]) ["grid", PITCH]],
        block = !has_half ? grid
              : half_at_min ? concat([["half", HALF_W]], grid)
                            : concat(grid, [["half", HALF_W]]),
        // 居中要“对半分”，但半条白板窄于 PIN_END 时放不下 X 销（槽会破出板边），
        // 这时把整条白板留在半格对侧，半格仍贴板边；宁可不对称也要保证能连。
        split_ok = (m >= 2 * PIN_END - 1e-6),
        mode = (blank_mode == "CENTER" && !split_ok)
               ? ((!has_half || half_at_min) ? "MIN" : "MAX")
               : blank_mode,
        pad_l = (mode == "MAX") ? [["blank", m]]
              : (mode == "CENTER") ? [["blank", m / 2]] : [],
        pad_r = (mode == "MIN") ? [["blank", m]]
              : (mode == "CENTER") ? [["blank", m / 2]] : [])
    clean(concat(pad_l, block, pad_r));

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

function seg_sum(segs, t, i = 0, a = 0) =
    (i >= len(segs)) ? a : seg_sum(segs, t, i + 1, (segs[i][0] == t) ? a + segs[i][1] : a);

function is_cell(ci, rj) = seg_is_cell(COLS[ci]) && seg_is_cell(ROWS[rj]);

// 四角 R 的物理上限：格角（有凹槽）≤ POCKET_R=4，否则凹槽顶面会从板角凿穿；
// 白板角没有凹槽，只要 ≤ 角块自身短边即可（单个圆角可以吃满整条短边）。
function clamp_corner(R, w, h, c) =
    min(max(R, 0), c ? min(POCKET_R, R) : min(w, h));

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
    len([for (q = ALLPINS)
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

// 打印排布（贪心逐行排）
function pack(i = 0, x = 0, y = 0, row_h = 0, acc = []) =
    (i >= len(PIECES)) ? acc
  : let(w = PW(PIECES[i]), h = PH(PIECES[i]),
        wrap = (x > 0 && x + w > BED_X + 1e-6),
        nx = wrap ? 0 : x,
        ny = wrap ? y + row_h + LAYOUT_GAP : y,
        nh = wrap ? h : max(row_h, h))
    pack(i + 1, nx + w + LAYOUT_GAP, ny, nh, concat(acc, [[nx, ny]]));

function PW(p) = POSX[p[1] + 1] - POSX[p[0]];
function PH(p) = POSY[p[3] + 1] - POSY[p[2]];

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

COLS = axis_layout(PLATE_X, X_HALF_MIN, X_BLANK_MODE);
ROWS = axis_layout(PLATE_Y, Y_HALF_MIN, Y_BLANK_MODE);
NCOL = len(COLS);
NROW = len(ROWS);
POSX = prefix_sums([for (c = COLS) c[1]]);
POSY = prefix_sums([for (r = ROWS) r[1]]);

GCI = [for (i = [0 : NCOL - 1]) if (COLS[i][0] == "grid") i];
GRI = [for (i = [0 : NROW - 1]) if (ROWS[i][0] == "grid") i];
assert(len(GCI) > 0, "X 方向不足 42mm，放不下完整单元格，请加大尺寸");
assert(len(GRI) > 0, "Y 方向不足 42mm，放不下完整单元格，请加大尺寸");
// 分块规则（用户要求）：白板跟着相邻件走、绝不单独出件，也不计入件数；
// 半格与整格总是分开切缝，但半格条不计入“件数”优化；只对整格块做
// “最少件 + 各段宽度尽量相等”的打印床分割。
// 于是每个方向只会出两块：整格块（贴边白板并进来）、半格条（半格列/行 + 贴它的白板）。
HALFXI = [for (i = [0 : NCOL - 1]) if (COLS[i][0] == "half") i];
HALFYI = [for (j = [0 : NROW - 1]) if (ROWS[j][0] == "half") j];
XH = len(HALFXI) > 0 ? HALFXI[0] : -1;
YH = len(HALFYI) > 0 ? HALFYI[0] : -1;
// 半格条吃掉“外侧”可能存在的白板（白板永远跟着半格，不单独切分）
XH0 = (XH > 0 && COLS[XH - 1][0] == "blank") ? XH - 1 : XH;
XH1 = (XH >= 0 && XH < NCOL - 1 && COLS[XH + 1][0] == "blank") ? XH + 1 : XH;
YH0 = (YH > 0 && ROWS[YH - 1][0] == "blank") ? YH - 1 : YH;
YH1 = (YH >= 0 && YH < NROW - 1 && ROWS[YH + 1][0] == "blank") ? YH + 1 : YH;
// 整格块 = 除半格条以外的全部行列（贴边白板列/行并进来）
MX0 = (XH < 0) ? 0 : (XH0 == 0) ? XH1 + 1 : 0;
MX1 = (XH < 0) ? NCOL - 1 : (XH0 == 0) ? NCOL - 1 : XH0 - 1;
MY0 = (YH < 0) ? 0 : (YH0 == 0) ? YH1 + 1 : 0;
MY1 = (YH < 0) ? NROW - 1 : (YH0 == 0) ? NROW - 1 : YH0 - 1;

MODULES = [
    [MX0, MX1, MY0, MY1],                                  // 整格块（白板并入）
    if (XH >= 0) [XH0, XH1, MY0, MY1],                      // X 半格条（白板行归它）
    if (YH >= 0) [0, NCOL - 1, YH0, YH1]                    // Y 半格条（全宽，吃掉四角）
];

CUTX_MOD = [for (m = MODULES) bed_cuts_from(POSX, m[0], m[1] + 1, BED_X)];
CUTY_MOD = [for (m = MODULES) bed_cuts_from(POSY, m[2], m[3] + 1, BED_Y)];

PIECES = [
    for (mi = [0 : len(MODULES) - 1])
        for (xr = ranges(MODULES[mi][0], MODULES[mi][1], CUTX_MOD[mi]))
            for (yr = ranges(MODULES[mi][2], MODULES[mi][3], CUTY_MOD[mi]))
                [xr[0], xr[1], yr[0], yr[1]]
];

XB = [for (i = [1 : NCOL - 1]) POSX[i]];
YB = [for (i = [1 : NROW - 1]) POSY[i]];

// 四角有效半径：网格角 ≤4（再大会把格角挖穿），空白角受角块尺寸限制
R_FL_EFF = clamp_corner(R_FL, POSX[1] - POSX[0], POSY[1] - POSY[0], is_cell(0, 0));
R_FR_EFF = clamp_corner(R_FR, POSX[NCOL] - POSX[NCOL - 1], POSY[1] - POSY[0],
                        is_cell(NCOL - 1, 0));
R_BL_EFF = clamp_corner(R_BL, POSX[1] - POSX[0], POSY[NROW] - POSY[NROW - 1],
                        is_cell(0, NROW - 1));
R_BR_EFF = clamp_corner(R_BR, POSX[NCOL] - POSX[NCOL - 1], POSY[NROW] - POSY[NROW - 1],
                        is_cell(NCOL - 1, NROW - 1));

if (R_FL > R_FL_EFF + 1e-6) echo(str("R_FL 被限制为 ", R_FL_EFF, "（格角上限 ", POCKET_R, "；空白角上限 角块短边）"));
if (R_FR > R_FR_EFF + 1e-6) echo(str("R_FR 被限制为 ", R_FR_EFF, "（格角上限 ", POCKET_R, "；空白角上限 角块短边）"));
if (R_BL > R_BL_EFF + 1e-6) echo(str("R_BL 被限制为 ", R_BL_EFF, "（格角上限 ", POCKET_R, "；空白角上限 角块短边）"));
if (R_BR > R_BR_EFF + 1e-6) echo(str("R_BR 被限制为 ", R_BR_EFF, "（格角上限 ", POCKET_R, "；空白角上限 角块短边）"));

OFFS = pack();
ALLPINS_RAW = concat([for (pi = [0 : len(PIECES) - 1]) for (p = piece_pins(pi)) p]);
ALLPINS = sparsify(vsort(dedupe(ALLPINS_RAW)), PIN_GAP);

echo(str("底板 ", PLATE_X, " × ", PLATE_Y, "；X 段: ", [for (c = COLS) c], "；Y 段: ", [for (r = ROWS) r]));
echo(str("分块 ", len(PIECES), " 块，尺寸: ", [for (p = PIECES) [PW(p), PH(p)]]));
CENTER_WAIVED_X = (X_BLANK_MODE == "CENTER") && seg_sum(COLS, "blank") > 1e-6
                   && seg_sum(COLS, "blank") < 2 * PIN_END - 1e-6;
CENTER_WAIVED_Y = (Y_BLANK_MODE == "CENTER") && seg_sum(ROWS, "blank") > 1e-6
                   && seg_sum(ROWS, "blank") < 2 * PIN_END - 1e-6;
if (CENTER_WAIVED_X || CENTER_WAIVED_Y)
    echo(str("提示: 白板余量不足 ", 2 * PIN_END, "mm，不居中——整条白板留在可用区对侧",
             "（半条太窄放不下 X 销，且白板本来就不单独切缝）"));

echo(str("半格: X ", (len([for (c = COLS) if (c[0] == "half") c]) > 0) ? "有" : "无（余量 < 21）",
         "；Y ", (len([for (r = ROWS) if (r[0] == "half") r]) > 0) ? "有" : "无（余量 < 21）",
         "；白板 X ", seg_sum(COLS, "blank"), " / Y ", seg_sum(ROWS, "blank")));
echo(str("X 形销 ", len(ALLPINS), " 个"));
if (len([for (pi = [0 : len(PIECES) - 1]) if (piece_slot_count(pi) == 0) pi]) > 0)
    echo(str("注意: 有 ", len([for (pi = [0 : len(PIECES) - 1]) if (piece_slot_count(pi) == 0) pi]),
             " 块没有连接销（白板条太窄，X 销会破出板边）；需要时可加大尺寸或把白板并进整格块"));
echo(str("当前输出: ", ASSEMBLY_PREVIEW ? "组装预览（导出 STL 请把 ASSEMBLY_PREVIEW 设为 false）"
                                         : (PART == "pins" ? "X 形销阵列" : "分块打印排布")));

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
    rfl = (ci == 0 && rj == 0) ? R_FL_EFF : 0;
    rfr = (ci == NCOL - 1 && rj == 0) ? R_FR_EFF : 0;
    rbr = (ci == NCOL - 1 && rj == NROW - 1) ? R_BR_EFF : 0;
    rbl = (ci == 0 && rj == NROW - 1) ? R_BL_EFF : 0;
    linear_extrude(PLATE_T) polygon(rrect_pts(x0, y0, x1, y1, rfl, rfr, rbr, rbl));
}

module pocket_cell(ci, rj) {
    x0 = POSX[ci]; y0 = POSY[rj];
    w = POSX[ci + 1] - x0;
    d = POSY[rj + 1] - y0;
    w0 = w - 2 * POCKET_INSET;  d0 = d - 2 * POCKET_INSET;
    w1 = w0 + 2 * POCKET_BOT_CHAM; d1 = d0 + 2 * POCKET_BOT_CHAM;
    w2 = w - 2 * TOP_GAP; d2 = d - 2 * TOP_GAP;
    z0 = FLOOR_T;
    z1 = z0 + POCKET_BOT_CHAM;
    z2 = z1 + POCKET_MID;
    z3 = PLATE_T;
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

module floor_cut(ci, rj) {
    x0 = POSX[ci]; y0 = POSY[rj];
    w = POSX[ci + 1] - x0;
    d = POSY[rj + 1] - y0;
    wo = w - 2 * POCKET_INSET - 2 * LW_RIB;
    do = d - 2 * POCKET_INSET - 2 * LW_RIB;
    ro = POCKET_R - LW_RIB;
    if (wo > 2 && do > 2)
        translate([x0 + w / 2, y0 + d / 2, -1])
            linear_extrude(FLOOR_T + 1.02) rr2d(wo, do, ro);
}

module x_shape(span, arm) {
    rotate(45) union() {
        square([span, arm], center = true);
        square([arm, span], center = true);
    }
}

module x_groove(px, py) {
    translate([px, py, -0.5])
        linear_extrude(PIN_DEPTH + 0.5)
            offset(delta = PIN_CLEAR) x_shape(PIN_SPAN, PIN_ARM);
}

module x_pin() {
    linear_extrude(PIN_HEIGHT)
        offset(delta = -PIN_CLEAR) x_shape(PIN_SPAN, PIN_ARM);
}

module piece(pi) {
    p = PIECES[pi];
    difference() {
        union() {
            for (ci = [p[0] : p[1]]) for (rj = [p[2] : p[3]]) tile_slab(ci, rj);
        }
        for (ci = [p[0] : p[1]]) for (rj = [p[2] : p[3]])
            if (is_cell(ci, rj)) pocket_cell(ci, rj);
        if (LIGHTWEIGHT)
            for (ci = [p[0] : p[1]]) for (rj = [p[2] : p[3]])
                if (is_cell(ci, rj)) floor_cut(ci, rj);
        for (q = ALLPINS)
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

if (ASSEMBLY_PREVIEW) {
    // 组装预览：各块原位拼好、按块配色，X 槽在底面（销不画，避免挡住槽口）
    for (pi = [0 : len(PIECES) - 1])
        color(COLORS[pi % len(COLORS)]) piece(pi);
} else if (PART == "pins") {
    for (i = [0 : len(ALLPINS) - 1])
        translate([(i % 10) * 12, floor(i / 10) * 12, 0]) x_pin();
} else {
    // 打印排布：各块按 LAYOUT_GAP 平铺，直接导 STL 给切片器
    for (pi = [0 : len(PIECES) - 1])
        translate([OFFS[pi][0] - POSX[PIECES[pi][0]], OFFS[pi][1] - POSY[PIECES[pi][2]]])
            piece(pi);
}
