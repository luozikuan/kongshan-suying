按键修改说明
----------------

本文件是对键盘按键功能进行自定义修改的说明。

键盘按键功能设置位于 `jsonnet/Buttons/` 文件夹下。
各文件及包含的按键对应如下：
- README.md：本说明文件。
- Common：一些通用按键功能，例如shift, space, enter 等。
- Layout9: 九宫格键盘。
- Layout14: 14键布局。
- Layout17：林氏乱序17键布局。
- LayoutKouKou：口口双拼（格道乱序17键）布局。
- Layout18：18键布局。
- Layout26：26 键中文和英文键盘。
- LayoutNumeric：数字键盘。
- LayoutBopomofo：注音键盘。
- LayoutSigma: 西戈码键盘。
- Toolbar：工具栏和浮动面板中的按键。

按键的具体配置语法可以参考后面的「按键语法说明」部分。

修改步骤：
1. 关闭本 README.md 文件。
2. 打开同一文件夹下需要修改的按键文件，例如 `Layout26.libsonnet`。
3. 根据需要修改对应按键的功能配置，修改完后保存文件。
4. 回到元书皮肤界面，长按皮肤，选择「运行 main.jsonnet」生效。


-----------------
以下是按键语法说明


## 声明
「空山素影」皮肤并未直接使用元书官方提供的部分关键字，而是扩展了一套按键语法，以支持用更简单的方式来定义按键行为。

以下描述的扩展语法仅在「空山素影」皮肤中有效，其他皮肤可能无法使用此语法。

## 按键语法说明
一个常规的按键定义如下：

```jsonnet
aButton: {
  name: 'aButton',
  params: {
    action: { character: 'a' },

    uppercased: {
      action: { character: 'A' }
    },

    swipeUp: {
      action: { character: '!' }
    },

    swipeDown: {
      action: { shortcut: '#selectText' },
      text: '全'
    },

    longPress: [
      {
        action: { shortcut: '#左手模式' },
        systemImageName: { ios: 'keyboard.onehanded.left', android: 'mobile_hand_left'}
      },
    ],
  },
},
```

### swipeUp，swipeDown 上下划动配置

其中 `swipeUp` 和 `swipeDown` 中可以配置新的 action 和前景，覆盖默认的按键配置，例如`swipeUp: { action: { character: '!' } },` 会将上划动作设置为`!`，并且将上划字符`!`显示在合适的位置。

前景显示会通过 action 自动推导，对于无法推导的情况，可以手动添加 `text` 或 `systemImageName` 来指定显示内容，例如下划的 `#selectText` 无法推导，就指定了 `text: '全'`。


### uppercased 大写配置

`uppercased` 在 Shift 激活时覆盖常态配置，也适用于大写锁定和按住 Shift 时的组合键。`capsLocked` 仅在大写锁定时覆盖上一层。省略的字段沿用常态层配置。

```jsonnet
uppercased: {
  action: { character: 'A' },
  swipeUp: { action: { character: '?' } },
},
capsLocked: {
  // 继续输入 A，沿用上滑的问号，清空下滑动作。
  swipeDownAction: null,
},
```

可在状态块内直接使用元书的动作和样式字段，例如 `swipeUpAction` 和 `foregroundStyle`。直接填写的字段优先于简写生成的同名字段。对动作或样式引用显式填写 `null` 可以清空继承值。


### capsLocked 大写锁定状态配置
`capsLocked` 可以叠加在 `uppercased` 大写配置之上指定动作或外观。下面的 Shift 键只替换锁定态图标，点击动作仍为 `shift`。

```jsonnet
shiftButton: {
  name: 'shiftButton',
  params: {
    systemImageName: { ios: 'shift', android: 'shift'},
    action: 'shift',

    uppercased: { systemImageName: { ios: 'shift.fill', android: 'shift.fill'}, },

    # 大写锁定状态下显示的图标
    capsLocked: { systemImageName: { ios: 'capslock.fill', android: 'shift_lock.fill'}, },
  },
},
```


### longPress 长按列表
`longPress` 是按键长按菜单的配置，它是一个列表，可以添加多个菜单项。如果需要指定初始选中项，可以在希望的菜单项中添加 `selected: true`，如果没有指定 `selected: true`，则默认选择中间（奇数）或中间靠右（偶数）的菜单项。例如:
```jsonnet
pButton: {
  name: 'pButton',
  params: {
    action: { character: 'p' },

    longPress: [
      {
        action: { character: 'p' },
      },
      {
        action: { character: '0' },
      },
      {
        action: { character: 'P' },
        selected: true,  # 初始选中项
      },
    ],
  },
},
```

### longPressGrid 长按符号网格

在按键的 `params.longPressGrid.rows` 中按行填写菜单项。每个可选格子写一个带 `action` 的对象，空位写 Jsonnet 的 `null`，也可以写字符串 `'~'`。各行长度可以不同。

给现有 F 键添加方向网格时，将下面的 `longPressGrid` 块复制到它的 `params` 中，保留原有的大写和划动配置。点按仍输入 `f`，长按时四个箭头围绕键帽显示。

坐标从 0 开始。`anchor` 将中心空格对齐 F 键，`selected` 指定打开网格时高亮上箭头。省略 `anchor` 时面板显示在按键上方；省略 `selected` 时初始没有高亮项。

```jsonnet
fButton: {
  name: 'fButton',
  params: {
    action: { character: 'f' },
    longPressGrid: {
      rows: [
        [null, { action: { sendKeys: 'up' }, text: '↑' }, null],
        [{ action: { sendKeys: 'left' }, text: '←' }, null, { action: { sendKeys: 'right' }, text: '→' }],
        [null, { action: { sendKeys: 'down' }, text: '↓' }, null],
      ],
      anchor: { row: 1, col: 1 },
      selected: { row: 0, col: 1 },
    },
  },
},
```

示例中的箭头由菜单项的 `text` 指定，也可以用 `systemImageName` 或 `assetImageName` 显示图标。省略标签时，`character` 和 `symbol` 动作使用自身的字符作为文字。其他动作（如 `sendKeys`）只保留动作，格子仍可选中。

网格支持 `size`（单格尺寸）、`spacing`、`insets`、`offset`、`moveStep`、`moveThreshold`、`backgroundStyle` 和 `selectedBackgroundStyle`。网格默认使用长按菜单的实色背景。设置 `anchor` 可以调整面板位置；显式设置 `backgroundStyle` 可以替换面板背景。

同一个键可以同时配置 `longPressGrid` 和 `longPress`。元书优先使用有效的网格，单行菜单可供旧版客户端使用。[元书文档 · 长按符号网格](https://ihsiao.com/apps/hamster/v3/docs/guides/skins/hintsymbolsgrid/)

### OnAlphabetic 当切换到英文键盘时的配置
注意此选项只能在两个场景使用：
1. 26 键布局的按键中使用，这些按键大部分位于 `jsonnet/Buttons/Layout26.libsonnet` 文件中，少部分位于 `jsonnet/Buttons/Common.libsonnet` 文件中。
2. 英文键盘切到行式数字键盘(row)时使用，这些按键位于 `jsonnet/Buttons/LayoutNumeric.libsonnet` 文件中。

`OnAlphabetic` 可以用来配置按键在切换到英文键盘（或英文行式数字键盘）时的显示和行为，例如逗号键，在中文键盘下显示中文逗号，在英文键盘下显示英文逗号，写法如下：

```jsonnet
commaButton: {
  name: 'commaButton',
  params: {
    action: { character: ',', },
    text: '，',
    center: { y: 0.52 },

    swipeUp: {
      action: { character: '.' },
      text: '。',
      center: { y: 0.3 }
    },

    OnAlphabetic: {
      text: ',', center: { y: 0.48 },
      swipeUp: { text: '.', center: { y: 0.28 } },
    }
  },
},
```

货币符号，在行式数字键盘下显示为￥，在英文键盘下显示为$，配置如下：

```jsonnet
// 货币符号
moneyButton: {
  name: 'moneyButton',
  params: {
    action: { character: '$' },
    text: '¥',

    OnAlphabetic: {
      text: '$',
    },
  },
},
```

### preediting 和 states

`preediting` 在 RIME 里有未上屏编码时生效。把它写在按键的 `params` 里，例如让数字键在输入中变成分词键：

```jsonnet
params: {
  action: { keyboardType: 'numeric' },
  text: '123',
  preediting: {
    action: { character: "'" },
    text: '分词',
  },
},
```

`states` 使用[元书的原生条件](https://ihsiao.com/apps/hamster/v3/docs/guides/skins/v2/states/)。
每项必须有一个 `when` 对象，匹配项按列表顺序覆盖。以下配置同时修改英文模式下的文字和上滑动作，并给该模式下的大写态单独指定文案：

```jsonnet
params: {
  action: { character: ',' },
  text: '，',
  swipeUp: { action: { character: '.' }, text: '。' },
  states: [
    {
      when: { rimeOption: { name: 'ascii_mode', value: true } },
      action: { character: '.' },
      text: '.',
      swipeUp: { action: { character: ',' }, text: ',' },
      uppercased: { text: '·', swipeDownAction: null },
    },
  ],
},
```

各覆盖块仍支持 `text`、`systemImageName`、`assetImageName`、`swipeUp`、`swipeDown` 和 `style`。

用 `when: { lastAction: { shortcut: '#copy' } }` 匹配上一按键动作。用 `when.skinState` 与 `setSkinState` 或 `toggleSkinState` 实现持续切换。`when` 中的动作按元书实际收到的值填写，例如英文独立键盘会把普通的 `character` 按键动作转换成 `symbol`。

## 给单个按键设置样式

布局的 `style` 可以填 `'alphabetic'`（默认）、`'system'`、`'color'`，也可以填从
`BasicStyle.libsonnet` 导出的 `baseStyle`、`alphabeticStyle`、`systemStyle`、`colorStyle` 派生的对象。
浮动面板继续用 `'floating'`。覆盖顺序为布局样式 → 按键的 `style` → 当前状态块的 `style`。

例如，在 `Components/Pinyin/Pinyin26.libsonnet` 的 `keyboardLayout` 中，
在现有的 `letter(button)` 定义之后增加：

```jsonnet
local homeKeyStyle = std.mergePatch(basicStyle.alphabeticStyle, {
  background: { normalColor: '#FF0000' },
});
```

把该行原有的 f、j 两个布局节点分别改成下面的写法，可以沿用 `letter` 设置的宽度和参数：

```jsonnet
letter(buttons.fButton) { style: homeKeyStyle },
letter(buttons.jButton) { style: homeKeyStyle },
```

`background` 和 `foreground` 都可以是样式对象或 `function(p)`。
常态函数收到当前布局处理后的按键参数，包括 `extraParam` 和计算出的 `size`。
状态样式函数收到叠加当前状态后的参数。函数也可以用 `p.isDark` 选择深浅色资源。
`swipeUp` 和 `swipeDown` 的函数收到对应方向的参数，例如 `p.action.symbol`。
要单独修改大写或锁定态，可以在样式集中写 `uppercased: { foreground: ... }` 或
`capsLocked: { background: ... }`。按键动作仍写在 `params` 及其状态节点中。

### 空格键在输入编码时换图

在 `Common.libsonnet` 中定义图片样式函数：

```jsonnet
local keyImage(id) = {
  buttonStyleType: 'fileImage',
  normalImage: { file: 'keys', image: id },
};
```

在原有的 `spaceButton` 对象上叠加以下配置。`style` 与 `name`、`params` 同级，
输入中的 `style` 位于 `params.preediting` 内。下面的 `+:` 保留原有输入中动作和滑动配置：

```jsonnet
{
  style: { foreground: keyImage('spaceIdle') },
  params+: {
    preediting+: {
      style: { foreground: keyImage('spaceComposing') },
    },
  },
}
```

这个例子使用当前主题 `resources/` 下的 `keys.png` 和配套的 `keys.yaml`，
其中需要定义 `spaceIdle`、`spaceComposing` 两个小图。方案名配置为独立图层时，只在未输入编码时显示。
