"""A walkable court at cloud level. All coordinates relative to the lake rim."""
from math import cos, sin, pi
from clouds import shape, bank
from kit import RGB, node, part, pose
from sect import AXIS, hall, summit, crossing, stroke
from variety import Scope
from mounts import arcade, curb_lamp

X, Y = 3072, 258
WHITE, GOLD, JADE = "e4dfcf", "f6bc62", "154252"


def lake(seed, walkable=False):
    region = Scope(seed).child("region","MirrorLake")
    scene = node("Folder")
    deck = scene["Ground"] = node("Folder")
    sky = scene["Horizon"] = node("Folder")
    clouds = scene["Mists"] = node("Folder")
    ring = scene["Mandala"] = node("Folder")

    def tile(label,x,y,z,w,h,d,tint,material="SmoothPlastic",*,solid,shine=0):
        return part(deck,label+str(len(deck)),(X+x,Y+y,z),(w,h,d),tint,material,
                    solid=solid,CastShadow=solid,Reflectance=shine)

    def mount(x,z,layers):
        for layer in layers:
            tile(layer.name,x,layer.y,z,*layer.size,layer.color,layer.material,solid=layer.solid)

    tile("Plaza",0,-2,20,192,4,144,"aec2c2","Marble",solid=True,shine=.24)
    tile("Causeway",0,-2,134,56,4,84,"e0cfb0","Marble",solid=True,shine=.28)
    tile("Lakebed",0,-9,-108,252,2,112,"24667b","Slate",solid=True)
    for z in range(-44,93,16):
        tile("Joint",0,.012,z,186,.024,.12,"748792", solid=False)
    for sign in (-1,1):
        for x in (22,24):
            tile("Thread",sign*x,.02,62,.32,.04,228,GOLD,"Metal", solid=False)
        curb = tile("Curb",sign*27,1,134,2,2,84,WHITE,solid=True)
        gallery = tile("Gallery",sign*84,35,20,25,2,144,JADE,solid=True)
        tile("Frieze",sign*72,33,20,1,2,144,GOLD, solid=False)
        tile("Coping",sign*95,1,20,2,2,144,WHITE,solid=True)
        canopy = gallery["$properties"]
        underside = canopy["CFrame"][1]-Y-canopy["Size"][1]/2
        for z in range(-40,90,24):
            x = sign*86
            mount(x,z,arcade(0,underside,WHITE,GOLD))
            tile("Bracket",sign*81,31,z,17,1,2,GOLD, solid=True)
            tile("Cord",sign*74,28,z,.2,6,.2,GOLD, solid=False)
            tile("Light",sign*74,24,z,2.4,4,2.4,"ffc66a","Neon", solid=False)
            tile("Tassel",sign*74,21,z,.35,2,.35,"bb4424", solid=False)
        for z in (-42,82):
            # Deliberately frame the corners outside both traffic strips.
            x = sign*77
            tile("Planter",x,1,z,7,2,7,JADE,solid=True)
            tile("Trunk",x,6,z,1.4,10,1.4,"58392f",solid=True)
            for level in range(4):
                canopy = tile("Pine",x+sign*(level%2*3-1),8+level*2,z,1,1,1,
                              ("1c5251","346657","287366","508365")[level], solid=False)
                canopy["Contour"] = node("SpecialMesh",MeshType="Sphere",Scale=[13-level*2,4,9-level])
        rail = curb["$properties"]
        for z in (106,136,166):
            mount(rail["CFrame"][0]-X,z,curb_lamp(rail["CFrame"][1]-Y+rail["Size"][1]/2,JADE))
        for i in range(5):
            patch = region.child("cliff",sign).child("spur",i)
            x = sign*(135+i*35)
            z = -167+48*i
            h = patch.pick("height",range(65,208))
            for j in range(3):
                shape(sky,"Needle",(X+x+j*14*sign,Y+h*.31,z-j*7),
                      (26+j*8,h*(1.35-j*.21),36),("558699","76a4b9","a6c6d5")[j],
                      roll=sign*(.09-j*.13), solid=walkable)
            for j in range(2):
                shape(sky,"Crest",(X+x+sign*j*16,Y+h*(.92-.19*j),z-4),
                      (23,23,32),("558699","76a4b9")[j],roll=.78, solid=walkable)
            bank(clouds,X+x,Y+patch.pick("shelf",range(4,39)),z+22,122,48,"f9eee0")
        for i in range(6):
            shelf = region.child("bank",sign).child("billow",i)
            bank(clouds,X+sign*(139 if i<3 else 106),Y-20+i%3*6,-118+i*61,
                 shelf.pick("width",range(155,204)),98,("bad8e8","dfeced","fff3de")[i%3])

    # Recessed shoreline steps let swimmers walk back onto the court.
    for i in range(6):
        tile("Landing",0,-.5-i*.6,-53-i*2,62,1,2,WHITE,solid=True)
    # Use the same silhouettes as the distant five-court study at full scale.
    skyline = node("Folder")
    summit(skyline,0,36,-208,134,walkable)
    hall(skyline,0,43,-204,90,3,walkable)
    for sign in (-1,1):
        summit(skyline,sign*105,63,-177,54,walkable)
        hall(skyline,sign*105,70,-177,44,2,walkable)
        hall(skyline,sign*53,43,-181,26,1,walkable)
        if walkable:
            crossing(skyline,(sign*48,0,-52),(sign*48,43,-159.76),clear_width=16,walkable=True)
            # Turn behind the shrines so neither approach ends in a steep step.
            stroke(skyline,"Pier",sign*105,55.5,-240,20,2,20,WHITE, solid=True)
            crossing(skyline,(sign*67,43,-240),(sign*95,56.5,-240),clear_width=15,walkable=True)
            crossing(skyline,(sign*105,56.5,-230),(sign*105,70,-196.44),clear_width=15,walkable=True)
    for label,obj in skyline.items():
        if isinstance(obj,dict) and obj.get("$className")=="Part":
            frame = obj["$properties"]["CFrame"]
            frame[0] += X-AXIS
            frame[1] += Y
            sky[label] = obj
            if label.startswith("Screen"):
                obj["$properties"].update(Material="SmoothPlastic",Color=RGB("f1ac60"))
                w,h,_ = obj["$properties"]["Size"]
                for side in (-1,1):
                    for r in (.19,.39):
                        shape(sky,"Lattice",(frame[0]+w*r*side,frame[1],frame[2]+.7),
                              (.5,h,.45),"6d352c", solid=False)
                shape(sky,"Crossbar",(frame[0],frame[1]+h*.25,frame[2]+.8),(w,.6,.5),"8d4222", solid=False)
    # Broad cloud shoulders behind the falls, with uneven sunlit tops.
    for side in (-1,1):
        for i in range(3):
            puff = region.child("cloud",side).child("cluster",i)
            for j in range(7):
                cell = puff.child("lobe",j)
                w = cell.pick("breadth",range(37,69))
                h = cell.pick("height",range(16,38))
                x = side*(61+20*j+i*8)
                y = 9+25*i+cell.pick("lift",range(-6,7))
                obj = shape(clouds,"Cumulus",(X+x,Y+y,-200-i*28+j*2),(1,1,1),
                            ("bad5e0","e6ede7","fff2d8")[i], solid=False)
                obj["Contour"] = node("SpecialMesh",MeshType="Sphere",Scale=[w,h,44])
        for i in range(9):
            puff = region.child("near",side).child("puff",i)
            x = side*(72+i*9)
            obj = shape(clouds,"Cloud",(X+x,Y+4+(i%3)*5+puff.pick("y",range(-2,3)),-142+i*5),
                        (1,1,1),("adcbd7","dce8e8","fff2d8")[i%3], solid=False)
            obj["$properties"]["Transparency"] = .48
            obj["Contour"] = node("SpecialMesh",MeshType="Sphere",Scale=[63,puff.pick("size",range(6,12)),18])
        for i in range(4):
            shape(sky,"Cascade",(X+side*(34+i*2.5),Y+20,-158+i*.3),
                  (2,43,1),("acf4fc","dffffe","a2dae8","d7ffff")[i], solid=False)["$properties"]["Transparency"] = .29
        # The high windows reflect behind the quay at a low viewing angle.
        # Suspend a second pair of warm lights low between the waterfalls.
        x = X+side*22
        for label,y,w,h,color in [("Chain",23,.48,18,GOLD),("Cap",14,6,1,JADE),
                                   ("Beacon",10,4.5,7,"ffb451"),("Foot",6,5,1,GOLD)]:
            shape(sky,label,(x,Y+y,-156),(w,h,w),color,glow=label=="Beacon", solid=walkable and label!="Chain")
    for i in range(48):
        a = i*pi/24
        shape(ring,"Orbit",(X+76*cos(a),Y+110+76*sin(a),-246),
              (10,.75,1),"ffda86",roll=a+pi/2,glow=True, solid=False)
        if i%3==0:
            shape(ring,"Star",(X+84*cos(a),Y+110+84*sin(a),-246),
                  (12 if i%6==0 else 6,1.6,1.6),"9bfffc",roll=a,glow=True, solid=False)
        shape(ring,"Seal",(X+44*cos(a),Y+.04,20+44*sin(a)),
              (5.6,.06,.42),GOLD, solid=False)["$properties"]["CFrame"] = pose(
                  X+44*cos(a),Y+.04,20+44*sin(a),pi/2-a)
    if walkable:
        # Keep the cloud banks below the approach and away from the palace interior.
        for obj in clouds.values():
            if isinstance(obj,dict) and "Contour" in obj:
                frame = obj["$properties"]["CFrame"]
                if frame[2] < -148:
                    frame[2] -= 84
                elif frame[2] < -60:
                    frame[1] = min(frame[1],Y+3)
    return scene
