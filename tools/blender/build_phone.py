"""Render the two storefronts' product photography and 85同城 room previews.
Blender --background --factory-startup --python build_phone.py [-- asset ...]
"""
import math
import sys
from pathlib import Path
from math import pi, cos, sin
import bpy
from mathutils import Vector

OUT = Path(__file__).resolve().parents[2] / 'street/phone/art'
OUT.mkdir(exist_ok=True, parents=True)
ONLY = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
scene = bpy.context.scene
scene.render.engine = 'CYCLES'
scene.cycles.samples = 12
scene.cycles.use_denoising = True
scene.cycles.max_bounces = 4
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = 'PNG'
scene.render.image_settings.color_mode = 'RGB'
scene.view_settings.view_transform = 'AgX'
scene.view_settings.look = 'AgX - Medium High Contrast'
scene.world.use_nodes = True
scene.world.node_tree.nodes['Background'].inputs[0].default_value = (.62,.64,.71,1)
materials = {}
white, navy, sun, gold, steel, ink = 'fff8ed', '203651', 'ffa124','eab671','b6bcc3','171a23'


def paint(obj, color, metal=0):
    if (color,metal) not in materials:
        mat = bpy.data.materials.new(color)
        mat.use_nodes = True
        shader = mat.node_tree.nodes['Principled BSDF']
        rgb = tuple((v / 255)**2.2 for v in bytes.fromhex(color))
        shader.inputs['Base Color'].default_value = (*rgb,1)
        shader.inputs['Metallic'].default_value = metal
        shader.inputs['Roughness'].default_value = .31 if metal else .52
        materials[color,metal] = mat
    obj.data.materials.append(materials[color,metal])
    return obj


def finish(color, radius, metal):
    obj = bpy.context.object
    if radius:
        bevel = obj.modifiers.new('Fillet','BEVEL')
        bevel.width = radius
        bevel.segments = 6
        obj.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
        for face in obj.data.polygons:
            face.use_smooth = True
    return paint(obj, color, metal)


def block(x,y,z,w,d,h,c,r=0,metal=0):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(x,y,z))
    obj = bpy.context.object
    obj.scale = (w,d,h)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    return finish(c,r,metal)


def cyl(x,y,z,r,h,c,bevel=.008,metal=0,top=None):
    bpy.ops.mesh.primitive_cone_add(vertices=64,radius1=r,radius2=top or r,depth=h,location=(x,y,z))
    return finish(c,bevel,metal)


def oval(x,y,z,w,d,h,c):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=20,location=(x,y,z))
    obj = bpy.context.object
    obj.scale = (w,d,h)
    for f in obj.data.polygons:
        f.use_smooth = True
    return paint(obj,c)


def word(x,y,z,txt,size,c,angle=pi/2):
    bpy.ops.object.text_add(location=(x,y,z),rotation=(angle,0,0))
    obj = bpy.context.object
    obj.data.body = txt
    obj.data.size = size
    obj.data.align_x = obj.data.align_y = 'CENTER'
    obj.data.extrude = .002
    paint(obj,c)


def light(pt, power, spread, rgb=(1,.95,.88), focus=(0,0,0)):
    bpy.ops.object.light_add(type='AREA',location=pt)
    obj = bpy.context.object
    obj.rotation_euler = (Vector(focus)-Vector(pt)).to_track_quat('-Z','Y').to_euler()
    obj.data.energy = power
    obj.data.shape = 'DISK'
    obj.data.size = spread
    obj.data.color = rgb


def shot(name,bg,scale,focus=.5,cam=(2,-6,3),room=False):
    if ONLY and name not in ONLY:
        return
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)
    scene.render.resolution_x,scene.render.resolution_y = (720,420) if room else (540,430)
    bpy.ops.object.camera_add(location=cam)
    scene.camera = camera = bpy.context.object
    target = (0,.4,focus) if room else (0,0,focus)
    camera.rotation_euler = (Vector(target)-Vector(cam)).to_track_quat('-Z','Y').to_euler()
    if room:
        camera.data.lens = 23
        light((-2,-.7,2.4),210,1.7,focus=(.3,1,.7))
        light((2.55,1.58,1.9),320,1.8,(.85,.94,1),(0,1,.7))
        bedroom(int(name[-1]))
    else:
        camera.data.type = 'ORTHO'
        camera.data.ortho_scale = scale
        light((-3,-3,5),470,3.5)
        light((2,2,4),350,2.5,(.88,.95,1))
        block(0,0,-.04,100,100,.08,bg)
        globals()[name]()
    scene.render.filepath = str(OUT/(name+'.png'))
    bpy.ops.render.render(write_still=True)


def soda():
    for x,y,col,tag in [(-.385,.12,'ffae14','SUN'),(.32,-.1,'f75921','POP')]:
        cyl(x,y,.715,.35,1.43,steel,.065,.68)
        cyl(x,y,.72,.369,1.34,col,.06)
        cyl(x,y,1.438,.308,.02,steel,.008,.85)
        oval(x,y+.09,1.45,.062,.12,.01,ink)
        word(x,y-.38,.92,tag,.228,white)
        word(x,y-.38,.72,'O R A N G E',.059,white)
        oval(x,y-.352,.352,.182,.024,.182,white)
        oval(x,y-.369,.352,.157,.015,.157,sun)
        oval(x+.08,y-.37,.532,.072,.017,.033,'63962e').rotation_euler.y = -.4


def cup():
    for x,y,c in [(-.34,.36,'ffd586'),(.076,-.39,'e87459')]:
        bpy.ops.mesh.primitive_torus_add(major_radius=.226,minor_radius=.064,
            location=(x+.42,y,.46), rotation=(pi/2,0,0))
        paint(bpy.context.object,c)
        cyl(x,y,.45,.421,.9,c,.055)
        cyl(x,y,.9,.385,.003,'6d3828',0)
        word(x,y-.427,.44,'morn.',.148,white)


def noodles():
    for x,y,c in [(-.39,.17,'f3ab1e'),(.38,-.09,'d92913')]:
        cyl(x,y,.508,.363,1,c,.03,top=.483)
        cyl(x,y,.991,.51,.048,white,.018)
        cyl(x,y,1.018,.488,.01,c,.003)
        word(x,y,1.029,'HOT!',.26,white,0)
        word(x,y-.448,.642,'HOT!',.21,white,1.45)
        word(x,y-.435,.47,'N O O D L E S',.056,white,1.45)
        for i in range(3):
            oval(x-.08+i*.084,y-.39,.218,.027,.022,.08,sun).rotation_euler.y = .32


def tissue():
    for i,c in enumerate(['87a9d8','6898ac','b4ccd6']):
        z = .189+i*.378
        block(0,0,z,1.48,.91,.38,c,.08)
        word(0,-.462,z,'soft     120',.17,white)
        for s in [-1,1]:
            oval(.53*s,-.452,z,.105,.01,.105,white)
        oval(0,0,z+.19,.48,.115,.007,navy)
    for i in [-1,0,1]:
        block(i*.05,i*.055,1.26,.73,.014,.26,white,.005).rotation_euler.y = .15*i


def cookies():
    for x,y,n in [(-.46,.15,5),(.47,-.14,3)]:
        for i in range(n):
            z = .1+.205*i
            for dz,c in [(-.061,'64341c'),(0,'ffebe0'),(.061,'77412b')]:
                cyl(x,y,z+dz,.462,.076,c,.02)
            for j in range(14):
                a = 2*pi*j/14
                oval(x+.361*sin(a),y+.361*cos(a),z+.097,.04,.04,.014,'784226')
            word(x,y,z+.103,'COCO',.177,'aa7047',0)


def shirt(coat=False):
    c = 'a77853' if coat else '6689b6'
    edge = '70462d' if coat else 'ebedf8'
    block(0,0,.096,1.23,1.63,.19,c,.083)
    for side in (-1,1):
        block(.746*side,.412,.081,.401,.627,.144,c,.07).rotation_euler.z = .42*side
        block(.85*side,.165,.082,.401,.052,.143,edge,.021).rotation_euler.z = .42*side
    oval(0,.697,.169,.285,.154,.043,edge)
    oval(0,.707,.18,.243,.115,.041,navy)
    if coat:
        for side in (-1,1):
            block(.154*side,.413,.217,.18,.65,.065,'c19771',.023).rotation_euler.z = -.454*side
            block(.34*side,-.41,.19,.237,.047,.043,edge,.02).rotation_euler.z = .46*side
        block(0,-.34,.187,.054,.89,.041,edge,.012)
        for i in range(4):
            cyl(0,-.62+.224*i,.22,.038,.02,ink)
    else:
        word(0,.115,.195,'COAST',.211,white,0)
        word(0,-.054,.195,'SINCE    1985',.056,white,0)


def coat():
    shirt(True)


def headset():
    for i in range(81):
        a = pi*i/80
        part = block(.77*cos(a),0,.92+.77*sin(a),.113,.31,.079,'ded6c6',.025)
        part.rotation_euler.y = -a
    for s in [-1,1]:
        block(.77*s,0,.735,.086,.183,.48,steel,.042,.9)
        for x,r,h,c in [(.454,.362,.26,'877a69'),(.624,.41,.179,'dac7af'),(.731,.351,.207,'f9eee0')]:
            cyl(x*s,0,.416,r,h,c,min(.092,h*.43)).rotation_euler.y = pi/2
        cyl(.834*s,0,.416,.221,.013,gold,.005,.65).rotation_euler.y = pi/2
        cyl(.846*s,0,.416,.212,.015,'ebdfc9',.005,.3).rotation_euler.y = pi/2


def keyboard():
    block(0,0,.112,2.49,1.105,.22,navy,.093)
    for i in range(5):
        for j in range(12):
            if i == 0 and 3<j<9:
                continue
            space = i == 0 and j==3
            col = sun if (i,j) in [(4,0),(2,11)] else '74859a' if i==0 or j in [0,11] else white
            x = 0 if space else (j-5.5)*.196
            y = (i-2)*.207
            block(x,y,.253,1.15 if space else .186,.189,.146,col,.025)
            if not space:
                word(x,y,.329,'QWERTYUIOPASDFGHJKLZXCVBNM1234567890'[(i*12+j)%36],.066,navy,0)


def watch():
    block(0,0,.134,.563,2.1,.26,'d55320',.113)
    for s in [-1,1]:
        for j in range(6):
            block(0,s*(.608+j*.075),.217,.54,.059,.126,'ff6426',.029)
    block(0,0,.318,.99,1.145,.318,'d6c8bb',.156,.76)
    block(0,0,.432,.91,1.043,.173,ink,.086)
    cyl(.503,0,.357,.103,.081,steel,.024,.7).rotation_euler.y=pi/2
    word(0,.151,.524,'10',.494,'ff6426',0)
    word(0,-.188,.524,'09',.494,white,0)


def phone():
    block(0,0,.091,.91,1.899,.18,'626cbb',.089,.54)
    block(0,.564,.174,.739,.631,.117,'838ccb',.056,.36)
    for x,y in [(-.16,.444),(-.16,.713),(.144,.58)]:
        for z,r,c in [(.238,.145,steel),(.254,.128,ink),(.27,.076,navy),(.28,.056,'0b1123')]:
            cyl(x,y,z,r,.034,c,.009,.55)
        oval(x-.016,y+.025,.297,.012,.012,.003,white)
    word(0,-.543,.184,'S  1  9',.098,white,0)


def coffee():
    block(-.361,.256,.73,.89,.65,1.46,'462822',.025)
    word(-.361,-.073,1.122,'Nº 8',.265,gold)
    word(-.361,-.073,.89,'C O L D    B R E W',.057,white)
    for x,y in [(.61,.156),(.193,-.335)]:
        cyl(x,y,.478,.261,.96,'381e15',.071)
        cyl(x,y,.99,.176,.225,'381e15',.035)
        cyl(x,y,1.132,.181,.114,gold,.019,.65)
        cyl(x,y,.471,.264,.616,'e7ddcc')
        word(x,y-.27,.526,'Nº 8',.138,'462822')
        word(x,y-.27,.391,'COFFEE',.064,'462822')


def bedroom(tier):
    bed = [1.15,1.66,2.04][tier]
    wall = ['ddd5c3','809aa7','776453'][tier]
    cover = ['90aabb','ece9df','c0aa91'][tier]
    for i in range(24):
        block(0,-2.52+i*.24,-.032,6.4,.239,.064,['a47c58','bc9569','b48f6a'][i%3])
    block(0,2.54,1.8,6.3,.08,3.6,wall)
    block(-2.94,.1,1.75,.12,5,3.5,'eee3d2')
    block(2.92,.1,1.75,.12,5,3.5,'e2e5ed')
    block(2.697,.98,1.694,.04,2.37,2.6,'ffffff')
    for i in range(4):
        block(2.654,.98-1.19+.79*i,1.69,.055,.046,2.6,steel)
    for s in [-1,1]:
        for i in range(7):
            cyl(2.53+.066*cos(3*i),.98+1.26*s+.083*i,.1+1.438,.084,2.86,cover)
    block(-.12,.84,.014,bed+1.55,2.81,.028,'bda890',.012)
    block(-.12,2.375,.7,bed+.25,.132,1.37,'74472a',.041)
    block(-.12,1.119,.223,bed,2.375,.385,'633f2b',.047)
    block(-.12,1.09,.485,bed+.044,2.41,.273,white,.106)
    block(-.12,.85,.625,bed+.123,1.911,.252,cover,.123)
    block(-.12,.351,.714,bed+.142,.466,.143,wall,.064)
    for s in [-1,1]:
        block(-.12+s*bed*.25,1.968,.763,bed*.48,.544,.31,white,.145).rotation_euler.x=.24
        block(-.12+s*(bed*.5+.417),1.94,.298,.547,.588,.569,'936446',.035)
        cyl(-.12+s*(bed*.5+.417),1.94,.823,.021,.54,gold)
        cyl(-.12+s*(bed*.5+.417),1.94,1.123,.204,.26,white,top=.139)
    for j in range(tier+1):
        x = (j-tier*.5)*.68
        block(x,2.45,2.018,.584,.077,.782,ink)
        block(x,2.4,2.018,.536,.021,.732,white)
        oval(x,2.386,2.12,.172,.009,.172,['b75735','d8a340','465669'][j])
        block(x,2.378,1.907,.439,.012,.198,wall)
    block(-2.41,.81,1.267,.86,2.78,2.51,'aa805a',.016)
    for i in range(4):
        block(-1.96,-.206+i*.68,1.266,.064,.671,2.478,'d6b992',.015)
        block(-1.91,-.018+i*.68,1.215,.061,.031,.39,ink,.013)
    if tier==2:
        for i in range(46):
            block(-2+i*.106,2.473,.694,.061,.029,1.36,'463225')
        block(.01,-.487,.211,1.88,.598,.35,'634737',.078)
        block(.01,-.487,.417,1.931,.617,.169,'dbc6ac',.082)
    elif tier==0:
        block(1.621,1.12,.402,.94,1.67,.763,'c69c72',.018)
        block(1.617,1.12,.81,1.054,1.71,.062,'835538',.018)
        block(1.562,1.598,1.072,.563,.091,.394,ink,.041)
        block(1.562,1.544,1.072,.525,.013,.358,navy)


shot('soda','ffc354',2.34,.738,(1,-6,2.3))
shot('noodles','ffb594',2.33,.495,(1,-6,3.36))
shot('cup','faddbf',2.39,.463,(1,-6,3.4))
shot('tissue','b4d9ee',2.47,.675,(2,-6,3))
shot('cookies','ffe6b1',2.36,.49,(1,-6,3.45))
shot('shirt','dbe1ef',2.48,.076,(1,-2,8))
shot('headset','c6af99',2.64,.859,(4,-5,2.18))
shot('keyboard','849aba',3.16,.13,(2,-3,4))
shot('coffee','c49c7f',2.62,.674,(1,-6,2.52))
shot('watch','d5c9bf',2.83,.175,(-3,-3,6))
shot('coat','dfcdbf',2.58,.117,(1,-2,8))
shot('phone','b6b8dd',2.78,.154,(-2,-4,6))
for i in range(3):
    shot('room'+str(i),None,0,1.13,[(.03,-2.62,1.48),(.94,-2.91,1.53),(-1,-3.1,1.33)][i],True)
