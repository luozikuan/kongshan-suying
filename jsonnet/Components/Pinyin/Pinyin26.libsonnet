local keyboardLayoutBuilder = import '../../Styles/KeyboardLayout.libsonnet';
local buttons = import '../../Buttons/Layout26.libsonnet';
local commonButtons = import '../../Buttons/Common.libsonnet';
local settings = import '../../Settings.libsonnet';
local basicStyle = import '../../Styles/BasicStyle.libsonnet';
local preedit = import '../Preedit.libsonnet';
local toolbar = import '../Toolbar.libsonnet';
local utils = import '../../Utils/Utils.libsonnet';

// 枚举键盘类型
local KeyboardType = {
  Chinese: 0,
  English: 1,
  Temp26Key: 2,
};

local getSwitchButton(keyboardType) =
  if keyboardType == KeyboardType.English then
    commonButtons.pinyinButton
  else if keyboardType == KeyboardType.Temp26Key then
    commonButtons.goBackButton
  else
    commonButtons.alphabeticButton;

local keyboardLayout(isDark, keyboardType) =
  local prepare(button) = button { params: utils.processButtonParams(keyboardType == KeyboardType.English, button.params) };
  local shifted = settings.keyboardLayout == '26b';
  local spaceLabel = if keyboardType == KeyboardType.English then 'English' else if keyboardType == KeyboardType.Temp26Key then '临时中文' else '$rimeSchemaName';
  local letter(button) = {
    Cell: prepare(button),
    weight: 1,
    extraParam: basicStyle.hintStyleSize + basicStyle.textCenterWhenShowSwipeText + (
      if keyboardType != KeyboardType.English && settings.uppercaseForChinese then
        basicStyle.newAlphabeticButtonUppercaseForegroundStyle(isDark, button.params) + basicStyle.getKeyboardActionText(button.params.uppercased)
      else {}
    ),
  };
  [
    { HStack: {
      subviews: [
        letter(buttons.qButton),
        letter(buttons.wButton),
        letter(buttons.eButton),
        letter(buttons.rButton),
        letter(buttons.tButton),
        letter(buttons.yButton),
        letter(buttons.uButton),
        letter(buttons.iButton),
        letter(buttons.oButton),
        letter(buttons.pButton),
      ],
    } },
    { HStack: {
      subviews: [
        letter(buttons.aButton) { weight: 1.5, extraParam+: { bounds: { width: '112.5/168.75', alignment: 'right' } } },
        letter(buttons.sButton),
        letter(buttons.dButton),
        letter(buttons.fButton),
        letter(buttons.gButton),
        letter(buttons.hButton),
        letter(buttons.jButton),
        letter(buttons.kButton),
        letter(buttons.lButton) { weight: 1.5, extraParam+: { bounds: { width: '112.5/168.75', alignment: 'left' } } },
      ],
    } },
    { HStack: {
      subviews: [
        {
          Cell: prepare(commonButtons.shiftButton),
          weight: if shifted then 1 else 1.5,
          style: basicStyle.systemStyle,
          extraParam: (if shifted then {} else { bounds: { width: '151/168.75', alignment: 'left' } }),
        },
        letter(buttons.zButton),
        letter(buttons.xButton),
        letter(buttons.cButton),
        letter(buttons.vButton),
        letter(buttons.bButton),
        letter(buttons.nButton),
        letter(buttons.mButton),
        {
          Cell: prepare(commonButtons.backspaceButton),
          weight: if shifted then 2 else 1.5,
          style: basicStyle.systemStyle,
          extraParam: (if shifted then {} else { bounds: { width: '151/168.75', alignment: 'right' } }),
        },
      ],
    } },
    { HStack: {
      subviews: keyboardLayoutBuilder.bottomLeftButtons(prepare(commonButtons.numericButton), defaultWidth='225/1125') + [
        {
          Cell: prepare(commonButtons.commaButton),
          extraParam: { size: { width: '112.5/1125' } } + basicStyle.hintStyleSize + { swipeTextFollowSetting: false },
        },
        keyboardLayoutBuilder.space(prepare(commonButtons.spaceButton), spaceLabel, isDark),
        {
          Cell: prepare(getSwitchButton(keyboardType)),
          style: basicStyle.systemStyle,
          extraParam: { size: { width: '112.5/1125' } },
        },
        { Cell: prepare(commonButtons.enterButton), style: basicStyle.colorStyle, extraParam: { size: { width: '250/1125' } } },
      ],
    } },
  ];

local newKeyLayout(isDark=false, isPad=false, isPortrait=true, keyboardType=KeyboardType.Chinese, needSplit=false) =
  local keyboardHeightVar = commonButtons.keyboardHeight(isPad);
  {
    keyboardHeight: if isPortrait then keyboardHeightVar.portrait else keyboardHeightVar.landscape,
    keyboardStyle: utils.newBackgroundStyle(style=basicStyle.keyboardBackgroundStyleName),
  }
  + keyboardLayoutBuilder.newRowLayout(keyboardLayout(isDark, keyboardType), isDark, needSplit=needSplit);

{
  // 枚举键盘类型
  KeyboardType:: KeyboardType,

  // keyboardType=Temp26Key 表示这个26键布局是临时使用的，比如当前是拼音17键布局，但是想使用雾凇方案中的 V 模式
  // 只在非26键布局下额外生成一个26键布局，action 使用 character，把动作发给 Rime 处理
  // 和主键盘的区别在于"中英切换键"改为"返回"键
  new(isDark, isPad, isPortrait, keyboardType=KeyboardType.Chinese):
    local needSplit = !isPortrait;
    local backgroundInsetsVar = commonButtons.backgroundInsets(isPad);
    local insets = if isPortrait then backgroundInsetsVar.portrait else backgroundInsetsVar.landscape;

    local extraParams = {
      insets: insets,
    };

    preedit.new(isDark)
    + toolbar.new(isDark, isPad, isPortrait, if keyboardType == KeyboardType.Chinese then 'pinyin' else 'alphabetic', needSplit=needSplit)
    + basicStyle.newKeyboardBackgroundStyle(isDark)
    + basicStyle.newAlphabeticButtonBackgroundStyle(isDark, extraParams)
    + basicStyle.newSystemButtonBackgroundStyle(isDark, extraParams)
    + basicStyle.newColorButtonBackgroundStyle(isDark, extraParams)
    + basicStyle.newAlphabeticHintBackgroundStyle(isDark, { cornerRadius: 10 })
    + basicStyle.newLongPressSymbolsBackgroundStyle(isDark, extraParams)
    + basicStyle.newLongPressSymbolsSelectedBackgroundStyle(isDark, extraParams)
    + basicStyle.newButtonAnimation()
    + newKeyLayout(isDark, isPad, isPortrait, keyboardType, needSplit=needSplit)
    // Notifications
}
