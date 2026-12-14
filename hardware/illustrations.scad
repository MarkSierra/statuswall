// Exploded views for the build guide (docs/images/build). Render e.g.:
//   openscad -D 'part="none"' -D 'view="module_back"' -o out.png illustrations.scad
include <statuswall.scad>
view = "module_back";
HOUSING = [0.32,0.33,0.36]; GOLDC = [0.85,0.68,0.15]; PCBC = [0.95,0.93,0.86]; LABELC=[0.12,0.12,0.13]; RAILC=[0.55,0.56,0.6];
module pogo_part(pins) {
  color(GOLDC) translate([-pogo_w/2, -pogo_d/2, 0]) cube([pogo_w, pogo_d, 6]);
}
module strip_piece() {
  color(PCBC) translate([-strip_w/2, 0, -strip_l/2]) cube([strip_w, 0.4, strip_l]);
  color([1,1,1]) translate([-2.5, -1.6, -2.5]) cube([5, 1.6, 5]);
  color(GOLDC) for (zz=[-strip_l/2+0.5, strip_l/2-2.5]) for (xx=[-4,-1,2]) translate([xx,-0.05,zz]) cube([2,0.1,2]);
}
module label_part() {
  color(LABELC) translate([0,0,H/2]) rotate([90,0,90]) linear_extrude(94) polygon([[0,-lab_hf/2],[0,lab_hf/2],[lab_t,lab_h/2],[lab_t,-lab_h/2]]);
}
if (view == "module_back") {
  color(HOUSING) status_module();
  translate([pogo_x, pogo_y, H + 14]) pogo_part();
  translate([pogo_x, pogo_y, -20]) pogo_part();
  translate([win_x, y_in + cham_l + 1.2 + 28, H/2]) strip_piece();
}
if (view == "module_front") {
  color(HOUSING) status_module();
  translate([chan_x + 60, -6, 0]) label_part();
}
if (view == "mount") {
  MOVE = [0.36,0.5,0.82];
  translate([W/2 - R_w/2, D - R_t, -2*H]) color(RAILC) rail(2, false);
  translate([W/2 - R_w/2, D - R_t, 0]) color(RAILC) rail(2, true);
  translate([0,0,H]) color(HOUSING) head();
  color(HOUSING) status_module();
  translate([0,-70,-H]) color(MOVE) status_module();
  translate([W/2 - R_w/2, D - R_t, -3*H - 35]) color(MOVE) rail(1, false);
}
if (view == "mount_side") {
  MOVE = [0.36,0.5,0.82];
  color([0.8,0.78,0.74]) translate([-5, D, -4*H - 20]) cube([W + 10, 4, 6*H + 20]);   // wall
  translate([W/2 - R_w/2, D - R_t, -2*H]) color(RAILC) rail(2, false);
  translate([W/2 - R_w/2, D - R_t, 0]) color(RAILC) rail(2, true);
  translate([0,0,H + 0.8]) color(HOUSING) head();
  color(HOUSING) status_module();
  translate([0,-45,-H]) color(MOVE) status_module();
  color(HOUSING) translate([0,0,-2*H - 0.8]) status_module();
  translate([W/2 - R_w/2, D - R_t, -3*H - 30]) color(MOVE) rail(1, false);
}
if (view == "foot_side") {
  MOVE = [0.36,0.5,0.82];
  color(RAILC) foot();
  translate([foot_w/2 - W/2, 38, 10 - 2]) rotate([-tilt,0,0]) translate([0, - (D - R_t), H + 2 + 30]) {
    translate([W/2 - R_w/2, D - R_t, 0]) color(MOVE) rail(2, true);
    color(HOUSING) translate([-0.01,-0.01,0]) status_module();
    color(HOUSING) translate([0,0,H + 0.8]) head();
  }
}
if (view == "foot") {
  color(RAILC) foot();
  translate([foot_w/2 - W/2, 38, 10 - 2]) rotate([-tilt,0,0]) translate([0, - (D - R_t), H + 2 + 25]) {
    translate([W/2 - R_w/2, D - R_t, 0]) color(RAILC) rail(2, true);
    color(HOUSING) status_module();
    color(HOUSING) translate([0,0,H]) head();
  }
}
