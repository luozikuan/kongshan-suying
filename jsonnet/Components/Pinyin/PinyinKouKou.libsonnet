local keyboardLayoutBuilder = import '../../Styles/KeyboardLayout.libsonnet';
local buttons = import '../../Buttons/LayoutKoukou.libsonnet';
local commonButtons = import '../../Buttons/Common.libsonnet';
local basicStyle = import '../../Styles/BasicStyle.libsonnet';
local preedit = import '../Preedit.libsonnet';
local toolbar = import '../Toolbar.libsonnet';
local utils = import '../../Utils/Utils.libsonnet';

// 口口双拼（格道乱序17键）布局
local keyboardLayout(isDark) =
  local letter(button) = {
    Cell: button,
    extraParam: basicStyle.hintStyleSize + basicStyle.textCenterWhenShowSwipeText,
  };
  [
    { HStack: {
      subviews: [
        letter(buttons.zButton),
        letter(buttons.sButton),
        letter(buttons.cButton),
        letter(buttons.fButton),
        letter(buttons.wButton),
        letter(buttons.mButton),
      ],
    } },
    { HStack: {
      subviews: [
        letter(buttons.lButton),
        letter(buttons.dButton),
        letter(buttons.yButton),
        letter(buttons.nButton),
        letter(buttons.jButton),
        letter(buttons.tButton),
      ],
    } },
    { HStack: {
      subviews: [
        letter(buttons.pButton),
        letter(buttons.qButton),
        letter(buttons.gButton),
        letter(buttons.bButton),
        letter(buttons.xButton),
        { Cell: commonButtons.backspaceButton, style: basicStyle.systemStyle },
      ],
    } },
    { HStack: {
      subviews: keyboardLayoutBuilder.bottomLeftButtons(commonButtons.numericButton) + [
        {
          Cell: commonButtons.commaButton,
          extraParam: { size: { width: { percentage: 0.12 } } } + basicStyle.hintStyleSize + { swipeTextFollowSetting: false },
        },
        keyboardLayoutBuilder.space(commonButtons.spaceButton, '$rimeSchemaName', isDark),
        {
          Cell: commonButtons.alphabeticButton,
          style: basicStyle.systemStyle,
          extraParam: { size: { width: { percentage: 0.12 } } },
        },
        { Cell: commonButtons.enterButton, style: basicStyle.colorStyle, extraParam: { size: { width: { percentage: 0.22 } } } },
      ],
    } },
  ];

local newKeyLayout(isDark=false, isPad=false, isPortrait=true, needSplit=false) =
  {
    local keyboardHeightVar = commonButtons.keyboardHeight(isPad),

    keyboardHeight: if isPortrait then keyboardHeightVar.portrait else keyboardHeightVar.landscape,
    keyboardStyle: utils.newBackgroundStyle(style=basicStyle.keyboardBackgroundStyleName),
  }
  + keyboardLayoutBuilder.newRowLayout(keyboardLayout(isDark), isDark, needSplit=needSplit);

{
  new(isDark, isPad, isPortrait):
    local needSplit = !isPortrait;
    local backgroundInsetsVar = commonButtons.backgroundInsets(isPad);
    local insets = if isPortrait then backgroundInsetsVar.portrait else backgroundInsetsVar.landscape;

    local extraParams = {
      insets: insets,
    };

    preedit.new(isDark)
    + toolbar.new(isDark, isPad, isPortrait, 'pinyin', needSplit=needSplit)
    + basicStyle.newKeyboardBackgroundStyle(isDark)
    + basicStyle.newAlphabeticButtonBackgroundStyle(isDark, extraParams)
    + basicStyle.newSystemButtonBackgroundStyle(isDark, extraParams)
    + basicStyle.newColorButtonBackgroundStyle(isDark, extraParams)
    + basicStyle.newAlphabeticHintBackgroundStyle(isDark, { cornerRadius: 10 })
    + basicStyle.newLongPressSymbolsBackgroundStyle(isDark, extraParams)
    + basicStyle.newLongPressSymbolsSelectedBackgroundStyle(isDark, extraParams)
    + basicStyle.newButtonAnimation()
    + newKeyLayout(isDark, isPad, isPortrait, needSplit=needSplit)
    // Notifications
}
