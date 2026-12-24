// Standalone collision/fit probes for the all-printed Crimpdeq dynamometer.
// Seating faces are backed off 0.01 mm where contact is intended, so face
// contact is not reported as an overlap.

use <parts.scad>
use <crimpdeq_reference.scad>
include <dimensions.scad>

render_fn = is_undef(render_fn) ? 24 : render_fn;
$fn = render_fn;
mode = is_undef(mode) ? "anchor_case" : mode;
test_position = is_undef(test_position) ? 0 : test_position;
assert(test_position >= 0 && test_position < rest_index_count &&
    test_position == floor(test_position), "Invalid test index.");

module lifted(dz = 0.01) { translate([0, 0, dz]) children(); }

module fixed_parts() {
    base_front();
    base_rear();
    anchor_block();
    anchor_key();
}

module tilted_by_key(angle = chain_tilt) {
    // Turned about the anchor pocket wall's top edge, +X end down.
    translate([anchor_pocket_x_max, 0, deck_z]) rotate([0, angle, 0])
        translate([-anchor_pocket_x_max, 0, -deck_z]) children();
}

module service_probe() {
    // Finger and cable room in front of each case's switch and USB openings.
    for (c = [[case2_y_max, case2_switch_z - case2_switch_h / 2, case2_usb_z + case2_usb_h / 2],
              [case3_y_half, case3_switch_z - case3_switch_h / 2, case31_usb_z + case3_usb_h / 2],
              [case3_y_half, case3_switch_z - case3_switch_h / 2, case32_usb_z + case3_usb_h / 2],
              [case40_y_half, case40_switch_z - case40_switch_h / 2, case40_usb_z + case4_usb_h / 2],
              [case41_y_half, case41_switch_z - case41_switch_h / 2, case41_usb_z + case4_usb_h / 2]])
        translate([service_x[0], c[0] + 0.01, c[1]])
            cube([service_x[1] - service_x[0], service_y_max - c[0], c[2] + 8 - c[1]]);
}

// Stoppers fitted under the liner, for each edge depth from 25 to 10 mm.
liner_configs = [[], [0], [1], [0, 1]];

module stopper_in_pocket(i, dx = 0, dy = 0, dz = 0) {
    translate([dx, dy, dz]) pocket_stopper(i);
}

module key_turned_over(offset = 0, pull = 0) {
    // Fitted from the -Y side: turned over about its length, head still
    // away from the grip.
    z_mid = (key_z_min + key_z_max) / 2;
    translate([0, 0, z_mid]) rotate([180, 0, 0]) translate([0, 0, -z_mid])
        index_key(offset, pull);
}

module stoppers_fitted(stoppers) {
    for (i = stoppers) translate([0, 0, stoppers_h([for (j = stoppers) if (j < i) j])])
        pocket_stopper(i);
}

module stored_parts() {
    stored_pocket_stoppers();
    stored_liner();
}

if (mode == "anchor_case") {
    intersection() { union() { anchor_block(); anchor_key(); } crimpdeq_cases_reference(); }
} else if (mode == "grip_case") {
    intersection() {
        union() { finger_grip(); translate([rated_preview_deflection, 0, 0]) finger_grip(); }
        crimpdeq_cases_reference();
    }
} else if (mode == "base_case") {
    // The case floats: even lowered by nearly its gap it clears the base.
    intersection() {
        union() { base_front(); base_rear(); }
        translate([0, 0, -case_float_gap + 0.1]) crimpdeq_cases_reference();
    }
} else if (mode == "clips_case") {
    intersection() { eye_clips(); crimpdeq_cases_reference(); }
} else if (mode == "case_drop") {
    // The case, with its load cell, lowers onto both lugs from above
    // without touching the tongues or lugs.
    intersection() {
        union() { anchor_block(); finger_grip(); }
        for (dz = [0.01, 1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 20])
            translate([0, 0, dz]) {
                crimpdeq_cases_reference();
                loadcell_reference();
            }
    }
} else if (mode == "anchor_base") {
    intersection() { lifted() anchor_block(); union() { base_front(); base_rear(); } }
} else if (mode == "anchor_seated") {
    intersection() { lifted(-0.02) anchor_block(); base_front(); }
} else if (mode == "anchor_bears") {
    // Pulled toward the grip, the anchor bears on the pocket's +X wall.
    intersection() {
        translate([anchor_play_x + 0.05, 0, 0.01]) anchor_block();
        base_front();
    }
} else if (mode == "anchor_key_clear") {
    // Drawn out along its tunnels, the key clears everything; seated, it
    // touches only the tunnels' roof and the block's tunnel floor.
    intersection() {
        for (pull = [2, 10, 25, 50, anchor_key_bar_y_max - anchor_key_tip_y + 1])
            lifted(-0.02) anchor_key(pull);
        union() {
            base_front(); base_rear(); anchor_block(); finger_grip(); eye_clips();
            crimpdeq_cases_reference();
        }
    }
} else if (mode == "anchor_key_clamps") {
    // Pushed in past its seat, the key's taper presses on the block.
    intersection() { anchor_key(-1); anchor_block(); }
} else if (mode == "anchor_key_seated") {
    // Lifted, the key bears on the base's tunnel roofs.
    intersection() { lifted(0.02) anchor_key(); base_front(); }
} else if (mode == "anchor_held") {
    // Lifted, the block's tunnel floor catches the key.
    intersection() { lifted(0.05) anchor_block(); anchor_key(); }
} else if (mode == "chain_tilt") {
    // Tilted by the key's bending at the rating, the grip, the clips, the
    // case and the load cell stay clear of the base.
    intersection() {
        tilted_by_key() {
            finger_grip(); eye_clips(); crimpdeq_cases_reference(); loadcell_reference();
        }
        union() { base_front(); base_rear(); anchor_key(); }
    }
} else if (mode == "grip_base") {
    intersection() {
        union() { finger_grip(); translate([rated_preview_deflection, 0, 0]) finger_grip(); }
        union() { fixed_parts(); }
    }
} else if (mode == "grip_guide_support") {
    // Dropped by just more than the guide gap, the grip lands on the ledge
    // of the selected side.
    assert(test_position < 2, "Guide index must be 0-1.");
    intersection() {
        translate([0, 0, -grip_guide_gap_z - 0.02]) finger_grip();
        base_front();
        translate([trench_x_min - 1, test_position == 0 ? -base_half_w_y : 0,
                   grip_guide_z_max - 1])
            cube([trench_x_max - trench_x_min + 2, base_half_w_y, 1.01]);
    }
} else if (mode == "tab_seated") {
    // The load cell rests on the anchor (0) and grip (1) seats.
    assert(test_position < 2, "Seat index must be 0-1.");
    intersection() {
        lifted(-0.02) loadcell_reference();
        if (test_position == 0) anchor_block(); else finger_grip();
    }
} else if (mode == "lug_clear") {
    // Both lugs pass through the eyes without touching the load cell.
    intersection() {
        lifted() loadcell_reference();
        union() { anchor_block(); finger_grip(); }
    }
} else if (mode == "lug_bearing") {
    // Pulling the grip (+X) brings each eye's outer rim onto its lug.
    assert(test_position < 2, "Lug index must be 0-1.");
    shift = lug_fit + 0.05;
    if (test_position == 0)
        intersection() { translate([shift, 0, 0.01]) loadcell_reference(); anchor_block(); }
    else
        intersection() { lifted() loadcell_reference(); translate([shift, 0, 0]) finger_grip(); }
} else if (mode == "clip_parts") {
    intersection() {
        lifted() eye_clips();
        union() { anchor_block(); finger_grip(); loadcell_reference(); }
    }
} else if (mode == "clip_clamp") {
    // Each clip presses on its end of the load cell.
    assert(test_position < 2, "Clip index must be 0-1.");
    intersection() {
        lifted(-0.02) eye_clip(test_position == 0 ? "left" : "right");
        loadcell_reference();
    }
} else if (mode == "clip_retained") {
    // Lifted (0-1), a clip catches its lug head; pulled outboard (2-3), its
    // fork snaps against the neck.
    assert(test_position < 4, "Clip index must be 0-3.");
    side = test_position % 2 == 0 ? "left" : "right";
    intersection() {
        if (test_position < 2)
            translate([0, 0, clip_head_gap + 0.05]) eye_clip(side);
        else
            lifted() eye_clip(side, dx = 1);
        if (side == "left") anchor_block(); else finger_grip();
    }
} else if (mode == "clip_path") {
    // Each clip drops into its U-slot beside the lug head, then slides in
    // over the load cell. Only the snap at the neck may touch on the way.
    assert(test_position < 2, "Clip index must be 0-1.");
    side = test_position == 0 ? "left" : "right";
    x_eye = test_position == 0 ? dyno_eye_x_left : dyno_eye_x_right;
    intersection() {
        union() {
            for (dz = [0.01, 2, 5, 10, 15, 20, 25])
                translate([0, 0, dz]) eye_clip(side, dx = clip_install_travel);
            for (dx = [0 : 1 : clip_install_travel])
                lifted() eye_clip(side, dx = dx);
        }
        difference() {
            union() {
                crimpdeq_cases_reference(); anchor_block(); finger_grip();
                loadcell_reference();
            }
            translate([x_eye, dyno_eye_y, loadcell_top_z - 0.1])
                cylinder(r = lug_neck_r + 0.01, h = lug_head_z_min - loadcell_top_z + 0.1);
        }
    }
} else if (mode == "service_path") {
    intersection() {
        service_probe();
        union() {
            fixed_parts(); finger_grip(); eye_clips();
            palm_rest(-rest_adjust_range); index_key(-rest_adjust_range);
            stored_parts();
        }
    }
} else if (mode == "base_halves_overlap") {
    intersection() { base_front(); translate([0.01, 0, 0.01]) base_rear(); }
} else if (mode == "base_joint_locked") {
    // Pulled apart, the rear half's sockets catch the dovetail tongues.
    intersection() { base_front(); translate([joint_catch_travel + 0.05, 0, 0.01]) base_rear(); }
} else if (mode == "base_joint_bears") {
    // Pushed together, the halves bear on their butt faces.
    intersection() { base_front(); translate([-0.02, 0, 0.01]) base_rear(); }
} else if (mode == "rest_position") {
    // The rest and the key at each of the seven positions.
    o = rest_offset(test_position);
    intersection() {
        lifted() palm_rest(o);
        union() { fixed_parts(); finger_grip(); eye_clips(); crimpdeq_cases_reference(); }
    }
    intersection() {
        lifted() index_key(o);
        union() { fixed_parts(); palm_rest(o); finger_grip(); }
    }
} else if (mode == "rest_locked") {
    // At both travel ends, the key catches its floor groove and the plate's
    // groove in X.
    assert(test_position < 4, "Lock index must be 0-3.");
    o = test_position < 2 ? -rest_adjust_range : rest_adjust_range;
    shift = (test_position % 2 == 0 ? -1 : 1) * (key_fit / 2 + 0.05);
    intersection() { translate([shift, 0, 0.02]) index_key(o); base_rear(); }
    intersection() { translate([shift, 0, 0.02]) index_key(o); palm_rest(o); }
} else if (mode == "key_turned_over") {
    o = rest_offset(test_position);
    intersection() {
        lifted() key_turned_over(o);
        union() { fixed_parts(); palm_rest(o); finger_grip(); }
    }
} else if (mode == "key_retained") {
    // Pulled until its barb's apex reaches the recess edge, the key catches
    // the far wall even with the bar shifted across its fit: fitted from +Y
    // and lifted (0), or turned over from -Y and resting on the floor (1).
    assert(test_position < 2, "Key index must be 0-1.");
    pull = key_snap_barb + key_snap_clearance;
    intersection() {
        if (test_position == 0)
            lifted(key_fit - 0.01) index_key(0, pull);
        else
            lifted() key_turned_over(0, pull);
        base_rear();
    }
} else if (mode == "rest_retained") {
    // Lifted off the channel floor at its least-engaged position, the
    // plate's flanks catch the channel's lips.
    intersection() {
        translate([0, 0, rest_catch_travel + 0.05]) palm_rest(rest_adjust_range);
        base_rear();
    }
} else if (mode == "rest_wings_seated") {
    // Pressed down, the bolster's wings bear on the deck beside the channel.
    intersection() {
        lifted(-0.02) palm_rest(rest_adjust_range);
        base_rear();
        translate([rest_channel_x_min, rest_channel_half_w_y, rest_heel_z - 1])
            cube([base_x_max - rest_channel_x_min, base_half_w_y, 2]);
    }
} else if (mode == "rest_slide_on") {
    // Without the key, the rest slides on from the rear end to its first position.
    start = base_x_max + 1 - rest_face_x(0);
    steps = ceil((start + rest_adjust_range) / rest_index_pitch);
    intersection() {
        union() { fixed_parts(); finger_grip(); }
        for (i = [0 : steps])
            lifted() palm_rest(max(-rest_adjust_range, start - i * rest_index_pitch));
    }
} else if (mode == "finger_entry") {
    // The pocket without the liner (0), and the finger room beside it for
    // either hand (1), drafted at the end walls, with an unobstructed +Z
    // approach.
    assert(test_position < 2, "Finger entry index must be 0-1.");
    x_max = test_position == 0 ? hangboard_opening_x_max
        : hangboard_opening_x_min + hangboard_finger_room_x;
    intersection() {
        dyno_rounded_prism_xy(
            hangboard_opening_x_min + 0.01, x_max - 0.01,
            hangboard_opening_y_min + hangboard_draft + 0.01,
            hangboard_opening_y_max - hangboard_draft - 0.01,
            hangboard_pocket_back_z + 0.01, hangboard_front_z + 40,
            hangboard_opening_r - hangboard_draft
        );
        union() {
            fixed_parts(); finger_grip(); eye_clips();
            if (test_position == 1) { edge_liner("right"); edge_liner("left"); }
            palm_rest(-rest_adjust_range); index_key(-rest_adjust_range);
            crimpdeq_cases_reference();
        }
    }
} else if (mode == "pocket_floor") {
    // The pocket cutter must stop at the nominal floor, not below it.
    intersection() {
        finger_grip();
        translate([(hangboard_opening_x_min + hangboard_opening_x_max) / 2,
            0, hangboard_pocket_back_z - 0.02])
            cube([2, 2, 0.01]);
    }
} else if (mode == "stopper_pocket") {
    assert(test_position < stopper_count, "Stopper index out of range.");
    intersection() { finger_grip(); stopper_in_pocket(test_position, dz = 0.01); }
} else if (mode == "stopper_seated") {
    assert(test_position < stopper_count, "Stopper index out of range.");
    intersection() { finger_grip(); stopper_in_pocket(test_position, dz = -0.02); }
} else if (mode == "stopper_located") {
    // The pocket walls stop each stopper within its clearance in X and Y.
    assert(test_position < 2 * stopper_count, "Stopper index out of range.");
    shift = stopper_clearance + 0.1;
    intersection() {
        finger_grip();
        stopper_in_pocket(test_position % stopper_count,
            dx = test_position < stopper_count ? shift : 0,
            dy = test_position < stopper_count ? 0 : shift, dz = 0.01);
    }
} else if (mode == "stopper_stack_pocket") {
    // Both stoppers stacked, either one at the bottom, clear of the grip and
    // of each other.
    assert(test_position < 2, "Stack order must be 0-1.");
    intersection() {
        finger_grip();
        translate([0, 0, 0.01]) stacked_pocket_stoppers(test_position, dz_top = 0.01);
    }
    intersection() {
        pocket_stopper(test_position);
        translate([0, 0, stopper_t_list[test_position] + 0.01])
            pocket_stopper(1 - test_position);
    }
} else if (mode == "stopper_stack_contact") {
    assert(test_position < 2, "Stack order must be 0-1.");
    intersection() {
        pocket_stopper(test_position);
        translate([0, 0, stopper_t_list[test_position] - 0.02])
            pocket_stopper(1 - test_position);
    }
} else if (mode == "stopper_stack_located") {
    // The pocket walls stop the top stopper in X, the drafted end walls in Y.
    assert(test_position < 4, "Stack index must be 0-3.");
    bottom = test_position % 2;
    shift_x = stopper_clearance + 0.1;
    shift_y = shift_x + hangboard_draft * stopper_t_list[bottom] / hangboard_pocket_depth_z;
    intersection() {
        finger_grip();
        translate([test_position < 2 ? shift_x : 0, test_position < 2 ? 0 : shift_y,
                   stopper_t_list[bottom] + 0.01])
            pocket_stopper(1 - bottom);
    }
} else if (mode == "stopper_finger_width") {
    // Nothing stands above the top stopper's plate, alone or stacked.
    assert(test_position < 4, "Index must be 0-3.");
    stacked = test_position >= 2;
    i = test_position % 2;
    top_z = hangboard_pocket_back_z + stopper_t_list[i]
        + (stacked ? stopper_t_list[1 - i] : 0);
    intersection() {
        if (stacked) stacked_pocket_stoppers(i); else pocket_stopper(i);
        translate([stopper_x_min, stopper_y_min, top_z + 0.01])
            cube([stopper_x_max - stopper_x_min, stopper_y_max - stopper_y_min, 50]);
    }
} else if (mode == "stopper_tab_proud") {
    // On the pocket floor, each pull tab stands above the grip top.
    assert(test_position < 2, "Stopper index out of range.");
    intersection() {
        pocket_stopper(test_position);
        translate([-500, -500, hangboard_front_z + stopper_tab_rise - 1])
            cube([1000, 1000, 0.5]);
    }
} else if (mode == "liner_pocket") {
    // For each edge depth, the liner for either hand stacks on the fitted
    // stoppers clear of them and of the grip, its top flush with the grip
    // top.
    assert(test_position < len(liner_configs), "Liner config index must be 0-3.");
    stoppers = liner_configs[test_position];
    for (hand = ["right", "left"]) {
        intersection() {
            union() { finger_grip(); stoppers_fitted(stoppers); }
            lifted() edge_liner(hand, stoppers);
        }
        intersection() {
            edge_liner(hand, stoppers);
            translate([-500, -500, hangboard_front_z + 0.01]) cube(1000);
        }
    }
} else if (mode == "liner_retained") {
    // Lifted, the cap's ridge catches the lip's groove, for either hand.
    assert(test_position < 2, "Hand index must be 0-1.");
    intersection() {
        finger_grip();
        lifted(0.3) edge_liner(test_position == 0 ? "right" : "left");
    }
} else if (mode == "liner_seated") {
    // The bottom piece rests on the floor or the top stopper.
    assert(test_position < len(liner_configs), "Liner config index must be 0-3.");
    stoppers = liner_configs[test_position];
    intersection() {
        union() { finger_grip(); stoppers_fitted(stoppers); }
        lifted(-0.02) edge_liner("right", stoppers);
    }
} else if (mode == "liner_located") {
    // On the floor (0, 2) and on both stoppers (1, 3), the liner bears on
    // the lip (0-1) and the end wall at its thick end stops it in Y (2-3).
    // Its thin end sits in the pocket's rounded corner.
    assert(test_position < 4, "Liner index must be 0-3.");
    stoppers = test_position % 2 == 0 ? [] : [0, 1];
    shift = liner_clearance + 0.1;
    shift_y = shift + hangboard_draft * stoppers_h(stoppers) / hangboard_pocket_depth_z;
    intersection() {
        finger_grip();
        translate([test_position < 2 ? shift : 0, test_position < 2 ? 0 : -shift_y, 0.01])
            edge_liner("right", stoppers);
    }
} else if (mode == "stopper_stored") {
    intersection() {
        lifted() stored_pocket_stoppers();
        union() {
            fixed_parts(); finger_grip(); eye_clips(); crimpdeq_cases_reference();
            stored_liner();
        }
    }
} else if (mode == "liner_stored") {
    // Clear of everything but the clamp pad and the hook, which press on it.
    intersection() {
        lifted() stored_liner();
        union() {
            difference() {
                base_front();
                translate([liner_well_center_x - liner_clamp_pad_len_x / 2 - 0.01,
                           liner_well_y_max - liner_clamp_pad_y - 0.1, liner_well_z_min - 0.1])
                    cube([liner_clamp_pad_len_x + 0.02, liner_clamp_pad_y + 0.095,
                          liner_hook_top_z - liner_well_z_min + 0.2]);
            }
            base_rear(); anchor_block(); finger_grip(); eye_clips(); crimpdeq_cases_reference();
            palm_rest(-rest_adjust_range); index_key(-rest_adjust_range);
        }
    }
} else if (mode == "liner_clamped") {
    // The pad presses on the top piece of every stack of spacers: each alone
    // (0-1) and both (2).
    stored_sets = [[0], [1], [0, 1]];
    assert(test_position < len(stored_sets), "Liner clamp index must be 0-2.");
    pieces = stored_sets[test_position];
    top = len(pieces) - 1;
    intersection() {
        liner_clamp_pad();
        liner_well_transform()
            translate([0, 0, liner_piece_z(pieces, top)]) liner_piece(pieces[top]);
    }
} else if (mode == "liner_hooked") {
    // The hook presses on the seated cap (0) and, sprung back by its preload,
    // still overlaps the ridge lifted level with the hook's apex (1).
    assert(test_position < 2, "Liner hook index must be 0-1.");
    intersection() {
        translate([0, test_position * liner_hook_preload, 0]) liner_hook();
        lifted(test_position * liner_hook_engage) stored_liner();
    }
} else if (mode == "liner_hook_opens") {
    // Sprung back within its relief, the hook lets the cap's ridge past.
    intersection() {
        translate([0, liner_hook_relief_y - 0.1, 0]) liner_hook();
        lifted(liner_hook_engage) stored_liner();
    }
} else if (mode == "liner_reach") {
    // A fingertip in each end notch reaches down to the well floor, beside
    // the end faces of any stored piece.
    intersection() {
        for (x0 = [liner_well_x_min - liner_well_notch_x, liner_well_x_max])
            translate([x0 + 0.01, -base_half_w_y - 5, liner_well_z_min + 0.01])
                cube([liner_well_notch_x - 0.02, liner_well_notch_y_max + base_half_w_y + 4.99, 40]);
        union() {
            fixed_parts(); finger_grip(); eye_clips(); crimpdeq_cases_reference();
            stored_pocket_stoppers(); stored_liner();
        }
    }
} else if (mode == "liner_stored_seated") {
    intersection() { base_front(); lifted(-0.02) stored_liner(); }
} else if (mode == "phone_slot") {
    // The largest phone clears everything in either orientation.
    intersection() {
        union() {
            phone_reference(portrait = false, drop = -0.02);
            phone_reference(portrait = true, drop = -0.02);
        }
        union() {
            fixed_parts(); finger_grip(); eye_clips(); crimpdeq_cases_reference();
            palm_rest(-rest_adjust_range); index_key(-rest_adjust_range);
            stored_parts();
        }
    }
} else if (mode == "phone_seated") {
    intersection() { base_front(); phone_reference(drop = 0.02); }
} else if (mode == "stopper_stored_seated") {
    intersection() { base_front(); lifted(-0.02) stored_pocket_stoppers(); }
} else if (mode == "stopper_stored_retained") {
    // Pushed against the well's far (-X) wall and lifted until its top edge
    // meets the ridge's apex, the stack still overlaps the ridge.
    intersection() {
        translate([-(stopper_well_clearance - 0.01), 0, stopper_snap_gap_z + stopper_snap_ridge])
            stored_pocket_stoppers();
        base_front();
    }
} else {
    assert(false, str("Unknown collision mode: ", mode));
}
