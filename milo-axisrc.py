# milo-axisrc.py — how AXIS looks on Milo (USER_COMMAND_FILE in milo.ini).
#
# AXIS execs this in its own namespace after building the window and the side
# panel, so root_window, vars and get_coordinate_font are AXIS's own. It is
# used instead of ~/.axisrc, so the look lives in the repo with the config.

# Fill the screen. Unmaximized, AXIS opens about 750x800 on the 1600x900
# monitor, with the preview and its readout cramped.
root_window.wm_attributes("-zoomed", True)

# Larger coordinate readout in the preview. AXIS offers only 11 pt or 20 pt
# (View > Large Coordinate Font); 20 covered most of the preview at this size,
# so "large" is redefined as 15 and forced on every start. Same body as AXIS's
# own get_coordinate_font (2.9), which reads these globals at every redraw.
def get_coordinate_font(large):
    global coordinate_font, coordinate_linespace, coordinate_charwidth, fontbase
    coordinate_font = "monospace 15" if large else "monospace 11"
    if coordinate_font not in font_cache:
        font_cache[coordinate_font] = \
            glnav.use_pango_font(coordinate_font, 0, 128)
    fontbase, coordinate_charwidth, coordinate_linespace = \
        font_cache[coordinate_font]

vars.dro_large_font.set(True)
get_coordinate_font(True)

# Dark palette. tk_setPalette recolours every widget still on Tk's default
# colours, side panel included. The 3D preview keeps its own colours.
root_window.tk_setPalette(
    background="#2e3135", foreground="#e6e6e6",
    activeBackground="#454a50", activeForeground="#ffffff",
    selectBackground="#3d6ea8", selectForeground="#ffffff",
    highlightBackground="#2e3135", highlightColor="#6a9fd8",
    insertBackground="#e6e6e6", troughColor="#1e2023",
    disabledForeground="#7a7f86", selectColor="#1e2023")

# The DRO tab's text box is created with an explicit light-grey background
# ([systembuttonface] in axis.tcl), so tk_setPalette above leaves its
# background alone but turns its text light grey: unreadable. Give it its own
# dark background and white text. (Applied live 2026-12-04 via Tk send.)
widgets.numbers_text.configure(background="#101214", foreground="#ffffff",
                               insertbackground="#ffffff")
