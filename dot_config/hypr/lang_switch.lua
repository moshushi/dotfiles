---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_variant = "",
        kb_model   = "",
    	-- kb_options = "grp:alt_shift_toggle",
    	kb_options = "grp:caps_toggle",
        kb_rules   = "",
    	resolve_binds_by_sym = 1, -- Горячие клавиши работают на любой раскладке

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

