"""Static workshop lighting and two depth targets. No runtime update loop."""
from kit import RGB, node


def morning():
    light = node("Lighting", Technology="ShadowMap", GlobalShadows=True,
                 ClockTime=8.4, GeographicLatitude=32, Brightness=2.45,
                 Ambient=RGB("545970"), OutdoorAmbient=RGB("8996a5"),
                 ColorShift_Top=RGB("ffdba3"), ShadowSoftness=.32,
                 EnvironmentDiffuseScale=.28, EnvironmentSpecularScale=.18)
    light["ValleyMist"] = node("Atmosphere", Density=.365, Offset=.08, Haze=2.05,
                               Glare=.12, Color=RGB("d2e5ea"), Decay=RGB("859cb2"))
    light["RicePaper"] = node("ColorCorrectionEffect", Enabled=True, Contrast=.065,
                              Saturation=-.08, TintColor=RGB("fff8ee"))
    return light
