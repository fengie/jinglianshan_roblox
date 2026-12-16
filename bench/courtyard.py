"""Courtyard studies. Upright editable parts, local display face toward +Z."""
from math import pi, sin, cos

NAMES = "TeaCounter HerbRack RiceChest CeramicStand ScrollDesk BookShelf BellFrame DrumStand StoneSeat IncenseTable LotusBasin ScreenWall BambooGrove RockGarden BannerPole PathBeacon".split()

INK, OAK, CEDAR, LACQUER = "242637", "64372d", "b97947", "ac342b"
BRASS, IVORY, JADE, CELADON = "e5ad54", "fff0cf", "215659", "80bfab"
SLATE, ASH, MOSS, BLOOM = "535369", "a39888", "739047", "eb8172"


def collection(model, part):
    result = {}

    def block(label, x, y, z, w, h, d, color, material="Wood", angle=0):
        part(current, label, (x,y,z), (w,h,d), color, material, angle, solid=label=="Core")

    def start(name, w, h, d, color=OAK, material="Wood"):
        nonlocal current
        current = result[name] = model()
        block("Core", 0,h/2,0, w,h,d, color, material)

    def disc(label, x,y,z, width,height, color, material="Metal"):
        # Two squares form an eight-sided rim with projecting corners.
        for i in range(2):
            block(label+str(i), x,y,z, width,height,width, color,material, i*pi/4)

    def rim(y, w, d, color):
        block("Trim"+str(y), 0,y,0, w,.12,d, color,"Metal")

    def legs(x, y, z):
        for i in (-1,1):
            for j in (-1,1):
                block(f"Leg{i}_{j}", i*x,y/2,j*z, .32,y,.32, OAK)

    current = None
    start("TeaCounter", 5.6,2.5,2.2)
    block("Apron", 0,1.42,1.15, 5.3,1.75,.12, JADE,"Fabric")
    for i in range(-2,3):
        block(f"Fold{i}", i,1.4,1.23, .08,1.7,.06, CELADON,"Fabric")
    rim(.25,5.8,2.4,BRASS)
    block("Counter", 0,2.6,0, 6.3,.2,2.8, CEDAR)
    disc("Kettle", -1.6,3.14,0, 1,.88, INK)
    disc("Lid", -1.6,3.64,0, .8,.12, BRASS)
    block("Spout",-1,3.3,0, .6,.27,.26, INK,"Metal")
    for i in range(3):
        disc(f"Cup{i}", .2+i*.85,2.9,.38, .46,.4, IVORY,"Marble")
        disc(f"Tea{i}", .2+i*.85,3.11,.38, .36,.03, CEDAR)

    for herbs in (True, False):
        start("HerbRack" if herbs else "BookShelf", 5.5,5.6,1.3)
        for row in range(3):
            y = .38 + row*1.75
            block(f"Plank{row}", 0,y,0, 5.9,.18,2.55, CEDAR)
            for i in range(5):
                x = (i-2)*1.02
                prefix = f"R{row}C{i}"
                if herbs:
                    block(prefix+"Box", x,y+.41,1, .94,.64,.67, JADE)
                    block(prefix+"Tag", x,y+.43,1.35, .38,.29,.04, IVORY,"Fabric")
                    for j in (-1,1):
                        block(prefix+f"Sprig{j}", x+.17*j,y+.92,1, .24,.38+.14*((i+j+row)%3),.42,
                              (MOSS,CELADON,JADE)[(i+row)%3],"Grass",j*.55)
                else:
                    h = .9+.19*((i+row)%3)
                    block(prefix+"Volume", x,y+.09+h/2,.91, .86,h,.54,
                          (LACQUER,JADE,INK)[(i+row)%3],"Fabric")
                    block(prefix+"Title", x+.18,y+h-.2,1.2, .21,.46,.04, IVORY)
        block("Crown", 0,5.74,0, 6.1,.28,2.7, INK)
        rim(5.55,5.9,2.5,BRASS)

    start("RiceChest", 4,2.3,2.8,CEDAR)
    for side in (-1,1):
        block(f"Hoop{side}", side*1.42,1.23,0, .21,2.46,2.92, INK,"Metal")
    rim(.16,4.1,2.94,INK)
    block("Lid",0,2.4,0, 4.25,.2,3, OAK)
    block("Clasp",0,2,1.52, .51,.64,.12, BRASS,"Metal")
    disc("GrainBowl",0,2.75,0, 1.3,.5,JADE)
    disc("Rice",0,3.06,0, 1.06,.14,IVORY,"Sand")

    start("CeramicStand", 4.8,1.25,2,INK)
    rim(1.3,5.2,2.4,BRASS)
    for i, color in enumerate((JADE,IVORY,CELADON)):
        h = (1.3,2.2,.85)[i]
        for j,(offset,w,height,c) in enumerate(((0,.8,.18,BRASS),(.18,1.08,h,color),
                                               (.18+h,.56,.44,color),(.62+h,.76,.15,BRASS))):
            disc(f"Vase{i}Band{j}", (i-1)*1.6,1.36+offset+height/2,0,w,height,c,"Marble")

    start("ScrollDesk", 5.4,1.9,2.5)
    legs(2.66,2,1.22)
    block("Top",0,2,0, 6,.22,3, CEDAR)
    block("Paper",0,2.14,0, 3.5,.06,2.3, IVORY,"Fabric")
    for side in (-1,1):
        block(f"Roll{side}",1.8*side,2.27,0,.31,.31,2.7,JADE)
    for i,w in enumerate((1.7,2.3,1.1,1.6)):
        block(f"Ink{i}",w/2-1.32,2.19,i*.35-.65,w,.04,.09,INK)
    block("Seal",1.12,2.2,.64,.42,.06,.42,LACQUER)

    start("BellFrame", 6,.44,2.4,SLATE,"Slate")
    for side in (-1,1):
        block(f"Post{side}",side*2.4,3.25,0,.54,5.7,.58,LACQUER)
        block(f"Shoe{side}",side*2.4,.7,0,.78,.54,.78,BRASS,"Metal")
    block("Beam",0,6,0,6.8,.45,.88,OAK)
    for i in range(3):
        block(f"Tile{i}",0,6.49+i*.46,0,7.6-i*.88,.5,3.6-i*.98,INK if i!=1 else JADE,"Slate")
    for i,(y,w,h) in enumerate(((5.41,.35,.76),(4.85,1.48,.4),(3.74,2,1.84),(2.71,2.5,.24),(2.28,.45,.65))):
        disc(f"Bell{i}",0,y,0,w,h,BRASS if i%2 else "977044")

    start("DrumStand", 3.8,1.32,2.2)
    for i in range(8):
        a = i*pi/4
        block(f"Stave{i}",1.43*sin(a),2.76,1.43*cos(a),1.22,2.9,.17,LACQUER,"Wood",a)
    for y in (1.4,4.12):
        disc(f"Binding{y}",0,y,0,2.63,.19,INK)
    disc("Hide",0,4.29,0,2.49,.16,IVORY,"Fabric")
    for i in range(12):
        block(f"Tack{i}",1.26*sin(i*pi/6),4.4,1.26*cos(i*pi/6),.15,.09,.15,BRASS,"Metal")

    start("StoneSeat", 5,1.3,1.6,SLATE,"Slate")
    block("Seat",0,1.46,0,5.8,.32,2.3,ASH,"Marble")
    for side in (-1,1):
        block(f"Cushion{side}",side*1.35,1.76,0,2.18,.28,1.73,JADE,"Fabric")
        block(f"Side{side}",side*2.7,1.89,0,.38,.54,2.34,SLATE,"Slate")

    start("IncenseTable", 3.8,2.4,2.1,LACQUER)
    rim(.17,4,2.3,INK)
    rim(2.46,4.3,2.5,BRASS)
    disc("Pot",0,2.93,0,1.7,.82,JADE)
    disc("Lip",0,3.39,0,1.94,.13,BRASS)
    disc("Ash",0,3.49,0,1.52,.08,ASH,"Sand")
    for i in (-1,0,1):
        block(f"Stem{i}",i*.31,4.37,0,.07,1.72,.07,CEDAR)
        block(f"Ember{i}",i*.31,5.26,0,.08,.08,.08,BLOOM,"Neon")

    start("LotusBasin", 4.6,1.16,4.6,SLATE,"Slate")
    for i in (-1,1):
        block(f"Edge{i}",0,1.28,i*2.3,5,.36,.4,ASH,"Marble")
        block(f"End{i}",i*2.3,1.28,0,.4,.36,4.2,ASH,"Marble")
    block("Pool",0,1.22,0,4.2,.12,4.2,JADE,"Glass")
    for i in range(3):
        x,z = 1.13*sin(i*2.1),1.13*cos(i*2.1)
        disc(f"Pad{i}",x,1.33,z,1.25,.1,MOSS,"Grass")
        for j in range(5):
            a = j*2*pi/5
            block(f"Petal{i}_{j}",x+.31*sin(a),1.52,z+.31*cos(a),.31,.28,.52,
                  BLOOM if i!=1 else IVORY,"Fabric",a)
        block(f"Center{i}",x,1.65,z,.26,.3,.26,BRASS)

    start("ScreenWall", 6.6,6,.32,IVORY,"Fabric")
    for i in (-1,1):
        block(f"Foot{i}",i*2.9,.22,0,.54,.44,2.44,OAK)
    for i in range(-3,4):
        block(f"Upright{i}",i*1.08,3,0,.14,6,.48,OAK)
    for i in range(5):
        block(f"Cross{i}",0,.28+i*1.36,0,6.78,.14,.49,OAK)
    block("Sill",0,6.12,0,7,.24,.68,INK)
    for i in (-1,1):
        block(f"Panel{i}",0,1.02,i*.26,6.5,1.18,.07,JADE)

    start("BambooGrove", 4.8,.92,2.3,SLATE,"Slate")
    rim(.93,5,2.5,ASH)
    for i,h in enumerate((5,8,6,9,6.5)):
        x,z = (i-2)*.92,(-1)**i*.48
        block(f"Cane{i}",x,1+h/2,z,.31,h,.31,MOSS,"Wood",i*.4)
        for j in range(1,5):
            y = 1+h*j/5
            block(f"Node{i}_{j}",x,y,z,.39,.13,.39,JADE)
            if j>2:
                a = i*1.3+j
                block(f"Leaf{i}_{j}",x+.66*sin(a),y+.1,z+.66*cos(a),.48,.16,1.6,
                      JADE if j==3 else CELADON,"Grass",a)

    start("RockGarden", 5.8,.48,4.8,ASH,"Sand")
    for i,(x,z,h,w) in enumerate(((-1.35,.27,2.2,1.66),(.31,-.7,3.58,1.81),(1.62,.63,1.18,1.34))):
        block(f"Rock{i}",x,.48+h/2,z,w,h,w,SLATE,"Slate",.46*i)
        block(f"Moss{i}",x,.55+h,z,w*.9,.16,w*.86,MOSS,"Grass",.46*i)
    for i in range(3):
        block(f"Rake{i}",0,.51,1.52+i*.29,5.4,.06,.08,IVORY,"Sand")

    start("BannerPole", .48,9,.48,OAK)
    disc("Foot",0,.44,0,1.67,.88,SLATE,"Slate")
    block("Yoke",0,8.44,0,5,.23,.33,BRASS,"Metal")
    for i in (-1,1):
        block(f"Silk{i}",i*1.09,5.64,0,1.87,5.5,.13,LACQUER,"Fabric")
        block(f"Stripe{i}",i*1.85,5.64,.08,.1,5.5,.05,BRASS,"Fabric")
        for j in range(3):
            block(f"Mark{i}_{j}",i*1.04,6-j*.42,.09,1.05-.22*j,.16,.06,IVORY,"Fabric")
    disc("Tip",0,9.22,0,.64,.44,BRASS)

    start("PathBeacon", 1.43,3.5,1.43,SLATE,"Slate")
    for i,(y,w,h,c) in enumerate(((.31,2.1,.62,ASH),(2.98,2,.23,ASH),(3.97,1.48,1.6,IVORY),
                                   (4.92,2.45,.32,INK),(5.24,1.72,.32,JADE),(5.61,.63,.42,BRASS))):
        disc(f"Tier{i}",0,y,0,w,h,c,"Neon" if i==2 else "Slate")
    for i in (-1,1):
        for j in (-1,1):
            block(f"Strut{i}_{j}",i*.78,3.94,j*.78,.15,1.7,.15,INK)

    assert set(result) == set(NAMES)
    return result
