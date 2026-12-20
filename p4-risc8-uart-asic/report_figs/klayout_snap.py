import pya
import os
gds = os.environ["GDS"]; out = os.environ["OUT"]; lyp = os.environ.get("LYP", "")
x0, y0, x1, y1 = [float(v) for v in os.environ.get("BOX", "60 60 85 85").split()]
lv = pya.LayoutView()
if lyp and os.path.exists(lyp):
    lv.load_layer_props(lyp)
lv.load_layout(gds, True)
lv.max_hier()
lv.set_config("background-color", "#ffffff")
lv.zoom_box(pya.DBox(x0, y0, x1, y1))
lv.save_image(out + "/layout_zoom.png", 3000, 3000)
lv.zoom_fit()
lv.save_image(out + "/layout_full.png", 2000, 2000)
print("saved")
