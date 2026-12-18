"""Courtyard studies. Upright editable parts, local display face toward +Z."""
from math import pi, sin, cos
from design import DEFAULT, layout

NAMES = "TeaCounter HerbRack RiceChest CeramicStand ScrollDesk BookShelf BellFrame DrumStand StoneSeat IncenseTable LotusBasin ScreenWall BambooGrove RockGarden BannerPole PathBeacon DyeVat SilkLoom ThreadTree ClothPress PaperDryer BrushPot SealBench PrintRack FruitCart SteamTower SpiceBins NoodleBar WellHouse WaterTrough RainChain FishDryer Waystone TrailSign PackFrame TravelChest TeaFlask RainCape MapBoard RestBench ShrineRoof OfferingTray VotiveWall BronzeUrn PrayerTree StonePagoda TempleGong RibbonPillar LatticeWall MoonWindow CourtyardDoor CornerPost TileFence RainAwning HouseFront WatchTower RicePaddy TeaBush PersimmonTree Trellis GrainMill StrawStack SeedCart WindBell".split()

INK, OAK, CEDAR, LACQUER = "242637", "64372d", "b97947", "ac342b"
BRASS, IVORY, JADE, CELADON = "e5ad54", "fff0cf", "215659", "80bfab"
SLATE, ASH, MOSS, BLOOM = "535369", "a39888", "739047", "eb8172"


def collection(model, part, seed=DEFAULT):
    result = {}

    def block(label, x, y, z, w, h, d, color, material="Wood", angle=0, *, solid):
        part(current, label, (x,y,z), (w,h,d), color, material, angle, solid=solid)

    def start(name, w, h, d, color=OAK, material="Wood"):
        nonlocal current
        current = result[name] = model()
        block("Core", 0,h/2,0, w,h,d, color, material, solid=True)

    def disc(label, x,y,z, width,height, color, material="Metal", *, solid):
        # Two squares form an eight-sided rim with projecting corners.
        for i in range(2):
            block(label+str(i), x,y,z, width,height,width, color,material, i*pi/4, solid=solid)

    def rim(y, w, d, color):
        block("Trim"+str(y), 0,y,0, w,.12,d, color,"Metal", solid=False)

    def legs(x, y, z):
        for i in (-1,1):
            for j in (-1,1):
                block(f"Leg{i}_{j}", i*x,y/2,j*z, .32,y,.32, OAK, solid=True)

    current = None
    start("TeaCounter", 5.6,2.5,2.2)
    block("Apron", 0,1.42,1.15, 5.3,1.75,.12, JADE,"Fabric", solid=False)
    for i in range(-2,3):
        block(f"Fold{i}", i,1.4,1.23, .08,1.7,.06, CELADON,"Fabric", solid=False)
    rim(.25,5.8,2.4,BRASS)
    block("Counter", 0,2.6,0, 6.3,.2,2.8, CEDAR, solid=True)
    disc("Kettle", -1.6,3.14,0, 1,.88, INK, solid=False)
    disc("Lid", -1.6,3.64,0, .8,.12, BRASS, solid=False)
    block("Spout",-1,3.3,0, .6,.27,.26, INK,"Metal", solid=False)
    for side in (-1,1):
        block(f"Handle{side}",-1.6+side*.48,3.62,0,.1,1.04,.12,BRASS,"Metal", solid=False)
    block("Grip",-1.6,4.14,0,1.1,.16,.18,OAK, solid=False)
    block("Knob",-1.6,3.76,0,.21,.14,.21,JADE,"Marble", solid=False)
    for i,(x,z) in enumerate(layout("TeaCounter",seed)):
        disc(f"Cup{i}", x,2.9,z, .46,.4, IVORY,"Marble", solid=False)
        disc(f"Tea{i}", x,3.11,z, .36,.03, CEDAR, solid=False)

    bindings = layout("BookShelf",seed)
    for herbs in (True, False):
        start("HerbRack" if herbs else "BookShelf", 5.5,5.6,1.3)
        for row in range(3):
            y = .38 + row*1.75
            block(f"Plank{row}", 0,y,0, 5.9,.18,2.55, CEDAR, solid=True)
            for i in range(5):
                x = (i-2)*1.02
                prefix = f"R{row}C{i}"
                if herbs:
                    block(prefix+"Box", x,y+.41,1, .94,.64,.67, JADE, solid=False)
                    block(prefix+"Tag", x,y+.43,1.35, .38,.29,.04, IVORY,"Fabric", solid=False)
                    for j in (-1,1):
                        block(prefix+f"Sprig{j}", x+.17*j,y+.92,1, .24,.38+.14*((i+j+row)%3),.42,
                              (MOSS,CELADON,JADE)[(i+row)%3],"Grass",j*.55, solid=False)
                else:
                    h,cloth = bindings[row][i]
                    block(prefix+"Volume", x,y+.09+h/2,.91, .86,h,.54,
                          (LACQUER,JADE,INK)[cloth],"Fabric", solid=False)
                    block(prefix+"Title", x+.18,y+h-.2,1.2, .21,.46,.04, IVORY, solid=False)
        block("Crown", 0,5.74,0, 6.1,.28,2.7, INK, solid=False)
        rim(5.55,5.9,2.5,BRASS)

    start("RiceChest", 4,2.3,2.8,CEDAR)
    for side in (-1,1):
        block(f"Hoop{side}", side*1.42,1.23,0, .21,2.46,2.92, INK,"Metal", solid=False)
    rim(.16,4.1,2.94,INK)
    block("Lid",0,2.4,0, 4.25,.2,3, OAK, solid=False)
    block("Clasp",0,2,1.52, .51,.64,.12, BRASS,"Metal", solid=False)
    disc("GrainBowl",0,2.75,0, 1.3,.5,JADE, solid=False)
    disc("Rice",0,3.06,0, 1.06,.14,IVORY,"Sand", solid=False)

    start("CeramicStand", 4.8,1.25,2,INK)
    rim(1.3,5.2,2.4,BRASS)
    for i,(h,z) in enumerate(layout("CeramicStand",seed)):
        color = JADE if h>2 else IVORY if i==1 else CELADON
        for j,(offset,w,height,c) in enumerate(((0,.8,.18,BRASS),(.18,1.08,h,color),
                                               (.18+h,.56,.44,color),(.62+h,.76,.15,BRASS))):
            disc(f"Vase{i}Band{j}", (i-1)*1.6,1.36+offset+height/2,z,w,height,c,"Marble", solid=False)

    start("ScrollDesk", 5.4,1.9,2.5)
    legs(2.66,2,1.22)
    block("Top",0,2,0, 6,.22,3, CEDAR, solid=True)
    block("Paper",0,2.14,0, 3.5,.06,2.3, IVORY,"Fabric", solid=False)
    for side in (-1,1):
        block(f"Roll{side}",1.8*side,2.27,0,.31,.31,2.7,JADE, solid=False)
    for i,w in enumerate((1.7,2.3,1.1,1.6)):
        block(f"Ink{i}",w/2-1.32,2.19,i*.35-.65,w,.04,.09,INK, solid=False)
    block("Seal",1.12,2.2,.64,.42,.06,.42,LACQUER, solid=False)

    tool = layout("ScrollDesk",seed)
    block("Stone",tool*2.46,2.18,-.73,.74,.14,.84,SLATE,"Slate", solid=True)
    block("InkWell",tool*2.46,2.26,-.73,.5,.04,.52,INK,"Marble", solid=False)
    block("Brush",tool*2.38,2.18,.49,.12,.14,1.28,OAK, solid=False)
    block("Bristles",tool*2.38,2.18,-.24,.08,.1,.24,INK,"Fabric", solid=False)

    start("BellFrame", 6,.44,2.4,SLATE,"Slate")
    for side in (-1,1):
        block(f"Post{side}",side*2.4,3.25,0,.54,5.7,.58,LACQUER, solid=True)
        block(f"Shoe{side}",side*2.4,.7,0,.78,.54,.78,BRASS,"Metal", solid=True)
    block("Beam",0,6,0,6.8,.45,.88,OAK, solid=True)
    for i in range(3):
        block(f"Tile{i}",0,6.46+i*.46,0,7.6-i*.88,.5,3.6-i*.98,INK if i!=1 else JADE,"Slate", solid=True)
    for i,(y,w,h) in enumerate(((5.41,.35,.76),(4.85,1.48,.4),(3.74,2,1.84),(2.71,2.5,.24),(2.28,.45,.65))):
        disc(f"Bell{i}",0,y,0,w,h,BRASS if i%2 else "977044", solid=True)

    start("DrumStand", 3.8,1.32,2.2)
    for i in range(8):
        a = i*pi/4
        block(f"Stave{i}",1.43*sin(a),2.76,1.43*cos(a),1.22,2.9,.17,LACQUER,"Wood",a, solid=True)
    for y in (1.4,4.12):
        disc(f"Binding{y}",0,y,0,2.63,.19,INK, solid=False)
    disc("Hide",0,4.29,0,2.49,.16,IVORY,"Fabric", solid=True)
    for i in range(12):
        block(f"Tack{i}",1.26*sin(i*pi/6),4.4,1.26*cos(i*pi/6),.15,.09,.15,BRASS,"Metal", solid=False)

    start("StoneSeat", 5,1.3,1.6,SLATE,"Slate")
    block("Seat",0,1.46,0,5.8,.32,2.3,ASH,"Marble", solid=True)
    for side in (-1,1):
        block(f"Cushion{side}",side*1.35,1.76,0,2.18,.28,1.73,JADE,"Fabric", solid=False)
        block(f"Side{side}",side*2.7,1.89,0,.38,.54,2.34,SLATE,"Slate", solid=True)

    start("IncenseTable", 3.8,2.4,2.1,LACQUER)
    rim(.17,4,2.3,INK)
    rim(2.46,4.3,2.5,BRASS)
    disc("Pot",0,2.93,0,1.7,.82,JADE, solid=True)
    disc("Lip",0,3.39,0,1.94,.13,BRASS, solid=False)
    disc("Ash",0,3.49,0,1.52,.08,ASH,"Sand", solid=False)
    for i in (-1,0,1):
        block(f"Stem{i}",i*.31,4.37,0,.07,1.72,.07,CEDAR, solid=False)
        block(f"Ember{i}",i*.31,5.26,0,.08,.08,.08,BLOOM,"Neon", solid=False)

    start("LotusBasin", 4.6,1.16,4.6,SLATE,"Slate")
    for i in (-1,1):
        block(f"Edge{i}",0,1.28,i*2.3,5,.36,.4,ASH,"Marble", solid=True)
        block(f"End{i}",i*2.3,1.28,0,.4,.36,4.2,ASH,"Marble", solid=True)
    block("Pool",0,1.22,0,4.2,.12,4.2,JADE,"Glass", solid=False)
    for i in range(3):
        x,z = 1.13*sin(i*2.1),1.13*cos(i*2.1)
        disc(f"Pad{i}",x,1.33,z,1.25,.1,MOSS,"Grass", solid=False)
        for j in range(5):
            a = j*2*pi/5
            block(f"Petal{i}_{j}",x+.31*sin(a),1.52,z+.31*cos(a),.31,.28,.52,
                  BLOOM if i!=1 else IVORY,"Fabric",a, solid=False)
        block(f"Center{i}",x,1.65,z,.26,.3,.26,BRASS, solid=False)

    start("ScreenWall", 6.6,6,.32,IVORY,"Fabric")
    for i in (-1,1):
        block(f"Foot{i}",i*2.9,.22,0,.54,.44,2.44,OAK, solid=True)
    for i in range(-3,4):
        block(f"Upright{i}",i*1.08,3,0,.14,5.88,.48,OAK, solid=False)
    for i in range(5):
        block(f"Cross{i}",0,.28+i*1.36,0,6.78,.14,.49,OAK, solid=False)
    block("Sill",0,6.12,0,7,.24,.68,INK, solid=True)
    for i in (-1,1):
        block(f"Panel{i}",0,1.02,i*.26,6.5,1.18,.07,JADE, solid=False)

    start("BambooGrove", 4.8,.92,2.3,SLATE,"Slate")
    rim(.96,5,2.5,ASH)
    for i,h in enumerate((5,8,6,9,6.5)):
        x,z = (i-2)*.92,(-1)**i*.48
        block(f"Cane{i}",x,1+h/2,z,.31,h,.31,MOSS,"Wood",i*.4, solid=True)
        for j in range(1,5):
            y = 1+h*j/5
            block(f"Node{i}_{j}",x,y,z,.39,.13,.39,JADE, solid=False)
            if j>2:
                a = i*1.3+j
                block(f"Leaf{i}_{j}",x+.66*sin(a),y+.1,z+.66*cos(a),.48,.16,1.6,
                      JADE if j==3 else CELADON,"Grass",a, solid=False)

    start("RockGarden", 5.8,.48,4.8,ASH,"Sand")
    for i,(x,z,h,w) in enumerate(((-1.35,.27,2.2,1.66),(.31,-.7,3.58,1.81),(1.62,.63,1.18,1.34))):
        block(f"Rock{i}",x,.48+h/2,z,w,h,w,SLATE,"Slate",.46*i, solid=True)
        block(f"Moss{i}",x,.55+h,z,w*.9,.16,w*.86,MOSS,"Grass",.46*i, solid=False)
    for i in range(3):
        block(f"Rake{i}",0,.51,1.52+i*.29,5.4,.06,.08,IVORY,"Sand", solid=False)

    start("BannerPole", .48,9,.48,OAK)
    disc("Foot",0,.44,0,1.67,.88,SLATE,"Slate", solid=True)
    block("Yoke",0,8.44,0,5,.23,.33,BRASS,"Metal", solid=False)
    for i in (-1,1):
        block(f"Silk{i}",i*1.09,5.64,0,1.87,5.5,.13,LACQUER,"Fabric", solid=False)
        block(f"Stripe{i}",i*1.85,5.64,.08,.1,5.4,.05,BRASS,"Fabric", solid=False)
        for j in range(3):
            block(f"Mark{i}_{j}",i*1.04,6-j*.42,.09,1.05-.22*j,.16,.06,IVORY,"Fabric", solid=False)
    disc("Tip",0,9.22,0,.64,.44,BRASS, solid=False)

    start("PathBeacon", 1.43,3.5,1.43,SLATE,"Slate")
    for i,(y,w,h,c) in enumerate(((.31,2.1,.62,ASH),(2.98,2,.23,ASH),(3.97,1.48,1.6,IVORY),
                                   (4.92,2.45,.32,INK),(5.24,1.72,.32,JADE),(5.61,.63,.42,BRASS))):
        disc(f"Tier{i}",0,y,0,w,h,c,"Neon" if i==2 else "Slate", solid=True)
    for i in (-1,1):
        for j in (-1,1):
            block(f"Strut{i}_{j}",i*.78,3.94,j*.78,.15,1.7,.15,INK, solid=False)

    # Outer west terrace. Textile and paper workshops.
    def posts(x, height, z=0):
        for side in (-1,1):
            block(f"Post{side}", side*x,height/2,z, .28,height,.34, OAK, solid=True)
            block(f"Cap{side}", side*x,height,z, .38,.18,.44, BRASS,"Metal", solid=False)

    def worktop():
        block("Top",0,2.4,0, 6,.24,3, CEDAR, solid=True)
        rim(.28,5.4,2.58,INK)

    start("DyeVat", 3.8,2.7,3.8,CEDAR)
    for i in range(12):
        a = i*pi/6
        block(f"Stave{i}",2.48*sin(a),1.5,2.48*cos(a),1.25,3,.25,OAK if i%2 else CEDAR,"Wood",a, solid=True)
    disc("Indigo",0,2.74,0,3.55,.12,"4654a3","Marble", solid=False)
    for i in (-1,1):
        block(f"Handle{i}",i*2.75,2.3,0,.6,.37,1.16,BRASS,"Metal", solid=False)
    block("Silk",0,2,2.69,1.6,2.2,.12,"788ce8","Fabric", solid=False)
    block("Lip",0,3.06,2.25,1.6,.12,1,"788ce8","Fabric", solid=False)

    start("SilkLoom",5.6,1,2.6)
    posts(2.64,6)
    for i,y in enumerate((1.4,3.5,5.68)):
        block(f"Beam{i}",0,y,0,6,.32,.44,CEDAR, solid=True)
    for i in range(17):
        block(f"Warp{i}",(i-8)*.27,4.6,0,.055,2.2,.05,IVORY,"Fabric", solid=False)
    block("Brocade",0,2.4,.25,4.56,2.2,.11,JADE,"Fabric", solid=False)
    for i in range(5):
        block(f"Band{i}",0,1.55+i*.4,.32,4.46,.08,.04,BRASS,"Fabric", solid=False)

    start("ThreadTree", 2.1,5.8,1.4,JADE)
    rim(.2,4.1,2.4,BRASS)
    for row,color in enumerate((BLOOM,IVORY,BRASS,CELADON)):
        y = 1+1.36*row
        block(f"Shelf{row}",0,y-.45,0,5,.17,1.5,OAK, solid=True)
        for side in (-1,1):
            disc(f"Bobbin{row}_{side}",side*1.78,y+.1,0,.92,.96,color,"Fabric", solid=False)
            disc(f"Axle{row}_{side}",side*1.78,y+.67,0,.3,.24,CEDAR, solid=False)

    start("ClothPress",5.3,2.3,2.5)
    worktop()
    posts(2.62,5.75)
    block("Arch",0,5.45,0,5.64,.36,1,CEDAR, solid=True)
    for i,color in enumerate((BLOOM,IVORY,JADE)):
        block(f"Fold{i}",0,2.67+.3*i,0,3.84,.3,2.46,color,"Fabric", solid=False)
    block("Plate",0,3.62,0,4.42,.4,2.58,INK, solid=False)
    disc("Screw",0,5,0,.56,2.4,BRASS, solid=False)
    block("Bar",0,6.2,0,3.8,.22,.26,OAK,"Wood",.36, solid=False)

    start("PaperDryer",5.7,1,1.74)
    posts(2.74,6.3)
    for row in range(2):
        y = 3.5+row*2.5
        block(f"Rail{row}",0,y,0,5.56,.14,.24,CEDAR, solid=True)
        for col in range(3):
            x = (col-1)*1.66
            block(f"Page{row}_{col}",x,y-1,.12,1.46,2,.06,IVORY,"Fabric", solid=False)
            block(f"Clip{row}_{col}",x,y,.2,.22,.38,.18,LACQUER, solid=False)
            block(f"Stamp{row}_{col}",x+.43,y-1.68,.17,.29,.29,.05,LACQUER, solid=False)

    start("BrushPot",2.5,2.94,2.5,JADE,"Marble")
    for y in (.26,2.84):
        rim(y,2.74,2.74,BRASS)
    for i in range(5):
        a = i*2*pi/5
        x,z,h = .86*sin(a),.86*cos(a),2.5+(i%3)*.65
        disc(f"Shaft{i}",x,2.94+h/2,z,.24,h,CEDAR,"Wood", solid=False)
        disc(f"Ferrule{i}",x,2.99+h,z,.36,.36,BRASS, solid=False)
        disc(f"Bristle{i}",x,3.58+h,z,.48,.86,IVORY,"Fabric", solid=False)
        disc(f"Ink{i}",x,4.14+h,z,.26,.26,INK, solid=False)

    start("SealBench",5.3,2.3,2.5,JADE)
    worktop()
    block("Sheet",-.9,2.56,0,2.9,.08,2.2,IVORY,"Fabric",-.13, solid=False)
    for i in range(3):
        block(f"Imprint{i}",-1.6+i*.7,2.62,.43,.46,.04,.46,LACQUER,"Fabric",-.13, solid=False)
    block("Pad",1.72,2.67,0,1.64,.3,1.64,INK, solid=False)
    block("Paste",1.72,2.84,0,1.42,.08,1.42,LACQUER, solid=False)
    block("Seal",1.72,3.24,0,.86,.76,.86,ASH,"Marble", solid=False)
    disc("Grip",1.72,3.86,0,.5,.5,BRASS, solid=False)

    start("PrintRack",5.6,4.5,1.6,INK)
    for row in range(4):
        for col in range(6):
            x,y = (col-2.5)*.9,.64+row*1.08
            key = f"Type{row}_{col}"
            block(key,x,y,.94,.8,.93,.36,CEDAR, solid=False)
            block(key+"Line",x,y,1.14,.48,.09,.07,INK, solid=False)
            block(key+"Stem",x+.12*(col%3-1),y,1.14,.09,.4+row*.09,.07,INK, solid=False)
    block("Roof",0,4.65,0,6.2,.3,2.8,LACQUER, solid=True)

    # Outer east terrace. Food preparation and water.
    start("FruitCart",5.3,2.3,2.5)
    worktop()
    for side in (-1,1):
        block(f"Axle{side}",side*1.74,1.1,1.3,.48,.48,.6,BRASS,"Metal", solid=False)
        block(f"Wheel{side}",side*1.74,1.1,1.54,2.2,2.2,.32,INK, solid=True)
        block(f"Hub{side}",side*1.74,1.1,1.75,.57,.57,.14,BRASS,"Metal", solid=False)
    for i,color in enumerate((BLOOM,"f59732",MOSS)):
        for j in range(5):
            x,z = j-2,i-1
            disc(f"Fruit{i}_{j}",x,2.91,z,.74,.78,color,"Marble", solid=False)
            block(f"Leaf{i}_{j}",x+.13,3.35,z,.42,.12,.21,JADE,"Grass",j*.6, solid=False)

    start("SteamTower",3.2,2.3,3.2,SLATE,"Slate")
    block("Hearth",0,1.12,1.62,1.97,1.58,.1,INK, solid=True)
    for i in range(3):
        block(f"Coal{i}",(i-1)*.46,.7,1.7,.38,.35+i*.2,.14,"ff8742","Neon", solid=False)
    for i in range(4):
        disc(f"Basket{i}",0,2.81+i,0,3.44,1.04,CEDAR,"Wood", solid=True)
        disc(f"Rim{i}",0,3.24+i,0,3.58,.15,OAK,"Wood", solid=False)
    disc("Lid",0,6.44,0,3.16,.27,IVORY,"Wood", solid=False)
    disc("Handle",0,6.76,0,.76,.38,INK, solid=False)

    start("SpiceBins",5.3,2.3,2.5,INK)
    worktop()
    for i,color in enumerate((LACQUER,BRASS,MOSS)):
        x = (i-1)*1.82
        block(f"Box{i}",x,2.94,0,1.68,.84,2.58,JADE, solid=False)
        block(f"Spice{i}",x,3.39,0,1.52,.12,2.41,color,"Grass", solid=False)
        block(f"Mound{i}",x,3.55,0,1.1,.22,1.7,color,"Grass", solid=False)
        block(f"Scoop{i}",x,3.91,-.4,.17,.85,.22,IVORY, solid=False)
        block(f"Card{i}",x,2.94,1.31,.8,.46,.06,IVORY, solid=False)

    start("NoodleBar",5.3,2.3,2.5,LACQUER)
    worktop()
    posts(2.66,6.4,-1)
    block("Canopy",0,6.28,0,6.52,.28,3.5,INK, solid=True)
    for i in range(5):
        x = (i-2)*1.22
        block(f"Curtain{i}",x,5.46,1.46,1.14,1.52,.1,JADE,"Fabric", solid=False)
        block(f"Stripe{i}",x,4.92,1.52,1.04,.13,.04,IVORY,"Fabric", solid=False)
    for i in (-1,0,1):
        disc(f"Bowl{i}",i*1.64,2.88,0,1.12,.72,IVORY,"Marble", solid=False)
        disc(f"Soup{i}",i*1.64,3.25,0,.93,.04,BRASS, solid=False)
        for j in (-1,1):
            block(f"Stick{i}_{j}",i*1.64,3.28,.13*j,1.46,.08,.08,OAK,"Wood",.32, solid=False)

    start("WellHouse",4.3,2.42,4.3,SLATE,"Slate")
    posts(2.4,7.3)
    disc("Water",0,2.45,0,2.92,.07,JADE,"Marble", solid=False)
    for i in range(12):
        a = i*pi/6
        block(f"Stone{i}",2.26*sin(a),2.65,2.26*cos(a),1.12,.5,.58,ASH,"Slate",a, solid=True)
    block("Axle",0,5.94,0,5.84,.31,.38,CEDAR, solid=False)
    block("Line",0,4.97,0,.09,1.96,.09,IVORY,"Fabric", solid=False)
    disc("Bucket",0,3.64,0,1,.98,CEDAR,"Wood", solid=False)
    for i in range(3):
        block(f"Roof{i}",0,7.32+.4*i,0,6.8,.4,5.4-1.66*i,INK if i!=1 else JADE, solid=True)

    start("WaterTrough",6,1.72,2.94,ASH,"Slate")
    block("Pool",0,1.75,0,5.5,.14,2.44,CELADON,"Marble", solid=False)
    for side in (-1,1):
        block(f"Edge{side}",0,1.86,side*1.35,6.1,.3,.28,SLATE,"Slate", solid=True)
        block(f"End{side}",side*2.87,1.86,0,.36,.3,2.48,SLATE,"Slate", solid=True)
    block("Reed",-2.24,2.76,0,.48,2.04,.48,MOSS, solid=False)
    block("Spout",-1.55,3.62,0,1.8,.36,.4,MOSS, solid=False)
    block("Stream",-.76,2.62,0,.16,1.64,.17,CELADON,"Marble", solid=False)

    start("RainChain",3.1,1.04,3.1,INK,"Slate")
    disc("Basin",0,1.06,0,2.35,.08,CELADON,"Marble", solid=True)
    block("Post",0,4.6,-1.28,.39,7.2,.39,OAK, solid=True)
    block("Eave",0,8.2,0,3.66,.34,3.56,JADE, solid=False)
    block("Chain",0,4.57,.42,.09,7,.09,BRASS,"Metal", solid=False)
    for i in range(6):
        disc(f"Bell{i}",0,1.8+i,.42,.66,.56,BRASS, solid=False)
        disc(f"Lip{i}",0,2.09+i,.42,.94,.11,CEDAR, solid=False)

    start("FishDryer",5.76,.84,1.88,SLATE,"Slate")
    posts(2.68,5.7)
    block("Rail",0,5.34,0,6,.28,.44,CEDAR, solid=True)
    for i in range(5):
        x = (i-2)*1.02
        y = 3.14+.38*(i%2)
        block(f"Twine{i}",x,(y+6.34)/2,0,.07,4.34-y,.07,IVORY,"Fabric", solid=False)
        block(f"Catch{i}",x,y,0,.69,2,.44,CELADON if i%2 else ASH,"Metal", solid=False)
        block(f"Eye{i}",x+.14,y+.65,.24,.13,.13,.07,INK, solid=False)
        for side in (-1,1):
            block(f"Fin{i}_{side}",x+side*.23,y-1.23,0,.36,.6,.26,JADE, solid=False)

    # Road. Brass route marks and jade travel gear.
    start("Waystone",3,.65,2,SLATE,"Slate")
    block("Tablet",0,2.4,0,2.36,3.6,1.34,ASH,"Slate", solid=True)
    block("Crown",0,4.36,0,2.7,.36,1.6,SLATE,"Slate", solid=False)
    for i,w in enumerate((1.25,.65,1)):
        block(f"Mark{i}",0,3.36-.65*i,.71,w,.22,.12,BRASS,"Metal", solid=False)
    block("Moss",-.86,.77,.69,1.1,.29,.45,MOSS,"Grass", solid=False)

    start("TrailSign",1.8,.54,1.8,SLATE,"Slate")
    block("Pole",0,3.36,0,.45,5.9,.45,OAK, solid=True)
    disc("Finial",0,6.4,0,.55,.4,BRASS, solid=False)
    for i,s in enumerate((-1,1)):
        y = 5.35-1.45*i
        block(f"Board{i}",s*.6,y,.3,4.5,1,.36,JADE if i else LACQUER, solid=True)
        for j in (-1,0,1):
            block(f"Step{i}_{j}",s*(2.4-.34*abs(j)),y+.27*j,.52,.36,.25,.1,IVORY, solid=True)

    start("PackFrame",2.65,2.9,1.65,CEDAR)
    posts(1.37,4,-.65)
    for i in range(4):
        block(f"Weave{i}",0,.36+.66*i,0,2.8,.26,1.8,OAK, solid=False)
    block("Blanket",0,3.28,0,3.65,.8,1.48,JADE,"Fabric", solid=False)
    for s in (-1,1):
        block(f"Strap{s}",s*.92,1.92,0,.18,3.84,1.94,IVORY,"Fabric", solid=False)

    start("TravelChest",4.6,2.1,2.7,LACQUER)
    block("Lid",0,2.37,0,4.78,.54,2.86,OAK, solid=False)
    rim(2.13,4.85,2.91,BRASS)
    for s in (-1,1):
        block(f"Brace{s}",1.68*s,1.36,0,.28,2.72,2.94,INK,"Metal", solid=False)
    block("Clasp",0,1.94,1.5,.74,.91,.18,BRASS,"Metal", solid=False)
    block("Lock",0,1.86,1.61,.16,.3,.07,INK, solid=False)

    start("TeaFlask",1.6,.4,1.6,OAK)
    for i,(y,w,h,color) in enumerate(((1.28,1.7,1.76,JADE),(2.23,1.1,.25,BRASS),
                                      (2.94,1.34,1.2,CELADON),(3.73,.68,.42,OAK))):
        disc(f"Gourd{i}",0,y,0,w,h,color,"SmoothPlastic", solid=True)
    block("Cord",1.31,1.6,0,.1,2,.14,LACQUER,"Fabric", solid=False)
    block("Knot",.94,2.5,0,.86,.16,.14,LACQUER,"Fabric", solid=False)
    block("Tassel",1.31,.58,0,.34,.65,.34,BRASS,"Fabric", solid=False)

    start("RainCape",3.6,.38,1.86,OAK)
    block("Hanger",0,2.83,-.4,.32,5,.38,OAK, solid=False)
    for i in range(5):
        block(f"Reed{i}",0,1.43+i*.68,0,4.5-i*.56,.78,1.65-i*.18,
              BRASS if i%2 else CEDAR,"Fabric", solid=False)
    block("Sash",0,3.04,.15,3.54,.27,1.4,JADE,"Fabric", solid=False)
    disc("Hat",0,4.85,-.18,2.14,.22,CEDAR,"Wood", solid=False)
    disc("Top",0,5.15,-.18,1.15,.4,BRASS,"Wood", solid=False)

    start("MapBoard",5.7,.52,1.64,SLATE,"Slate")
    posts(2.57,5.78)
    block("Frame",0,3.54,0,5.16,3.55,.26,OAK, solid=True)
    block("Chart",0,3.54,.18,4.68,3.1,.14,IVORY,"Fabric", solid=False)
    for i,x in enumerate((-1.6,-.82,-.82,.12,.12,1,1.67)):
        block(f"Route{i}",x,2.48+.34*i,.29,.85,.36,.11,JADE, solid=False)
    for s in (-1,1):
        block(f"Pin{s}",1.64*s,3.5+s,.38,.44,.44,.18,LACQUER, solid=False)

    start("RestBench",5.96,1.48,1.85,OAK)
    for i in range(3):
        block(f"Seat{i}",0,1.6,(i-1)*.72,6.5,.27,.66,CEDAR, solid=True)
    posts(2.74,3.3,-.92)
    block("Back",0,2.7,-.92,6.3,.8,.28,JADE, solid=True)
    block("Inset",0,2.7,-.75,2,.12,.12,BRASS, solid=False)

    # Shrine. Layered roofs, bells and cloth tied to lacquered wood.
    def roof(tag,y,width):
        for i in range(3):
            block(f"{tag}Tile{i}",0,y+.32*i,0,width-i*1.2,.35,width*.64-i*.72,JADE if i else SLATE,"Slate", solid=False)
        for s in (-1,1):
            block(f"{tag}Tip{s}",s*(width/2-.28),y+.28,0,.46,.46,width*.64-.1,BRASS,"Metal", solid=False)

    start("ShrineRoof",5.25,.84,3.9,SLATE,"Slate")
    for s in (-1,1):
        for t in (-1,1):
            block(f"Column{s}_{t}",s*2,3.05,t*1.43,.48,4.45,.48,LACQUER, solid=True)
    block("Altar",0,1.63,0,3.46,1.58,2.32,OAK, solid=True)
    block("Lintel",0,5.12,0,5.86,.56,3.86,LACQUER, solid=True)
    roof("Eave",5.54,7.32)
    disc("Light",0,3.01,0,.88,1.2,BRASS,"Neon", solid=False)

    start("OfferingTray",3.65,.65,2.4,OAK)
    rim(.70,4.24,2.9,LACQUER)
    for i in range(3):
        for j in range(2):
            disc(f"Fruit{i}_{j}",(i-1)*1.23,1.21,j-.5,.78,.94,
                 (BRASS,BLOOM,MOSS)[(i+j)%3],"SmoothPlastic", solid=False)
    disc("Pear",0,1.98,0,.82,.76,CELADON,"SmoothPlastic", solid=False)

    start("VotiveWall",6.1,.62,1.68,SLATE,"Slate")
    posts(2.84,5.4)
    for j in range(3):
        y=1.95+1.47*j
        block(f"Beam{j}",0,y,0,5.76,.22,.33,LACQUER, solid=True)
        for i in range(5):
            x=(i-2)*1.03
            block(f"Tie{i}_{j}",x,y-.25,0,.1,.6,.1,BRASS,"Fabric", solid=False)
            block(f"Plaque{i}_{j}",x,y-.79,0,.76,.88,.18,CEDAR if (i+j)%2 else IVORY, solid=False)
            block(f"Seal{i}_{j}",x,y-.81,.12,.25,.3,.1,LACQUER, solid=False)

    start("BronzeUrn",2.35,.64,2.35,SLATE,"Slate")
    for i,(y,w,h) in enumerate(((1,1.6,.8),(2.23,2.66,1.66),(3.3,2,.5),(3.73,2.96,.36))):
        disc(f"Band{i}",0,y,0,w,h,BRASS if i%2 else JADE, solid=True)
    for s in (-1,1):
        block(f"Handle{s}",s*1.86,2.89,0,.48,1.71,.6,BRASS,"Metal", solid=False)
        block(f"Link{s}",s*1.6,2.28,0,1.04,.35,.6,BRASS,"Metal", solid=False)

    start("PrayerTree",2.36,.83,2.36,SLATE,"Slate")
    block("Trunk",0,3.88,0,.77,6.25,.74,OAK, solid=True)
    for i in range(6):
        a=i*pi/3
        x,z=cos(a),-sin(a)
        y=4.6+.65*i
        block(f"Bough{i}",1.27*x,y,1.27*z,2.88,.36,.42,OAK,"Wood",a, solid=False)
        block(f"Leaves{i}",2*x,y+.46,2*z,2.5,.82,1.54,MOSS if i%2 else JADE,"Grass",a, solid=False)
        block(f"Wish{i}",2.41*x,y-1,2.41*z,.4,2,.17,LACQUER if i%2 else BRASS,"Fabric",a, solid=False)

    start("StonePagoda",3.94,.82,3.94,SLATE,"Slate")
    for i in range(3):
        y=.82+2.81*i
        block(f"Tower{i}",0,y+.94,0,3.28-.5*i,1.9,2.36-.42*i,ASH,"Slate", solid=True)
        block(f"Window{i}",0,y+.92,1.18-.21*i,.83,1.14,.14,INK, solid=False)
        roof(f"Tier{i}",y+2,5.86-.74*i)
    disc("Spire",0,9.84,0,.67,1.4,BRASS, solid=False)

    start("TempleGong",6.34,.54,2.06,SLATE,"Slate")
    posts(2.88,6.52)
    block("Top",0,6.34,0,6.55,.46,.56,LACQUER, solid=True)
    for s in (-1,1):
        block(f"Cord{s}",s,5.62,0,.16,1.52,.16,JADE,"Fabric", solid=False)
    for i,w in enumerate((2.52,3.76,4.32,4.58,4.32,3.76,2.52)):
        block(f"Plate{i}",0,3.36+.61*(i-3),0,w,.61,.36,BRASS,"Metal", solid=False)
    block("Boss",0,3.36,.25,1.34,1.34,.4,OAK,"Metal", solid=False)

    start("RibbonPillar",2.52,.81,2.52,SLATE,"Slate")
    block("Shaft",0,4.36,0,1.18,7.14,1.18,LACQUER, solid=True)
    disc("Collar",0,7.72,0,1.5,.39,BRASS, solid=False)
    roof("Crown",8.06,4.2)
    for i in range(4):
        a=i*pi/2
        x,z=cos(a),-sin(a)
        block(f"Bar{i}",x,6.9,z,2.28,.18,.28,OAK,"Wood",a, solid=False)
        block(f"Silk{i}",1.94*x,5.1,1.94*z,.15,3.58,.82,JADE if i%2 else BLOOM,"Fabric",a, solid=False)
        block(f"Hem{i}",1.94*x,3.32,1.94*z,.19,.19,.86,BRASS,"Metal",a, solid=False)

    # Village facades face +Z. Their solid cores are scenery, never door triggers.
    def posts(tag, x, low, high, z, width=.36):
        for side in (-1,1):
            block(f"{tag}{side}",side*x,(low+high)/2,z,width,high-low,width,OAK, solid=False)

    def lattice(tag, x, y, z, width, height):
        block(tag+"Paper",x,y,z,width,height,.1,IVORY,"Fabric", solid=False)
        for i in range(-2,3):
            block(f"{tag}Bar{i}",x+width*i/5,y,z+.08,.09,height-.1,.09,JADE, solid=False)
        for i in (-1,1):
            block(f"{tag}Rail{i}",x,y+i*height*.32,z+.09,width-.1,.09,.1,JADE, solid=False)

    start("LatticeWall",6.8,5.2,.68,ASH,"Slate")
    posts("Pillar",3.26,0,5.6,.38)
    lattice("Light",0,3,.38,5.9,3)
    block("Sill",0,1.45,.48,6,.25,.68,OAK, solid=True)
    block("Eave",0,5.37,0,7.65,.4,1.85,JADE,"Slate", solid=False)
    block("Ridge",0,5.7,0,7.5,.3,.55,SLATE,"Slate", solid=True)

    start("MoonWindow",6.4,6,.7,IVORY,"Marble")
    block("Sky",0,3,.39,3.5,3.5,.1,JADE, solid=False)
    for i in range(11):
        y=(i-5)*.4
        half=(4.84-y*y)**.5
        block(f"Pane{i}",0,3+y,.48,2*half,.41,.14,CELADON,"Glass", solid=False)
        for side in (-1,1):
            block(f"Arc{i}_{side}",side*half,3+y,.52,.26,.42,.3,OAK, solid=False)
    for side in (-1,1):
        block(f"ArcCap{side}",0,3+side*2.2,.52,2,.22,.3,OAK, solid=False)
    block("Cap",0,6.12,0,7.15,.3,1.5,SLATE,"Slate", solid=False)

    start("CourtyardDoor",5.6,6.2,.8,LACQUER)
    posts("Frame",2.84,0,6.6,.3,.52)
    for i in range(-3,4):
        block(f"Seam{i}",i*.73,3.1,.41,.06,6.08,.06,OAK, solid=False)
        for j in (1,3,5):
            block(f"Stud{i}_{j}",i*.73,j,.49,.16,.16,.18,BRASS,"Metal", solid=False)
    for side in (-1,1):
        block(f"Pull{side}",side*.4,2.7,.62,.16,.85,.48,INK,"Metal", solid=False)
    roof("Door",6.6,7.4)

    start("CornerPost",1.8,1.2,1.8,SLATE,"Slate")
    block("Column",0,4.1,0,1.04,5.84,1.04,LACQUER, solid=True)
    for i,y in enumerate((1.26,1.7,6.48,6.94)):
        disc(f"Binding{i}",0,y,0,1.31,.22,BRASS, solid=False)
    for i in range(3):
        block(f"Bracket{i}",0,7.19+i*.28,0,2.4+i,.32,.8,JADE,"Wood",i*pi/2, solid=False)

    start("TileFence",7,1.5,.9,SLATE,"Slate")
    posts("End",3.31,0,3.55,0,.52)
    for i in range(-5,6):
        block(f"Picket{i}",i*.54,2.24,0,.26,1.6,.3,OAK, solid=True)
    block("Rail",0,3.05,0,7.3,.3,.6,LACQUER, solid=True)
    for i in range(-7,8):
        block(f"Tile{i}",i*.5,3.37,0,.48,.4,1.55,JADE if i%2 else SLATE,"Slate", solid=True)

    start("RainAwning",5.5,.42,2.2,SLATE,"Slate")
    posts("Frame",2.49,.4,5.39,0)
    block("Beam",0,5.35,0,6.4,.4,.48,CEDAR, solid=True)
    for i in range(-4,5):
        color=IVORY if i%2 else LACQUER
        block(f"Canvas{i}",i*.78,5.61,0,.78,.19,4.7,color,"Fabric", solid=False)
        block(f"Fringe{i}",i*.78,5.24,2.31,.78,.65,.12,color,"Fabric", solid=False)
    block("Bench",0,1.46,0,5.2,.32,1.15,CEDAR, solid=True)

    start("HouseFront",6.4,5.9,3.8,IVORY,"Marble")
    posts("Corner",3.12,0,6,1.9)
    block("Door",0,2.2,1.98,2,4.4,.22,OAK, solid=True)
    for side in (-1,1):
        lattice(f"Panel{side}",side*2,3,1.94,1.52,2.3)
    block("Step",0,.2,2.46,3.4,.4,1.35,ASH,"Slate", solid=True)
    roof("House",6,7.9)

    start("WatchTower",4.4,4.7,4.4,SLATE,"Slate")
    for i in range(5):
        block(f"Course{i}",0,.55+i*.92,0,4.55,.1,4.55,ASH,"Slate", solid=True)
    block("Deck",0,4.94,0,6,.5,6,OAK, solid=True)
    for side in (-1,1):
        posts(f"Pier{side}",2.34,5.15,9,side*2.34,.52)
        block(f"Guard{side}",0,6,side*2.34,5.6,.3,.3,LACQUER, solid=True)
        block(f"Side{side}",side*2.34,6,0,.3,.3,5.6,LACQUER, solid=True)
    block("Lamp",0,8.26,0,1,1.5,1,"ffb95b","Neon", solid=False)
    roof("Lookout",9,7.6)
    disc("Finial",0,10.14,0,.62,.78,BRASS, solid=False)

    start("RicePaddy",6.8,.32,5.8,OAK)
    block("Pool",0,.33,0,6.3,.16,5.3,CELADON,"Glass", solid=False)
    for i in range(-2,3):
        for j in range(-2,3):
            block(f"Rice{i}_{j}",i*1.21,.86,j, .27,1+.1*((i+j)%3),.48,MOSS,"Grass",i*j*.51, solid=False)
            block(f"Ear{i}_{j}",i*1.21,1.42,j,.48,.22,.26,BRASS,"Grass", solid=False)

    start("TeaBush",5.8,.64,3.8,OAK)
    for side in (-1,1):
        for i in range(-1,2):
            x,z=i*1.85,side*.9
            block(f"Stem{i}_{side}",x,1,z,.35,1,.35,CEDAR, solid=False)
            block(f"Leaf{i}_{side}",x,1.78,z,2.1,1.25,1.85,JADE,"Grass",i*.22, solid=False)
            block(f"Bud{i}_{side}",x,2.53,z,1.64,.48,1.35,MOSS,"Grass",-side*.26, solid=False)

    start("PersimmonTree",1.3,5.5,1.3,OAK)
    for i in range(5):
        a=i*2*pi/5
        x,z=cos(a),-sin(a)
        y=3.86+i*.59
        block(f"Bough{i}",x,y,z,2.64,.42,.45,CEDAR,"Wood",a, solid=False)
        block(f"Leaves{i}",2*x,y+.55,2*z,2.42,1.18,2.32,MOSS if i%2 else JADE,"Grass",a, solid=False)
        for j in (-1,1):
            disc(f"Fruit{i}_{j}",2*x+j*.58*z,y-.29,2*z-j*.58*x,.52,.55,"ed7834","SmoothPlastic", solid=False)

    start("Trellis",6.3,.86,1.7,CEDAR)
    posts("Stake",2.7,.8,6.48,0)
    for j in range(4):
        block(f"Slat{j}",0,1.8+j*1.41,0,6.4,.22,.3,OAK, solid=False)
    for i in range(-2,3):
        block(f"Vine{i}",i,3.45,.19,.14,5.48,.18,MOSS,"Grass", solid=False)
        for j in range(3):
            block(f"Leaf{i}_{j}",i+.21,2.4+j*1.4,.21,.66,.36,.33,JADE,"Grass",.42, solid=False)
            block(f"Bloom{i}_{j}",i,2+j*1.4,.42,.42,.45,.42,BLOOM,"Fabric", solid=False)

    start("GrainMill",3.9,1.35,3.9,SLATE,"Slate")
    disc("Basin",0,1.62,0,4.16,.56,ASH,"Slate", solid=True)
    disc("Stone",0,2.34,0,3.55,.89,SLATE,"Slate", solid=True)
    disc("Hopper",0,2.99,0,1.2,.5,CEDAR,"Wood", solid=True)
    disc("Grain",0,3.25,0,1,.06,BRASS,"Grass", solid=False)
    block("Arm",1.8,2.63,0,3.8,.24,.34,OAK, solid=False)
    block("Handle",3.48,3.15,0,.28,1.22,.28,CEDAR, solid=False)
    block("Chute",0,1.29,2.4,.86,.22,1.6,CEDAR, solid=False)

    start("StrawStack",5.4,.3,3.65,OAK)
    for row in range(3):
        for i in range(3-row):
            x,y=(i-(2-row)/2)*1.68,.99+1.38*row
            block(f"Bale{row}_{i}",x,y,0,1.65,1.39,3.45,"d8a24a","Grass", solid=True)
            for side in (-1,1):
                block(f"Twine{row}_{i}_{side}",x,y,side,1.69,1.41,.1,OAK,"Fabric", solid=False)

    start("SeedCart",3.48,1.7,3.6,OAK)
    block("Bed",0,1.87,0,4.4,.36,4.25,CEDAR, solid=True)
    for s in (-1,1):
        block(f"Wheel{s}",s*2,.98,0,.64,1.94,1.94,INK, solid=True)
        block(f"Hub{s}",s*2.36,.98,0,.28,.6,.6,BRASS,"Metal", solid=False)
        block(f"Shaft{s}",s*1.45,1.8,2.61,.23,.29,2.65,OAK, solid=True)
        block(f"Side{s}",s*2,2.53,0,.26,1.12,4.2,LACQUER, solid=True)
        for t in (-1,1):
            disc(f"Sack{s}_{t}",s*.88,2.7,t*.95,1.43,1.38,IVORY,"Fabric", solid=False)
            disc(f"Tie{s}_{t}",s*.88,3.47,t*.95,.51,.22,JADE,"Fabric", solid=False)

    start("WindBell",2.5,.57,2.5,SLATE,"Slate")
    block("Spine",0,3.91,0,.44,6.75,.44,LACQUER, solid=True)
    block("Crossbar",0,7.18,0,6.64,.35,.59,OAK, solid=True)
    for i in (-3,-2,-1,1,2,3):
        x,y=i*.98,4.5+abs(i)*.54
        block(f"Cord{i}",x,(7.1+y)/2,0,.08,7.1-y,.08,BRASS,"Metal", solid=False)
        disc(f"Bell{i}",x,y,0,.64,.62,CELADON,"Glass", solid=False)
        disc(f"Lip{i}",x,y-.32,0,.74,.12,BRASS, solid=False)
        block(f"Paper{i}",x,y-1.12,0,.41,1.6,.08,BLOOM if i%2 else IVORY,"Fabric",i*.43, solid=False)
    disc("Crest",0,7.64,0,.76,.62,BRASS, solid=False)

    assert set(result) == set(NAMES)
    return result
