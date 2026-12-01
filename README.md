## 「空山素影」皮肤特点
- 支持多种键盘布局，包括 26 键、9键、14键、17键、18键、注音键盘、[西戈拼音](https://www.bilibili.com/video/BV1aipxzPEj5/?t=705.3)等布局。
- 数字键盘布局包括九宫格、全键盘、16进制等布局。
- 符号键盘布局包括默认、全键盘、分类符号等布局。
- 不包含图片资源，风格接近原生键盘。
- 支持 iOS 和 android 版本的元书输入法。
- 工具栏滑动按钮自定义，方便快速对工具栏进行个性化设置，且可以设置为纯文本工具栏。
- 空格键显示当前输入方案名称，方便查看当前输入方案。
- 中文模式下字母键大写显示，英文模式下字母键小写显示，是中文还是英文一目了然。
- 中文模式下 shift 在打字过程中充当“分词”功能（`'`）。
- 可在“微调”中配置显示小地球按钮，为平板和非全面屏手机加上输入法切换键。
- 支持按键上下滑动功能，26键盘布局可以输入 PC 键盘上的所有符号，可快速设置是否显示滑动提示文字。
- a,z,x,c,v 五个按键下滑对应全选、撤销、剪切、复制、粘贴，与 PC 键盘习惯一致。
- 按键支持特定的自定义语法，可以非常简单地实现各种按键功能。
- 主题色可选，满足不同用户的审美需求。
- 可以使用浮动面板中的“微调”功能对皮肤进行快速调整。

## 上下滑动功能说明
```
1234567890 上滑功能
qwertyuiop 按键
       |<> 下滑功能，q下滑输入Tab

!^/;(-#{" 上滑功能
asdfghjkl 按键
 `\:)_+}' 下滑功能，a全选

@*%=[&? 上滑功能
zxcvbnm 按键
    ]~$ 下滑功能，z撤销、x剪切、c复制、v粘贴

backspace 输入中上滑可删除一个音节
123 上滑切换符号键盘，下滑切换 emoji 键盘
逗号 上滑输入句号
中/En 上滑切换方案
enter 上滑行首，下滑行尾，长按换行
```

## 自定义皮肤调整说明
- 编译皮肤
  + 元书主页 $\to$ 全部皮肤 $\to$ 右上角菜单 $\to$ 启动皮肤开发者模式 $\to$ 确定
  + 长按皮肤，点击“运行 main.jsonnet”

- 皮肤的基本设置`jsonnet/Settings.libsonnet`
  + 浮动键盘中的“微调”可以直接打开该文件进行编辑。
  + 修改后保存，重新编译皮肤即可生效。

- 键盘按键功能设置`jsonnet/Buttons/`
  + 浮动键盘中的“按键”会打开`jsonnet/Buttons/`文件夹下的 README.md，方便查看各按键在哪个文件
  + 退出 README.md 后再打开同目录下的具体按键文件进行编辑。
  + 修改后保存，重新编译皮肤即可生效。

## PC 端编译

PC 端编译时需要安装 `jrsonnet`，推荐版本 `0.5.0-pre98`。

```shell
# windows
jrsonnet -S -m . .\jsonnet\main.jsonnet

# linux/macOS
jrsonnet -S -m . ./jsonnet/main.jsonnet
```

## github 仓库地址
- [空山素影](https://github.com/luozikuan/kongshan-suying)
- [最新版本发布地址](https://github.com/luozikuan/kongshan-suying/releases/latest)
- [配套测试方案](https://github.com/luozikuan/rime-tailor)
