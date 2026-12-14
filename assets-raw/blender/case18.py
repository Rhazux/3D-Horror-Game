"""Records office. Rebuild the open case in its original footprint, in metres."""
import bpy
import runpy
from pathlib import Path
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
folder = Path(__file__).parent
ward = runpy.run_path(str(folder / "hospital_props.py"))
ward["MAT_COLORS"].update({
    "Umber glass": ((.23, .056, .013), .18, .08),
    "Herringbone lining": ((.051, .071, .057), .925, 0),
    "Pen lacquer": ((.012, .044, .059), .24, .12),
    "Calfskin": ((.135, .048, .023), .62, 0),
    "Field enamel": ((.09, .166, .137), .39, .21)
})
case = ward["Prop"]("field_case")
box = case.box
cyl = case.cyl
felt, shell, strap = "Herringbone lining", "Field enamel", "Calfskin"
box((.77, .086, .49), (0, .043, 0), shell)
box((.77, .415, .031), (0, .2935, -.224), shell)
box((.733, .37, .007), (0, .293, -.206), felt)
box((.742, .012, .428), (0, .091, .009), felt)
for side in [-1, 1]:
    box((.012, .389, .012), (.37*side, .293, -.201), "chrome")
    box((.018, .072, .422), (.358*side, .128, .008), shell)
    box((.77, .014, .012), (0, .292 + side*.19, -.201), "chrome")
    box((.744, .071, .014), (0, .124, .217*side + .011), shell)
    box((.755, .006, .018), (0, .161, .217*side + .011), "chrome")
    x = .248*side
    box((.053, .049, .008), (x, .058, .248), "dark_metal")
    box((.039, .043, .01), (x, .063, .256), "brass")
    cyl(.005, .045, (x, .052, .262), "chrome", (0, 0, 90), 10)
    cyl(.005, .006, (x, .072, .261), "dark_metal", (90, 0, 0), 10)
    cyl(.009, .098, (x, .097, -.241), "brass", (0, 0, 90), 12)
    box((.036, .038, .013), (.096*side, .059, .248), "chrome")
    box((.016, .052, .016), (.096*side, .036, .255), strap, (7, 0, 0))
    cyl(.006, .016, (.096*side, .06, .261), "brass", (90, 0, 0), 12)
    for h in (.145, .43):
        cyl(.006, .006, (.344*side, h, -.202), "brass", (90, 0, 0), 10)
box((.201, .017, .019), (0, .013, .259), strap)
for x in (-.11, .143):
    box((.011, .062, .412), (x, .127, .011), shell)
box((.584, .157, .025), (0, .229, -.189), strap)
for x, h in [(-.165,.36), (.015,.398), (.175,.346)]:
    box((.208, h-.283, .007), (x, (h+.283)/2, -.197+x*.06), "paper")
    box((.092, .005, .002), (x-.037, h-.021, -.193+x*.06), "dark_metal")
for x in (-.263, .263):
    box((.027, .173, .008), (x, .229, -.175), strap)
    cyl(.006,.006,(x, .276, -.17), "brass", (90, 0, 0), 10)
box((.54, .006, .006), (0, .308, -.178), "cardboard")
for x in (-.285, -.19):
    for radius, top, y, height, mat in [
        (.036,.037,.139,.084,"Umber glass"), (.037,.017,.19,.018,"Umber glass"),
        (.017,.017,.204,.014,"Umber glass"), (.022,.022,.22,.022,"dark_metal"),
        (.038,.038,.145,.041,"paper"), (.0385,.0385,.157,.004,strap)]:
        cyl(radius,height,(x,y,-.089),mat,seg=20,r_top=top)
    cyl(.028,.134,(x,.164,.063),"paper",seg=12)
    cyl(.03,.014,(x,.233,.063),shell,seg=12)
box((.207,.008,.319),(.003,.101,.012),strap)
box((.199,.035,.311),(.003,.122,.012),"paper")
box((.207,.008,.32),(.003,.143,.012),strap)
box((.017,.053,.319),(-.093,.122,.012),strap)
box((.098,.004,.046),(-.008,.148,-.07),"cardboard")
box((.014,.06,.324),(.069,.123,.012),"dark_metal")
cyl(.007,.188,(.117,.106,.017),"Pen lacquer",(90,0,0))
cyl(.008,.045,(.117,.107,-.077),"brass",(90,0,0))
for i in range(4):
    z=.158-.097*i
    box((.162,.018,.087),(.245,.106,z),"paper")
    box((.15,.003,.026),(.245,.116,z-.027),"cardboard")
    box((.022,.003,.027),(.245,.118,z-.014),strap)
case.finish(bevel=.002)
bpy.ops.wm.save_as_mainfile(filepath=str(folder / "FieldCase18.blend"), compress=True)
