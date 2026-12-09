local keyboardLayoutBuilder = import '../../Styles/KeyboardLayout.libsonnet';
local buttons = import '../../Buttons/LayoutSigma.libsonnet';
local commonButtons = import '../../Buttons/Common.libsonnet';
local basicStyle = import '../../Styles/BasicStyle.libsonnet';
local preedit = import '../Preedit.libsonnet';
local toolbar = import '../Toolbar.libsonnet';
local utils = import '../../Utils/Utils.libsonnet';

local firstRowStyle = {
  local this = self,
  name: 'firstRowStyle',
  style: {
    [this.name]: {
      size: {
        height: { percentage: 0.25 },
      },
    },
  },
};

local secondRowStyle = {
  local this = self,
  name: 'secondRowStyle',
  style: {
    [this.name]: {
      size: {
        height: { percentage: 0.27 },
      },
    },
  },
};

local thirdRowStyle = {
  local this = self,
  name: 'thirdRowStyle',
  style: {
    [this.name]: {
      size: {
        height: { percentage: 0.25 },
      },
    },
  },
};

local fourthRowStyle = {
  local this = self,
  name: 'fourthRowStyle',
  style: {
    [this.name]: {
      size: {
        height: { percentage: 0.23 },
      },
    },
  },
};

local keyboardLayout(isDark) =
  local letter(button) = {
    Cell: button,
    extraParam: basicStyle.hintStyleSize + basicStyle.textCenterWhenShowSwipeText + { needHint: false },
  };
  [
    { HStack: {
      style: firstRowStyle.name,
      subviews: [
        letter(buttons.qButton) { weight: 18 },
        letter(buttons.tButton) { weight: 23 },
        letter(buttons.lButton) { weight: 18 },
        letter(buttons.nButton) { weight: 23 },
        letter(buttons.cButton) { weight: 18 },
      ],
    } },
    { HStack: {
      style: secondRowStyle.name,
      subviews: [
        letter(buttons.jButton) { weight: 16 },
        letter(buttons.eButton) { weight: 20 },
        letter(buttons.oButton) { weight: 28 },
        letter(buttons.yButton) { weight: 20 },
        letter(buttons.zButton) { weight: 16 },
      ],
    } },
    { HStack: {
      style: thirdRowStyle.name,
      subviews: [
        letter(buttons.xButton) { weight: 22 },
        letter(buttons.wButton) { weight: 28 },
        letter(buttons.aButton) { weight: 28 },
        letter(buttons.sButton) { weight: 22 },
      ],
    } },
    { HStack: {
      style: fourthRowStyle.name,
      subviews: keyboardLayoutBuilder.bottomLeftButtons(commonButtons.enterButton, style=basicStyle.colorStyle, widthWithGlobe=0.17) + [
        {
          Cell: buttons.commaButton,
          extraParam: { size: { width: { percentage: 0.12 } } } + basicStyle.hintStyleSize + { swipeTextFollowSetting: false },
        },
        keyboardLayoutBuilder.space(commonButtons.spaceButton, '$rimeSchemaName', isDark),
        { Cell: buttons.alphabeticButton, style: basicStyle.systemStyle, extraParam: { size: { width: { percentage: 0.12 } } } },
        {
          Cell: commonButtons.backspaceButton,
          style: basicStyle.systemStyle,
          extraParam: { size: { width: { percentage: 0.22 } } },
        },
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
  portrait: { top: 3, left: 3, bottom: 3, right: 3 },
  landscape: { top: 2, left: 3, bottom: 2, right: 3 },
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
    + firstRowStyle.style
    + secondRowStyle.style
    + thirdRowStyle.style
    + fourthRowStyle.style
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
