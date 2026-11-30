# Baseus 25W MagSafe

按两个上传的 STL 截面重建的充电器底座和锁紧螺母，单位为毫米。
打开 [baseus-25w-magsafe.scad](./baseus-25w-magsafe.scad) 可同时查看两件。默认尺寸沿用原文件的热床位置。放大底座时，螺母会向外移，为裙边留出间距。
单件入口以各自的轴线为 XY 原点，保留原件的朝向和 `Z=0` 底面。

- [base.scad](./base.scad) 对应 `obj_1_组合体.stl`。底座有走线缺口、七瓣球窝和外螺纹。`magsafe_base()` 的 `ball_diameter` 和 `finger_gap` 默认为 17 和 1.6 mm。
- [nut.scad](./nut.scad) 对应 `obj_2_Body1.stl`。锁紧螺母有六个握持凸瓣。`magsafe_nut()` 的 `fit_offset` 为内螺纹半径增量，正值使配合变松。`grip_scale` 控制凸瓣起伏。
- [common.scad](./common.scad) 定义两件共用的右旋螺纹。改变螺距时可统一修改 `joint_pitch()`，默认值为 2 mm。

原底座含有重叠壳体。源码按实体轮廓重建，并保留中心柱周围的封闭环腔。
圆角、螺纹牙形和握持凸瓣按网格截面拟合。所有几何都在本目录的 SCAD 源码中。

## 修改充电盘槽内径和外环高度

在 `base.scad` 顶部或 OpenSCAD 的自定义面板中设置尺寸，单位为毫米。保存源文件后，单件和组合入口共用这些设置。

- `charger_cavity_diameter = 56.156;` 控制底面大圆槽直壁处的直径。
- `charger_skirt_height = 4.141;` 控制外环从底边（打印面 `Z=0`）到槽内靠外圈的水平台阶的高度。环高取正数。走线口随环高贯通到台阶，较矮的环会自动缩小边缘圆角。

内径取正数。裙边单侧壁厚为 2.02 mm，因此 **裙边外径 = 槽内径 + 4.04 mm**。默认内径 56.156 mm 对应外径 60.196 mm。槽底台阶随内径调整，走线缺口一直通到裙边外侧。

球窝配合 17 mm 球头，其根部直径为 24.30 mm。若裙边外径小于这个尺寸，整件最宽处在球窝根部。极小内径下，走线开口会随槽径收窄，实际装配还需容纳线缆。

下面的命令导出内径 70 mm、裙边外径 74.04 mm、环高 8 mm 的底座。

```sh
openscad -D 'charger_cavity_diameter=70' -D 'charger_skirt_height=8' --export-format binstl -o base_70x8.stl base.scad
```

## 导出

在本目录运行以下命令，也可分别打开两个单件入口，按 F6 渲染后导出 STL。

```sh
openscad --export-format binstl -o base_rebuilt.stl base.scad
openscad --export-format binstl -o nut_rebuilt.stl nut.scad
```
