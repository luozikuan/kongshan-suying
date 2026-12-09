# 修改单个按键样式

以空山素影的 Q 键为例，下面两种方法都把常态键帽改成米色，给小写和大写各指定一张前景图，并保留原有的输入、滑动和长按动作。中文拼音 26 键和英文 26 键共用这套布局代码。

| 方法 | 修改位置 | 适用场景 |
| --- | --- | --- |
| 在按键定义中写 `style` | `Layout26.libsonnet` 中的 `qButton.style` | 直接修改单个键，沿用所在布局的默认样式 |
| 派生一套布局样式 | `Pinyin26.libsonnet` 中的 `letter(buttons.qButton)` | 在布局中指定样式，或让多个键复用同一套样式 |

## 共用的图片示例

在采用的方法所对应的文件里声明 `keyImage`。两种状态共用同一张图时，`normalImage` 和 `highlightImage` 都要填写。

```jsonnet
local keyImage(id) = {
  buttonStyleType: 'fileImage',
  contentMode: 'scaleToFill',
  normalImage: { file: 'letters', image: id },
  highlightImage: { file: 'letters', image: id },
};
```

把 `letters.png` 和同名的 `letters.yaml` 放入皮肤包的 `light/resources/` 和 `dark/resources/`。在描述文件中用 `rect` 定义切片的像素位置和尺寸。下面假设两张带透明背景的前景图横向排列，每张为 108 × 144 像素。

```yaml
q_fg:
  rect: { x: 0, y: 0, width: 108, height: 144 }
q_upper_fg:
  rect: { x: 108, y: 0, width: 108, height: 144 }
```

## 方法一：在按键定义里覆盖样式

在现有的 `qButton` 内加入下面的字段，与 `name`、`params` 同级。`background` 里的字段会合并到默认几何背景上，所以这里可以只写要改的颜色和圆角。

```jsonnet
style: {
  background: {
    normalColor: '#DED6C8',
    highlightColor: '#BEB2A1',
    cornerRadius: 8,
  },
  foreground: keyImage('q_fg'),
  uppercased: {
    foreground: keyImage('q_upper_fg'),
  },
},
```

如果想把大写动作和外观放在一起，可以把上例的 `style.uppercased` 移到现有的 `params.uppercased.style`。例如，Q 键现有的 `params.uppercased` 可以写成：

```jsonnet
uppercased: {
  action: { character: 'Q' },
  style: {
    foreground: keyImage('q_upper_fg'),
  },
},
```

两处同时定义时，`params.uppercased.style` 覆盖同名字段。 [按键定义](Layout26.libsonnet) · [状态合并代码](../Styles/BasicStyle.libsonnet)

## 方法二：从字母键样式派生

在 `Pinyin26.libsonnet` 的 `keyboardLayout` 里，紧接现有的 `letter(button)` 定义，加入：

```jsonnet
local qButtonStyle = basicStyle.alphabeticStyle + {
  background+: {
    normalColor: '#DED6C8',
    highlightColor: '#BEB2A1',
    cornerRadius: 8,
  },
  foreground: keyImage('q_fg'),
  uppercased+: {
    foreground: keyImage('q_upper_fg'),
  },
};
```

把 Q 键原来的布局节点替换成：

```jsonnet
letter(buttons.qButton) { style: qButtonStyle },
```

外层 `+` 保留基类的隐藏方法 `renderButton`，布局用它生成 YAML。`background+:` 保留原有的几何类型、边缘颜色等字段。如果要把整层背景换成 PNG，可写 `background: keyImage('q_bg')`，并在图片描述里增加 `q_bg` 切片。默认 `foreground` 是函数，换图时用 `foreground:` 替换它。

布局上的 `style` 需要保留 `renderButton`。`std.mergePatch(basicStyle.alphabeticStyle, ...)` 会丢掉这个隐藏字段，在布局里调用时会报错。 [26 键布局](../Components/Pinyin/Pinyin26.libsonnet) · [布局调用](../Styles/KeyboardLayout.libsonnet) · [布局样式定义](../Styles/BasicStyle.libsonnet)

## 样式字段和覆盖顺序

- `background` 控制键帽，`foreground` 控制主字形，`swipeUp` 和 `swipeDown` 控制键面上的滑动提示。这四项可以是样式对象，也可以是返回样式对象的 `function(p)`，例如用 `p.isDark` 选择深浅色图片。滑动提示的显示位置由 [Settings.libsonnet](../Settings.libsonnet) 控制。
- `uppercased`、`capsLocked` 和 `preediting` 可以覆盖相应状态的样式。要改状态下的动作，把 `action` 写进对应的 `params` 状态块。
- 同一个键同时使用两种写法时，顺序是**布局节点的 `style` → 按键定义的 `style` → 当前状态的样式覆盖**。例如，改了布局样式里的 Q 键背景，但按键定义也给了背景颜色，最终会使用按键定义里的颜色。
