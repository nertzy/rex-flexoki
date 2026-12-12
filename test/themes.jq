# Each check emits nothing on success and stops at the first failure.
def fail($message): error("\($name): \($message)");
def require($ok; $message): if $ok then empty else fail($message) end;
def object_at($role): if type == "object" then . else fail("expected object at \($role)") end;
def document($file):
  if length == 1 then .[0] | object_at($file) else fail("expected one JSON object in \($file)") end;
def rgb($role):
  if type == "string" and test("\\A#[0-9a-fA-F]{6}\\z") then .
  else fail("\($role): expected #RRGGBB, got \(tojson)") end;
def rex($key): $ARGS.named["rex.\($key)"] // fail("missing Rex setting or ANSI slot \($key)");

# WCAG relative luminance: decode a two-digit sRGB channel, then linearize it.
def channel:
  ascii_downcase | explode | map(if . >= 97 then . - 87 else . - 48 end)
  | (.[0] * 16 + .[1]) / 255
  | if . <= 0.04045 then . / 12.92 else pow((. + 0.055) / 1.055; 2.4) end;
def luminance:
  (.[1:3] | channel) * 0.2126 + (.[3:5] | channel) * 0.7152 + (.[5:7] | channel) * 0.0722;
def contrast($a; $b): [$a, $b] | map(luminance) | sort | (.[1] + 0.05) / (.[0] + 0.05);
def rounded: (. * 100 | round) / 100;
def band($role; $fg; $bg; $min; $max):
  contrast($fg | rgb("\($role) foreground"); $bg | rgb("\($role) background")) as $r
  | if $r < $min then fail("\($role) (\($fg) on \($bg)) \($r|rounded):1, need at least \($min):1")
    elif $max != null and $r > $max then fail("\($role) (\($fg) on \($bg)) \($r|rounded):1, need at most \($max):1")
    else empty end;
def floor_ratio($role; $fg; $bg; $min): band($role; $fg; $bg; $min; null);
def shade($light; $dark): if $mode == "light" then $light else $dark end;

def resolve_colors($vars):
  with_entries(.key as $role | .value |= (
    if type != "string" then fail("pi \($role): expected a color or variable name")
    elif startswith("#") then .
    else . as $ref | $vars[$ref] // fail("pi \($role): missing variable \($ref)") end
    | rgb("pi \($role)")
  ));

def check_pi($p; $c):
  require($p.name == $name; "wrong pi name: \($p.name)"),
  require($p.appearance == $mode; "wrong pi appearance: \($p.appearance)"),
  require($p.vars.bg == rex("background"); "pi vars.bg must match Rex background"),
  require($c.text == rex("foreground"); "pi text must match Rex foreground"),
  ({border:"ui", borderAccent:"cy", customMessageBg:"bg-2", mdLink:"row-cy",
    warning:"row-or", error:"row-re", success:"row-gr"} | to_entries[] as $e
   | require($p.colors[$e.key] == $e.value; "pi \($e.key): expected reference \($e.value)")),
  # Pin resolved colors, not aliases: swapping readable swatches must still fail.
  ({syntaxKeyword:shade("#536907"; "#BEC97E"), syntaxFunction:shade("#9D4310"; "#F9AE77"),
    syntaxVariable:shade("#205EA6"; "#92BFDB"), syntaxString:shade("#1C6C66"; "#87D3C3"),
    syntaxNumber:shade("#5E409D"; "#C4B9E0"), syntaxType:shade("#664D01"; "#DFB431")} | to_entries[] as $e
   | require($c[$e.key] == $e.value; "pi \($e.key): expected \($e.value), got \($c[$e.key])")),
  # Standard pi roles without a dedicated contrast or swatch check below.
  ("borderMuted", "thinkingText", "scrollbarTrack", "scrollbarThumb", "customMessageText",
   "mdQuoteBorder", "mdHr", "thinkingOff", "thinkingMinimal", "thinkingLow", "thinkingMedium",
   "thinkingHigh", "thinkingXhigh", "thinkingMax", "bashMode" | . as $role
   | require($c | has($role); "missing pi role \($role)"));

def check_terminal($canvas; $c):
  floor_ratio("default terminal text"; rex("foreground"); $canvas; 4.5),
  floor_ratio("selected range"; rex("selection-background"); $canvas; 3),
  (("userMessageBg", "toolPendingBg", "toolSuccessBg", "toolErrorBg") as $surface
   | floor_ratio("drag selection on \($surface)"; rex("selection-background"); $c[$surface]; 3)),
  floor_ratio("selected text"; rex("selection-foreground"); rex("selection-background"); 4.5),
  floor_ratio("cursor"; rex("cursor-color"); $canvas; 3),
  floor_ratio("cursor text"; rex("cursor-text"); rex("cursor-color"); 4.5),
  # Normal white doubles as text; bright black is the gray used for comments.
  ((7, 8) as $i | floor_ratio("ANSI \($i) neutral text"; rex($i); $canvas; 4.5)),
  require((rex(8)|luminance) < (rex(7)|luminance); "ANSI gray (8) must be darker than white (7)"),
  floor_ratio("black on bright white"; rex(0); rex(15); 7),
  # Ghostty's Flexoki pair, in ANSI order: red, green, yellow, blue, magenta, cyan.
  (["#AF3029", "#66800B", "#AD8301", "#205EA6", "#A02F6F", "#24837B"] as $ink600
   | ["#D14D41", "#879A39", "#D0A215", "#4385BE", "#CE5D97", "#3AA99F"] as $ink400
   | range(0; 6) as $i
   | ({slot:($i + 1), ink:shade($ink600; $ink400)[$i]},
      {slot:($i + 9), ink:shade($ink400; $ink600)[$i]}) as $ref
   | require((rex($ref.slot)|ascii_upcase) == $ref.ink;
             "ANSI \($ref.slot): expected Ghostty \($ref.ink), got \(rex($ref.slot))"));

def expected_chroma($vars; $c):
  {text:"mdCodeBlock", comment:"syntaxComment", keyword:"syntaxKeyword", keyword_type:"syntaxType",
   operator:"syntaxOperator", punctuation:"syntaxPunctuation", name:"syntaxVariable", name_builtin:"syntaxFunction",
   name_function:"syntaxFunction", name_tag:"syntaxVariable", name_attribute:"syntaxVariable", name_class:"syntaxType",
   literal_string:"syntaxString", literal_number:"syntaxNumber"}
  | with_entries(.value |= (. as $role | $c[$role] | rgb("pi \($role)")))
  # Glow exposes these token kinds separately; pi does not.
  | . + {name_decorator:($vars.ma | rgb("pi vars.ma")), name_constant:shade("#8E6B01"; "#D0A215"),
         error:shade("#AF3029"; "#E8705F"), keyword_namespace:shade("#AF3029"; "#E8705F")};

def check_chroma($expected; $canvas):
  object_at("Glow code_block.chroma") as $chroma
  | ((($chroma | keys) - ($expected | keys))[] as $extra | fail("unexpected Glow chroma.\($extra)")),
    ($expected | to_entries[] as $e
     | require($chroma[$e.key] == {color:$e.value}; "Glow chroma.\($e.key): expected only color \($e.value), got \($chroma[$e.key])"),
       floor_ratio("Glow chroma.\($e.key)"; $e.value; $canvas; 4.5));

def check_glow($g; $h; $expected; $canvas):
  # These Glow roles follow Ghostty's exact terminal inks, including their contrast.
  {link:"6", link_text:"6", code:"11", code_block:"14"} as $indexed
  | (("document", "text", "paragraph") as $role
   | require(($g[$role] | has("color") | not); "Glow \($role): expected terminal foreground")),
  ($indexed | to_entries[] as $e
   | require($g[$e.key].color == $e.value; "Glow \($e.key): expected ANSI \($e.value)")),
  ($g | to_entries[] | .key as $role | .value | object_at("Glow \($role)")
   | require(has("background_color") | not; "Glow \($role): expected terminal background"),
     (select(has("color")) | .color as $slot
      | if ($slot|type) == "string" and ($slot|test("\\A([0-9]|1[0-5])\\z"))
        then select($indexed | has($role) | not) | floor_ratio("Glow \($role) ANSI \($slot)"; rex($slot); $canvas; 4.5)
        else fail("Glow \($role): invalid ANSI slot \($slot|tojson)") end)),
  (($h | del(.code_block.chroma)) as $rest | (($rest + $g) | keys[]) as $role
   | require(($rest | has($role)) == ($g | has($role)) and $rest[$role] == $g[$role];
             "Glow \($role): only fenced syntax should differ from the terminal style")),
  ($h.code_block.chroma | check_chroma($expected; $canvas));

def check_surfaces($c; $canvas):
  ["toolPendingBg", "toolSuccessBg", "toolErrorBg"] as $tools
  | (["userMessageBg", "customMessageBg", "selectedBg"] + $tools) as $surfaces
  | (["mdCode", "mdCodeBlock", "mdCodeBlockBorder"] + ($c | keys | map(select(startswith("syntax"))))) as $code
  | ["text", "muted", "dim", "accent", "warning", "error", "success", "toolTitle", "toolOutput", "customMessageLabel",
     "mdLink", "mdLinkUrl", "mdHeading", "mdQuote", "mdListBullet", "toolDiffAdded", "toolDiffRemoved", "toolDiffContext"] as $text
  | band("userMessageBg/canvas"; $c.userMessageBg; $canvas; 1.15; 1.35),
    floor_ratio("userMessageText/userMessageBg"; $c.userMessageText; $c.userMessageBg; 7),
    ($tools[] as $role | band("\($role)/canvas"; $c[$role]; $canvas; 1.1; 1.2)),
    (range(0; $tools|length) as $i | $tools[$i] as $a | $tools[$i+1:][] as $b
     | require(($c[$a]|ascii_downcase) != ($c[$b]|ascii_downcase); "\($a) and \($b) must have distinct colors"),
       band("\($a)/\($b)"; $c[$a]; $c[$b]; 1; 1.05)),
    # The cursor marks the selected row; keep its fill faint.
    band("selectedBg/canvas"; $c.selectedBg; $canvas; 1.1; 1.4),
    floor_ratio("searchMatchBg/canvas"; $c.searchMatchBg; $canvas; 3),
    floor_ratio("searchMatchText/searchMatchBg"; $c.searchMatchText; $c.searchMatchBg; 4.5),
    (($text + $code)[] as $fg
     | floor_ratio("\($fg)/canvas"; $c[$fg]; $canvas; 4.5),
       ($surfaces[] as $bg
        | floor_ratio("\($fg)/\($bg)"; $c[$fg]; $c[$bg]; 4.5)));

($pi | document("pi/\($name).json")) as $p
| ($base | document("glow/rex-flexoki.json")) as $g
| ($highlighted | document("glow/\($name).json")) as $h
| ($p.vars | object_at("pi vars")) as $vars
| ($p.colors | object_at("pi colors") | resolve_colors($vars)) as $c
| rex("background") as $canvas
| check_pi($p; $c), check_terminal($canvas; $c), check_glow($g; $h; expected_chroma($vars; $c); $canvas), check_surfaces($c; $canvas),
  "\($name): weakest ANSI accent/canvas \([range(1;7),range(9;15) | contrast(rex(.); $canvas)] | min | rounded):1, " +
  "running/canvas \(contrast($c.toolPendingBg; $canvas)|rounded):1, " +
  "running/finished \(contrast($c.toolPendingBg; $c.toolSuccessBg)|rounded):1, " +
  "user text/band \(contrast($c.userMessageText; $c.userMessageBg)|rounded):1"
