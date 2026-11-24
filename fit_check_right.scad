// Fit check: right palm rest (with its plate) against the real Charybdis frame and the trackball unit.
//   frame:          "3x6 mini/CMini_v1_v11_frame.stl", exported from CMini_v1_v11.step
//   trackball unit: "3x6 mini/trackball_unit_placed.stl" = adapter_v4_bottom_v17 + sensor_cover_v51, placed under
//                   the frame's ring on its 30° tilted axis
// Preview (F5) only: the frame mesh is not watertight, so F6 / booleans on it fail. Files use Y = up, so the scene
// is turned to Z = up.
show_rest  = true;
show_frame = true;
show_unit  = true;
rest_file  = "palm_rest_3x6_mini_right.stl";
rotate([90, 0, 0]) {
    if (show_rest)  color("steelblue")    import(rest_file, convexity = 10);
    if (show_frame) color("orange", 0.85) import("3x6 mini/CMini_v1_v11_frame.stl", convexity = 10);
    if (show_unit)  color("crimson")      import("3x6 mini/trackball_unit_placed.stl", convexity = 10);
}
