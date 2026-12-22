# 星光里 Blender 资产

在项目根目录运行 Blender 5.3 的后台模式。网格以米为单位，原点位于店面门槛，Godot 的局部 +Z 为店面正面。照明、营业时段、碰撞和门头朝向由游戏场景配置。

```sh
/Applications/Blender.app/Contents/MacOS/Blender --background --factory-startup \
  --python-exit-code 1 --python tools/blender/build_starlight.py
```

在命令末尾加 `-- portal coffee` 可只重新导出门楼和咖啡店。脚本从项目内的字体生成立体字，并把程序生成的颜色与法线纹理嵌入 GLB。Godot 的导入配置将这些纹理保留在场景内。

| GLB | 内容 |
| --- | --- |
| `portal` | 弧顶钢构、开放格栅、立体字和嵌灯 |
| `moon`、`barbecue`、`convenience`、`coffee`、`echo`、`ktv`、`arcade` | 七家店铺的外壳、门窗及实装内景 |
| `hotel`、`blade` | 星光国际酒店、双面侧招灯箱 |
| `terrace`、`grill`、`flowerbox`、`planter`、`bin` | 外摆伞桌、烧烤炉、花箱、盆栽、垃圾桶 |
| `chair`、`table`、`ac`、`shelf`、`cooler`、`window` | 跨街区复用的商铺部件 |

输出在 `street/models/starlight/`。用 Godot 4.7.2 重新导入后可执行地图自检和截图：

```sh
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/map_expansion_check.gd
godot --path . --script review/map-expansion/capture_map.gd -- --starlight-only
godot --path . --script review/map-expansion/capture_orientation.gd -- --starlight-only
```

截图脚本需要图形环境。两组新图分别是自定义构图的昼夜、街道与店铺特写，以及游戏跟随相机和小地图。


## 兴华居民楼、座驾和 PBR

用同一个 Blender 后台命令分别运行下列脚本。常规自行车、电动车的车架、前叉、车轮、曲柄和踏板分开导出，停放车辆从相同造型组合导出。四栋兴华居民楼使用带独立窗洞、窗框、防盗网和女儿墙的模型。

- `build_residences.py` 导出 `xinghua_1.glb` 至 `xinghua_4.glb`。
- `build_vehicles.py` 导出自行车、电动车和复古电动车，包含独立动画部件和停放组合件。
- `build_pbr_textures.py` 将 512×512 可平铺的色图、法线图和 ORM 打包贴图写入 `street/textures/pbr/`。

专项检查 `tests/street_rework_check.gd` 可无界面运行。性能基准 `tests/street_south_benchmark.gd` 与特写脚本 `tests/street_rework_visual.gd` 需要图形环境。通过 `-- <输出目录>` 保存 PNG，性能基准同时输出逐帧统计。基准固定 1360×850、关闭垂直同步，按相同位置推进相机并暂停常规 AI 物理更新，适合复现相机与渲染负载对比。

南行比较基准可用 `-- <输出目录> --prewarm` 预热当前时段的星光里区域，或用 `-- <输出目录> --full` 执行和正式游戏启动一致的整套预热。另加 `--live` 可用正常输入、碰撞与 NPC 更新进行同路线南行采样，单独输出 `live-measurements.json`。

## 职校、文明路、城中村和滨江华府

`build_district_assets.py` 支持通过 `--` 按名称筛选。它要求 `STREET_MODEL_STAGING` 指向游戏模型目录以外的暂存目录。先重新导入导出的模型并检查三视图，再将已审模型放入 `street/models/starlight/`。

```sh
STREET_MODEL_STAGING=/tmp/beitiao-model-review blender --background --factory-startup \
  --python-exit-code 1 --python tools/blender/build_district_assets.py -- village_powerpole school_portico
blender --background --factory-startup --python-exit-code 1 \
  --python tools/blender/preview_district_assets.py -- /tmp/beitiao-model-review /tmp/beitiao-previews
```

模块保持米制尺寸，正面沿局部 +Z。道具按兼容渲染器的可见距离裁剪，同行同类资产共用 `MultiMesh`，村屋的楼层细节使用单独的低面数投影网格。街区数据继续提供碰撞范围。

| 文件名 | 内容 |
| --- | --- |
| `blade_*`、`wall_lamp` | 星光里七种双面侧挂招牌及檐下壁灯 |
| `sorting_bin`、`wheelie_*` | 分类投口、带脚踏的圆角桶身及可辨识的轮式垃圾桶 |
| `bakery_*`、`bookcase_stocked`、`repair_showcase` | 面包房弧面玻璃展柜与烘焙品、书架及手机展柜 |
| `gym_*`、`school_*` | 健身房门面、四类器械与学校的弧形层间梁和门廊 |
| `village_*` | 民房、瓦屋面、单坡金属棚、带变压器的灯杆、三轮摊车和外摆 |
| `estate_*` | 高层首层、退台楼层及屋顶、别墅、主门、铁艺围墙、喷泉和凉亭 |
| `river_rail_*` | 滨河与两座石桥的望柱、镂空石栏板、寻杖扶手和地袱 |

`tests/street_district_capture.gd` 在图形环境中采集分区截图。把已有输出目录作为用户参数传入，例如 `godot --path . --rendering-method gl_compatibility --script tests/street_district_capture.gd -- /tmp/district-review`。统计文件的 FPS 用中位帧耗时换算，原始文件同时记录 P95 帧耗时及每帧平均绘制调用。

## 车辆与街边商品

在项目根目录依次运行以下命令，重新生成车辆及零售道具并导入 Godot。脚本会覆盖对应的 GLB。需要保留的手工调整应先同步回建模脚本。

```sh
BLENDER=/Applications/Blender.app/Contents/MacOS/Blender
"$BLENDER" --background --factory-startup --python-exit-code 1 --python tools/blender/build_cars.py
"$BLENDER" --background --factory-startup --python-exit-code 1 --python tools/blender/build_vehicles.py
"$BLENDER" --background --factory-startup --python-exit-code 1 --python tools/blender/build_street_goods.py
"$BLENDER" --background --factory-startup --python-exit-code 1 --python tools/blender/build_starlight.py -- terrace
godot --headless --path . --editor --import --quit
```

- 四种轿车、面包车和三种轮组由 `build_cars.py` 生成。车头沿局部 +X，车漆和玻璃由 `vehicle_finish.gdshader` 处理。
- 骑行模型朝局部 +Z。骑行用车架、转向组件、车轮和脚踏各有独立旋转中心。修改尺寸时一并检查握把、座位、脚踏和轮胎碰撞采样。
- 露台桌椅的座位朝向和位置由 `build_starlight.py` 中的 `table` 定义。改动时同步更新 `street_nightlife_quarter.gd` 的座椅碰撞和 `street_life.gd` 中的顾客位置。
- 展示冰柜、饮品、餐盘和果摊在 Blender 内合并为各一个绘制表面。`ShopGoods` 材质在模型加载时启用顶点颜色。停放车辆按空间分组，停车碰撞按旋转后的包围盒写入街区网格。

### 手机商城和租房预览

使用 Blender 后台渲染两家商城和旧版房源的预览图，输出到 `street/phone/art/`。可在第一条命令末尾加 `-- soda headset room1` 只重建指定图。壁纸和四款应用的图标存放在 `street/phone/` 下的 SVG 文件中。

```sh
"$BLENDER" --background --factory-startup --python-exit-code 1 --python tools/blender/build_phone.py
godot --headless --path . --editor --import --quit
godot --path . --script tests/street_renewal_capture.gd -- /tmp/phone-review --phone
```

### 兴华外立面和独立住宅

`build_residences.py` 生成兴华小区的四栋楼。独立室内由 `street/homes/apartment.gd` 、`shell.gd` 和 `furnishings.gd` 生成，材质见 `interior.gdshader`，租售配置见 `street/phone/rental.gd`。现用房源卡片来自游戏内相机，改动户型后可按下列命令重新拍摄。

```sh
"$BLENDER" --background --factory-startup --python-exit-code 1 --python tools/blender/build_residences.py
godot --headless --path . --editor --import --quit
godot --path . --script tests/home_capture.gd -- /tmp/house-review
for i in 0 1 2 3 4 5; do
  cp "/tmp/house-review/unit${i}_0_card.png" "street/homes/unit${i}.png"
done
godot --headless --path . --editor --import --quit
godot --path . --script tests/street_renewal_capture.gd -- /tmp/house-street --housing
```

### 街区检查

```sh
godot --headless --path . --script tests/home_check.gd
godot --headless --path . --script tests/street_phone_check.gd
godot --headless --path . --script tests/street_renewal_check.gd
godot --headless --path . --script tests/map_expansion_check.gd
godot --headless --path . --script tests/street_repair_check.gd
godot --headless --path . --script tests/street_rework_check.gd
```

有图形环境时可生成实机截图和帧时间报告。输出目录置于项目外时，Godot 不会把截图作为游戏资源导入。

```sh
godot --path . --script tests/street_startup_check.gd
godot --path . --script tests/street_renewal_capture.gd -- /tmp/street-renewal
godot --path . --script tests/street_day_benchmark.gd -- --prewarm --ride --menus
godot --path . --script tests/street_day_benchmark.gd -- --prewarm --ride --menus --native
godot --path . --script tests/street_south_benchmark.gd -- /tmp/street-renewal --full --live
```

白天测试关闭垂直同步，每帧更新一次 1/60 秒的模拟，依次渲染主街横移 540 帧、实际电动车输入 210 帧、反复切换手机与背包等界面 300 帧。默认按 1360×850 测量，`--native` 使用项目的 1440×900 窗口。`--prewarm` 执行启动阶段预热，采样不含启动和读图。日志的 `over_16ms` 按 1000/60 毫秒计算。夜间 `--live` 使用引擎的实时物理更新。截图脚本包含跟随镜头和为检查模型设置的近景机位。
