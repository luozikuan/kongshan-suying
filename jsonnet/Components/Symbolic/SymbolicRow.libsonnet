local keyboardLayoutBuilder = import '../../Styles/KeyboardLayout.libsonnet';
local symbolicButtons = import '../../Buttons/LayoutSymbolic.libsonnet';
local commonButtons = import '../../Buttons/Common.libsonnet';
local basicStyle = import '../../Styles/BasicStyle.libsonnet';
local preedit = import '../Preedit.libsonnet';
local toolbar = import '../Toolbar.libsonnet';
local utils = import '../../Utils/Utils.libsonnet';

local KeyboardType = {
  Chinese: 0,
  English: 1,
};

local keyboardLayout(isDark, keyboardType) =
  local prepare(button) = button { params: utils.processButtonParams(keyboardType == KeyboardType.English, button.params) };
  local symbol(button) = { Cell: prepare(button), extraParam: basicStyle.hintStyleSize };
  [
    { HStack: {
      subviews: [
        symbol(symbolicButtons.leftBracketButton),
        symbol(symbolicButtons.rightBracketButton),
        symbol(symbolicButtons.leftBraceButton),
        symbol(symbolicButtons.rightBraceButton),
        symbol(symbolicButtons.leftCornerBracketButton),
        symbol(symbolicButtons.rightCornerBracketButton),
        symbol(symbolicButtons.percentButton),
        symbol(symbolicButtons.caretButton),
        symbol(symbolicButtons.multipleSymButton),
        symbol(symbolicButtons.divideSymButton),
      ],
    } },
    { HStack: {
      subviews: [
        symbol(symbolicButtons.underscoreButton),
        symbol(symbolicButtons.backSlashButton),
        symbol(symbolicButtons.pipeButton),
        symbol(symbolicButtons.tildeButton),
        symbol(symbolicButtons.lessThanButton),
        symbol(symbolicButtons.greaterThanButton),
        symbol(symbolicButtons.backQuoteButton),
        symbol(symbolicButtons.yenButton),
        symbol(symbolicButtons.euroButton),
        symbol(symbolicButtons.poundButton),
      ],
    } },
    { HStack: {
      subviews: [
        {
          Cell: prepare(commonButtons.numericButton),
          weight: 1.5,
          style: basicStyle.systemStyle,
          extraParam: { bounds: { width: '151/168.75', alignment: 'left' } },
        },
        symbol(symbolicButtons.longDashButton),
        symbol(symbolicButtons.centerDotButton),
        symbol(symbolicButtons.almostEqualButton),
        symbol(symbolicButtons.leftBookTitleMarkButton),
        symbol(symbolicButtons.rightBookTitleMarkButton),
        symbol(symbolicButtons.sectionSymButton),
        symbol(symbolicButtons.temperatureButton),
        {
          Cell: prepare(commonButtons.backspaceButton),
          weight: 1.5,
          style: basicStyle.systemStyle,
          extraParam: { bounds: { width: '151/168.75', alignment: 'right' } },
        },
      ],
    } },
    { HStack: {
      subviews: [
        {
          Cell: prepare(commonButtons.gotoPrimaryKeyboardButton),
          style: basicStyle.colorStyle,
          extraParam: { size: { width: '225/1125' } },
        },
        symbol(symbolicButtons.ellipsisButton) { extraParam+: { size: { width: '112.5/1125' } } },
        symbol(symbolicButtons.symbolicSpaceButton),
        symbol(symbolicButtons.etcButton) { extraParam+: { size: { width: '112.5/1125' } } },
        { Cell: prepare(commonButtons.enterButton), style: basicStyle.systemStyle, extraParam: { size: { width: '250/1125' } } },
      ],
    } },
  ];

local newKeyLayout(isDark=false, isPad=false, isPortrait=false, keyboardType=KeyboardType.Chinese, needSplit=false) =
  {
    local keyboardHeightVar = commonButtons.keyboardHeight(isPad),

    keyboardHeight: if isPortrait then keyboardHeightVar.portrait else keyboardHeightVar.landscape,
    keyboardStyle: utils.newBackgroundStyle(style=basicStyle.keyboardBackgroundStyleName),
  }
  + keyboardLayoutBuilder.newRowLayout(keyboardLayout(isDark, keyboardType), isDark, needSplit=needSplit);

{
  // 枚举键盘类型
  KeyboardType:: KeyboardType,

  // 从拼音键盘切过来时，keyboardType 为 KeyboardType.Chinese；从英文键盘切过来时，keyboardType 为 KeyboardType.English
  new(isDark, isPad, isPortrait, keyboardType=KeyboardType.Chinese):
    local needSplit = !isPortrait;
    local backgroundInsetsVar = commonButtons.backgroundInsets(isPad);
    local insets = if isPortrait then backgroundInsetsVar.portrait else backgroundInsetsVar.landscape;

    local extraParams = {
      insets: insets,
    };

    preedit.new(isDark)
    + toolbar.new(isDark, isPad, isPortrait, 'symbolic', needSplit=needSplit)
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
