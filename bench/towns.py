"""Peak town geometry. Each plot reserves the same movement envelope."""
from kit import node
from sect import stroke, crossing, solid, bank, AXIS, GOLD, WALL
from variety import Scope
from math import pi, sin, cos

# Local x, ground level, world z, glazed tiles, foliage, court stone, local industry.
TOWNS = {
    "High court": (0,176,-4000,"104859","a74432","e3d3b6","TempleGong"),
    "West peak": (-1280,142,-4000,"385273","929ed6","c1d0d9","BronzeUrn"),
    "East peak": (1280,154,-4000,"31584b","b4cc65","dbd3ae","TeaCounter"),
    "West pass": (-640,108,-2800,"54363e","d4783c","d2b194","SpiceBins"),
    "East pass": (640,108,-2800,"26456d","e8abba","c5d7cf","WaterTrough"),
}


def landings():
    stops = {name:(AXIS+x,y+4,z+54) for name,(x,y,z,*_) in TOWNS.items()}
    x,y,z,*_ = TOWNS["High court"]
    stops["Great hall"] = (AXIS+x,y+4,z-274)
    return stops


def town(scene, name, scope):
    x,y,z,tile,leaf,stone,trade = TOWNS[name]
    district = scene[name] = node("Folder")
    district["Trade"] = node("StringValue",Value=trade)
    def block(key,at,size,tint,material,collision=False,angle=0):
        a,b,c = at
        part = stroke(district,key,x+a,y+b,z+c,*size,tint,angle)
        part["$properties"]["Material"] = material
        if collision:
            solid(part)
        return part

    block("Court",(0,-6,0),(896,12,832),stone,"Limestone",True)
    district["Court"] = district.pop(next(k for k in district if k.startswith("Court")))
    block("Plinth",(0,-24,0),(872,24,814),"967958","Sandstone")
    for j in range(9):
        angle = j*2*pi/9
        h = scope.child("ridge",j).pick("drop",(580,690,800))
        block("Crag",(296*cos(angle),-h/2-38,269*sin(angle)),(340,h,348),
              ("34505c","526765","3e585a")[j%3],"Slate",False,.07*cos(angle))
    block("Root",(0,-422,0),(626,800,608),"34505c","Rock")
    # The central 320 x 320 square is flush. Six 48-stud strides fit on either axis.
    for s in (-1,1):
        block("Border",(s*161,.025,0),(2,.05,324),GOLD,"Metal")
        block("Border",(0,.025,s*161),(320,.05,2),GOLD,"Metal")
        # A pair of monumental gates frames the approach without narrowing the court.
        for j in (-1,1):
            block("Post",(s*87,24,j*186),(8,48,8),"962d24","Wood",True)
            block("Cap",(s*87,46,j*186),(15,7,14),GOLD,"Metal")
            block("Beacon",(s*76,35,j*186),(5,11,5),"ffb955","Neon")
        block("Arch",(0,50,s*186),(208,6,18),tile,"Slate")
        block("Tablet",(0,43,s*186),(32,11,4),"703326","Wood")
        block("Garden",(s*347,.05,76),(166,.1,280),leaf,"Grass")
        block("Rill",(s*250,.05,76),(16,.1,280),"61b8be","Glass")
        block("Falls",(s*336,-205,417),(44,408,3),"94d5dd","Glass")
        for j in range(5):
            grove = scope.child("court",s).child("tree",j)
            a = s*grove.pick("row",(310,350,390))
            c = j*51-34
            h = grove.pick("height",(23,32,40))
            block("Bole",(a,h/2,c),(4,h,4),"523529","Wood",True)
            block("Canopy",(a,h,c),(40,14,32),leaf,"Grass",False,s*.1)
            block("Crown",(a+6,h+10,c),(24,12,23),leaf,"Grass",False,-s*.17)

    def pavilion(a,c,w,role):
        h = w*.31
        block("Rear",(a,h/2,c-w*.25),(w*.76,h,3),"882f24","WoodPlanks",True)
        block("Silk",(a,h/2,c-w*.25+2),(w*.52,h*.69,2),"c59554","Fabric")
        face = c-w*.25+4
        for side in (-1,1):
            block("ScreenFrame",(a+side*w*.204,h*.5,face),(w*.038,h*.74,2),tile,"Wood")
            block("Brocade",(a,h*(.5+side*.31),face+.2),(w*.53,1.8,2),GOLD,"Metal")
            block("CarpetEdge",(a+side*w*.15,.07,c+w*.08),(1,.14,w*.6),GOLD,"Metal")
        if role=="Relay":
            for j in range(12):
                angle = j*pi/6
                block("Seal",(a+18*cos(angle),h*.5+18*sin(angle),face+2),
                      (9.9,1.4,2),GOLD,"Neon",False,angle+pi/2)
            for side in (-1,1):
                block("Mountain",(a+side*5,h*.5,face+2),(18,2,2),tile,"Wood",False,-side*.95)
        block("Runner",(a,.06,c+w*.08),(w*.29,.12,w*.6),"942e24","Fabric")
        for s in (-1,1):
            for depth in (-.19,.18):
                block("Pillar",(a+s*w*.32,h/2,c+depth*w),(w*.045,h,w*.045),"902c21","Wood",True)
                block("Bracket",(a+s*w*.32,h-3,c+depth*w),(w*.08,6,w*.08),GOLD,"Metal")
            block("Lantern",(a+s*w*.24,h-8,c+w*.23),(4,11,4),"ffab51","Neon")
        for i in range(3 if role=="Relay" else 1):
            r = w*(1-.23*i)
            block("Eave",(a,h,c),(r,5,.59*r),tile,"Slate",True)
            block("Frieze",(a,h-3,c+.29*r),(r,2,3),GOLD,"Metal")
            for s in (-1,1):
                block("Wing",(a+s*r*.55,h+r*.047,c),(r*.17,5,.6*r),tile,"Slate",False,s*.55)
                block("Ridge",(a+s*r*.21,h+r*.108,c),(r*.5,r*.07,r*.53),tile,"Slate",False,-s*.39)
            block("Crest",(a,h+r*.21,c),(r*.33,4,r*.55),GOLD,"Metal")
            if i<2 and role=="Relay":
                block("Loft",(a,h+r*.165,c),(r*.54,r*.29,r*.38),"862e25","WoodPlanks")
                block("Gallery",(a,h+r*.254,c+r*.196),(r*.5,r*.075,3),"dfac65","Fabric")
                for k in (-2,-1,0,1,2):
                    block("Mullion",(a+k*r*.093,h+r*.254,c+r*.205),(3,r*.09,3),tile,"Wood")
            h += r*.31
        desk = block(role,(a,2,c),(16,4,6),"553828","WoodPlanks",True)
        desk["Service"] = node("ProximityPrompt",ActionText={"Relay":"Next peak","Trial":"Start crossing","Finish":"Check time"}[role],
                               ObjectText=name+" / "+role,MaxActivationDistance=16,RequiresLineOfSight=False)
    pavilion(0,-284,244,"Relay")
    for s in (-1,1):
        pavilion(s*310,-253,136,"Trial" if s<0 else "Finish")
        for j in range(3):
            a = s*(187+j*93)
            h = scope.child("row",s).pick("storeys",(16,24,29))
            block("Lodge",(a,h/2,318),(68,h,49),"efe0c7","Brick",True)
            block("Shutters",(a,h*.55,292),(55,h*.51,3),"77362c","WoodPlanks")
            for k in (-1,1):
                block("Roof",(a+k*19,h+6,318),(44,4,66),tile,"Slate",False,-k*.35)
            block("Lintel",(a,h-1,286),(79,3,6),GOLD,"Metal")


def grounds(seed):
    scene = node("Folder")
    sea = scene["Sea"] = node("Folder")
    for name,(x,y,z,*_) in TOWNS.items():
        town(scene,name,Scope(seed).child("town",name))
        bank(sea,AXIS+x,y-88,z+445,980,280,"d3e6e6")
    for side in (-1,1):
        y = 142 if side<0 else 154
        for a,b in [((side*448,176,-4000),(side*832,y,-4000)),
                    ((side*92,176,-3584),(side*458,108,-3216)),
                    ((side*1188,y,-3584),(side*822,108,-3216))]:
            crossing(scene,a,b,clear_width=72,walkable=True)
            if a[2]!=b[2]:
                # Continuous support under the oblique ends even at full lane width.
                for x,h,z in (a,b):
                    apron = solid(stroke(scene,"Apron",x,h-2,z,116,4,68, WALL))
                    apron["$properties"]["Material"] = "Marble"
    for key,piece in scene.items():
        if key.startswith("Span"):
            piece["$properties"]["Material"] = "Marble" if piece["$properties"]["Size"][2]>1 else "Metal"
    ring = scene["Formation"] = node("Folder")
    ranks = scene["Assembly"] = node("Folder")
    for i in range(24):
        a = pi*i/12
        stroke(ring,"Halo",100*cos(a),298+100*sin(a),-4374,26.6,2,2,GOLD,a+pi/2,True)
    for s in (-1,1):
        for i in range(6):
            stroke(ranks,"Robe",s*(46+i*6),178,-181,3,5,2,"29364c")["$properties"]["Material"]="Fabric"
            stroke(ranks,"Head",s*(46+i*6),181,-181,1.6,1.6,1.6,"573525")["$properties"]["Material"]="Wood"
    return scene
