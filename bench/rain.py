"""Paired architecture for the existing gallery rack."""
import math

from kit import model, part, INK, RED, GOLD, WOOD, JADE

BAY = 24
# Half profile in local X and height. The two ends land on the same datum.
PROFILE = [(0, 13.45), (4, 13.03), (8.5, 12.6), (10.6, 12.46), (11.76, 12.94)]


def bar(m, name, a, b, z, thickness, depth, color, material, solid=False):
    x, y = a
    u, v = b
    length = math.hypot(u-x, v-y)
    c, s = (u-x)/length, (v-y)/length
    obj = part(m, name, ((x+u)/2, (y+v)/2, z), (length, thickness, depth),
               color, material, solid=solid)
    obj["$properties"]["CFrame"][3:] = [c,-s,0,s,c,0,0,0,1]


def bay(screen):
    m = model()
    timber = "244c51" if screen else "88372f"
    for side, key in [(-1,"West"), (1,"East")]:
        x = side*8.8
        for name,y,w,h,d,color,mat in [
                ("Base",.37,2.85,.74,2.85,"786962","Slate"),
                ("Foot",.99,2.05,.50,2.05,"baa686","Marble"),
                ("Shaft",5.55,1.47,10.9,1.47,timber,"Wood"),
                ("Belt",1.56,1.6,.22,1.6,GOLD,"Metal"),
                ("Neck",9.45,1.6,.24,1.6,GOLD,"Metal"),
                ("Capital",10.2,2.25,.55,2.1,WOOD,"Wood"),
                ("Bracket",10.77,3.45,.28,3.55,timber,"Wood"),
                ("Crown",11.04,4.35,.28,4.6,JADE,"Wood")]:
            part(m,key+name,(x,y,0),(w,h,d),color,mat,solid=name == "Shaft")
        part(m,key+"Joint",(side*11.87,12.94,0),(.26,1.45,5.85),GOLD,"Metal",solid=False)
        # A pair of broad, walkable roof planes supports the thin swept trim.
        bar(m,key+"Deck",(0,12.95),(side*11.76,11.83),0,1.0,5.6,"233b49","Slate",True)
        for i,(a,b) in enumerate(zip(PROFILE,PROFILE[1:])):
            # Meet at the module edge without extending the raked cap into its neighbour.
            for stripe,dy,thick,depth,col,mat in [
                    ("Tile",.07,.26,5.7,"233b49","Slate"),
                    ("Crest",.32,.26,.54,"397170","Slate")]:
                bar(m,f"{key}{stripe}{i}",(side*a[0],a[1]+dy),(side*b[0],b[1]+dy),
                    0,thick,depth,col,mat)
            bar(m,f"{key}Lip{i}",(side*a[0],a[1]-.04),(side*b[0],b[1]-.04),
                0,.11,5.84,GOLD,"Metal")
        for sign in (-1,1):
            bar(m,key+"Brace"+str(sign),(x,8.3),(side*6,10.65),sign*.47,.46,.26,WOOD,"Wood")
        if not screen:
            for dx in (-.59,.59):
                for dz in (-.59,.59):
                    part(m,f"{key}Frame{dx}_{dz}",(side*5.2+dx,8.25,dz),
                         (.12,1.6,.12),WOOD,"Wood",solid=False)
            for k,y,w,h,c,mat in [
                    ("Line",9.72,.09,1.2,GOLD,"Metal"),("Cap",9.13,1.42,.24,INK,"Metal"),
                    ("Silk",8.25,1.23,1.55,"ffa952","Neon"),("Base",7.39,1.38,.21,WOOD,"Wood"),
                    ("Cord",6.8,.15,1.03,RED,"Fabric")]:
                part(m,key+"Lamp"+k,(side*5.2,y,0),(w,h,w),c,mat,solid=False)
    part(m,"Lintel",(0,11.47,0),(19.1,2.14,1.4),timber,"Wood",solid=True)
    part(m,"Frieze",(0,11, .76),(6.8,1.38,.18),INK,"Wood",solid=False)
    for side in (-1,1):
        for up in (-1,1):
            bar(m,f"Seal_{side}_{up}",(side*.73,11),(0,11+up*.55), .9,.105,.12,GOLD,"Metal")
        part(m,f"Line_{side}",(side*1.99,11, .89),(1.8,.09,.1),GOLD,"Metal",solid=False)
    if screen:
        part(m,"Sill",(0,1,0),(16.4,2,1.36),"695b5b","Slate",solid=True)
        part(m,"Crossbar",(0,2.08,0),(16.6,.24,1.64),WOOD,"Wood",solid=False)
        # A single solid pane keeps the visible tracery free of snag points.
        part(m,"Silk",(0,6.19,0),(16.3,8.38,.2),"edcf9b","Fabric",solid=True,Transparency=.18)
        for i in range(-2,3):
            x = i*3.6
            part(m,"Mullion"+str(i),(x,6.3,0),(.22,8.24,.44),timber,"Wood",solid=False)
            if i == 2: continue
            for j in (-1,1):
                for side in (-1,1):
                    bar(m,f"Leaf{i}_{j}_{side}",(x+1.8,6.3+j*2.13),
                        (x+1.8+side*1.8,6.3),0,.17,.4,WOOD,"Wood")
    return m


def bays():
    return {"SwallowGate": bay(False), "ReedScreen": bay(True)}
