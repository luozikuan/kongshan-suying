local settings = import '../Settings.libsonnet';
local commonButtons = import '../Buttons/Common.libsonnet';
local basicStyle = import './BasicStyle.libsonnet';
local utils = import '../Utils/Utils.libsonnet';

local renderButton(cell, isDark, totalWeight) =
  local button = cell.Cell;
  local style = std.get(cell, 'style', basicStyle.alphabeticStyle);
  local extra = std.get(cell, 'extraParam', {});
  local params = button.params + utils.excludeProperties(extra, ['needHint', 'swipeTextFollowSetting'])
                 + (if totalWeight == null then {} else {
                     size+: { width: { percentage: std.get(cell, 'weight', 1) / totalWeight } },
                   });
  style.renderButton(button.name, isDark, params,
    needHint=std.get(extra, 'needHint', true),
    swipeTextFollowSetting=std.get(extra, 'swipeTextFollowSetting', true),
    buttonStyle=std.get(button, 'style', {}));

local renderStackedViews(views, isDark) =
  local rendered = [
    if 'Cell' in view && std.isObject(view.Cell) then {
      view: { Cell: view.Cell.name },
      defs: renderButton(view, isDark, null),
    } else
      local stack = if 'HStack' in view then 'HStack' else if 'VStack' in view then 'VStack' else null;
      if stack != null && 'subviews' in view[stack] then
        local children = renderStackedViews(view[stack].subviews, isDark);
        {
          view: view + { [stack]+: { subviews: children.views } },
          defs: children.defs,
        }
      else { view: view, defs: {} }
    for view in views
  ];
  {
    views: [item.view for item in rendered],
    defs: std.foldl(function(acc, item) acc + item.defs, rendered, {}),
  };

local indices(items) = std.range(0, std.length(items) - 1);
local epsilon = 1e-9;

local unusedName(name, reserved) =
  if std.member(reserved, name) then unusedName(name + '_', reserved) else name;

local relativeWidth(button) =
  local width = std.get(std.get(button, 'size', {}), 'width', null);
  if width == null || width == 0 then width
  else if std.isObject(width) then width.percentage
  else
    assert std.isString(width) : 'Split rows require relative key widths';
    local fraction = std.split(width, '/');
    std.parseJson(fraction[0]) / std.parseJson(fraction[1]);

local splitRow(items, rowIndex, names, gapPercent, overlapPercent) =
  local specified = [relativeWidth(item.defs[item.name]) for item in items];
  local flexible = std.length([w for w in specified if w == null]);
  local remaining = 1 - std.sum([w for w in specified if w != null]);
  local widths = [if w == null then remaining / flexible else w for w in specified];
  local gapName = unusedName('gapButtonRow%d' % (rowIndex+1), names);
  local gap(width) = { name: gapName, defs: { [gapName]: {
    size: { width: 0 }, split: { size: { width: { percentage: width } } },
  } } };
  local segments(i) =
    local item = items[i];
    local name = item.name;
    local button = item.defs[name];
    local start = std.sum(widths[:i]);
    local end = start + widths[i];
    local full = widths[i] * (1 - gapPercent);
    local splitSize(width) = { size: { width: { percentage: width } } };
    local original(width) = item { defs+: { [name]+: { split+: splitSize(width) } } };
    if end <= 0.5 + epsilon then
      [original(full)] + (if start < 0.5 - epsilon && end >= 0.5 - epsilon then [gap(gapPercent)] else [])
    else if start >= 0.5 - epsilon then [original(full)]
    else
      local left = (0.5 - start) / widths[i];
      local right = 1 - left;
      local isSpace = std.get(button, 'action', null) == 'space';
      // Absorb a hidden space segment into the gap to keep the other segment in place.
      if left + epsilon < overlapPercent then [
        gap(if isSpace then gapPercent + full * left else gapPercent),
        original(if isSpace then full * right else full),
      ] else if right + epsilon < overlapPercent then [
        original(if isSpace then full * left else full),
        gap(if isSpace then gapPercent + full * right else gapPercent),
      ]
      else
        local fits = !isSpace && full <= gapPercent + epsilon;
        local copy = unusedName(name + 'Split', names);
        [
          original(if fits then full else full * left),
          gap(if fits then std.max(0, gapPercent - full) else gapPercent),
          { name: copy, defs: { [copy]: button {
            size+: { width: 0 },
            split+: splitSize(if fits then full else full * right),
          } } },
        ];
  std.flattenArrays([segments(i) for i in indices(items)]);

{
  bottomLeftButtons(button, style=basicStyle.systemStyle, widthWithGlobe=0.15, defaultWidth={ percentage: 0.2 }): [
    {
      Cell: button,
      style: style,
      extraParam: {
        size: { width: if settings.showGlobeButton then { percentage: widthWithGlobe } else defaultWidth },
      },
    },
  ] + (if settings.showGlobeButton then [
    {
      Cell: commonButtons.iOSNextKeyboardButton,
      style: basicStyle.systemStyle,
      extraParam: { size: { width: { percentage: 0.1 } } },
    },
  ] else []),

  space(button, label, isDark): {
    Cell: button { params: basicStyle.newSpaceButtonForegroundStyle(button.params, label, isDark) },
    extraParam: { needHint: false },
  },

  newStackedLayout(views, isDark):
    local rendered = renderStackedViews(views, isDark);
    { keyboardLayout: rendered.views } + rendered.defs,

  newRowLayout(rows, isDark, needSplit=false, gapPercent=0.3, overlapPercent=0.4):
    assert !needSplit || (gapPercent >= 0 && gapPercent < 1) : 'gapPercent must be in [0, 1)';
    assert !needSplit || (overlapPercent >= 0 && overlapPercent <= 0.5) : 'overlapPercent must be in [0, 0.5]';
    local names = std.flattenArrays([[c.Cell.name for c in r.HStack.subviews] for r in rows]);
    local makeRow(i) =
      local row = rows[i];
      local cells = row.HStack.subviews;
      local weighted = std.length([c for c in cells if 'weight' in c]) > 0;
      local total = if weighted then std.sum([std.get(c, 'weight', 1) for c in cells]) else null;
      local rendered = [
        local cell = cells[j];
        local original = cell.Cell.name;
        local prior = [c.Cell.name for c in cells[:j]] +
                      std.flattenArrays([[c.Cell.name for c in r.HStack.subviews] for r in rows[:i]]);
        local name = if needSplit && std.member(prior, original)
                     then unusedName(original + 'Row%dCell%d' % [i+1, j+1], names) else original;
        { name: name, defs: renderButton(cell { Cell+: { name: name } }, isDark, total) }
        for j in indices(cells)
      ];
      local result = if needSplit then splitRow(rendered, i, names, gapPercent, overlapPercent) else rendered;
      {
        layout: row { HStack+: { subviews: [{ Cell: item.name } for item in result] } },
        defs: std.foldl(function(acc, item) acc + item.defs, result, {}),
      };
    local result = [makeRow(i) for i in indices(rows)];
    { keyboardLayout: [r.layout for r in result] } +
    std.foldl(function(acc, r) acc + r.defs, result, {}),
}
