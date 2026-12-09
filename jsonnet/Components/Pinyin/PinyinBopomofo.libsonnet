local keyboardLayoutBuilder = import '../../Styles/KeyboardLayout.libsonnet';
local buttons = import '../../Buttons/LayoutBopomofo.libsonnet';
local commonButtons = import '../../Buttons/Common.libsonnet';
local basicStyle = import '../../Styles/BasicStyle.libsonnet';
local preedit = import '../Preedit.libsonnet';
local toolbar = import '../Toolbar.libsonnet';
local utils = import '../../Utils/Utils.libsonnet';

local keyboardLayout(isDark) =
  local letter(button) = {
    Cell: button,
    weight: 3,
    extraParam: basicStyle.hintStyleSize + basicStyle.textCenterWhenShowSwipeText,
  };
  [
    { HStack: {
      subviews: [
        letter(buttons.bpmfOneButton),
        letter(buttons.bpmfTwoButton),
        letter(buttons.bpmfThreeButton),
        letter(buttons.bpmfFourButton),
        letter(buttons.bpmfFiveButton),
        letter(buttons.bpmfSixButton),
        letter(buttons.bpmfSevenButton),
        letter(buttons.bpmfEightButton),
        letter(buttons.bpmfNineButton),
        letter(buttons.bpmfZeroButton),
        letter(buttons.bpmfDashButton),
      ],
    } },
    { HStack: {
      subviews: [
        letter(buttons.qButton) { weight: 4, extraParam+: { bounds: { width: '3/4', alignment: 'right' } } },
        letter(buttons.wButton),
        letter(buttons.eButton),
        letter(buttons.rButton),
        letter(buttons.tButton),
        letter(buttons.yButton),
        letter(buttons.uButton),
        letter(buttons.iButton),
        letter(buttons.oButton),
        letter(buttons.pButton) { weight: 5, extraParam+: { bounds: { width: '3/5', alignment: 'left' } } },
      ],
    } },
    { HStack: {
      subviews: [
        letter(buttons.aButton) { weight: 5, extraParam+: { bounds: { width: '3/5', alignment: 'right' } } },
        letter(buttons.sButton),
        letter(buttons.dButton),
        letter(buttons.fButton),
        letter(buttons.gButton),
        letter(buttons.hButton),
        letter(buttons.jButton),
        letter(buttons.kButton),
        letter(buttons.lButton),
        letter(buttons.bpmfSemicolonButton) { weight: 4, extraParam+: { bounds: { width: '3/4', alignment: 'left' } } },
      ],
    } },
    { HStack: {
      subviews: [
        letter(buttons.zButton),
        letter(buttons.xButton),
        letter(buttons.cButton),
        letter(buttons.vButton),
        letter(buttons.bButton),
        letter(buttons.nButton),
        letter(buttons.mButton),
        letter(buttons.bpmfCommaButton),
        letter(buttons.bpmfPeriodButton),
        letter(buttons.bpmfSlashButton),
        { Cell: commonButtons.backspaceButton, weight: 3, style: basicStyle.systemStyle },
      ],
    } },
    { HStack: {
      subviews: keyboardLayoutBuilder.bottomLeftButtons(commonButtons.numericButton) + [
        {
          Cell: buttons.commaButton,
          extraParam: { size: { width: { percentage: 0.1 } } } + basicStyle.hintStyleSize + { swipeTextFollowSetting: false },
        },
        keyboardLayoutBuilder.space(buttons.spaceButton, '$rimeSchemaName', isDark),
        {
          Cell: commonButtons.alphabeticButton,
          style: basicStyle.systemStyle,
          extraParam: { size: { width: { percentage: 0.1 } } },
        },
        { Cell: buttons.enterButton, style: basicStyle.colorStyle, extraParam: { size: { width: { percentage: 0.22 } } } },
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

local backgroundInsets(isPad=false) = if !isPad then
{
  portrait: { top: 3, left: 2, bottom: 3, right: 2 },
  landscape: { top: 2, left: 2, bottom: 2, right: 2 },
}
else
{
  portrait: { top: 3, left: 3, bottom: 3, right: 3 },
  landscape: { top: 4, left: 6, bottom: 4, right: 6 },
};

{
  new(isDark, isPad, isPortrait):
    local needSplit = !isPortrait;
    local backgroundInsetsVar = backgroundInsets(isPad);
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
