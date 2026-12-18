"""Peak town geometry. Each plot reserves the same movement envelope."""
from kit import node
from sect import stroke, crossing, bank, AXIS, GOLD, WALL
from variety import Scope
from design import grove
from mounts import timber
from math import pi, sin, cos, hypot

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
    def block(key,at,size,tint,material,*,collision,angle=0):
        a,b,c = at
        part = stroke(district,key,x+a,y+b,z+c,*size,tint,angle, solid=collision)
        part["$properties"]["Material"] = material
        return part

    block("Court",(0,-6,0),(896,12,832),stone,"Limestone",collision=True)
    district["Court"] = district.pop(next(k for k in district if k.startswith("Court")))
    block("Plinth",(0,-24,0),(872,24,814),"967958","Sandstone", collision=False)
    for j in range(9):
        angle = j*2*pi/9
        h = scope.child("ridge",j).pick("drop",(580,690,800))
        block("Crag",(296*cos(angle),-h/2-38,269*sin(angle)),(340,h,348),
              ("34505c","526765","3e585a")[j%3],"Slate",collision=False,angle=.07*cos(angle))
    block("Root",(0,-422,0),(626,800,608),"34505c","Rock", collision=False)
    # The central 320 x 320 square is flush. Six 48-stud strides fit on either axis.
    for s in (-1,1):
        block("Border",(s*161,.025,0),(2,.05,324),GOLD,"Metal", collision=False)
        block("Border",(0,.025,s*161),(320,.05,2),GOLD,"Metal", collision=False)
        # A pair of monumental gates frames the approach without narrowing the court.
        for j in (-1,1):
            block("Post",(s*87,24,j*186),(8,48,8),"962d24","Wood",collision=True)
            block("Cap",(s*87,46,j*186),(15,7,14),GOLD,"Metal", collision=False)
            block("Beacon",(s*76,35,j*186),(5,11,5),"ffb955","Neon", collision=False)
        block("Arch",(0,50,s*186),(208,6,18),tile,"Slate",collision=True)
        block("Tablet",(0,43,s*186),(32,11,4),"703326","Wood", collision=False)
        block("Garden",(s*347,.05,76),(166,.1,280),leaf,"Grass", collision=False)
        block("Rill",(s*250,.05,76),(16,.1,280),"61b8be","Glass", collision=False)
        block("Falls",(s*336,-205,417),(44,408,3),"94d5dd","Glass", collision=False)
        for a,c,h in grove(scope,s):
            block("Bole",(a,h/2,c),(4,h,4),"523529","Wood",collision=True)
            block("Canopy",(a,h,c),(40,14,32),leaf,"Grass",collision=False,angle=s*.1)
            block("Crown",(a+6,h+10,c),(24,12,23),leaf,"Grass",collision=False,angle=-s*.17)

    def pavilion(a,c,w,role):
        h = w*.31
        block("Rear",(a,h/2,c-w*.25),(w*.76,h,3),"882f24","WoodPlanks",collision=True)
        block("Silk",(a,h/2,c-w*.25+2),(w*.52,h*.69,2),"c59554","Fabric", collision=False)
        face = c-w*.25+4
        for side in (-1,1):
            block("ScreenFrame",(a+side*w*.204,h*.5,face),(w*.038,h*.74,2),tile,"Wood", collision=False)
            block("Brocade",(a,h*(.5+side*.31),face+.2),(w*.53,1.8,2),GOLD,"Metal", collision=False)
            block("CarpetEdge",(a+side*w*.15,.07,c+w*.08),(1,.14,w*.6),GOLD,"Metal", collision=False)
        if role=="Relay":
            for j in range(12):
                angle = j*pi/6
                block("Seal",(a+18*cos(angle),h*.5+18*sin(angle),face+2),
                      (9.9,1.4,2),GOLD,"Neon",collision=False,angle=angle+pi/2)
            for side in (-1,1):
                block("Mountain",(a+side*5,h*.5,face+2),(18,2,2),tile,"Wood",collision=False,angle=-side*.95)
        block("Runner",(a,.06,c+w*.08),(w*.29,.12,w*.6),"942e24","Fabric", collision=False)
        for s in (-1,1):
            for depth in (-.19,.18):
                for layer in timber(0,h-2.5,w,GOLD,town=True):
                    block(layer.name,(a+s*w*.32,layer.y,c+depth*w),layer.size,
                          layer.color,layer.material,collision=layer.solid)
            block("Lantern",(a+s*w*.24,h-8,c+w*.23),(4,11,4),"ffab51","Neon", collision=False)
        for i in range(3 if role=="Relay" else 1):
            r = w*(1-.23*i)
            block("Eave",(a,h,c),(r,5,.59*r),tile,"Slate",collision=True)
            block("Frieze",(a,h-3,c+.29*r),(r,2,3),GOLD,"Metal", collision=False)
            for s in (-1,1):
                block("Wing",(a+s*r*.55,h+r*.047,c),(r*.17,5,.6*r),tile,"Slate",collision=True,angle=s*.55)
                block("Ridge",(a+s*r*.21,h+r*.108,c),(r*.5,r*.07,r*.53),tile,"Slate",collision=True,angle=-s*.39)
            block("Crest",(a,h+r*.21,c),(r*.33,4,r*.55),GOLD,"Metal", collision=False)
            if i<2 and role=="Relay":
                block("Loft",(a,h+r*.165,c),(r*.54,r*.29,r*.38),"862e25","WoodPlanks",collision=True)
                block("Gallery",(a,h+r*.254,c+r*.196),(r*.5,r*.075,3),"dfac65","Fabric", collision=False)
                for k in (-2,-1,0,1,2):
                    block("Mullion",(a+k*r*.093,h+r*.254,c+r*.205),(3,r*.09,3),tile,"Wood", collision=False)
            h += r*.31
        desk = block(role,(a,2,c),(16,4,6),"553828","WoodPlanks",collision=True)
        desk["Service"] = node("ProximityPrompt",ActionText={"Relay":"Next peak","Trial":"Start crossing","Finish":"Check time"}[role],
                               ObjectText=name+" / "+role,MaxActivationDistance=16,RequiresLineOfSight=False)
    pavilion(0,-284,244,"Relay")
    for s in (-1,1):
        pavilion(s*310,-253,136,"Trial" if s<0 else "Finish")
        for j in range(3):
            a = s*(187+j*93)
            h = scope.child("row",s).pick("storeys",(16,24,29))
            block("LodgeBack",(a,h/2,341),(68,h,2),"efe0c7","Brick",collision=True)
            rest = block("Rest",(a+18,1,314),(5,2,4),"77362c","WoodPlanks",collision=True)
            rest["$className"] = "Seat"
            rest["$properties"]["CanTouch"] = True
            for k in (-1,1):
                block("LodgeWall",(a+k*33,h/2,317),(2,h,46),"efe0c7","Brick",collision=True)
                block("Roof",(a+k*19,h+6,318),(44,4,66),tile,"Slate",collision=True,angle=-k*.35)
            block("Lintel",(a,h-1,286),(79,3,6),GOLD,"Metal",collision=True)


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
            if a[2]==b[2]:
                crossing(scene,a,b,clear_width=72,walkable=True)
                continue
            # Turn both landings with the deck. Start the incline beyond the
            # farthest corner of the court and recess the overlap by 0.06.
            dx,dz = b[0]-a[0], b[2]-a[2]
            run = hypot(dx,dz)
            ux,uz = dx/run,dz/run
            ends = []
            for (x,h,z),direction in ((a,1),(b,-1)):
                ends.append((x+42*direction*ux,h-.06,z+42*direction*uz))
            crossing(scene,*ends,clear_width=72,walkable=True)
            for x,h,z in (a,b):
                props = stroke(scene,"Apron",x,h-2.06,z,84,4,74,WALL, solid=True)["$properties"]
                props["CFrame"][3:] = [ux,0,-uz,0,1,0,uz,0,ux]
                props["Material"] = "Marble"
    for key,piece in scene.items():
        if key.startswith("Span"):
            piece["$properties"]["Material"] = "Marble" if piece["$properties"]["Size"][2]>1 else "Metal"
    ring = scene["Formation"] = node("Folder")
    scene["Assembly"] = node("Folder")
    for i in range(24):
        a = pi*i/12
        stroke(ring,"Halo",100*cos(a),298+100*sin(a),-4374,26.6,2,2,GOLD,a+pi/2,True, solid=False)
    return scene
