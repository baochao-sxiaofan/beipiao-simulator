# 北漂模拟器（Beipiao Simulator）

一款基于 **Godot 4** 打造的 3D 现实题材生活模拟与探索游戏。玩家将在一座充满烟火气的真实感城郊/县城街区中谋生、租房、进修职业技能、结识形形色色的普通人，并一步步在老城区与新城区之间闯出自己的路。

> 视觉基调：低饱和灰黄胶片滤镜 + 细腻建筑素描轮廓线 + 高精度程序化写实街景与室内陈设。

---

## 整体规划效果图

### 《大多数》风格城市立体微缩总览
![城市立体总览](docs/design/county_town_isometric_map.jpg)

### 城市功能分区平面规划图
![城市规划平面图](docs/design/county_master_plan_map.jpg)

---

## 当前实机画面预览

| 街景总览（西侧职校 L 型楼） | 兴华职业技术学校大门与大厅 |
| :---: | :---: |
| ![街景总览](docs/screenshots/street_wide.png) | ![职校大门](docs/screenshots/school_portal.png) |

| 力健健身房（商用 Matrix 器材） | 启明书店（西西弗风格室内） |
| :---: | :---: |
| ![健身房](docs/screenshots/gym_front.png) | ![书店室内](docs/screenshots/bookstore_interior.png) |

---

## 运行环境与操作说明

- **引擎版本**：Godot 4.7+（GL Compatibility 渲染器）
- **主场景**：`res://street/commercial_street.tscn`
- **基础按键**：
  - `WASD`：移动
  - `Shift`：奔跑（消耗体力）
  - `1` / `2`：切换骑行自行车（跑步 1.5 倍速）/ 电动车（跑步 2 倍速）
  - `E`：与 NPC 交谈、进店互动、扫码骑行共享单车（¥2）
  - `B`：打开背包（吃东西恢复饱食度，提高体力上限与恢复速度）

---

## 目录结构

```text
├── project.godot              # Godot 项目配置（北漂模拟器）
├── main.tscn                  # 项目入口场景
├── assets/                    # 中文字体资源
├── scripts/                   # 通用基础脚本、字体与像素/纸张着色器
├── street/                    # 核心 3D 街道场景、程序化建筑与玩法逻辑
│   ├── commercial_street.tscn # 主街道场景
│   ├── street_west_district.gd    # 西侧职校 L 型楼、电动车行、手机维修与河滨公园
│   ├── street_west_storefronts.gd # 高精度书店、健身房与职校大厅组件
│   ├── street_frontages.gd        # 兴华老小区（4 栋楼）与商贸街临街商铺
│   ├── street_wenming_road.gd     # 河对岸文明路餐饮街
│   ├── street_east_district.gd    # 东侧城中村、农贸市场与旧厂房区
│   ├── street_player_vehicles.gd  # 骑行自行车/电动车模型与姿势
│   ├── street_hud.gd              # 饱食度、体力条、资金与时间 HUD
│   └── street_dialogue.gd         # NPC 对话、消费与支线交互
└── docs/                      # 设计思路与美术概念稿
    ├── GAME_DESIGN.md         # 完整游戏策划案与地图/技能/剧情思路
    ├── design/                # 城市规划图、建筑效果图与概念设计稿
    └── screenshots/           # Godot 实机渲染参考图
```

详细策划案请查阅：[docs/GAME_DESIGN.md](docs/GAME_DESIGN.md)。
