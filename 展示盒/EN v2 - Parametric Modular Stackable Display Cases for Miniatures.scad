// =============================================================
// vitrines_en.scad — modular display case system for miniatures
// v2 — single-file build, generated 2026-09-27
//
// Interface V6 — UNCHANGED.
// Parts you have already printed still fit: everything this
// version adds is optional and off by default.
//
// GENERATED FILE — DO NOT EDIT. The sources are separate files;
// rebuild with:  python bundle.py --langue en
// =============================================================

// =============================================================
// MODULAR DISPLAY CASES FOR MINIATURES — master file
//
// A system of stackable display boxes. Set three sizes and you get
// any part of the system.
//
// WHERE TO START
//   1. Pick the PART to make (group 1).
//   2. Set the BOX SIZE (group 2): width and depth are counted in
//      40 mm cells, height in 20 mm steps.
//   3. For a tile, set its size (group 3) and how the miniatures
//      are held on it (group 4).
//   Groups 5 and 6 have sensible defaults.
//   The "Advanced" group is only for fit problems.
//
// FROM THE COMMAND LINE
//   openscad -D 'part="box"' -D width=3 -D depth=2 \
//            -D height=4 -o box.stl vitrines_en.scad
//
// User guide: docs/guide.html (English and French)
//
// GENERATED FILE — do not edit. Built by bundle.py from the French
// sources; only this header is language-specific.
// =============================================================


/* [1. What to make] */

// The part to produce.
//   box         : the body, print as-is on the plate
//   lid         : the lid for that same box
//   tile        : the removable floor tile that holds miniatures
//   panels      : the 4 window panes, printed — a cutting template
//                 for the acrylic, or an opaque coloured backdrop
//   frame       : the frame that locks the pane of a glazed lid
//                 (see group 6)
//   calibration : small test piece, print this FIRST
//   all         : box + lid + tile side by side, plus the frame if
//                 the lid is glazed
//   glass2d / sheet2d : 2D glazing outlines, to export as DXF or
//                 SVG (not STL)
part = "box"; // [box, lid, tile, panels, frame, calibration, all]

// Fast preview: drops chamfers, fillets and engravings and lowers
// cylinder resolution, so previewing stays responsive on large
// formats.
// LEAVE UNCHECKED TO EXPORT — otherwise the part comes out without
// its details. Only tick it while dialling in a setting.
fast_preview = false;


/* [2. Box size] */

// Width, in 40 mm cells. 1 cell = 40 mm, 3 cells = 120 mm.
width = 3; // [1:6]

// Depth, in 40 mm cells.
depth = 3; // [1:6]

// Height, in 20 mm steps. 1 step = 20 mm overall.
//   1 to 2  : flat drawer (dice, cards) — holds no miniature
//   3 to 6  : everyday use, miniatures 45 to 105 mm tall
//   7 to 12 : exceptional miniatures, up to 240 mm
height = 12; // [1:12]


/* [3. Floor tile size] */

// A full-size tile (same cells as the box) leaves no gap. Several
// small tiles can be rearranged freely, at the cost of a visible
// gap between them.

// Tile width, in 40 mm cells.
tile_width = 1; // [1:6]

// Tile depth, in 40 mm cells.
tile_depth = 1; // [1:6]

// Text engraved under the tile. Leave empty for the automatic
// reference. Putting the miniature's name here is handy: the tile
// follows it when you rearrange the collection.
tile_engraving = "";


/* [4. Miniature slots] */

// How slots are defined on the tile.
//   auto   : a regular grid, all identical (simplest)
//   string : free positions, typed in the field further down
//   list   : free positions, edited in the code (exotic cases)
layout = "auto"; // [auto, string, list]

// Number of slots across the width. Independent of the cell count:
// a 2-cell tile can carry 1, 2 or 3 miniatures.
slots_x = 1; // [1:6]

// Number of slots across the depth.
slots_y = 1; // [1:6]

// How the miniature is held.
//   arcs_3   : 3 arcs at 120 deg — the standard, for round bases
//   arcs_4   : 4 arcs, better grip for a heavy piece
//   polygon  : straight sides, for square, hex or octagonal bases
//   capsule  : rectangle with fully rounded short ends
//   flat     : nothing, bare surface for gluing
//   groove   : just an outline groove, a positioning mark
//   magnet   : flush magnet pocket, for a magnetised base
//              (requires a 4.5 mm tile, see Advanced)
//   steel    : flat-bottomed pocket for a glued-in piece of steel
//              sheet, for miniatures whose base already carries a
//              magnet. Square cut, no chamfer. Size is set by
//              steel_size, not by the base dimensions.
holder_type = "arcs_3"; // [arcs_3, arcs_4, polygon, capsule, flat, groove, magnet, steel]

// Number of sides, if holder_type = polygon.
polygon_sides = 6; // [3:8]

// Base diameter, in mm. Pick 0 to type free dimensions in the two
// fields below (oval or non-standard bases).
base_diameter = 25; // [25, 32, 40, 50, 100, 0]

// Base long axis in mm — only used if base_diameter = 0.
base_long_axis = 25;

// Base short axis in mm. Equal to the long axis for a round base.
base_short_axis = 25;

// Slot rotation, in degrees.
base_rotation = 0; // [0:15:345]

// Size of the steel sheet to cut, in mm, if holder_type = steel.
// This is the figure you cut to: the cutting clearance (0.5 mm per
// edge) is added on top, so cut to the nominal size.
//
// 0 = as large as the tile allows. This is the recommended setting,
// and the default: picking "tile" and "steel" is enough. An
// oversized value is refused, with the maximum in the message:
// 23.8 mm on a 1-cell tile, 63.8 on two, 103.8 on three, 143.8 on
// four.
steel_size = 0; // [0:1:240]

// Thickness of the steel sheet to glue in, in mm, if
// holder_type = steel. Measure it with callipers: a sheet sold as
// "0.6" is really anywhere between 0.5 and 0.75.
//
// The tile thickness NEVER has to change. The pocket goes down to
// the ceiling of the indexing pocket and stops there — 0.6 mm on a
// standard tile. A thicker sheet simply stands proud of the tile,
// which costs nothing: the miniature sits on it and the magnet
// touches the steel.
steel_thickness = 0.75; // [0.3:0.05:3]

// Free positions, if layout = string. One slot per semicolon:
//     <long>[x<short>][r<rotation>][<shape>]@<x>,<y>
//   <long>    base diameter, or its long axis
//   x<short>  short axis if the base is not round
//   r<rot>    rotation in degrees
//   <shape>   a = magnet, c = groove, v = void (flat), g = capsule,
//             t = steel-sheet pocket,
//             n<k> = polygon with k sides, omitted = 3 arcs
//             (these letters are part of the file format and are
//              the same in every language)
//   @<x>,<y>  CENTRE position, in mm from the tile corner
// Example:  25@20,20; 60x35r90@75,35; 50x25g@130,35
layout_string = "";


/* [5. Magnets] */

// How the lid is held on its box.
//   magnet : 4 glued 5x2 mm magnets (recommended)
//   clip   : printed lugs, if you would rather avoid magnets
lid_hold = "magnet"; // [magnet, clip]

// Cuts 4 pockets under the floor, at the corners, to bind the box
// to the one below. Leaving them empty is harmless: you decide
// whether to glue magnets in afterwards.
stacking_magnets = true;

// Cuts pockets UNDER THE LID everywhere a corner of a box placed on
// top can land. Without this, only boxes of the same footprint
// attract each other; with it, four 1x1 boxes on a 2x2 lid each
// find all four of their magnets. Only glue the positions you
// actually use.
lid_magnet_grid = false;


/* [6. Options] */

// Cuts a vertical 5 mm cable duct through the rear-left post and
// the lid, for future lighting. Enabling it removes that post's
// magnet (3 magnets left).
led_channel = false;

// Cuts ONE large window in the lid, to let light in from above:
// 51 % of the area on a 2x2, 72 % on a 5x3. The pane drops onto a
// ledge from above and the "frame" part locks it flush — nothing
// is glued to the acrylic. Stacking ribs that fall inside the
// window are omitted: a glazed lid no longer guides boxes placed
// on it, except around the edge. Not compatible with
// lid_magnet_grid.
glazed_lid = false;

// Removes the indexing pins from the box floor: the floor becomes
// perfectly smooth, so a full-size steel plate can be glued
// straight onto it. A FULL-SIZE tile still sits in the box, held by
// the walls to within 0.3 mm. It is the tiles SMALLER than the box
// that lose their location — the pin is the only thing placing
// those.
smooth_floor = false;

// Which panes to export, for the glass2d and sheet2d parts.
// x = front and back, y = both sides.
glazing_face = "xy"; // [x, y, xy]


/* [Advanced — do not touch without a reason] */

// These values are frozen after testing. Changing them makes new
// parts incompatible with the ones already printed.

// Tile thickness, in mm. It eats into the usable miniature height.
// 4.5 minimum for a magnet slot.
adv_tile_thickness = 2; // [1:0.5:6]

// Height of the holder arcs, in mm. 3 is fine; 4 grips a heavy
// resin piece better.
adv_holder_height = 3; // [1.5:0.5:5]

// Thickness of the holder arcs, in mm.
adv_holder_thickness = 1.5; // [1:0.5:3]

// Radial clearance of the holders, in mm. This is what absorbs the
// spread of commercial bases (24.8 to 25.6 for a "25").
adv_holder_clearance = 0.4; // [0:0.1:1.5]

// Actual thickness of the glazing sheet, in mm. Measure the batch
// you bought with callipers.
adv_glazing_thickness = 1.2; // [0.5:0.05:3]

// Depth of the glazing grooves, in mm. The extra depth forgives an
// imprecise hand cut.
adv_groove_depth = 3; // [1.5:0.5:5]

// Tile clearance against the box and neighbouring tiles, in mm.
adv_tile_clearance = 0.3; // [0:0.05:1]

// Clearance of the locating pin in its pocket, in mm.
adv_pin_clearance = 0.2; // [0:0.05:1]

// Clearance of magnets in their pockets, in mm.
adv_magnet_clearance = 0.1; // [0:0.05:0.5]

// Clearance of the stacking ribs in their grooves, in mm.
adv_rib_clearance = 0.3; // [0:0.05:1]

// Engrave the interface version under each part, on top of its
// reference. Only useful if several generations of parts must
// coexist.
adv_engrave_version = false;


/* [Hidden] */

// "list" mode: free positions, in mm from the tile corner. One
// vector per slot:
//   [x, y, shape, long axis, short axis, rotation, sides]
// Shapes are the internal names: arcs3, arcs4, poly, capsule,
// plat, cuvette, aimant.
placement_liste = [
    // [15, 15, "arcs3", 25, 25,  0, 3],
    // [50, 15, "poly",  32, 32, 22, 6],
];

// [width, depth] list of same-height boxes to group on one cutting
// sheet. Injected by export.py.
planche_faces = [];

ecart_pieces = 5;   // gap between parts, "all" and sheet modes
apercu_rapide = fast_preview;
$fn = apercu_rapide ? 32 : 96;


// =============================================================
// [bundle] début de config.scad
// =============================================================
// =============================================================
// config.scad — Système de vitrines modulaires pour figurines
// TOUTES les variables et TOUTES les tolérances. Rien d'autre.
// Aucune dimension ne doit être écrite en dur ailleurs.
// =============================================================

// ---- Version d'interface --------------------------------------
// Gravée en sous-face de chaque pièce. À incrémenter si PAS_XY,
// PAS_Z ou EP_PAROI change : toute pièce déjà imprimée devient
// alors incompatible.
// V3 (2026-08-08) : empilage par cadre de nervures par case (la
// croix V2 n'a jamais été imprimée). La douille garde le perçage
// rond V1 : les pièces V1 (calibration, première 1x1x3) restent
// utilisables en bas de pile.
// V4 (2026-08-08) : trou de tuile borgne (voile en surface), picot
// raccourci à 1.2, et suppression du perçage rond hérité de V1
// dans la douille. Compatibilité : l'empilage V3/V4 est identique ;
// raboter de ~0.5 mm le picot du corps V3 imprimé pour les tuiles
// V4 ; couper le cône du couvercle V1 s'il doit porter une boîte.
// V5 (2026-08-08) : damier de polarité des aimants (deux boîtes
// voisines se repoussaient). Géométrie de montage inchangée — une
// V4 se recycle en V5 en repivotant deux de ses quatre aimants.
// V6 (2026-08-08) : tête de montant élargie (l'aimant recoupait la
// rainure et bloquait la vitre), traverse abaissée à 3, encoche de
// préhension supprimée, aimants d'empilage au centre des cases.
// Les panneaux de vitrage changent de hauteur : redécouper.
// (V6 amendée le 2026-08-08 avant toute impression — traverse 4 -> 3.)
INTERFACE_VERSION = "V6";

// ---- Version de publication -----------------------------------
// Rien à voir avec la précédente, et c'est important : celle-ci
// numérote les MISES EN LIGNE du fichier, celle du dessus garantit
// la COMPATIBILITÉ des pièces déjà imprimées. Une publication peut
// avancer sans que l'interface bouge — c'est même le cas normal,
// tant qu'on n'ajoute que des options.
//   v1 (2026-08-10) : première publication
//   v2 (2026-09-27) : calage « tole », fond de boîte lisse
VERSION_PUBLICATION = "v2";

// ÉCART CDC §1 (demande de Jérôme, 2026-08-08) : la version n'est
// plus gravée par défaut, seule la référence de pièce reste. Le CDC
// l'imposait pour garantir la compatibilité entre pièces ; la
// remettre à true si un jour plusieurs générations coexistent.
graver_version = false;

// ---- Constantes de grille (structurantes) ---------------------
PAS_XY   = 40;   // pas horizontal, paroi comprise
PAS_Z    = 20;   // pas vertical = demi-unité X/Y
EP_PAROI = 5;    // épaisseur de paroi, comptée DANS le module

// ---- Corps ----------------------------------------------------
EP_FOND         = 5;    // fond plein, porte les douilles d'empilage
// Traverse abaissée de 6 à 3 le 2026-08-08 : elle ne masque plus
// qu'1 mm au-dessus de la tuile (bas des figurines dégagé) et la
// vitre descend d'autant. À 3, H_TRAVERSE = prof_rainure : le fond
// de rainure arrive au niveau du sol, la vitre s'appuie sur la
// dalle. Ne pas descendre plus bas sans réduire prof_rainure.
H_TRAVERSE      = 3;    // traverse basse, au-dessus du fond
SECTION_MONTANT = 7;    // montants d'angle 7 x 7
// Tête de montant : section élargie sur le haut du montant, pour
// loger l'aimant HORS des rainures de vitrage (dans un montant de
// 7, le logement Ø5,1 recoupait la rainure et bloquait la vitre).
// Le biseau à 45 deg rend la surépaisseur imprimable sans support.
h_tete_droite = 2.6;   // partie à pleine section (>= prof. logement)
h_tete_biseau = 3;     // transition 45 deg vers la section courante
CONGE_ANGLE     = 2;    // congé R2 des arêtes verticales extérieures
CHANFREIN       = 0.6;  // chanfrein des arêtes extérieures visibles

// ---- Couvercle ------------------------------------------------
// ÉCART CDC : dalle uniforme de 3 mm au lieu de 2 mm courant /
// 5 mm en périphérie. Voir README §Écarts (imprimabilité sans
// support + coplanéité d'empilage en placement intérieur).
EP_COUVERCLE = 3;

// ---- Vitrage --------------------------------------------------
ep_plexi             = 1.2;  // feuille réelle mesurée (calibration 2026-08-07)
prof_rainure         = 3;    // surprofondeur volontaire (1.5 suffirait)
prof_gorge_couvercle = 1.5;  // gorge en sous-face du couvercle
marge_insertion      = 1.0;  // marge de découpe manuelle des panneaux

// ---- Interface d'empilage (V3 : cadre de nervures par case) ---
// Quatre nervures basses à flancs inclinés, inscrites dans chaque
// case en retrait du bord, coins ouverts (pas de friction dans les
// angles). Centrage sans rétention, anti-rotation, et par case :
// une boîte posée à cheval ou au milieu d'un grand couvercle
// trouve toujours des nervures sous elle.
h_plot      = 1.2;  // hauteur des nervures
w_plot_base = 2.5;  // largeur à la base
w_plot_haut = 1.5;  // largeur au sommet
inset_plot  = 4;    // axe de nervure, en retrait du bord de case
// Coins ouverts portés de 4 à 8 le 2026-08-08 : c'est ce qui laisse
// passer les aimants d'empilage d'angle en sous-face (1 mm de
// matière entre le logement et la rainure). L'écartement des
// nervures ne change pas, donc le bras de levier anti-rotation non
// plus — seule leur longueur passe de 24 à 16.
coin_plot   = 8;    // ouverture supplémentaire aux angles
l_barre     = PAS_XY - 2 * inset_plot - 2 * coin_plot;  // 16


// ---- Interface plaque -----------------------------------------
// Inversé le 2026-08-07 (imprimabilité des tuiles) : le picot est
// SUR LE FOND de la boîte, le trou DANS la tuile. Depuis V4 le
// trou est BORGNE : un voile reste en surface, le fond du slot
// est plein quand la case est vide.
d_picot        = 5;    // picot d'indexation, dressé au centre de case
ep_plaque      = 2;    // épaisseur de base des tuiles
ep_voile_tuile = 0.6;  // voile au-dessus du trou (3 couches de 0.2)
h_picot        = 1.2;  // = profondeur de poche (1.4) - 0.2 de marge

// ---- Couvercle vitre (option) ---------------------------------
// UNE seule grande fenetre par couvercle, pas une par case : c'est
// ce qui donne vraiment de la lumiere (49 % d'un 2x2, 70 % d'un
// 5x3, contre 16 % avec des fenetres par case).
//
// La feuillure est sur la FACE SUPERIEURE, et l'appui donc en
// partie basse. C'est ce qui rend la piece imprimable sans le
// moindre porte-a-faux : l'appui repose sur le plateau, et la
// feuillure s'ouvre vers le haut. L'inverse aurait oblige a
// imprimer l'appui en pont au-dessus du vide.
//
// Le retrait est dicte par les LOGEMENTS D'AIMANTS d'angle, qui
// vont jusqu'a 9,2 mm du bord (et non par la gorge de vitrage, qui
// s'arrete a 3,3).
// 9,8 est la valeur PLANCHER : la feuillure (z 0,8 a 3) et la poche
// d'aimant d'angle (z 0 a 2,1) se recouvrent sur 1,3 mm de hauteur,
// leur ecart en plan est donc une vraie paroi. A 9,8 elle fait
// 0,6 mm ; en dessous, elle n'est plus imprimable.
retrait_fenetre = 9.8;  // retrait de la feuillure depuis le bord
larg_appui      = 1.5;  // largeur de l'appui qui porte la vitre
conge_fenetre   = CONGE_ANGLE;  // arrondi de l'ouverture vue, R2,
                                // comme les angles exterieurs du corps
ep_cadre        = 1.0;  // epaisseur du cadre de verrouillage
jeu_cadre       = 0.3;  // jeu de la vitre et du cadre dans la feuillure

// ---- Aimants --------------------------------------------------
// Ø5 x 2 (stock existant). Ne PAS passer h_aimant à 3 : le
// couvercle fait EP_COUVERCLE = 3, un aimant de 3 le transperce.
// Dans les montants de 7, le logement Ø5,1 laisse ~1 mm de paroi.
d_aimant = 5;
h_aimant = 2;

// ---- Encoches de préhension -----------------------------------
// L'encoche Ø14 du corps (CDC §3.2) a été SUPPRIMÉE le 2026-08-08 :
// elle descendait sous le bas de la vitre et perçait la paroi. Le
// couvercle se prend de toute façon à l'ongle sous son bord, au
// milieu d'une face, là où la fenêtre est ouverte.
d_encoche_plaque = 10;  // demi-lune sur un bord de tuile

// ---- Option LED -----------------------------------------------
d_canal_led = 5;   // canal vertical, montant arrière-gauche

// ---- Calages de socle (plaque variante A) ---------------------
h_calage        = 3;
ep_calage       = 1.5;
chanfrein_calage = 0.8;  // entrée 0.8 x 45 deg
jeu_calage      = 0.4;   // rayon ajouté : absorbe socles 24.8..25.6

// ---- Plaque d'acier collée (calage « tole ») -------------------
// Pour les figurines dont le socle porte un aimant : une poche à
// fond plat reçoit un morceau de tôle collé, sur lequel l'aimant
// vient au contact. La poche est RECTANGULAIRE — on ne découpe que
// des carrés à la cisaille, jamais de chanfrein ni de congé.
// La poche descend jusqu'au PLAFOND de la poche d'indexation, et
// s'arrête là. L'épaisseur de tuile n'a donc jamais à changer : une
// tôle plus épaisse que la profondeur disponible dépasse simplement
// au-dessus de la tuile, ce qui ne gêne rien — la figurine se pose
// dessus et l'aimant touche l'acier, c'est tout ce qui compte.
ep_tole  = 0.75;  // épaisseur de la feuille achetée, à mesurer
jeu_tole = 0.5;   // par bord. Une coupe à la cisaille n'est pas
                  // d'équerre, et la tôle est de toute façon
                  // collée : du jeu ne coûte rien, du serrage
                  // empêche de l'asseoir à fond. Ce jeu absorbe
                  // aussi le congé que la buse laisse dans un angle
                  // interne (~0,3 mm) — d'où l'absence de
                  // dégagement d'angle, qui serait redondant.
rive_tole = 3.1;  // matière laissée entre la poche et le bord de
                  // tuile quand la taille est calculée
                  // automatiquement : coin_tuile (2,3) + 0,8 de
                  // voile au droit des encoches de coin.

// ---- Bloc de tolérances -----------------------------------------
// FIGÉES le 2026-08-07 après impression et mesure de la pièce de
// calibration : les cinq valeurs ci-dessous sont validées telles
// quelles (seul ep_plexi a été corrigé, 1.0 -> 1.2, feuille réelle).
jeu_plot   = 0.30;  // plot d'empilage <-> douille (diamétral)
jeu_plexi  = 0.40;  // largeur de rainure = ep_plexi + jeu_plexi
jeu_plaque = 0.30;  // tuile <-> poche et tuiles voisines (par bord)
jeu_picot  = 0.20;  // picot <-> étage haut du trou (CDC §5 : 5.3 ;
                    // ici dérivé = 5.2 — trancher à l'étalonnage)
jeu_aimant = 0.10;
serrage_clip = 0.05; // interférence des pions en mode_retenue="clip"

// ---- Cotes dérivées -------------------------------------------
function emprise_x(nx)  = PAS_XY * nx;
function emprise_y(ny)  = PAS_XY * ny;
function interieur(n)   = PAS_XY * n - 2 * EP_PAROI;
function h_corps(nz)    = PAS_Z * nz - EP_COUVERCLE;   // le couvercle complète le pas
function h_utile(nz)    = PAS_Z * nz - EP_FOND - EP_COUVERCLE;
function centre_case(i) = PAS_XY / 2 + PAS_XY * i;     // 20, 60, 100...

// Vitrage dérivé
larg_rainure   = ep_plexi + jeu_plexi;                  // 1.4
offset_rainure = (EP_PAROI - larg_rainure) / 2;         // paroi ext. de la rainure
z_fond_rainure = EP_FOND + H_TRAVERSE - prof_rainure;   // 8
function ouverture(n)     = PAS_XY * n - 2 * SECTION_MONTANT;
function larg_panneau(n)  = ouverture(n) + 2 * (prof_rainure - marge_insertion);
function haut_panneau(nz) = (h_corps(nz) - z_fond_rainure)
                            - marge_insertion + prof_gorge_couvercle;

// Douille d'empilage (sous-face du fond) et trou de tuile
l_douille          = l_barre + 4;              // rainures, marge aux bouts
w_douille          = w_plot_base + jeu_plot;
prof_douille_barre = h_plot + jeu_plot;        // 1.5, borgne
d_trou_picot       = d_picot + jeu_picot;      // poche borgne de tuile
// Profondeur de poche d'indexation : pilotée par le PICOT, pas par
// l'épaisseur de tuile — une tuile épaisse (slot aimanté) n'a aucune
// raison d'être percée plus profond. Plafonnée par le voile.
prof_trou_tuile    = min(ep_plaque - ep_voile_tuile, h_picot + 0.4);
// Encoche de coin des tuiles : dégage la saillie intérieure des
// montants (section 7 > paroi 5)
coin_tuile = SECTION_MONTANT - EP_PAROI + jeu_plaque;  // 2.3

// Grille de réception du couvercle (option aimants_grille) : les
// positions où peut tomber un angle de boîte posée sur la grille.
// Deux par case et par axe — les angles d'une boîte sont à
// pos_aimant de SES bords, donc à pos_aimant et 40-pos_aimant de
// chaque case. Les extrêmes coïncident avec les propres aimants du
// couvercle : la grille les englobe.
function pos_grille(n) =
    [for (i = [0 : n - 1], s = [0, 1])
        PAS_XY * i + (s == 0 ? pos_aimant : PAS_XY - pos_aimant)];

// Couvercle vitre derive
prof_feuillure = ep_plexi + ep_cadre;           // 2.2, depuis le dessus
ep_appui       = EP_COUVERCLE - prof_feuillure; // 0.8, appui en bas

// Emprise de la feuillure et du trou vu, en coordonnees couvercle
function feuillure_rect(X, Y) =
    [retrait_fenetre, retrait_fenetre, X - retrait_fenetre, Y - retrait_fenetre];
function trou_rect(X, Y) =
    [retrait_fenetre + larg_appui, retrait_fenetre + larg_appui,
     X - retrait_fenetre - larg_appui, Y - retrait_fenetre - larg_appui];
// Cotes de la vitre a decouper
function vitre_couvercle(n) = PAS_XY * n - 2 * retrait_fenetre - jeu_cadre;

// Aimants dérivé
d_logement_aimant    = d_aimant + jeu_aimant;
prof_logement_aimant = h_aimant + jeu_aimant;

// Axe d'aimant de tête : dégagé de la rainure de vitrage et du bord
// intérieur de la tête, 0.8 mm de paroi de chaque côté. La section
// de tête en découle — ne pas les saisir en dur.
paroi_aimant = 0.8;
pos_aimant   = offset_rainure + larg_rainure + paroi_aimant
               + d_logement_aimant / 2;                          // 6.65
SECTION_TETE = pos_aimant + d_logement_aimant / 2 + paroi_aimant; // 10.0
h_tete       = h_tete_droite + h_tete_biseau;                    // 5.6

// Plaques dérivé — dimensionnées pour le pire cas (paroi des 2 côtés).
// Conséquence assumée : jeux visibles aux frontières de cases en
// milieu de fond. Voir README §Écarts.
function dim_tuile(k) = PAS_XY * k - 2 * EP_PAROI - 2 * jeu_plaque;

// Gravure
h_texte_gravure    = 3;    // hauteur de caractère
prof_gravure       = 0.4;  // "embossage 0.4" du CDC, réalisé en creux
// [bundle] fin de config.scad

// -------- Bridge to the internal names ------------------------
// The names above are the Customizer ones, chosen to read well.
// The geometry code uses short, stable names. This block bridges
// the two, and MUST come after config.scad to override it.
nx = width;
ny = depth;
nz = height;

ep_plaque    = adv_tile_thickness;
h_calage     = adv_holder_height;
ep_calage    = adv_holder_thickness;
jeu_calage   = adv_holder_clearance;
ep_plexi     = adv_glazing_thickness;
prof_rainure = adv_groove_depth;
jeu_plaque   = adv_tile_clearance;
jeu_picot    = adv_pin_clearance;
jeu_aimant   = adv_magnet_clearance;
jeu_plot     = adv_rib_clearance;
graver_version = adv_engrave_version;
ep_tole      = steel_thickness;
taille_tole  = steel_size;

_piece = part == "box"         ? "body"
       : part == "lid"         ? "lid"
       : part == "tile"        ? "plate"
       : part == "panels"      ? "panels"
       : part == "frame"       ? "frame"
       : part == "calibration" ? "calib"
       : part == "all"         ? "all"
       : part == "glass2d"     ? "glass2d"
       : part == "sheet2d"     ? "sheet2d"
       : part;

forme_calage = holder_type == "arcs_3"  ? "arcs3"
             : holder_type == "arcs_4"  ? "arcs4"
             : holder_type == "polygon" ? "poly"
             : holder_type == "flat"    ? "plat"
             : holder_type == "groove"  ? "cuvette"
             : holder_type == "magnet"  ? "aimant"
             : holder_type == "steel"   ? "tole"
             : holder_type;

socle_d1 = base_diameter > 0 ? base_diameter : base_long_axis;
socle_d2 = base_diameter > 0 ? base_diameter : base_short_axis;

// Les autres noms attendus par le corps du fichier
piece            = part;
tuile_largeur    = tile_width;
tuile_profondeur = tile_depth;
tuile_gravure    = tile_engraving;
placement        = layout == "string" ? "chaine"
                 : layout == "list"   ? "liste" : layout;
emplacements_x   = slots_x;
emplacements_y   = slots_y;
polygone_cotes   = polygon_sides;
socle_rotation   = base_rotation;
placement_chaine = layout_string;
retenue_couvercle = lid_hold == "magnet" ? "aimant" : "clip";
aimants_empilage = stacking_magnets;
aimants_grille   = lid_magnet_grid;
canal_led        = led_channel;
couvercle_vitre  = glazed_lid;
face_vitrage     = glazing_face;
fond_lisse       = smooth_floor;

// [i18n] fin de l'en-tête traduisible
// qui précède par lang/<code>_header.scad pour produire une autre
// langue. Ne pas déplacer ce repère.


// =============================================================
// [bundle] début de interfaces.scad
// =============================================================
// =============================================================
// interfaces.scad — les trois contrats figés et versionnés
//   1. Empilage : plot() / douille()
//   2. Vitrage  : rainure_slot() / gorge_slot()
//   3. Plaque   : picot() sur le fond / trou traversant dans la tuile
// + primitives transverses : enveloppe(), logement_aimant(), gravure()
// Ces modules lisent les variables globales de config.scad (ou des
// copies figées dans /tests). Aucune cote en dur.
// =============================================================

// ---- Enveloppe extérieure -------------------------------------
// Prisme X x Y x H, congés R sur les arêtes verticales, chanfrein
// ch sur les arêtes périphériques haute et basse. Remplace BOSL2
// (voir README §Écarts) : congés via offset(), chanfreins via hull().
module enveloppe(X, Y, H, r = CONGE_ANGLE, ch = CHANFREIN, rapide = false) {
    module fp(inset = 0)
        translate([X/2, Y/2])
            offset(r = max(r - inset, 0.01))
                square([max(X - 2*r, 0.1), max(Y - 2*r, 0.1)], center = true);
    if (rapide) {
        cube([X, Y, H]);
    } else {
        union() {
            translate([0, 0, ch])
                linear_extrude(H - 2*ch) fp();
            // chanfrein bas
            hull() {
                linear_extrude(0.01) fp(ch);
                translate([0, 0, ch]) linear_extrude(0.01) fp();
            }
            // chanfrein haut
            hull() {
                translate([0, 0, H - ch]) linear_extrude(0.01) fp();
                translate([0, 0, H - 0.01]) linear_extrude(0.01) fp(ch);
            }
        }
    }
}

// ---- Interface 1 : empilage -----------------------------------
// Plot mâle V3 : cadre de quatre nervures basses à flancs inclinés
// et bouts rampés, inscrit dans la case (retrait inset_plot, coins
// ouverts), centré sur z=0 = centre de case. Auto-centrant,
// anti-rotation, sans rétention (le centrage seul ; la retenue est
// ailleurs, cf. CDC §6).
module _nervure_plot() {
    hull() {
        translate([0, 0, 0.005])
            cube([l_barre, w_plot_base, 0.01], center = true);
        translate([0, 0, h_plot - 0.005])
            cube([l_barre - 2 * h_plot, w_plot_haut, 0.01], center = true);
    }
}

module plot() {
    ecart = PAS_XY / 2 - inset_plot;
    for (a = [0, 90], s = [-1, 1])
        rotate([0, 0, a])
            translate([0, s * ecart, 0])
                _nervure_plot();
}

// Douille d'empilage : découpe borgne à soustraire de la sous-face
// du fond (z=0 = sous-face) : quatre rainures en face des nervures.
// Les plafonds se ferment en bridging naturel, face sur le plateau.
module douille() {
    ecart = PAS_XY / 2 - inset_plot;
    for (a = [0, 90], s = [-1, 1])
        rotate([0, 0, a])
            translate([0, s * ecart, prof_douille_barre / 2 - 0.05])
                cube([l_douille, w_douille, prof_douille_barre + 0.1],
                     center = true);
}

// ---- Interface 2 : vitrage ------------------------------------
// Fente de rainure d'une face, à soustraire. Posée le long de
// l'axe X, paroi extérieure de la face en y=0. `L` = longueur de
// la face, `H` = hauteur totale de coupe depuis z_fond_rainure.
// La fente pénètre de prof_rainure dans chaque montant et ne
// tourne PAS le coin (les deux fentes d'un angle restent borgnes).
module rainure_slot(L, H) {
    translate([SECTION_MONTANT - prof_rainure, offset_rainure, z_fond_rainure])
        cube([L - 2 * (SECTION_MONTANT - prof_rainure), larg_rainure, H]);
}

// Gorge du couvercle (sous-face, z=0 = sous-face du couvercle),
// même plan de vitrage, même emprise en plan que rainure_slot.
module gorge_slot(L) {
    translate([SECTION_MONTANT - prof_rainure, offset_rainure, -0.1])
        cube([L - 2 * (SECTION_MONTANT - prof_rainure), larg_rainure,
              prof_gorge_couvercle + 0.1]);
}

// ---- Interface 3 : plaque -------------------------------------
// Picot d'indexation mâle, dressé vers +Z depuis z=0 (posé sur le
// fond de la boîte, au centre de case), chanfrein d'entrée au
// sommet. Le trou correspondant traverse la tuile (d_trou_picot).
module picot() {
    cylinder(h = h_picot - 0.4, d = d_picot);
    translate([0, 0, h_picot - 0.4])
        cylinder(h = 0.4, d1 = d_picot, d2 = d_picot - 0.8);
}

// ---- Aimants --------------------------------------------------
// Logement borgne, à soustraire : ouverture sur la face z=0,
// creusé vers +Z sur prof_logement_aimant.
module logement_aimant() {
    translate([0, 0, -0.1])
        cylinder(h = prof_logement_aimant + 0.1, d = d_logement_aimant);
}

// Tête de montant : surépaisseur intérieure du haut du montant qui
// éloigne le logement d'aimant des rainures de vitrage. Coin
// extérieur du montant en [0,0], croissance vers +X/+Y, base en
// z=0. Le biseau à 45 deg la rend imprimable sans support.
module tete_montant() {
    hull() {
        cube([SECTION_MONTANT, SECTION_MONTANT, 0.01]);
        translate([0, 0, h_tete_biseau])
            cube([SECTION_TETE, SECTION_TETE, 0.01]);
    }
    translate([0, 0, h_tete_biseau])
        cube([SECTION_TETE, SECTION_TETE, h_tete_droite]);
}

// Repère de polarité : coin intérieur clippé à 45 deg (jambe 2 mm,
// 0.5 mm de creux), marquant les angles dont l'aimant a son NORD
// VERS LE HAUT — règle du damier, voir README §Polarité. Placé au
// coin intérieur du montant : invisible de l'extérieur, et à 1 mm
// du logement d'aimant. Le coin de la pièce est en [0, 0], le
// triangle mord vers -X/-Y. À soustraire ; ouverture sur la face
// z=0, creusé vers +Z.
module repere_polarite() {
    translate([0, 0, -0.1])
        linear_extrude(0.5 + 0.1)
            polygon([[0.1, 0.1], [-2, 0.1], [0.1, -2]]);
}

// Pion de friction du mode_retenue="clip" : remplace l'aimant du
// couvercle, s'engage dans le logement d'aimant du corps.
module pion_clip() {
    cylinder(h = h_aimant, d = d_logement_aimant + serrage_clip);
    translate([0, 0, h_aimant])
        cylinder(h = 0.5, d1 = d_logement_aimant + serrage_clip,
                 d2 = d_logement_aimant - 1);
}

// Texte de gravure : référence seule, ou préfixée de la version
// d'interface si graver_version est vrai.
function ref_gravure(txt) =
    graver_version ? str(INTERFACE_VERSION, " ", txt) : txt;

// ---- Gravure de sous-face -------------------------------------
// Texte en creux (prof_gravure) dans la face z=0, lisible quand on
// retourne la pièce. À soustraire. `rapide` saute le texte (lent).
module gravure(txt, rapide = false) {
    if (!rapide)
        translate([0, 0, -0.1])
            linear_extrude(prof_gravure + 0.1)
                mirror([1, 0])
                    text(txt, size = h_texte_gravure,
                         halign = "center", valign = "center");
}

// ---- Rectangle a coins arrondis (2D) --------------------------
// Contour de x0,y0 a x1,y1, coins adoucis au rayon r.
module rect_arrondi(x0, y0, x1, y1, r) {
    translate([x0 + r, y0 + r])
        offset(r = r)
            square([x1 - x0 - 2 * r, y1 - y0 - 2 * r]);
}

// ---- Encoche demi-lune ----------------------------------------
// Cylindre horizontal (axe Y) de diamètre d, centre en [0,0,0],
// coupe limitée à z >= z_min pour ne pas mordre le fond.
module encoche_demi_lune(d, ep, z_min) {
    intersection() {
        rotate([-90, 0, 0])
            translate([0, 0, -0.1])
                cylinder(h = ep + 0.2, d = d);
        translate([-d, 0.001 - 0.1, z_min])
            cube([2 * d, ep + 0.2, d]);
    }
}
// [bundle] fin de interfaces.scad

// =============================================================
// [bundle] début de body.scad
// =============================================================
// =============================================================
// body.scad — corps de boîte
// Construit par soustraction depuis l'enveloppe : cavité, fenêtres
// vitrées, rainures, trous étagés, logements d'aimants, encoches,
// canal LED, gravure. Utilise config.scad + interfaces.scad.
// =============================================================

// Les 4 montants d'angle et leurs têtes, en un seul solide. Sert
// deux fois : ajouté au corps, ET soustrait de la découpe de
// fenêtre — c'est ce qui garantit qu'une fenêtre ne peut JAMAIS
// mordre une colonne, quelle que soit la géométrie de la tête.
// (Défaut corrigé le 2026-08-08 : la découpe rectangulaire
// éventrait les têtes et ouvrait les logements d'aimants.)
module montants(X, Y, H) {
    M = SECTION_MONTANT;
    for (cx = [0, 1], cy = [0, 1]) {
        translate([cx * (X - M), cy * (Y - M), EP_FOND])
            cube([M, M, H - EP_FOND]);
        translate([cx * X, cy * Y, H - h_tete])
            mirror([cx, 0, 0]) mirror([0, cy, 0])
                tete_montant();
    }
}

// Découpe des 4 fenêtres : toute la bande de paroi au-dessus de la
// traverse, moins les montants. Le contour de fenêtre épouse donc
// le biseau des têtes sans intervention.
module fenetres(X, Y, H) {
    difference() {
        union() {
            for (m = [0, 1]) {
                translate([-1, m * (Y - EP_PAROI) - 1, EP_FOND + H_TRAVERSE])
                    cube([X + 2, EP_PAROI + 2, H + 1]);
                translate([m * (X - EP_PAROI) - 1, -1, EP_FOND + H_TRAVERSE])
                    cube([EP_PAROI + 2, Y + 2, H + 1]);
            }
        }
        montants(X, Y, H);
    }
}

// Corps nx x ny x nz. `rapide` désactive congés/chanfreins/gravure.
// mode_retenue : "aimant" = logements en haut des montants ;
// "clip" = ergots de friction imprimés, engagés dans les logements
// du couvercle (le couvercle est identique dans les deux modes).
// picots = false : fond parfaitement lisse, pour y coller une
// plaque d'acier de plein format. Une tuile PLEINE TAILLE se pose
// toujours dedans — elle est tenue par les parois a 0,3 mm pres.
// Ce sont les tuiles plus petites que la boite qui perdent leur
// calage, puisque le picot est alors la seule chose qui les situe.
module body(nx, ny, nz, canal_led = true, mode_retenue = "aimant",
            aimants_empilage = true, picots = true, rapide = false) {
    X = emprise_x(nx);
    Y = emprise_y(ny);
    H = h_corps(nz);
    M = SECTION_MONTANT;

    difference() {
        // le clip final dans l'enveloppe garantit congés et
        // chanfreins continus sur toute la hauteur (les cubes des
        // montants dépasseraient sinon du congé d'angle)
        intersection() {
            union() {
                difference() {
                    enveloppe(X, Y, H, rapide = rapide);
                    // cavité intérieure au-dessus du fond
                    translate([EP_PAROI, EP_PAROI, EP_FOND])
                        cube([interieur(nx), interieur(ny), H]);
                }
                // montants d'angle et leurs têtes élargies
                montants(X, Y, H);

                // picots d'indexation des tuiles, dressés au centre
                // de chaque case (le trou traverse la tuile)
                if (picots)
                    for (i = [0 : nx - 1], j = [0 : ny - 1])
                        translate([centre_case(i), centre_case(j), EP_FOND])
                            picot();
            }
            enveloppe(X, Y, H, rapide = rapide);
        }

        // fenêtres vitrées sur les 4 faces (montants préservés)
        fenetres(X, Y, H);

        // rainures de vitrage : 4 fentes borgnes, ouvertes vers le haut
        rainure_slot(X, H);                                       // face y=0
        translate([X, Y, 0]) rotate([0, 0, 180]) rainure_slot(X, H); // face y=Y
        translate([X, 0, 0]) rotate([0, 0, 90])  rainure_slot(Y, H); // face x=X
        translate([0, Y, 0]) rotate([0, 0, -90]) rainure_slot(Y, H); // face x=0

        // douilles d'empilage borgnes en sous-face, centre de case
        for (i = [0 : nx - 1], j = [0 : ny - 1])
            translate([centre_case(i), centre_case(j), 0])
                douille();

        // logements d'aimants en haut des montants (centre de montant).
        // Le montant arrière-gauche perd le sien si le canal LED passe
        // (3 aimants restants, retenue toujours largement suffisante).
        if (mode_retenue == "aimant")
            for (cx = [0, 1], cy = [0, 1]) {
                arriere_gauche = (cx == 0 && cy == 1);
                if (!(canal_led && arriere_gauche))
                    translate([cx == 0 ? pos_aimant : X - pos_aimant,
                               cy == 0 ? pos_aimant : Y - pos_aimant, H])
                        mirror([0, 0, 1]) logement_aimant();
                // repère sur la diagonale "Nord vers le haut"
                // (damier anti-répulsion, README §Polarité)
                if (cx == cy)
                    translate([cx == 0 ? SECTION_TETE : X - SECTION_TETE,
                               cy == 0 ? SECTION_TETE : Y - SECTION_TETE, H])
                        rotate([0, 0, cx == 0 ? 0 : 180])
                            mirror([0, 0, 1]) repere_polarite();
            }

        // aimants d'empilage : 4 en sous-face, aux angles, à
        // l'aplomb des aimants d'angle du couvercle de la boîte du
        // dessous. Celui-ci travaille donc deux fois — il retient
        // son propre couvercle ET attire la boîte du dessus à
        // travers les 0.9 mm de dalle qui le coiffent. Aucun aimant
        // supplémentaire dans le couvercle.
        if (aimants_empilage)
            for (cx = [0, 1], cy = [0, 1]) {
                translate([cx == 0 ? pos_aimant : X - pos_aimant,
                           cy == 0 ? pos_aimant : Y - pos_aimant, 0])
                    logement_aimant();
                // même damier de polarité qu'en face supérieure :
                // le repère marque les angles "Nord vers le haut"
                if (cx == cy)
                    translate([cx == 0 ? SECTION_TETE : X - SECTION_TETE,
                               cy == 0 ? SECTION_TETE : Y - SECTION_TETE, 0])
                        rotate([0, 0, cx == 0 ? 0 : 180])
                            repere_polarite();
            }

        // canal LED vertical traversant, montant arrière-gauche
        if (canal_led)
            translate([M/2, Y - M/2, -0.1])
                cylinder(h = H + 0.2, d = d_canal_led);

        // (l'encoche de préhension Ø14 du CDC a été supprimée : elle
        // perçait la paroi sous le bas de la vitre — voir README)

        // gravure version + référence en sous-face, AU CENTRE de la
        // première case : seule zone franchement libre (à l'intérieur
        // du cadre de rainures et loin des logements d'aimants
        // d'angle, dont elle entamait la paroi le long du bord)
        translate([centre_case(0), centre_case(0), 0])
            gravure(ref_gravure(str("body ", nx, "x", ny, "x", nz)),
                    rapide = rapide);
    }

    // mode clip : ergots de friction en haut des montants, en regard
    // des logements du couvercle
    if (mode_retenue == "clip")
        for (cx = [0, 1], cy = [0, 1]) {
            arriere_gauche = (cx == 0 && cy == 1);
            if (!(canal_led && arriere_gauche))
                translate([cx == 0 ? pos_aimant : X - pos_aimant,
                           cy == 0 ? pos_aimant : Y - pos_aimant, H])
                    pion_clip();
        }
}
// [bundle] fin de body.scad

// =============================================================
// [bundle] début de lid.scad
// =============================================================
// =============================================================
// lid.scad — couvercle
// Dalle uniforme EP_COUVERCLE, strictement dans le gabarit.
// Sous-face : gorge de vitrage + aimants (ou pions clip) + gravure.
// Face supérieure : plots d'empilage aux centres de case.
// Modélisé en coordonnées locales, z=0 = sous-face (= face plateau
// à l'impression : imprimable sans aucun support).
// =============================================================

module lid(nx, ny, canal_led = true, aimants_grille = false,
           vitre = false, rapide = false) {
    X = emprise_x(nx);
    Y = emprise_y(ny);
    M = SECTION_MONTANT;

    union() {
        difference() {
            enveloppe(X, Y, EP_COUVERCLE, rapide = rapide);

            // gorge de vitrage : mêmes fentes en plan que les
            // rainures du corps, profondeur prof_gorge_couvercle
            gorge_slot(X);
            translate([X, Y, 0]) rotate([0, 0, 180]) gorge_slot(X);
            translate([X, 0, 0]) rotate([0, 0, 90])  gorge_slot(Y);
            translate([0, Y, 0]) rotate([0, 0, -90]) gorge_slot(Y);

            // logements aux angles : reçoivent les aimants en mode
            // "aimant", les ergots du corps en mode "clip"
            for (cx = [0, 1], cy = [0, 1]) {
                    arriere_gauche = (cx == 0 && cy == 1);
                    if (!(canal_led && arriere_gauche))
                        translate([cx == 0 ? pos_aimant : X - pos_aimant,
                                   cy == 0 ? pos_aimant : Y - pos_aimant, 0])
                            logement_aimant();
                    // repère en regard de celui du corps (damier de
                    // polarité, README §Polarité) : même règle,
                    // NORD VERS LE HAUT sur les angles marqués
                    if (cx == cy)
                        translate([cx == 0 ? SECTION_TETE : X - SECTION_TETE,
                                   cy == 0 ? SECTION_TETE : Y - SECTION_TETE,
                                   0])
                            rotate([0, 0, cx == 0 ? 0 : 180])
                                repere_polarite();
                }

            // GRILLE DE RÉCEPTION (option aimants_grille) : deux
            // positions par case et par axe, soit exactement les
            // endroits où tombe un angle de n'importe quelle boîte
            // posée sur la grille. Quatre 1x1 sur un couvercle 2x2
            // y trouvent donc leurs 4 aimants chacune.
            // Le FOND, lui, ne change pas : il garde ses 4 aimants
            // d'angle. C'est ce qui préserve la hiérarchie — on
            // soulève toujours contre 4 couples, jamais plus.
            if (aimants_grille)
                for (px = pos_grille(nx), py = pos_grille(ny)) {
                    led = canal_led && abs(px - pos_aimant) < 0.01
                                    && abs(py - (Y - pos_aimant)) < 0.01;
                    if (!led)
                        translate([px, py, 0]) logement_aimant();
                }

            // (pas d'aimant d'empilage propre au couvercle aux angles : ce sont
            // ses 4 aimants d'angle ci-dessus qui attirent la boîte
            // posée dessus, à travers les 0.9 mm de dalle qui les
            // coiffent. Cet écart affaiblit volontairement le couple
            // boîte/boîte : la pile se sépare toujours entre deux
            // boîtes, jamais entre une boîte et son couvercle.)

            // continuité du canal LED à travers le couvercle
            if (canal_led)
                translate([M/2, Y - M/2, -0.1])
                    cylinder(h = EP_COUVERCLE + 0.2, d = d_canal_led);

            // FENÊTRE VITRÉE (option) : une seule grande ouverture.
            // La feuillure est creusée depuis la FACE SUPÉRIEURE, ce
            // qui laisse l'appui en partie basse — donc rien à
            // imprimer en porte-à-faux. La vitre se pose par-dessus
            // sur cet appui, le cadre la verrouille et affleure.
            if (vitre) {
                f = feuillure_rect(X, Y);
                t = trou_rect(X, Y);
                translate([f[0], f[1], EP_COUVERCLE - prof_feuillure])
                    cube([f[2] - f[0], f[3] - f[1], prof_feuillure + 0.1]);
                // l'ouverture vue est adoucie au rayon conge_fenetre,
                // sur l'appui comme sur le cadre — la feuillure, elle,
                // reste d'equerre pour recevoir une vitre carree
                translate([0, 0, -0.1])
                    linear_extrude(EP_COUVERCLE + 0.2)
                        rect_arrondi(t[0], t[1], t[2], t[3], conge_fenetre);
            }

            // gravure au centre de la première case : seule zone
            // libre quand la grille de réception est active.
            // Un couvercle vitré n'a plus cette place — la référence
            // reste gravée sur la boîte et sur la tuile.
            if (!vitre)
                translate([centre_case(0), centre_case(0), 0])
                    gravure(ref_gravure(str("lid ", nx, "x", ny)),
                            rapide = rapide);
        }

        // Nervures d'empilage. Sur un couvercle vitré, celles qui
        // tomberaient dans la fenêtre sont omises — pas coupées :
        // il ne doit rester aucun fragment sans appui. Les nervures
        // du pourtour survivent, un couvercle 1x1 vitré garde donc
        // son cadre complet.
        nervures(nx, ny, vitre ? feuillure_rect(X, Y) : []);
    }
}

// Les nervures d'empilage d'un couvercle, avec exclusion d'une
// zone rectangulaire (la fenêtre vitrée). Une barre est posée si
// et seulement si son emprise est ENTIÈREMENT hors de la zone.
module nervures(nx, ny, zone = []) {
    ecart = PAS_XY / 2 - inset_plot;
    module barre_si_libre(bx, by, hw, hh, angle) {
        libre = len(zone) == 0
                || bx + hw <= zone[0] || bx - hw >= zone[2]
                || by + hh <= zone[1] || by - hh >= zone[3];
        if (libre)
            translate([bx, by, EP_COUVERCLE])
                rotate([0, 0, angle]) _nervure_plot();
    }
    for (i = [0 : nx - 1], j = [0 : ny - 1], s = [-1, 1]) {
        cx = centre_case(i);
        cy = centre_case(j);
        barre_si_libre(cx, cy + s * ecart, l_barre / 2, w_plot_base / 2, 0);
        barre_si_libre(cx + s * ecart, cy, w_plot_base / 2, l_barre / 2, 90);
    }
}


// Cadre de verrouillage de la fenêtre vitrée. Se colle dans la
// feuillure, PAR-DESSUS la vitre : celle-ci est donc tenue
// mécaniquement entre l'appui et le cadre, sans une goutte de colle
// sur le plexi (la cyanoacrylate le voilerait irrémédiablement).
// Il affleure la face supérieure du couvercle, l'empilage reste
// donc parfaitement plan.
module cadre_fenetre(nx, ny, rapide = false) {
    X = emprise_x(nx);
    Y = emprise_y(ny);
    f = feuillure_rect(X, Y);
    t = trou_rect(X, Y);
    j = jeu_cadre / 2;
    linear_extrude(ep_cadre)
        difference() {
            // contour exterieur d'equerre : il doit remplir la
            // feuillure sans laisser de jour dans les angles
            translate([f[0] + j, f[1] + j])
                square([f[2] - f[0] - jeu_cadre, f[3] - f[1] - jeu_cadre]);
            // ouverture vue : meme arrondi que celle du couvercle
            rect_arrondi(t[0], t[1], t[2], t[3], conge_fenetre);
        }
    echo(str("Couvercle vitré ", nx, "x", ny, " — vitre à découper : ",
             vitre_couvercle(nx), " x ", vitre_couvercle(ny), " mm dans la ",
             "feuille de ", ep_plexi, " mm. Ouverture vue : ",
             t[2] - t[0], " x ", t[3] - t[1], " mm."));
}
// [bundle] fin de lid.scad

// =============================================================
// [bundle] début de plate.scad
// =============================================================
// =============================================================
// plate.scad — tuiles de plaque de fond
//
// NE S'OUVRE PAS SEUL dans OpenSCAD. C'est une bibliothèque : elle
// attend que config.scad ait été inclus AVANT elle, ce que fait
// main.scad. Ouverte directement, elle sort huit avertissements
// « Ignoring unknown variable » (prof_trou_tuile, h_picot…) et ne
// dessine rien d'utile — ce n'est pas une panne, il manque juste
// les cotes. Passer par main.scad, ou par vitrines.scad.
//
// Elle ne peut pas inclure config.scad elle-même : main.scad
// surcharge les cotes entre son propre include et celui-ci, et une
// seconde inclusion écraserait tous les réglages du Customizer.
//
// Une tuile fait kx x ky cases. Elle porte :
//   - une poche d'indexation borgne au centre de chaque case
//     (elle vient sur le picot du fond de boîte) ;
//   - des encoches de coin dégageant la saillie des montants ;
//   - une encoche de préhension en demi-lune ;
//   - N x M SLOTS de calage, dont le nombre est INDÉPENDANT du
//     nombre de cases, répartis à marges égales (voir plus bas).
//
// Formes de slot : arcs3 (défaut), arcs4, poly (3 à 8 côtés
// droits), plat, cuvette. Toutes gardent les coins ouverts : c'est
// ce qui absorbe la dispersion des socles, laisse passer les
// débordements de décor et divise la matière imprimée.
//
// Trois modes de définition :
//   "auto"   : slots_nx x slots_ny slots identiques, répartis
//   "chaine" : "60x35r90@50,35; 50x25g@120,35" — voir la grammaire
//              détaillée devant _entree_chaine(), plus bas
//   "liste"  : [[x, y, forme, d1, d2, rot, cotes], ...] en dur
// =============================================================

// ---- Petites fonctions de chaîne -------------------------------
function _find(s, ch, i = 0) =
    i >= len(s) ? -1 : s[i] == ch ? i : _find(s, ch, i + 1);

function _sub(s, a, b) = a >= b ? "" : str(s[a], _sub(s, a + 1, b));

function _split(s, ch) =
    let (i = _find(s, ch))
    i < 0 ? [s] : concat([_sub(s, 0, i)], _split(_sub(s, i + 1, len(s)), ch));

function _trim(s) =
    let (n = len(s))
    n == 0 ? "" :
    s[0] == " " ? _trim(_sub(s, 1, n)) :
    s[n - 1] == " " ? _trim(_sub(s, 0, n - 1)) : s;

_CHIFFRES = "0123456789";
function _est_chiffre(c) = _find(_CHIFFRES, c) >= 0;

function _num(s, i = 0, acc = 0, dec = 0) =
    i >= len(s) ? acc :
    s[i] == "." ? _num(s, i + 1, acc, 1) :
    !_est_chiffre(s[i]) ? acc :
    dec == 0 ? _num(s, i + 1, acc * 10 + _find(_CHIFFRES, s[i]), 0) :
               _num(s, i + 1, acc + _find(_CHIFFRES, s[i]) / pow(10, dec), dec + 1);

function _fin_num(s, i = 0) =
    i >= len(s) ? i :
    (_est_chiffre(s[i]) || s[i] == ".") ? _fin_num(s, i + 1) : i;

// Une entrée de chaîne -> [x, y, forme, d1, d2, rot, cotes]
//
//   <grand>[x<petit>][r<rotation>][<forme>]@<x>,<y>
//
// <grand>    diamètre du socle, ou son grand axe        (obligatoire)
// x<petit>   petit axe, si le socle n'est pas rond
// r<rot>     rotation en degrés
// <forme>    a = aimanté      c = cuvette      v = vide (plat)
//            g = gélule (bouts ronds)          n<k> = polygone à k côtés
//            t = poche à tôle collée (socle aimanté du commerce)
//            absent = 3 arcs, le standard
// @<x>,<y>   position du CENTRE, en mm depuis le coin de la tuile
//
// Exemples :  25@20,20        socle rond de 25
//             60x35r90@50,35  ovale 60x35 dressé
//             50x25g@120,35   gélule couchée
//             32n6@20,20      hexagone de 32
//             25a@60,20       emplacement aimanté
//             60x40t@55,35    poche à tôle de 60 x 40
function _apres(s, i) = _sub(s, i, len(s));

function _entree_chaine(e) =
    let (s0   = _trim(e),
         iat  = _find(s0, "@"),
         tete = _sub(s0, 0, iat),
         q    = _trim(_apres(s0, iat + 1)),
         virg = _find(q, ","),
         cx   = _num(q),
         cy   = _num(_apres(q, virg + 1)),
         d1   = _num(tete),
         r1   = _apres(tete, _fin_num(tete)),
         a2   = len(r1) > 0 && r1[0] == "x",
         s2   = a2 ? _apres(r1, 1) : "",
         d2   = a2 ? _num(s2) : d1,
         r2   = a2 ? _apres(s2, _fin_num(s2)) : r1,
         ar   = len(r2) > 0 && r2[0] == "r",
         s3   = ar ? _apres(r2, 1) : "",
         rot  = ar ? _num(s3) : 0,
         r3   = ar ? _apres(s3, _fin_num(s3)) : r2,
         suf  = len(r3) > 0 ? r3[0] : "",
         cotes = suf == "n" ? _num(_apres(r3, 1)) : 6,
         forme = suf == "t" ? "tole"
               : suf == "a" ? "aimant"
               : suf == "c" ? "cuvette"
               : suf == "v" ? "plat"
               : suf == "g" ? "capsule"
               : suf == "n" ? "poly"
               : "arcs3")
    [cx, cy, forme, d1, d2, rot, cotes];

function parse_slots(chaine) =
    [for (e = _split(chaine, ";")) if (len(_trim(e)) > 0)
        _entree_chaine(e)];

// ---- Répartition à marges égales -------------------------------
// n slots d'encombrement e sur une largeur utile W : la marge est
// la même aux deux bords et entre voisins. C'est ce qui « récupère
// au bord le vide du milieu » sur les tuiles multi-cases.
function marge_slots(W, n, e) = (W - n * e) / (n + 1);
function pos_slots(W, n, e) =
    let (m = marge_slots(W, n, e))
    [for (i = [0 : n - 1]) m + e / 2 + i * (e + m)];

// Encombrement d'un slot, calages compris
function _enc(d) = d + 2 * (jeu_calage + ep_calage);
// Encombrement en X et Y, en tenant compte d'une rotation droite
function enc_x(d1, d2, rot) = _enc((rot % 180 == 90) ? d2 : d1);
function enc_y(d1, d2, rot) = _enc((rot % 180 == 90) ? d1 : d2);

// ---- Géométrie d'un slot ---------------------------------------
// Profil commun : montant vertical, chanfrein d'entrée en tête.
function _profil_calage(rapide) =
    let (ch = rapide ? 0 : chanfrein_calage)
    [[0, 0], [ep_calage, 0], [ep_calage, h_calage],
     [ch, h_calage], [0, h_calage - ch]];

// Un arc : révolution du profil, limitée à un secteur
module _arc(d, secteur, rapide) {
    intersection() {
        rotate_extrude()
            translate([d / 2 + jeu_calage, 0])
                polygon(_profil_calage(rapide));
        linear_extrude(h_calage + 1)
            polygon([[0, 0],
                     [2 * d * cos(-secteur / 2), 2 * d * sin(-secteur / 2)],
                     [2 * d * cos( secteur / 2), 2 * d * sin( secteur / 2)]]);
    }
}

// Contour 2D d'une gélule d1 x d2 (bouts complètement ronds),
// dilaté de j. Défini au niveau du fichier : OpenSCAD n'accepte
// pas de définition de module à l'intérieur d'un if.
module _contour_capsule(d1, d2, j) {
    ecl = max(d1 - d2, 0.01) / 2;
    offset(r = j) hull() {
        translate([-ecl, 0]) circle(d = d2);
        translate([ ecl, 0]) circle(d = d2);
    }
}

// Un mur droit de longueur L, face intérieure à l'origine,
// matière vers +X, axe le long de Y
module _mur(L, rapide) {
    translate([0, L / 2, 0])
        rotate([90, 0, 0])
            linear_extrude(L)
                polygon(_profil_calage(rapide));
}

// Epaisseur de tuile minimale pour un slot aimante : la poche
// d'aimant (creusee depuis le dessus) et la poche d'indexation
// (creusee depuis le dessous) doivent coexister avec une cloison.
ep_tuile_mini_aimant = prof_logement_aimant + prof_trou_tuile + 0.5;

// Les configurations FIGEES des pieces de reference
// (tests/config_fige_*.scad) datent d'avant le calage "tole" et
// n'en definissent pas les cotes. Elles ne demandent jamais de
// poche a tole ; une valeur neutre evite donc un "unknown variable"
// sans rien changer a la geometrie qu'elles produisent. Ce n'est PAS
// une seconde source de verite : le defaut reel est dans config.scad.
_ep_tole   = is_undef(ep_tole)   ? 0 : ep_tole;
_jeu_tole  = is_undef(jeu_tole)  ? 0 : jeu_tole;
_rive_tole = is_undef(rive_tole) ? 0 : rive_tole;

// PROFONDEUR DE LA POCHE. On creuse jusqu'au plafond de la poche
// d'indexation, et on s'arrete la : c'est tout ce que la tuile peut
// donner sans percer ailleurs. Consequence voulue — l'epaisseur de
// tuile n'a JAMAIS a changer :
//   - tole plus fine que la place disponible : elle se loge dedans,
//     a fleur ou tres legerement en retrait ;
//   - tole plus epaisse : la poche est a fond et la tole depasse
//     au-dessus de la tuile. Sans consequence : la figurine se pose
//     dessus et l'aimant touche l'acier, c'est tout ce qui compte.
// Sur une tuile de 2 mm la poche fait donc 0,6 mm au maximum, et la
// poche d'indexation devient un trou traversant — le picot s'arrete
// alors 0,2 mm sous la tole.
prof_poche_tole = min(_ep_tole, ep_plaque - prof_trou_tuile);

// Plus grande tole CENTREE que porte une tuile de cote L : il faut
// laisser coin_tuile de rive, sinon la poche debouche dans une
// encoche de coin.
function tole_max(L) = L - 2 * (coin_tuile + _jeu_tole);

// Taille calculee automatiquement pour n poches alignees sur L, avec
// rive_tole de matiere aux bords et entre elles.
function tole_auto(L, n) = (L - (n + 1) * _rive_tole) / n - 2 * _jeu_tole;

// Demi-encombrements reels d'une poche a tole. Sans rapport avec
// _enc(), qui reserve la place des murs d'un calage a arcs — une
// poche n'en a pas.
function tole_hx(d1, d2, rot) =
    ((rot % 180 == 90 ? d2 : d1) + 2 * _jeu_tole) / 2;
function tole_hy(d1, d2, rot) =
    ((rot % 180 == 90 ? d1 : d2) + 2 * _jeu_tole) / 2;

// Plus petite marge au bord parmi toutes les poches a tole de la
// liste ; 1e9 s'il n'y en a aucune.
function marge_tole(liste, w, h, i = 0) =
    i >= len(liste) ? 1e9
  : let (c = liste[i], suite = marge_tole(liste, w, h, i + 1))
    c[2] != "tole" ? suite
  : let (hx = tole_hx(c[3], c[4], c[5]), hy = tole_hy(c[3], c[4], c[5]))
    min(suite, c[0] - hx, w - c[0] - hx, c[1] - hy, h - c[1] - hy);

// Slot, partie AJOUTEE (murs de calage). Les formes plates
// n'ajoutent rien. d1 x d2 = encombrement du socle ; pour "poly",
// d1 = cercle circonscrit, mesure de pointe a pointe.
module slot_ajout(forme = "arcs3", d1 = 25, d2 = 25, rot = 0,
                  cotes = 6, rapide = false) {
    if (forme == "poly") {
        n = max(3, min(8, cotes));
        r = d1 / 2 + jeu_calage;
        cote = 2 * r * sin(180 / n);          // longueur d'un cote
        rotate([0, 0, rot])
            scale([1, d2 / d1, 1])
                for (i = [0 : n - 1])
                    rotate([0, 0, 360 * i / n])
                        translate([r * cos(180 / n), 0, 0])
                            _mur(cote * 0.6, rapide);   // coins ouverts
    } else if (forme == "capsule") {
        // Gélule : rectangle à bouts complètement ronds. La paroi
        // suit le contour, avec quatre ouvertures aux épaulements —
        // là où l'arc rejoint le côté droit. Même raison que les
        // coins ouverts des autres formes.
        ch  = rapide ? 0 : chanfrein_calage;
        ecl = max(d1 - d2, 0.01) / 2;   // demi-écart des deux centres
        rotate([0, 0, rot])
            difference() {
                linear_extrude(h_calage)
                    _contour_capsule(d1, d2, jeu_calage + ep_calage);
                // face intérieure : droite, puis évasée en tête
                translate([0, 0, -0.1])
                    linear_extrude(h_calage - ch + 0.1)
                        _contour_capsule(d1, d2, jeu_calage);
                if (ch > 0)
                    translate([0, 0, h_calage - ch])
                        hull() {
                            linear_extrude(0.01)
                                _contour_capsule(d1, d2, jeu_calage);
                            translate([0, 0, ch]) linear_extrude(0.01)
                                _contour_capsule(d1, d2, jeu_calage + ch);
                        }
                // ouvertures aux quatre épaulements
                for (sx = [-1, 1], sy = [-1, 1])
                    translate([sx * ecl, sy * (d2 / 2 + jeu_calage), -0.1])
                        cylinder(h = h_calage + 0.2, d = 6);
            }

    } else if (forme == "arcs3" || forme == "arcs4") {
        n   = (forme == "arcs4") ? 4 : 3;
        sec = (forme == "arcs4") ? 50 : 60;
        rotate([0, 0, rot])
            scale([1, d2 / d1, 1])
                for (i = [0 : n - 1])
                    rotate([0, 0, 90 + 360 * i / n])
                        _arc(d1, sec, rapide);
    }
    // "plat", "cuvette", "aimant", "tole" : rien a ajouter
}

// Slot, partie CREUSEE dans la face superieure de la tuile.
// z = 0 est cette face ; on creuse vers -Z.
module slot_creux(forme = "arcs3", d1 = 25, d2 = 25, rot = 0,
                  cotes = 6, rapide = false) {
    if (forme == "cuvette") {
        // rainure marquant le contour du socle : repere de pose
        // pour un collage, sans aucune matiere en saillie
        rotate([0, 0, rot])
            scale([1, d2 / d1, 1])
                translate([0, 0, -0.5])
                    difference() {
                        cylinder(h = 0.6, d = d1 + 2 * (jeu_calage + ep_calage));
                        translate([0, 0, -0.1])
                            cylinder(h = 0.8, d = d1 + 2 * jeu_calage);
                    }
    } else if (forme == "tole") {
        // Poche a fond plat pour une plaque d'acier collee. d1 x d2
        // est la cote qu'on DECOUPE : le jeu est ajoute par-dessus,
        // si bien qu'on coupe au nominal et que ca rentre toujours.
        //
        // Pas de degagement d'angle : les 0,5 mm de jeu par bord
        // avalent deja largement le conge que la buse laisse dans un
        // angle interne (~0,3 mm). En ajouter un etait redondant, et
        // ca se voyait.
        lx = d1 + 2 * _jeu_tole;
        ly = d2 + 2 * _jeu_tole;
        rotate([0, 0, rot])
            translate([-lx / 2, -ly / 2, -prof_poche_tole])
                cube([lx, ly, prof_poche_tole + 0.1]);

    } else if (forme == "aimant") {
        // poche d'aimant affleurant la surface : le socle aimante
        // vient AU CONTACT, c'est le maximum de force. Petit
        // chanfrein d'entree pour la mise en place.
        translate([0, 0, -prof_logement_aimant]) {
            cylinder(h = prof_logement_aimant + 0.1, d = d_logement_aimant);
            translate([0, 0, prof_logement_aimant - 0.3])
                cylinder(h = 0.4, d1 = d_logement_aimant,
                         d2 = d_logement_aimant + 0.6);
        }
    }
}

// ---- Résolution du mode auto -----------------------------------
// Retourne la liste [[x, y, forme, d1, d2, rot, cotes], ...] en
// coordonnées locales de tuile.
function slots_auto(W, H, n, m, forme, d1, d2, rot, cotes) =
    let (ex = enc_x(d1, d2, rot), ey = enc_y(d1, d2, rot),
         xs = pos_slots(W, n, ex), ys = pos_slots(H, m, ey))
    [for (i = [0 : n - 1], j = [0 : m - 1])
        [xs[i], ys[j], forme, d1, d2, rot, cotes]];

// ---- La tuile ---------------------------------------------------
module plate(kx, ky,
             slots_mode = "auto", slots_nx = 1, slots_ny = 1,
             slot_forme = "arcs3", slot_d1 = 25, slot_d2 = 25,
             slot_rot = 0, slot_cotes = 6,
             slots_chaine = "", slots_liste = [],
             gravure_txt = "", rapide = false) {
    w = dim_tuile(kx);
    h = dim_tuile(ky);
    off = (PAS_XY * kx - w) / 2;   // décalage emprise de cases -> base

    // Taille automatique des poches a tole : une taille a 0 prend le
    // maximum que la tuile accepte. C'est le reglage par defaut, pour
    // que « piece = tuile » + « type_calage = tole » suffise a sortir
    // une piece juste, sans aller chercher trois autres champs.
    _auto_tole = slot_forme == "tole" && slot_d1 <= 0;
    _d1 = _auto_tole ? tole_auto(w, slots_nx) : slot_d1;
    _d2 = _auto_tole ? tole_auto(h, slots_ny) : slot_d2;

    liste =
        slots_mode == "chaine" ? parse_slots(slots_chaine) :
        slots_mode == "liste"  ? slots_liste :
        slots_auto(w, h, slots_nx, slots_ny,
                   slot_forme, _d1, _d2, slot_rot, slot_cotes);

    // garde-fou : un slot aimante impose une tuile assez epaisse
    // pour loger l'aimant SANS percer la poche d'indexation
    if (len([for (c = liste) if (c[2] == "aimant") 1]) > 0
        && ep_plaque < ep_tuile_mini_aimant)
        echo(str("ERREUR : slot aimante sur une tuile de ", ep_plaque,
                 " mm. Il en faut au moins ", ep_tuile_mini_aimant,
                 " (poche d'aimant ", prof_logement_aimant,
                 " + poche d'indexation ", prof_trou_tuile,
                 " + cloison 0.5). Porter adv_ep_plaque a 4.5."));

    // Plus de garde-fou sur la PROFONDEUR : la poche est plafonnee
    // par construction (min() dans prof_poche_tole), elle ne peut plus
    // percer. Seule la limite laterale reste a verifier.
    _a_tole = len([for (c = liste) if (c[2] == "tole") 1]) > 0;

    // garde-fou lateral : une poche a tole doit rester a coin_tuile
    // du bord de tuile. Plus pres, elle debouche dans une encoche de
    // coin (ou dans l'encoche de prehension) : la tole perd son appui
    // sur deux cotes ET deborde dans l'espace du montant, si bien que
    // la tuile ne descend plus dans la boite.
    // Le controle du mode "auto" ne couvre pas ce cas : il mesure
    // contre le bord de tuile et ignore les encoches, donc il reste
    // muet sur toute une plage de tailles.
    assert(!_a_tole || marge_tole(liste, w, h) >= coin_tuile,
           str("Poche a tole a ", marge_tole(liste, w, h),
               " mm du bord de tuile, il en faut ", coin_tuile,
               " : elle deboucherait dans une encoche de coin, la tole",
               " perdrait son appui et buterait sur un montant a",
               " l'insertion. Sur cette tuile, tole centree de ",
               tole_max(w), " x ", tole_max(h), " mm au maximum."));

    // avertissements
    if (slots_mode == "auto") {
        mx = marge_slots(w, slots_nx, enc_x(slot_d1, slot_d2, slot_rot));
        my = marge_slots(h, slots_ny, enc_y(slot_d1, slot_d2, slot_rot));
        if (mx < 0 || my < 0)
            echo(str("AVERTISSEMENT : ", slots_nx, "x", slots_ny,
                     " slots de ", slot_d1, "x", slot_d2,
                     " ne tiennent pas sur une tuile ", kx, "x", ky,
                     " (marges ", mx, " / ", my,
                     " mm). Réduire le nombre de slots ou agrandir la tuile."));
        else if (mx < 1 || my < 1)
            echo(str("NOTE : marges de seulement ", min(mx, my),
                     " mm entre slots et bord de tuile."));
    }

    translate([off, off, 0]) {
        difference() {
            enveloppe(w, h, ep_plaque, r = 1, ch = rapide ? 0 : 0.3,
                      rapide = rapide);

            // encoche de préhension sur le bord y=0
            translate([w / 2, 0, ep_plaque])
                encoche_demi_lune(d_encoche_plaque, 2, -ep_plaque);

            // encoches de coin : dégagent la saillie des montants
            for (cx = [0, 1], cy = [0, 1])
                translate([cx * (w - coin_tuile) + (2 * cx - 1) * 0.01,
                           cy * (h - coin_tuile) + (2 * cy - 1) * 0.01,
                           -0.1])
                    cube([coin_tuile, coin_tuile, ep_plaque + 0.2]);

            // poches d'indexation borgnes, ouvertes en sous-face
            for (i = [0 : kx - 1], j = [0 : ky - 1])
                translate([centre_case(i) - off, centre_case(j) - off, -0.1])
                    cylinder(h = prof_trou_tuile + 0.1, d = d_trou_picot);

            // parties creusees des slots (cuvette, aimant)
            for (c = liste)
                translate([c[0], c[1], ep_plaque])
                    slot_creux(c[2], c[3], c[4], c[5], c[6], rapide = rapide);

            // gravure d'identification en sous-face (référence de
            // tuile par défaut, ou nom de figurine si fourni)
            translate([w / 2, h / 2, 0])
                gravure(gravure_txt != "" ? gravure_txt
                        : ref_gravure(str("pl ", kx, "x", ky)),
                        rapide = rapide);
        }

        // parties ajoutees des slots (murs de calage)
        for (c = liste)
            translate([c[0], c[1], ep_plaque])
                slot_ajout(c[2], c[3], c[4], c[5], c[6], rapide = rapide);
    }
}
// [bundle] fin de plate.scad

// =============================================================
// [bundle] début de calibration.scad
// =============================================================
// =============================================================
// calibration.scad — pièce d'étalonnage (CDC §9, étape 1)
// V6 : les cinq jeux d'origine ont été validés le 2026-08-07 ;
// cette version sert surtout à vérifier LE point qui a échoué en
// V5 — un aimant collé dans la tête de montant ne doit plus mordre
// la rainure, et la vitre doit descendre librement.
//
// Sur un socle de 60 x 60 x 5 :
//   - un tronçon de paroi de 40 mm avec sa rainure de vitrage
//   - à son extrémité, un montant d'essai de 20 mm surmonté de sa
//     TÊTE élargie et de son logement d'aimant, à leurs cotes
//     réelles : coller un aimant, puis glisser un panneau imprimé
//     dans la rainure — il doit passer sans frotter ni écarter
//   - la douille d'empilage creusée dans la face supérieure
//   - un picot d'indexation dressé
// À côté, une plaque d'essai 36 x 36 portant le cadre de nervures
// et percée au centre : se retourne dans la douille (test
// plot/douille) et s'emboîte sur le picot (test picot/poche).
// =============================================================

module calibration(rapide = false) {
    C  = 60;             // côté du socle
    EP = EP_FOND;
    L  = PAS_XY;         // longueur du tronçon de paroi
    HP = 20;             // hauteur du montant d'essai
    X0 = 10;             // origine du tronçon sur le socle

    difference() {
        union() {
            enveloppe(C, C, EP, rapide = rapide);

            translate([X0, 0, 0]) {
                // traverse basse, qui porte le fond de rainure
                translate([0, 0, EP])
                    cube([L, EP_PAROI, H_TRAVERSE]);
                // montant d'angle et sa tête élargie
                translate([0, 0, EP])
                    cube([SECTION_MONTANT, SECTION_MONTANT, HP]);
                translate([0, 0, EP + HP - h_tete])
                    tete_montant();
            }

            // picot d'indexation, comme sur le fond d'une boîte
            translate([8, 52, EP]) picot();
        }

        // rainure de vitrage, aux cotes exactes du corps
        translate([X0, 0, 0]) rainure_slot(L, EP + HP);

        // logement d'aimant dans la tête, à sa position réelle
        translate([X0 + pos_aimant, pos_aimant, EP + HP])
            mirror([0, 0, 1]) logement_aimant();

        // douille d'empilage, creusée dans la face supérieure :
        // la plaque d'essai s'y pose retournée
        translate([C / 2, C / 2, EP]) mirror([0, 0, 1]) douille();

        // gravure version en sous-face
        translate([C / 2, C / 2, 0])
            gravure(ref_gravure("calib"), rapide = rapide);
    }

    // plaque d'essai : cadre de nervures dessus, poche de picot
    // borgne dessous
    translate([C + 5 + 18, 18, 0]) {
        difference() {
            translate([-18, -18, 0]) cube([36, 36, ep_plaque]);
            translate([0, 0, -0.1])
                cylinder(h = prof_trou_tuile + 0.1, d = d_trou_picot);
        }
        translate([0, 0, ep_plaque]) plot();
    }
}
// [bundle] fin de calibration.scad

// -------- Garde-fous ------------------------------------------
assert(nx >= 1 && nx <= 6,
       "largeur : 1 a 6 cases (7 x 40 = 280 mm, plus large que le plateau)");
assert(ny >= 1 && ny <= 6, "profondeur : 1 a 6 cases");
assert(nz >= 1 && nz <= 12, "hauteur : 1 a 12 crans (12 x 20 = 240 mm)");

if (nz < 3 && (_piece == "body" || _piece == "all"))
    echo("NOTE : hauteur < 3 = tiroir plat (dés, cartes) — ne loge pas de figurine.");
if (nz >= 7 && (_piece == "body" || _piece == "all"))
    echo(str("NOTE : boîte de ", PAS_Z * nz, " mm hors tout. Élancée : ",
             "prévoir un brim, et vérifier la stabilité de la pile."));
assert(ep_appui >= 0.6,
       str("L'appui de vitre du couvercle ne fait plus que ", ep_appui,
           " mm. Réduire adv_epaisseur_vitre ou ep_cadre."));
assert(!(couvercle_vitre && aimants_grille),
       str("couvercle_vitre et aimants_grille sont incompatibles : la ",
           "fenêtre occupe la zone des logements de réception."));
if (couvercle_vitre && (_piece == "lid" || _piece == "all"))
    echo(str("NOTE : couvercle vitré — vitre à découper ",
             vitre_couvercle(nx), " x ", vitre_couvercle(ny),
             " mm dans la feuille de ", ep_plexi,
             " mm, et imprimer la pièce « cadre »."));
if (aimants_grille && (_piece == "lid" || _piece == "all"))
    echo(str("NOTE : grille de réception de ", 2 * nx, " x ", 2 * ny, " = ",
             4 * nx * ny, " logements sous le couvercle. N'y coller que les ",
             "aimants des positions réellement utilisées."));

// -------- Contours 2D du vitrage ------------------------------
module panneau_2d(n, nz) {
    square([larg_panneau(n), haut_panneau(nz)]);
}

// Les 2 formats de panneaux d'une boîte, côte à côte, en un seul
// contour 2D exportable en DXF/SVG. Mêmes formules que la 3D.
module gabarit_2d(nx, ny, nz, face) {
    e = ecart_pieces;
    if (face == "x" || face == "xy")
        panneau_2d(nx, nz);
    if (face == "y" || face == "xy")
        translate([face == "xy" ? larg_panneau(nx) + e : 0, 0])
            panneau_2d(ny, nz);
    echo(str("Panneau X : ", larg_panneau(nx), " x ", haut_panneau(nz),
             " mm (x2) — Panneau Y : ", larg_panneau(ny), " x ",
             haut_panneau(nz), " mm (x2), épaisseur ", ep_plexi, " mm"));
}

// Les 4 panneaux d'une boîte en version IMPRIMÉE (épaisseur
// ep_plexi) : gabarit physique de découpe du vitrage, contrôle de
// l'ajustement en rainure, ou fond opaque coloré à la place du
// plexi. Mêmes formules que la découpe 2D.
module panneaux_3d(nx, ny, nz) {
    e = ecart_pieces;
    for (m = [0, 1]) {
        translate([0, m * (haut_panneau(nz) + e), 0])
            cube([larg_panneau(nx), haut_panneau(nz), ep_plexi]);
        translate([larg_panneau(nx) + e, m * (haut_panneau(nz) + e), 0])
            cube([larg_panneau(ny), haut_panneau(nz), ep_plexi]);
    }
    echo(str("Panneaux imprimés : 2 x ", larg_panneau(nx), " et 2 x ",
             larg_panneau(ny), ", hauteur ", haut_panneau(nz),
             ", épaisseur ", ep_plexi, " mm"));
    lp = larg_panneau(nx) + e + larg_panneau(ny);
    hp = 2 * haut_panneau(nz) + e;
    if (lp > 256 || hp > 256)
        echo(str("AVERTISSEMENT : la planche de panneaux fait ", lp, " x ", hp,
                 " mm > plateau 256. Les séparer dans le slicer et les",
                 " imprimer en deux fois."));
}

// Planche de découpe : tous les panneaux d'une même hauteur, 2
// exemplaires par face, rangés en ligne
module planche_2d(faces, nz) {
    e = ecart_pieces;
    largeurs = [for (f = faces) for (rep = [0, 1]) for (n = [f[0], f[1]])
                    larg_panneau(n)];
    for (i = [0 : len(largeurs) - 1])
        translate([i == 0 ? 0 : cumul(largeurs, i) + i * e, 0])
            square([largeurs[i], haut_panneau(nz)]);
    echo(str("Planche hauteur=", nz, " : ", len(largeurs),
             " panneaux de ", haut_panneau(nz), " mm de haut"));
}
function cumul(v, i) = i <= 0 ? 0 : v[i - 1] + cumul(v, i - 1);

// -------- Une tuile, avec tous ses réglages --------------------
module la_tuile(kx, ky) {
    plate(kx, ky,
          slots_mode = placement,
          slots_nx = emplacements_x, slots_ny = emplacements_y,
          slot_forme = forme_calage,
          slot_d1 = forme_calage == "tole" ? taille_tole : socle_d1,
          slot_d2 = forme_calage == "tole" ? taille_tole : socle_d2,
          slot_rot = socle_rotation, slot_cotes = polygone_cotes,
          slots_chaine = placement_chaine, slots_liste = placement_liste,
          gravure_txt = tuile_gravure, rapide = apercu_rapide);
}

// -------- Mode « tout » : disposition sur plateau --------------
module tout_sur_plateau(nx, ny, nz) {
    X = emprise_x(nx);
    Y = emprise_y(ny);
    e = ecart_pieces;
    kx = min(tuile_largeur, nx);
    ky = min(tuile_profondeur, ny);

    body(nx, ny, nz, canal_led = canal_led,
         mode_retenue = retenue_couvercle,
         aimants_empilage = aimants_empilage, picots = !fond_lisse,
         rapide = apercu_rapide);
    translate([X + e, 0, 0])
        lid(nx, ny, canal_led = canal_led, aimants_grille = aimants_grille,
            vitre = couvercle_vitre, rapide = apercu_rapide);
    translate([2 * (X + e), 0, 0]) la_tuile(kx, ky);
    // le cadre de vitrage accompagne le couvercle quand il est vitré
    if (couvercle_vitre)
        translate([2 * (X + e) + PAS_XY * kx + e, 0, 0])
            cadre_fenetre(nx, ny, rapide = apercu_rapide);

    emprise_totale = 2 * (X + e) + PAS_XY * kx
                     + (couvercle_vitre ? e + X - 2 * retrait_fenetre : 0);
    if (emprise_totale > 256 || Y > 256)
        echo(str("AVERTISSEMENT : emprise du mode « tout » = ", emprise_totale,
                 " x ", Y, " mm > plateau 256 x 256. Exporter les pièces",
                 " séparément (export.py) ou réduire la largeur."));
}

// -------- Quelle pièce produire -------------------------------
if (_piece == "body") {
    body(nx, ny, nz, canal_led = canal_led,
         mode_retenue = retenue_couvercle,
         aimants_empilage = aimants_empilage, picots = !fond_lisse,
         rapide = apercu_rapide);

} else if (_piece == "lid") {
    lid(nx, ny, canal_led = canal_led, aimants_grille = aimants_grille,
        vitre = couvercle_vitre, rapide = apercu_rapide);

} else if (_piece == "plate") {
    la_tuile(tuile_largeur, tuile_profondeur);

} else if (_piece == "panels") {
    panneaux_3d(nx, ny, nz);

} else if (_piece == "frame") {
    cadre_fenetre(nx, ny, rapide = apercu_rapide);

} else if (_piece == "calib") {
    calibration(rapide = apercu_rapide);

} else if (_piece == "all") {
    tout_sur_plateau(nx, ny, nz);

} else if (_piece == "glass2d") {
    gabarit_2d(nx, ny, nz, face_vitrage);

} else if (_piece == "sheet2d") {
    planche_2d(len(planche_faces) > 0 ? planche_faces : [[nx, ny]], nz);

} else {
    assert(false, str("pièce inconnue : ", piece));
}
