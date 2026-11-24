// Charybdis 3x6 mini / TBK-Mini - palm rest fused to the flush bottom plate (no tent)
// One print: original plate + web that fills the gap + solid palm rest. Slicer infill does the rest.
//
//   half = "right"  Charybdis 3x6 mini, trackball half (3x6 mini/ files). Rest keeps `gap` clear of the
//                   case outline, which includes the trackball socket.
//   half = "left"   TBK-Mini, no trackball (TBK-Mini left/ files). Rest keeps `gap` clear of the plate edge.
//                   The left plate is its own design, not a mirror of the right one.
//
// Which half is built is set by `half` below. In the OpenSCAD window change that line to "left" or "right",
// then F6 (render) and File > Export > STL. From the command line:
//   openscad -D 'half="right"' -o right.stl palm_rest_3x6_mini.scad
//   openscad -D 'half="left"'  -o left.stl  palm_rest_3x6_mini.scad
// Keep the folders "3x6 mini" and "TBK-Mini left" next to this file: the plate STLs and outlines are read from there.
//
// Coordinates follow the plate STLs: X = left/right, Z = depth (front = +Z), Y = height.
// 2D shapes are built in X/Z and extruded along Y from the underside of the plate.

include <3x6 mini/outlines.scad>
include <TBK-Mini left/outlines.scad>

half = "right";
mirror_left = true;   // left half: mirror the whole model (plate and rest) so the thumbs are on the other side than on the right half
left = half == "left";

// plate outline (from the plate STL) and its X extent: the rest is as wide as the plate
plate_pts    = left ? plate_outline_l : plate_outline_r;
plate_xmax   = max([for (p = plate_pts) p[0]]);
plate_xmin   = min([for (p = plate_pts) p[0]]);


// --- palm rest size ---
gap          = 2;     // clearance between body outline and start of the rest
rest_depth   = 110;   // length of the rest, measured from where it starts (body edge + gap)
rest_height  = 42;    // total height from underside of plate (on the pinky side when tilt_angle != 0; body_height is the same on both sides)
tilt_angle   = 4;     // sideways tilt of the top in degrees: the pinky side stays at the heights above, the thumb side gets taller (0 = level, negative = thumb side lower)
plate_thick  = 2;     // thickness of the web that fills the gap (= plate)
corner_r     = 12;    // radius of the two outer front corners
sliver_r     = 5;     // convex corners next to the body; also drops rest slivers narrower than 2*sliver_r
inner_r      = 8;     // concave corner radius
socket_clear = 3;     // extra room around the trackball socket: the rest and the web stay this much further from the socket than gap / min_clear (1 was too tight on the print: had to be cut by hand at the thumb-side arm)
case_clear   = 3.5;   // right half: hard minimum distance between the rest and the real case outline (the case is 1.5 mm larger than the plate, so `gap` from the plate left only ~2.5 mm, too tight on the print)
min_clear    = 2;     // hard minimum distance between the rest and the plate/socket: the concave rounding may fill notches but never closer than this (it used to reach into the plate)
overlap      = 1;     // how far the web reaches into the plate's solid border, so the two are fused
rest_x_max   = plate_xmax;  // right edge of the plate = the side away from the thumbs
rest_width   = 110;   // width of the rest at its front edge, measured from rest_x_max
rest_width_body = plate_xmax - plate_xmin; // width of the rest at the body side = full width of the plate. The thumb-side edge runs at an angle between the two
rest_x_front = rest_x_max - rest_width;
rest_x_body  = rest_x_max - rest_width_body;
rest_x_min   = min(rest_x_front, rest_x_body);   // overall left limit
body_height  = 17;    // height of the rest at the body side
max_height_length_little = 70; // length of the flat full-height zone at the front, on the little-finger side (right edge)
max_height_length_thumb  = 20; // same at the thumb-side edge
start_curve  = 2;     // same idea for the line where the ramp starts (the body_height line): 0 = straight from little-finger edge to thumb tip, larger = stays back first, then swings forward toward the thumb
length_curve = 3;     // how the full-height length changes from the little-finger edge to the thumb edge: 0 = straight line, larger = exponential (almost constant first, then curving forward toward the thumb)
thumb_slope_run = 0;  // width of the slope along the thumb-side edge, measured across the edge (0 = vertical wall)
thumb_slope_foot = body_height; // height of the rest at the very edge of the thumb side; rises to full surface over thumb_slope_run
edge_round   = 2;     // radius of the rounded top edge of the rest (all around: sides, front and the wall facing the body); 0 = sharp edge
round_front  = true;  // round the front edge (the hand side); false = it stays sharp
round_body_edge = false; // round the edge on the keyboard side (the wall facing the plate); false = it stays sharp
edge_round_steps = 12; // the rounding is built from this many steps (more = smoother, slower)
foot_d       = 10.5;  // rubber foot recess diameter (same as the recesses in the plate)
foot_depth   = 1;     // recess depth (same as the plate)
foot_inset   = 20;    // distance of the two foot recesses from the front edge and from the side edges (little-finger side straight, thumb side measured along X from the angled edge)
edge_blend   = 3;     // softens the creases where the slopes meet (the ramp, the full-height zone and the thumb-side slope); 0 = hard edges
surface_grid = 1.0;   // resolution of the top surface in mm (smaller = smoother, slower)



// --- per-half data ---
plate_file   = left ? "TBK-Mini left/plate_flush_v1_v2.stl" : "3x6 mini/plate_flush_v1_v1.stl";
plate_bottom = left ? 0 : -10;                      // Y of the plate underside in its STL
body_edge_z  = 22.5;                                // front edge (Z) of the main body of the plate (both halves)
rest_z0      = body_edge_z;                         // the rest may not start before the main body edge
rest_z1      = body_edge_z + gap + rest_depth;      // front edge of the rest

// --- trackball unit (right half only) ---
// The housing under the socket ring (adapter_v4_bottom_v17 + sensor_cover_v51, Ø44.7 mm) is not part of the case
// outline: it hangs under the ring on the ring's tilted axis and reaches ~12 mm further toward the rest than the ring.
// Ring centre and axis fitted from 3x6 mini/CMini_v1_v11.step. The adapter (r 22.35) is wider than the ring bore
// (r 20.8), so it seats right under the ring; the sensor cover then ends at desk level (Y = -10), which confirms it.
tb_ring_centre = [-48.9, 23.5, 32.0];   // [X, Y, Z] centre of the ring bore (plate STL coordinates)
tb_axis        = [-0.50, 0.865, 0];     // ring axis pointing up: tilted 30° toward the thumb side
tb_r           = 22.4;                  // outer radius of the adapter / sensor cover
tb_top         = -1.5;                  // along the axis from the ring centre: top of the adapter
tb_bottom      = -25.8;                 // bottom of the sensor cover
tb_n   = tb_axis / norm(tb_axis);
tb_ang = atan2(tb_n[2], tb_n[0]);       // direction (in X/Z) in which the tilted end discs are squashed
function tb_end(h) = let(p = tb_ring_centre + tb_n * h) [p[0], p[2]];
// top-down footprint = hull of the two end discs, each projecting to an ellipse
module trackball_unit2d() {
    hull() for (h = [tb_top, tb_bottom])
        translate(tb_end(h)) rotate(tb_ang) scale([abs(tb_n[1]), 1]) circle(r = tb_r, $fn = 96);
}
// the same footprint as points (for the ramp start, see body_pts)
tb_pts = [for (h = [tb_top, tb_bottom], a = [0 : 6 : 354])
             let(e = tb_end(h), u = [cos(tb_ang), sin(tb_ang)], v = [-sin(tb_ang), cos(tb_ang)],
                 s = abs(tb_n[1]) * tb_r * cos(a), t = tb_r * sin(a))
             [e[0] + u[0] * s + v[0] * t, e[1] + u[1] * s + v[1] * t]];

// outline smoothed by 1.5 mm to remove the pixel steps from the extraction
module smooth() { offset(r = -1.5) offset(delta = 1.5) offset(r = 1.5) offset(delta = -1.5) children(); }
// the plate's filled outer contour
module plate_filled2d() { smooth() polygon(plate_pts); }
// right half only: the part of the trackball socket that sticks out beyond the plate (case area without plate;
// the opening drops the thin lip around the plate edge), plus the trackball unit hanging under the ring
module socket2d() {
    if (!left) union() {
        offset(r = 2) offset(delta = -2) difference() { smooth() polygon(case_outline_r); plate_filled2d(); }
        difference() { trackball_unit2d(); plate_filled2d(); }
    }
}
// right half: the full case outline (only the rest keeps clear of it; the web still reaches under the lip into the plate)
module case2d() { smooth() polygon(case_outline_r); }
// what the rest keeps its distance from: the plate edge, plus the trackball socket
module body() { union() { plate_filled2d(); socket2d(); } }

// thumb-side edge: X at depth z, running from rest_x_body at the body edge to rest_x_front at the front edge
function edge_x(z) = rest_x_body + (rest_x_front - rest_x_body) * (z - rest_z0) / (rest_z1 - rest_z0);

// outer shape of the rest: only the two front corners are rounded. z1 is the front edge (a longer rest is only used
// for the top-edge rounding, see eroded2d).
module outer2d(z0, z1 = rest_z1) {
    intersection() {
        translate([rest_x_min - 100, z0]) square([rest_x_max - rest_x_min + 100, z1 - z0]);
        offset(r = corner_r) offset(delta = -corner_r)
            polygon([[edge_x(z0 - 100), z0 - 100], [rest_x_max, z0 - 100], [rest_x_max, z1], [edge_x(z1), z1]]);
    }
}

module rest2d(z1 = rest_z1) {
    difference() {
    intersection() {
        outer2d(rest_z0, z1);                             // the concave rounding below must not push past the outer shape
        offset(r = -inner_r) offset(delta = inner_r)      // concave corners
        offset(r = sliver_r) offset(delta = -sliver_r)    // corners facing the body, drops thin slivers
        difference() {
            outer2d(rest_z0, z1);
            offset(delta = gap) plate_filled2d();
            offset(delta = gap + socket_clear) socket2d();
            if (!left) offset(delta = max(gap, case_clear)) case2d();   // the full case incl. the lip beyond the plate
        }
    }
    offset(delta = min_clear) plate_filled2d();           // the rounding must not reach into the plate
    offset(delta = min_clear + socket_clear) socket2d();
    if (!left) offset(delta = case_clear) case2d();
    }
}

// thin web at plate level: fills everything between the plate edge and the rest, starting straight at the plate
// outline and reaching `overlap` into its solid border. The trackball socket stays open. Pieces that are not near
// the rest (web_reach) are dropped.
web_reach = 15;
module web2d() {
    offset(r = 0.5) offset(delta = -0.5)     // drops any shard thinner than 1 mm
    intersection() {
        difference() {
            outer2d(rest_z0 - overlap);
            offset(delta = -overlap) plate_filled2d();
            offset(delta = socket_clear) socket2d();
        }
        offset(delta = web_reach) rest2d();
    }
}

// shape (x,z) -> world, extruded along +Y starting at the plate underside
module up(h) {
    translate([0, plate_bottom, 0]) rotate([-90, 0, 0]) mirror([0, 1, 0]) linear_extrude(height = h) children();
}

// slope on top of the rest: body_height where the rest starts (body edge + gap), rising to rest_height,
// then flat at rest_height for the last max_height_length mm at the front. That length goes from
// max_height_length_little (little-finger edge) to max_height_length_thumb (thumb-side edge) along one smooth
// exponential curve (length_curve), so the line where full height starts is a single curve, not a few straight pieces.
// Near the keyboard the rest reaches further toward the thumb than the thumb-side edge does at zmid (s > 1 there).
// The curve is continued in a straight line beyond s = 1 (same value and same slope), not cut off at 1: cutting it off
// put a crease into the top surface at the thumb end.
function max_len_at(x) =
    let(zmid = rest_z1 - (max_height_length_little + max_height_length_thumb) / 2,
        s    = max(0, (rest_x_max - x) / (rest_x_max - edge_x(zmid))),     // 0 at the little-finger edge, 1 at the thumb edge
        k    = length_curve,
        g1   = k <= 0.01 ? 1 : k * exp(k) / (exp(k) - 1),                   // slope of the curve at s = 1
        g    = s > 1 ? 1 + g1 * (s - 1) : k <= 0.01 ? s : (exp(k * s) - 1) / (exp(k) - 1))
    max_height_length_little + (max_height_length_thumb - max_height_length_little) * g;

// top surface height (absolute Y) at (x,z): the ramp from body_height (at the body edge, wherever that is for this x) up to rest_height, then the
// thumb-side edge slope, with the creases between them blended by edge_blend
function smin(a, b, r) = r <= 0 ? min(a, b) : min(a, b) - pow(max(r - abs(a - b), 0), 2) / (4 * r);

edge_ang = atan2(rest_x_front - rest_x_body, rest_z1 - rest_z0);   // thumb-side edge direction, from the Z axis

// Z where the ramp starts (the line at body_height). One smooth curve across the width, like the full-height line:
// from the real start of the rest at the little-finger edge to the real start at the thumb tip (both measured from the
// body outline: furthest-forward point near that X, plus gap). start_curve shapes it exactly like length_curve:
// 0 = straight line, larger = stays back first and then swings forward toward the thumb, negative = the opposite.
body_pts = left ? plate_pts : concat(plate_pts, case_outline_r, tb_pts);
function body_front_raw(x) = max(concat([body_edge_z], [for (p = body_pts) if (abs(p[0] - x) <= gap + sliver_r) p[1]]));
function rest_start_calc(x) = gap + (body_front_raw(x - 4) + body_front_raw(x - 2) + body_front_raw(x) + body_front_raw(x + 2) + body_front_raw(x + 4)) / 5;
start_z_little = rest_start_calc(rest_x_max - 5);   // start of the rest at the little-finger edge
start_z_thumb  = rest_start_calc(rest_x_body + 5);  // start of the rest at the thumb tip (override with a number to tune)
function rest_start_z(x) =
    let(s = min(1, max(0, (rest_x_max - x) / (rest_x_max - rest_x_body))),
        k = start_curve,
        g = abs(k) <= 0.01 ? s : (exp(k * s) - 1) / (exp(k) - 1))
    start_z_little + (start_z_thumb - start_z_little) * g;

// full height at x: rest_height on the pinky side, plus the sideways tilt toward the thumb side
function full_y(x) = plate_bottom + rest_height + tilt_y(x);

function ramp_y(x, z) =
    let(zA = min(rest_start_z(x), rest_z1 - 2), yA = plate_bottom + body_height, yB = full_y(x),
        zB = max(zA + 1, rest_z1 - max_len_at(x)))
    yA + (yB - yA) / (zB - zA) * (z - zA);

function surface_y(x, z) =
    let(yB = full_y(x),
        y1 = smin(ramp_y(x, z), yB, edge_blend),
        d  = (x - edge_x(z)) * cos(edge_ang),                       // distance in from the thumb-side edge
        yE = plate_bottom + thumb_slope_foot,
        y2 = yE + max(d, 0) / max(thumb_slope_run, 0.01) * (yB - yE))
    max(plate_bottom + plate_thick + 1, thumb_slope_run > 0 ? smin(y1, y2, edge_blend) : y1);

// sideways tilt of the full-height top: the pinky-side edge (rest_x_max) stays put, every mm toward the thumb side
// adds tan(tilt_angle) mm. Only the full height tilts: the ramp still starts at body_height on both sides
// (and the thumb-side foot stays at thumb_slope_foot), so the ramp is simply steeper on the thumb side.
function tilt_y(x) = tan(tilt_angle) * (rest_x_max - x);
rest_height_max = rest_height + max(0, tilt_y(rest_x_min));   // tallest point, for the extrusions below

// closed solid under the surface, as a polyhedron on a regular grid; intersected with the rest outline
module surface_solid() {
    x0 = rest_x_min - 2;  z0 = rest_z0 - 2;
    nx = ceil((rest_x_max + 2 - x0) / surface_grid);  nz = ceil((rest_z1 + 2 - z0) / surface_grid);
    id = function(i, j) i * (nz + 1) + j;
    B  = (nx + 1) * (nz + 1);
    top = [for (i = [0 : nx]) for (j = [0 : nz])
              let(x = x0 + i * surface_grid, z = z0 + j * surface_grid) [x, surface_y(x, z), z]];
    bot = [for (i = [0 : nx]) for (j = [0 : nz]) [x0 + i * surface_grid, plate_bottom - 1, z0 + j * surface_grid]];
    faces = concat(
        [for (i = [0 : nx - 1], j = [0 : nz - 1], t = [0, 1])
            t == 0 ? [id(i, j), id(i + 1, j), id(i + 1, j + 1)] : [id(i, j), id(i + 1, j + 1), id(i, j + 1)]],
        [for (i = [0 : nx - 1], j = [0 : nz - 1], t = [0, 1])
            t == 0 ? [B + id(i, j), B + id(i + 1, j + 1), B + id(i + 1, j)] : [B + id(i, j), B + id(i, j + 1), B + id(i + 1, j + 1)]],
        [for (j = [0 : nz - 1]) [id(0, j), id(0, j + 1), B + id(0, j + 1), B + id(0, j)]],
        [for (j = [0 : nz - 1]) [id(nx, j + 1), id(nx, j), B + id(nx, j), B + id(nx, j + 1)]],
        [for (i = [0 : nx - 1]) [id(i + 1, 0), id(i, 0), B + id(i, 0), B + id(i + 1, 0)]],
        [for (i = [0 : nx - 1]) [id(i, nz), id(i + 1, nz), B + id(i + 1, nz), B + id(i, nz)]]);
    polyhedron(points = concat(top, bot), faces = faces, convexity = 4);
}

// the rest outline pulled in by `inset` (the top-edge rounding). An edge is left alone by pulling in a copy of the rest
// that has more material beyond that edge, then cutting back to the real outline: for the front a longer rest, for the
// keyboard side the area behind the wall (the body outline grown by gap + 8 mm).
module eroded2d(inset) {
    intersection() {
        offset(delta = -inset) union() {
            rest2d(round_front ? rest_z1 : rest_z1 + 40);
            if (!round_body_edge) offset(delta = gap + 8) body();
        }
        rest2d();
    }
}

// the rest itself: the top surface under the rest outline. With edge_round > 0 the top edge is rounded like a quarter
// circle: step k keeps the outline pulled in by edge_round*(1 - cos(phi)) and the top lowered by edge_round*(1 - sin(phi)).
module rest_solid() {
    if (edge_round <= 0) {
        intersection() { up(rest_height_max) rest2d(); surface_solid(); }
    } else {
        union() for (k = [0 : edge_round_steps]) {
            phi   = 90 * k / edge_round_steps;
            inset = edge_round * (1 - cos(phi));
            drop  = edge_round * (1 - sin(phi));
            intersection() {
                up(rest_height_max) eroded2d(inset);
                translate([0, -drop, 0]) surface_solid();
            }
        }
    }
}

// two round recesses in the underside of the rest for rubber feet, like the ones in the plate, near the front corners
foot_z   = rest_z1 - foot_inset;
foot_pos = [[rest_x_max - foot_inset, foot_z], [edge_x(foot_z) + foot_inset, foot_z]];
module foot_recesses() {
    for (c = foot_pos)
        translate([c[0], plate_bottom - 1, c[1]]) rotate([-90, 0, 0]) cylinder(d = foot_d, h = foot_depth + 1, $fn = 64);
}

debug2d = false;   // true: export a flat top view (body outline, web, rest) as SVG instead of the 3D model

if (debug2d) {
    color("lightgray") body();
    color("orange") web2d();
    color("steelblue") rest2d();
} else {
    // the left half is mirrored about X (a mirror of the whole model: plate, rest, feet)
    mirror([left && mirror_left ? 1 : 0, 0, 0])
    difference() {
        union() {
            import(plate_file, convexity = 10);
            rest_solid();
            up(plate_thick) web2d();
        }
        foot_recesses();
    }
}
