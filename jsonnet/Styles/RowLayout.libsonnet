local basicStyle = import './BasicStyle.libsonnet';
local utils = import '../Utils/Utils.libsonnet';

local renderButton(cell, isDark, totalWeight) =
  local button = cell.Cell;
  local style = std.get(cell, 'style', 'alphabetic');
  local extra = std.get(cell, 'extraParam', {});
  local params = button.params + utils.excludeProperties(extra, ['needHint', 'swipeTextFollowSetting'])
                 + (if totalWeight == null then {} else {
                     size+: { width: { percentage: std.get(cell, 'weight', 1) / totalWeight } },
                   });
  local kind = if std.isObject(style) then style.kind else style;
  if kind == 'floating' then basicStyle.newFloatingKeyboardButton(button.name, isDark, params)
  else
    assert std.member(['alphabetic', 'system', 'color'], kind) : 'Unknown button style: ' + kind;
    basicStyle.buildButton(button.name, kind, isDark, params,
      needHint=kind == 'alphabetic' && std.get(extra, 'needHint', true),
      swipeTextFollowSetting=std.get(extra, 'swipeTextFollowSetting', true),
      layoutStyle=if std.isObject(style) then style else null,
      buttonStyle=std.get(button, 'style', {}));

{
  width(value): { size: { width: value } },

  space(button, label, isDark): {
    Cell: button { params: basicStyle.newSpaceButtonForegroundStyle(button.params, label, isDark) },
    extraParam: { needHint: false },
  },

  new(rows, isDark):
    local buttons(row) =
      local cells = row.HStack.subviews;
      local weighted = std.length([c for c in cells if 'weight' in c]) > 0;
      local total = if weighted then std.sum([std.get(c, 'weight', 1) for c in cells]) else null;
      std.foldl(function(acc, cell) acc + renderButton(cell, isDark, total), cells, {});
    {
      keyboardLayout: [
        row { HStack+: { subviews: [{ Cell: cell.Cell.name } for cell in row.HStack.subviews] } }
        for row in rows
      ],
    } + std.foldl(function(acc, row) acc + buttons(row), rows, {}),
}
