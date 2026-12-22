"""Export the four Xinghua apartment elevations as low-poly, UV-mapped GLBs."""
from math import cos, pi, sin, tau
from pathlib import Path
import sys
import os

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
import build_starlight as model

if "STREET_MODEL_STAGING" in os.environ:
    model.OUTPUT = Path(os.environ["STREET_MODEL_STAGING"])
    model.OUTPUT.mkdir(exist_ok=True, parents=True)

PLASTER = model.material("XinghuaWeatheredPlaster", (.64,.56,.43), .86, 0, "plaster")
TILE = model.material("XinghuaCeramicTile", (.61,.65,.56), .71, 0, "brick")
TRIM = model.material("XinghuaPrecastSills", (.63,.62,.54), .78, 0, "stone")
LIT_GLASS = model.material("XinghuaWarmWindows", (.72,.47,.22), .33, glow=.18)
COOL_GLASS = model.material("XinghuaWindowGlass", (.20,.29,.30), .30)
CURTAIN = model.material("XinghuaCurtain", (.43,.31,.22), .94)
for m in (PLASTER, TILE, TRIM, LIT_GLASS, COOL_GLASS, CURTAIN, model.DARK):
    m.use_backface_culling = False

STORY = 2.84
STAIR = model.material("XinghuaLandingGlass", (.10,.18,.18), .42)
PANEL = model.material("XinghuaBalconyTile", (.33,.42,.39), .77, 0, "brick")
STAIR.use_backface_culling = False
EAVES = model.material("AgedTealSheet", (.087,.195,.18), .57, .22)
CLAY = model.material("BurntClay", (.43,.153,.072), .92)
LEAVES = model.material("WindowPlants", (.12,.22,.064), .95)
CABLE = model.material("TarCable", (.036,.029,.023), .81)
LAUNDRY = [model.material("Laundry"+str(i), c, .95) for i,c in enumerate(
    [(.35,.13,.09),(.56,.55,.42),(.14,.23,.31),(.22,.32,.28)])]


def wall(origin, across, inward, width, ground, doors, brick, facade_number):
    # Each bay has four coplanar wall quads surrounding a missing opening. The
    # common outside edges touch; the reveals turn into the opening in depth.
    def at(u,y,d=0):
        return (origin[0]+across[0]*u+inward[0]*d,y,origin[1]+across[1]*u+inward[1]*d)

    def panel(points, mat, group):
        # Recalculating normals on an isolated open quad can reverse it.
        # Preserve the designed winding for Godot's single-sided facade shader.
        obj = model.mesh(points, [(0,1,2,3)], mat, group)
        a,b,c = [model.point(v) for v in points[:3]]
        if obj.data.polygons[0].normal.dot((b-a).cross(c-a)) < 0:
            obj.data.flip_normals()
            obj.data.update()

    def quad(bounds, mat, inset=0, group="Shell"):
        l,b,r,t=bounds
        if r-l > 0.0001 and t-b > 0.0001:
            panel([at(l,b,inset),at(r,b,inset),at(r,t,inset),at(l,t,inset)],mat,group)

    def ledge(x,y,d,w,h,depth,mat):
        dims=(w,h,depth) if across[0] else (depth,h,w)
        model.part(at(x,y,d),dims,mat,0,"Facade" if depth>.05 or h>1 else "Detail")

    def pipe(points, radius, mat):
        model.extrusion([at(*p) for p in points],radius,mat,"Detail",6)

    height = 5*STORY
    # Divide the remaining elevation into flats on either side of a stair core.
    # Street doors are built below this mesh in Godot. Inside the courtyard
    # the same axes also cut the ground-floor openings out of the mesh.
    bays = []
    start = 0
    for axis in (*doors, None):
        end = width if axis is None else axis-1.325
        n = max(1,round((end-start)/3.08))
        run = (end-start)/n
        for j in range(n):
            bays.append((start+j*run,start+(j+1)*run,False))
        if axis is not None:
            bays.append((end,axis+1.325,True))
            start = axis+1.325

    if facade_number < 2:
        for j,(left,right,core) in enumerate(bays):
            if core:
                # Continuous precast ribs on the sides of the half-landings.
                for u in (left+.085,right-.085):
                    ledge(u,height/2,-.075,.17,height,.16,TRIM)
                continue
            if j%4==1:
                u=left+.1
                pipe([(u,.13,-.16),(u,.54,-.09),(u,height-.24,-.09),(u,height+.14,.06)],.061,TRIM)
                for f in range(5):
                    pipe([(u,f*STORY+.51,-.09),(u,f*STORY+.59,-.09)],.078,model.STEEL)
                    ledge(u,f*STORY+.55,-.035,.23,.036,.08,model.STEEL)
            for y0 in (.46,.52):
                y0 += 1.98 if ground else 0
                pipe([(left+(right-left)*k/6,y0-.15*sin(pi*k/6),-.209) for k in range(7)],.015,CABLE)
    for floor in range(5):
        for i,(left,right,core) in enumerate(bays):
            run = right-left
            mid = (left+right)/2
            y=floor*STORY
            if core and ground and floor == 0:
                l,r=mid-.84,mid+.84
                quad((left,0,l,STORY),brick)
                quad((l,2.29,r,STORY),brick)
                quad((r,0,right,STORY),brick)
                quad((l,0,r,2.29),model.DARK,.23)
                for x in (l,r):
                    ledge(x,1.145,.115,.06,2.29,.24,TRIM)
                continue
            if core:
                quad((left,y,right,y+STORY),PANEL)
                ledge(mid,y+1.25,-.043,1.62,2.28,.115,model.DARK)
                ledge(mid,y+1.25,-.118,1.50,2.16,.025,STAIR)
                for x in (-.75,-.25,.25,.75):
                    ledge(mid+x,y+1.25,-.135,.046,2.18,.05,TRIM)
                for yy in (.16,.83,1.95,2.34):
                    ledge(mid,y+yy,-.136,1.55,.048,.059,TRIM)
                ledge(mid,y+.075,-.174,1.8,.105,.35,TRIM)
                continue
            balcony = (facade_number == 0 and (not ground or floor>0)
                       and i in (0, len(bays)-1, len(bays)//2-1, len(bays)//2))
            if balcony:
                # Enclosed balconies with a tiled parapet, sliding sashes,
                # narrow return lights and an exposed slab edge.
                w = run-.15
                ledge(mid,y+.07,-.37,w+.12,.14,.81,TRIM)
                ledge(mid,y+.49,-.335,w,.72,.70,PANEL if brick==TILE else brick)
                ledge(mid,y+.865,-.37,w+.05,.075,.78,TRIM)
                shade = (i*5+floor*3+int(width))%7
                ledge(mid,y+1.80,-.31,w-.07,1.79,.64,(LIT_GLASS,CURTAIN,COOL_GLASS)[min(shade,2)])
                for j in range(5):
                    u=mid+(w-.04)*(j/4-.5)
                    ledge(u,y+1.8,-.66,.045,1.84,.073,TRIM)
                for yy in (1.21,2.33,2.69):
                    ledge(mid,y+yy,-.664,w,.046,.071,TRIM)
                for u in (mid-w/2+.03,mid+w/2-.03):
                    ledge(u,y+1.8,-.34,.056,1.8,.056,TRIM)
                    ledge(u,y+2.33,-.34,.052,.05,.65,TRIM)
                ledge(mid,y+2.764,-.38,w+.13,.15,.81,TRIM)
                if floor==4:
                    ledge(mid,y+STORY+.086,-.406,w+.18,.074,.86,EAVES)
                continue
            size=min(1.92, run-.57)
            l,r=(left+right-size)/2,(left+right+size)/2
            bottom,top=y+.79,y+(2.05 if ground and floor==0 else 2.27)
            quad((left,y,right,bottom),brick)
            quad((left,top,right,y+STORY),brick)
            quad((left,bottom,l,top),brick)
            quad((r,bottom,right,top),brick)
            outer=[at(l,bottom),at(r,bottom),at(r,top),at(l,top)]
            inner=[at(l+.055,bottom+.04,.23),at(r-.055,bottom+.04,.23),
                   at(r-.055,top-.04,.23),at(l+.055,top-.04,.23)]
            for k in range(4):
                j=(k+1)%4
                panel([outer[k],outer[j],inner[j],inner[k]],TRIM,"Reveals")
            windows=(COOL_GLASS,CURTAIN,LIT_GLASS)
            style = 2 if (i*7+floor*17+facade_number)%13<2 else (i+floor)%2
            quad((l+.042,bottom+.03,r-.042,top-.03),windows[style],.231,"Glass")
            for x in (l+.066, (l+r)/2, r-.066):
                model.extrusion([at(x,bottom+.045,.211),at(x,top-.044,.211)],.023,model.INOX,"Trim",6)
            model.extrusion([at(l+.05,bottom+.48,.203),at(r-.05,bottom+.48,.203)],.017,model.INOX,"Trim",6)
            mid=(l+r)/2
            seed=(i*17+floor*31+facade_number*19+i*floor)%37
            ledge(mid,bottom-.025,-.049,size+.19,.073,.205,TRIM)
            ledge(mid,top+.04,-.025,size+.135,.055,.113,TRIM)
            if facade_number < 2 and (i+floor)%5!=1 and not (ground and floor==0):
                if seed%4==1:
                    # Cantilevered rain hood, drip edge and brackets
                    ledge(mid,top+.106,-.272,size+.32,.054,.59,EAVES)
                    ledge(mid,top+.062,-.551,size+.33,.093,.04,EAVES)
                    for u in (l,r):
                        pipe([(u,top-.23,-.025),(u,top+.07,-.47)],.017,model.STEEL)
                if seed%7==0:
                    ledge(mid,bottom-.07,-.25,size+.26,.109,.57,TRIM)
                    for k in range(10):
                        u=l+size*k/9
                        pipe([(u,bottom,-.495),(u,bottom+.73,-.495)],.012,model.STEEL)
                    pipe([(l,bottom+.73,0),(l,bottom+.73,-.495),(r,bottom+.73,-.495),(r,bottom+.73,0)],.023,model.INOX)
                    for k in range(3):
                        u=l+.18+.33*k
                        model.turn(at(u,bottom,-.286),[(.087,0),(.13,.17),(.14,.20),(.12,.22)],CLAY,"Detail",steps=10)
                        for a in range(5):
                            pipe([(u,bottom+.17,-.286),(u+.14*cos(a*2),bottom+.31+.078*sin(2*a),-.286+.095*sin(a*2))],.052,LEAVES)
                elif seed%9==2:
                    pipe([(l,bottom+1.16,0),(l,bottom+1.16,-.38),(r,bottom+1.16,-.38),(r,bottom+1.16,0)],.019,model.INOX)
                    for k in range(3):
                        u=l+.32+.55*k
                        y0=bottom+1.17
                        # Folded, pleated towels draped over the rail.
                        verts=[at(u+t*.045,y0-h,-.38+d+.018*sin(t*2.1+h)) for h,d in ((.32,.038),(0,.03),(0,-.03),(.71+.09*k,-.048)) for t in range(-4,5)]
                        model.mesh(verts,[(j,j+1,j+10,j+9) for j in range(27) if j%9!=8],LAUNDRY[(seed+k)%4],"Detail")
            if facade_number in (0,1) and ((i+floor)%5==1 or (ground and floor==0)):
                # Bent security cage; the steel can be dropped at distance independently of glazing.
                for j in range(7):
                    u=l+.115+(r-l-.23)*j/6
                    model.extrusion([at(u,bottom+.02,.12),at(u,bottom+.10,-.24),
                                     at(u,top-.18,-.24),at(u,top-.02,.13)],.013,model.STEEL,"Detail",5)
                for yy in (bottom+.28,top-.26):
                    model.extrusion([at(l+.10,yy,-.23),at(r-.10,yy,-.23)],.018,model.STEEL,"Detail",6)
            if facade_number in (0,1) and not (ground and floor==0) and (i+floor*3)%5==4 and (i+1)%4!=1:
                x=r+.39
                x0,y0,z0=at(x,y+.45,-.146)
                dims=(.65,.36,.26) if across[0] else (.26,.36,.65)
                model.part((x0,y0,z0),dims,model.IVORY,.033,"Detail")
                for u in (x-.22,x+.22):
                    pipe([(u,y+.14,0),(u,y+.25,-.26),(u,y+.25,0)],.021,model.STEEL)
                for k in range(5):
                    ledge(x+.15,y+.39+k*.033,-.284,.186,.014,.011,model.STEEL)
                for ri in range(2):
                    rad=.114-ri*.044
                    model.extrusion([at(x-.12+rad*cos(j*tau/12),y+.45+rad*sin(j*tau/12),-.285)
                                     for j in range(13)],.007,model.INOX,"Detail",5)
                model.extrusion([at(x+.21,y+.46,-.19),at(x+.34,y+.45,-.13),at(x+.37,y+.23,-.045)],
                                .015,model.IVORY,"Detail",6)

    quad((0,height,width,height+.52),brick)
    model.extrusion([at(0,height+.53,-.063),at(width,height+.53,-.063)],.063,TRIM,"Roof",6)


def residence(width,depth,front,brick,doors=()):
    h=5*STORY
    wall((-width/2,0),(1,0),(0,-1),width,not front,doors,brick,0)
    wall((width/2,-depth),(-1,0),(0,1),width,False,(),brick,1)
    wall((-width/2,-depth),(0,1),(1,0),depth,False,(),brick,2)
    wall((width/2,0),(0,-1),(-1,0),depth,False,(),brick,3)
    model.prism(model.round_rect(0,-depth/2,width-.12,depth-.12,.06),h-.07,h+.06,model.DARK,"Roof",.023)
    model.prism(model.round_rect(0,-depth/2,width-.33,depth-.34,.10),h+.01,h+.028,model.STONE,"Roof")
    for axis in doors:
        x=axis-width/2
        model.prism(model.round_rect(x,-depth*.7,1.62,1.44,.09),h+.064,h+.76,brick,"Roof",.033)
        model.prism(model.round_rect(x,-depth*.7,1.76,1.58,.095),h+.76,h+.87,TRIM,"Roof",.044)
        model.turn((x+1.2,h+.10,-depth*.63),[(.23,0),(.31,.15),(.31,.65),(.25,.82),(0.04,.86)],
                   model.INOX,"Detail",steps=12)
    # Projecting floor-band belt course between 1F shops and 2F-6F apartments (no coplanar overlap).
    if front:
        model.prism(model.round_rect(0,-depth/2,width+.08,depth+.08,.09),-.055,.045,TRIM,"Shell",.020)


if __name__ == "__main__":
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for name, width, depth, front, brick, doors in [
        ("xinghua_1",41.65,12.22,True,TILE,(12.925,28.675)),
        ("xinghua_2",42.25,12.22,True,PLASTER,(12.925,33.775)),
        ("xinghua_3",39.8,10.8,False,TILE,(10.2,29.6)),("xinghua_4",39.8,10.8,False,PLASTER,(10.2,29.6)),
    ]:
        model.export(name, lambda: residence(width,depth,front,brick,doors))
