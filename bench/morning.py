"""Static workshop lighting and two depth targets. No runtime update loop."""
from kit import RGB, node


def morning(gallery=False):
    light = node("Lighting", Technology="ShadowMap", GlobalShadows=True,
                 ClockTime=8.4, GeographicLatitude=32, Brightness=2.45,
                 Ambient=RGB("545970"), OutdoorAmbient=RGB("8996a5"),
                 ColorShift_Top=RGB("ffdba3"), ShadowSoftness=.32,
                 EnvironmentDiffuseScale=.28, EnvironmentSpecularScale=.18)
    light["ValleyMist"] = node("Atmosphere", Density=.365, Offset=.08, Haze=2.05,
                               Glare=.12, Color=RGB("d2e5ea"), Decay=RGB("859cb2"))
    light["RicePaper"] = node("ColorCorrectionEffect", Enabled=True, Contrast=.065,
                              Saturation=-.08, TintColor=RGB("fff8ee"))
    if gallery:
        # Editor view uses the same sunrise as the live cycle at 06:25.
        light["$properties"].update(ClockTime=6.42, Brightness=2.95, Ambient=RGB("725775"),
                                    OutdoorAmbient=RGB("a5959c"), ColorShift_Top=RGB("ffb566"),
                                    EnvironmentSpecularScale=.58)
        light["ValleyMist"]["$properties"].update(Density=.42, Haze=3.7, Glare=.48,
                                                Color=RGB("ffdda5"), Decay=RGB("997996"))
        light["RicePaper"]["$properties"].update(Contrast=.0899, TintColor=RGB("fff0dc"))
    return light
