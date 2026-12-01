local rowLayout = import '../Styles/RowLayout.libsonnet';
local toolbarParams = import '../Buttons/Toolbar.libsonnet';
local basicStyle = import '../Styles/BasicStyle.libsonnet';
local utils = import '../Utils/Utils.libsonnet';

local keyboardLayout =
  [
    { HStack: {
      subviews: [
        { Cell: toolbarParams.toolbarButton.toolbarHamster3Button, style: 'floating' },
        { Cell: toolbarParams.toolbarButton.toolbarKeyboardDefinition, style: 'floating' },
        { Cell: toolbarParams.toolbarButton.toolbarFeedbackButton, style: 'floating' },
        { Cell: toolbarParams.toolbarButton.toolbarCheckUpdateButton, style: 'floating' },
      ],
    } },
    { HStack: {
      subviews: [
        { Cell: toolbarParams.toolbarButton.toolbarSkinButton, style: 'floating' },
        { Cell: toolbarParams.toolbarButton.toolbarSkinPreference, style: 'floating' },
        { Cell: toolbarParams.toolbarButton.toolbarUploadButton, style: 'floating' },
        { Cell: toolbarParams.toolbarButton.toolbarToggleEmbeddedButton, style: 'floating' },
      ],
    } },
  ];

local newKeyLayout(isDark=false, isPortrait=false) =
  local floatTargetScale = if isPortrait then toolbarParams.floatingKeyboard.floatTargetScale.portrait else toolbarParams.floatingKeyboard.floatTargetScale.landscape;
  {
    floatTargetScale: floatTargetScale,
    keyboardStyle: {
        insets: toolbarParams.floatingKeyboard.insets,
      }
      + utils.newBackgroundStyle(style=basicStyle.keyboardBackgroundStyleName),
  }
  + rowLayout.new(keyboardLayout, isDark);

{
  new(isDark=false, isPad=false, isPortrait=false):
    basicStyle.newKeyboardBackgroundStyle(isDark)
    + basicStyle.newFloatingKeyboardButtonBackgroundStyle(isDark, isPad)
    + newKeyLayout(isDark, isPortrait),
}
