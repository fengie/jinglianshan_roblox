"""Local building components. Mount planes are measured from the finished floor."""
from dataclasses import dataclass
from math import isfinite


@dataclass(frozen=True)
class Layer:
    name: str
    y: float
    width: float
    height: float
    color: str
    material: str
    solid: bool

    @property
    def size(self):
        return self.width,self.height,self.width


def stack(bottom, courses):
    """Build from one datum so adjoining pieces never compete for a surface."""
    result = []
    for name,width,height,color,material,solid in courses:
        if not all(map(isfinite,(bottom,width,height))) or min(width,height)<=0:
            raise ValueError(f"Invalid fit for {name}")
        result.append(Layer(name,bottom+height/2,width,height,color,material,solid))
        bottom += height
    return tuple(result)


def column(floor,soffit,shaft,*,base=(),head=()):
    """Fit the shaft between reusable foot and capital courses."""
    remaining = soffit-floor-sum(row[2] for row in (*base,*head))
    name,width,color,material = shaft
    return stack(floor,(*base,(name,width,remaining,color,material,True),*head))


def curb_lamp(top, jade):
    return stack(top,[
        ("Lamp",1.68,2,"e4dfcf","Marble",True),
        ("Lamp",2,2,"ffbf65","Neon",True),
        ("Lamp",3,.8,jade,"Metal",True)])


def arcade(floor,soffit,white,gold):
    return column(floor,soffit,("Pillar",5,"aa3931","SmoothPlastic"),
        base=[("Pillar",8,2,white,"SmoothPlastic",True)],
        head=[("Pillar",7,2,gold,"SmoothPlastic",True),
              ("Pillar",10,2,white,"SmoothPlastic",True)])


def timber(floor,soffit,width,gold,*,town):
    if town:
        shaft = ("Pillar",width*.045,"902c21","Wood")
        cap = ("Bracket",width*.08,3.5,gold,"Metal",True)
    else:
        shaft = ("Pillar",width*.044,"922f26","SmoothPlastic")
        cap = ("Capital",width*.082,1.6,gold,"SmoothPlastic",True)
    return column(floor,soffit,shaft,head=[cap])


def palace_column(floor,soffit,red,white,gold,blue):
    return column(floor,soffit,("Column",3.25,red,"SmoothPlastic"),
        base=[("Bracket",4.6,1.7,white,"SmoothPlastic",True)],
        head=[("Bracket",4,1.4,gold,"SmoothPlastic",True),("Bracket",6,1.4,blue,"SmoothPlastic",True),
              ("Bracket",9,1.4,gold,"SmoothPlastic",True)])


def pendant(center,anchor,dark,gold,red):
    return stack(center-4,[
        ("Fringe",.46,2,red,"SmoothPlastic",False),("Cap",2.2,.4,gold,"SmoothPlastic",False),
        ("Silk",2.6,3.2,"ff4c16","Neon",False),("Cap",2.2,.4,gold,"SmoothPlastic",False),
        ("Chain",.25,anchor-center-2,dark,"SmoothPlastic",False)])


def samples():
    return {
        "CurbLamp": curb_lamp(0,"154252"),
        "ArcadeColumn": arcade(0,34,"e4dfcf","f6bc62"),
        "HallColumn": timber(0,18.675,90,"ffd472",town=False),
        "TownColumn": timber(0,39.66,136,"ffd472",town=True),
        "PalaceColumn": palace_column(0,29.5,"992e20","e2d7bd","ffc965","13606e"),
        "Pendant": pendant(4,8.5,"532326","ffc965","992e20"),
    }


if __name__=="__main__":
    import argparse
    from pathlib import Path
    from design import export_model
    from kit import model,part
    recipes = samples()
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("name",choices=recipes)
    parser.add_argument("--out",type=Path,required=True)
    parser.add_argument("--rojo",default="rojo")
    args = parser.parse_args()
    piece = model()
    for i,p in enumerate(recipes[args.name]):
        part(piece,"Core" if i==0 else p.name+str(i),(0,p.y,0),p.size,p.color,p.material,solid=p.solid,CastShadow=p.solid)
    export_model(args.name,piece,args.out,args.rojo,False)
