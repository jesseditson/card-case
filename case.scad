include <BOSL2/std.scad>
include <voronoi.scad>

$fn=100;

num_cards = 15;
card_depth = 1;
card_w = 71;
card_h = 97;
case_spacing = 4;
case_rounding = 6;
case_chamfer = false;
voronoi_count = 15;
voronoi_thickness = 1.6;
case_cover_height = case_spacing * 0.8;
hinge_size = 5;

case_height = card_depth * num_cards + case_cover_height;
// Inner
module card_void(depth=10) {
    cube([card_w,card_h,depth], anchor=BOTTOM+CENTER);
}

module case(rounding = 6) {
    difference() {
        cuboid([
                card_w + (case_spacing * 2),
                card_h + (case_spacing * 2),
                case_height
            ],
            chamfer = case_chamfer ? rounding : undef,
            rounding = !case_chamfer ? rounding : undef,
            trimcorners=!case_chamfer,
            anchor = BOTTOM+CENTER
        );
        translate([-1.2,0,case_height/2-((card_depth * num_cards)/2)]) card_void(card_depth * num_cards);
        pattern_depth = case_cover_height * 0.5;
        intersection() {
            translate([-1.2,0,-0.1]) card_void(case_height);
            // bottom pattern
            translate([0,0,-0.1]) linear_extrude(pattern_depth + 0.2) random_voronoi(n = voronoi_count, nuclei = false, L = card_w, thickness = voronoi_thickness, round = 3, min = 0, max = card_h, seed = 42, center = true);
        }
        intersection() {
            translate([-1.2,0,case_height/2-((card_depth * num_cards)/2)]) card_void(case_height);
            // top pattern
            translate([0,0,case_height - pattern_depth - 0.1]) linear_extrude(pattern_depth + 0.2) random_voronoi(n = voronoi_count, nuclei = false, L = card_w, thickness = voronoi_thickness, round = 3, min = 0, max = card_h, seed = 24, center = true);
        }
    }
}

// Cuts an object (first child) by using the second object (the second child) to
// mask it. The second object should completely cover the object.
module cut_with_hinge(top_only=false, bottom_only=false, height=0, depth=10, gap=0.1) {
    // Render the top half
    if (!bottom_only) {
        difference() {
            children(1);
            translate([0,0,-height-depth]) children(0);
        }
        // Top hinge that inserts into bottom
        difference() {
            children(2);
            children(6);
        }
        // Registration pegs
        children(7);
    }
    if (!top_only) {
        // Render the bottom half
        difference() {
            children(1);
            translate([0,0,height-(depth + gap)]) children(0);
            // Cut outs for hinge & clearance
            children(3);
            children(4);
            // Registration holes
            children(8);
        }
        // Hinge pegs
        children(5);
    }
}

module case_part(top_only = false, bottom_only = false) {
    peg_size = 3;
    peg_depth = 2;
    registration_peg_size = [1.2,4,1];
    cut_depth = case_height * 0.4;
    hinge_x = (card_w/2) + 1.3;
    hinge_z = cut_depth;
    hinge_clearance = 1;

    cut_with_hinge(top_only, bottom_only, case_height, cut_depth) {
        cube([
            card_w + (case_spacing * 2) + 2,
            card_h + (case_spacing * 2) + 2,
            case_height * 2
        ], anchor = BOTTOM+CENTER);
        case(case_rounding);
        // hinge
        translate([hinge_x,0,hinge_z - .5]) cuboid([hinge_size,card_h-2,hinge_size], rounding=hinge_size/2, edges = [BOT+LEFT, BOT+RIGHT], anchor = BOTTOM+CENTER);
        // hinge hole
        translate([hinge_x,0,hinge_z - .5]) cuboid([hinge_size+hinge_clearance,card_h-2 + hinge_clearance,hinge_size+hinge_clearance], rounding=(hinge_size+hinge_clearance)/2, edges = [BOT+LEFT], anchor = BOTTOM+CENTER);
        // hinge clearance curve
        translate([hinge_x,0,hinge_z - .5]) difference() {
            cube([hinge_size/2 + 1,card_h + (case_spacing * 2),hinge_size], anchor = BOTTOM+LEFT);
            cuboid([hinge_size/2,card_h + (case_spacing * 2),hinge_size], rounding=hinge_size/2, edges = [TOP+RIGHT, BOT+RIGHT], anchor = BOTTOM+LEFT);
        }
        // pegs
        group() {
            translate([hinge_x,-card_h/2 + peg_depth/2,hinge_z]) ycyl(h=peg_depth,d=peg_size, rounding=peg_size*0.3, anchor=BOTTOM+CENTER);
            translate([hinge_x,card_h/2 - peg_depth/2,hinge_z]) ycyl(h=peg_depth,d=peg_size, rounding=peg_size*0.3, anchor=BOTTOM+CENTER);
        }
        // peg gap
        group() {
            peg_hole_size = peg_size + 0.4;
            peg_hole_depth = peg_depth + 0.5;
            translate([hinge_x,-card_h/2 + peg_hole_depth/2,hinge_z]) ycyl(h=peg_hole_depth,d=peg_hole_size, anchor=BOTTOM+CENTER);
            translate([hinge_x,card_h/2 - peg_hole_depth/2,hinge_z]) ycyl(h=peg_hole_depth,d=peg_hole_size, anchor=BOTTOM+CENTER);
        }
        // registration pegs
        group () {
            translate([-card_w/2 - case_spacing/2 - registration_peg_size[0]/2 + .5,-card_h/2 + 20,case_height-cut_depth]) cuboid(registration_peg_size, rounding=.3, edges = [BOTTOM+RIGHT,BOTTOM+LEFT], anchor=TOP+CENTER);
            translate([-card_w/2 - case_spacing/2 - registration_peg_size[0]/2 + .5,card_h/2 - 20,case_height-cut_depth]) cuboid(registration_peg_size, rounding=.3, edges = [BOTTOM+RIGHT,BOTTOM+LEFT], anchor=TOP+CENTER);
        }
        // registration peg holes
        registration_peg_spacing = 0.3;
        registration_peg_hole_size = [
            registration_peg_size[0] + registration_peg_spacing,
            registration_peg_size[1] + registration_peg_spacing,
            registration_peg_size[2] + registration_peg_spacing
        ];
        group () {
            translate([-card_w/2 - case_spacing/2 - registration_peg_hole_size[0]/2,-card_h/2 + 20,case_height-cut_depth]) cuboid(registration_peg_hole_size, anchor=TOP+CENTER);
            translate([-card_w/2 - case_spacing/2 - registration_peg_hole_size[0]/2,card_h/2 - 20,case_height-cut_depth]) cuboid(registration_peg_hole_size, anchor=TOP+CENTER);
        }
    }
}

// case_part(true, false);
case_part(false, true);

