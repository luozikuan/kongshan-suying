local keyboardLayoutBuilder = import '../../Styles/KeyboardLayout.libsonnet';
local numericButtons = import '../../Buttons/LayoutNumeric.libsonnet';
local commonButtons = import '../../Buttons/Common.libsonnet';
local fonts = import '../../Constants/Fonts.libsonnet';
local basicStyle = import '../../Styles/BasicStyle.libsonnet';
local preedit = import '../Preedit.libsonnet';
local toolbar = import '../Toolbar.libsonnet';
local utils = import '../../Utils/Utils.libsonnet';
local settings = import '../../Settings.libsonnet';

local KeyboardType = {
  Chinese: 0,
  English: 1,
};

local keyboardLayout(isDark, keyboardType) =
  local prepare(button) = button { params: utils.processButtonParams(keyboardType == KeyboardType.English, button.params) };
  local symbol(button) = { Cell: prepare(button), extraParam: basicStyle.hintStyleSize };
  local digit(button) = {
    Cell: prepare(button),
    extraParam: basicStyle.hintStyleSize + { fontSize: fonts.numericButtonTextFontSize }
                + (if utils.numericActionNeedSymbol(settings.keyboardLayout) then {
                    action: utils.replaceCharacterToSymbolRecursive(button.params.action),
                    preediting: { action: button.params.action },
                  } else {}),
  };
  [
    { HStack: {
      subviews: [
        digit(numericButtons.oneButton),
        digit(numericButtons.twoButton),
        digit(numericButtons.threeButton),
        digit(numericButtons.fourButton),
        digit(numericButtons.fiveButton),
        digit(numericButtons.sixButton),
        digit(numericButtons.sevenButton),
        digit(numericButtons.eightButton),
        digit(numericButtons.nineButton),
        digit(numericButtons.zeroButton),
      ],
    } },
    { HStack: {
      subviews: [
        symbol(numericButtons.hyphenButton),
        symbol(numericButtons.forwardSlashButton),
        symbol(numericButtons.colonButton),
        symbol(numericButtons.semicolonButton),
        symbol(numericButtons.leftParenthesisButton),
        symbol(numericButtons.rightParenthesisButton),
        symbol(numericButtons.moneyButton),
        symbol(numericButtons.atButton),
        symbol(numericButtons.leftCurlyQuoteButton),
        symbol(numericButtons.rightCurlyQuoteButton),
      ],
    } },
    { HStack: {
      subviews: [
        {
          Cell: prepare(commonButtons.symbolicButton),
          weight: 1.5,
          style: basicStyle.systemStyle,
          extraParam: { bounds: { width: '151/168.75', alignment: 'left' } },
        },
        symbol(numericButtons.plusButton),
        symbol(numericButtons.asteriskButton),
        symbol(numericButtons.ideographicCommaButton),
        symbol(numericButtons.hashButton),
        symbol(numericButtons.questionMarkButton),
        symbol(numericButtons.exclamationMarkButton),
        symbol(numericButtons.dotButton),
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
        symbol(numericButtons.chinesePeriodButton) { extraParam+: { size: { width: '112.5/1125' } } },
        { Cell: prepare(numericButtons.numericSpaceButton), extraParam: { needHint: false } },
        symbol(numericButtons.numericEqualButton) { extraParam+: { size: { width: '112.5/1125' } } },
        { Cell: prepare(commonButtons.enterButton), style: basicStyle.systemStyle, extraParam: { size: { width: '250/1125' } } },
      ],
    } },
  ];

local newKeyLayout(isDark=false, isPad=false, isPortrait=false, keyboardType=KeyboardType.Chinese, needSplit=false) =
  local keyboardHeightVar = commonButtons.keyboardHeight(isPad);
  {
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
    + toolbar.new(isDark, isPad, isPortrait, 'numeric', needSplit=needSplit)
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
