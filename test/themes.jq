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
  ({border:"ui", borderAccent:"cy", userMessageBg:"bg-2", customMessageBg:"bg-2",
    toolPendingBg:"bg-2", mdCodeBlockBorder:"tx-2", mdLink:"cy", mdCode:"cy",
    mdCodeBlock:"cy", warning:"or", error:"re", success:"gr", muted:"tx-2", dim:"tx-2",
    syntaxComment:"tx-3", syntaxOperator:"tx-2", syntaxPunctuation:"tx-2"} | to_entries[] as $e
   | require($p.colors[$e.key] == $e.value; "pi \($e.key): expected reference \($e.value)")),
  # Pin canonical Flexoki semantic swatches (600 on paper, 400 on black, plus base tokens).
  ({text:shade("#100F0F"; "#CECDC3"),
    userMessageBg:shade("#F2F0E5"; "#1C1B1A"),
    toolPendingBg:shade("#F2F0E5"; "#1C1B1A"),
    toolSuccessBg:shade("#EDEECF"; "#1A1E0C"),
    toolErrorBg:shade("#FFE1D5"; "#261312"),
    selectedBg:shade("#DDF1E4"; "#101F1D"),
    accent:shade("#24837B"; "#3AA99F"), success:shade("#66800B"; "#879A39"),
    warning:shade("#BC5215"; "#DA702C"), error:shade("#AF3029"; "#D14D41"),
    customMessageLabel:shade("#5E409D"; "#8B7EC8"),
    muted:shade("#6F6E69"; "#878580"), dim:shade("#6F6E69"; "#878580"),
    mdCode:shade("#24837B"; "#3AA99F"), mdCodeBlock:shade("#24837B"; "#3AA99F"),
    mdCodeBlockBorder:shade("#6F6E69"; "#878580"),
    syntaxComment:shade("#B7B5AC"; "#575653"),
    syntaxKeyword:shade("#66800B"; "#879A39"), syntaxFunction:shade("#BC5215"; "#DA702C"),
    syntaxVariable:shade("#205EA6"; "#4385BE"), syntaxString:shade("#24837B"; "#3AA99F"),
    syntaxNumber:shade("#5E409D"; "#8B7EC8"), syntaxType:shade("#AD8301"; "#D0A215")} | to_entries[] as $e
   | require($c[$e.key] == $e.value; "pi \($e.key): expected \($e.value), got \($c[$e.key])")),
  # Standard pi roles without a dedicated contrast or swatch check below.
  ("borderMuted", "thinkingText", "scrollbarTrack", "scrollbarThumb", "customMessageText",
   "mdQuoteBorder", "mdHr", "thinkingOff", "thinkingMinimal", "thinkingLow", "thinkingMedium",
   "thinkingHigh", "thinkingXhigh", "thinkingMax", "bashMode" | . as $role
   | require($c | has($role); "missing pi role \($role)"));

def check_terminal($canvas; $c):
  require((rex("foreground")|ascii_upcase) == shade("#100F0F"; "#CECDC3");
          "default foreground: expected Flexoki tx, got \(rex("foreground"))"),
  floor_ratio("default terminal text"; rex("foreground"); $canvas; 4.5),
  require((rex("selection-background")|ascii_upcase) == shade("#1C6C66"; "#2F968D");
          "selection-background: expected Flexoki cyan, got \(rex("selection-background"))"),
  require((rex("selection-foreground")|ascii_upcase) == ($canvas|ascii_upcase);
          "selection-foreground: expected canvas \($canvas), got \(rex("selection-foreground"))"),
  floor_ratio("selected range"; rex("selection-background"); $canvas; 3),
  (("userMessageBg", "toolPendingBg", "toolSuccessBg", "toolErrorBg") as $surface
   | floor_ratio("drag selection on \($surface)"; rex("selection-background"); $c[$surface]; 3)),
  floor_ratio("selected text"; rex("selection-foreground"); rex("selection-background"); 4.5),
  require((rex("cursor-color")|ascii_upcase) == shade("#24837B"; "#3AA99F");
          "cursor-color: expected Flexoki cy, got \(rex("cursor-color"))"),
  floor_ratio("cursor"; rex("cursor-color"); $canvas; 3),
  floor_ratio("cursor text"; rex("cursor-text"); rex("cursor-color"); 4),
  # ANSI 7 is Flexoki tx-2 (readable muted text); ANSI 8 is tx-3 (faint comments).
  require((rex(7)|ascii_upcase) == shade("#6F6E69"; "#878580");
          "ANSI 7: expected Flexoki tx-2, got \(rex(7))"),
  require((rex(8)|ascii_upcase) == shade("#B7B5AC"; "#575653");
          "ANSI 8: expected Flexoki tx-3, got \(rex(8))"),
  floor_ratio("ANSI 7 muted text"; rex(7); $canvas; 4.5),
  require(contrast(rex(8); $canvas) < contrast(rex(7); $canvas);
          "ANSI 8 (tx-3) must sit quieter than ANSI 7 (tx-2) against the canvas"),
  floor_ratio("black on bright white"; rex(0); rex(15); 7),
  # Ghostty's Flexoki pair, in ANSI order: red, green, yellow, blue, magenta, cyan.
  (["#AF3029", "#66800B", "#AD8301", "#205EA6", "#A02F6F", "#24837B"] as $ink600
   | ["#D14D41", "#879A39", "#D0A215", "#4385BE", "#CE5D97", "#3AA99F"] as $ink400
   | range(0; 6) as $i
   | ({slot:($i + 1), ink:shade($ink600; $ink400)[$i]},
      {slot:($i + 9), ink:shade($ink400; $ink600)[$i]}) as $ref
   | require((rex($ref.slot)|ascii_upcase) == $ref.ink;
             "ANSI \($ref.slot): expected Ghostty \($ref.ink), got \(rex($ref.slot))"));

def expected_glow_colors:
  shade("#6F6E69"; "#878580") as $tx2
  | shade("#E6E4D9"; "#282726") as $ui
  | shade("#24837B"; "#3AA99F") as $cy
  | {h1:shade("#AF3029"; "#D14D41"), h2:shade("#BC5215"; "#DA702C"),
     h3:shade("#AD8301"; "#D0A215"), h4:shade("#66800B"; "#879A39"),
     h5:shade("#205EA6"; "#4385BE"), h6:shade("#5E409D"; "#8B7EC8"),
     block_quote:$tx2, strikethrough:$tx2, hr:$ui, image_text:$tx2,
     link:$cy, link_text:$cy, code:rex("foreground"), code_block:$cy};

def expected_glow_code_bg: shade("#F2F0E5"; "#1C1B1A");

def expected_chroma:
  # Canonical Flexoki syntax mappings: 600 on paper, 400 on black, tx-3 for comments,
  # and tx-2 for operators and punctuation.
  shade("#6F6E69"; "#878580") as $tx2
  | shade("#B7B5AC"; "#575653") as $tx3
  | shade("#AF3029"; "#D14D41") as $re
  | shade("#BC5215"; "#DA702C") as $or
  | shade("#AD8301"; "#D0A215") as $ye
  | shade("#66800B"; "#879A39") as $gr
  | shade("#24837B"; "#3AA99F") as $cy
  | shade("#205EA6"; "#4385BE") as $bl
  | {text:rex("foreground"), comment:$tx3, comment_preproc:$tx3,
     keyword:$gr, keyword_reserved:$gr, keyword_namespace:$re, keyword_type:$ye,
     operator:$tx2, punctuation:$tx2, name:$bl, name_builtin:$or,
     name_tag:$bl, name_attribute:$bl, name_class:$or, name_constant:$ye,
     name_decorator:shade("#A02F6F"; "#CE5D97"), name_exception:$re,
     name_function:$or, name_other:$bl,
     literal_number:shade("#5E409D"; "#8B7EC8"),
     literal_string:$cy, literal_string_escape:$or,
     generic_deleted:$re, generic_inserted:$gr, generic_subheading:$cy,
     error:$re};

def check_chroma($expected; $canvas):
  object_at("Glow code_block.chroma") as $chroma
  | ((($chroma | keys) - ($expected | keys))[] as $extra | fail("unexpected Glow chroma.\($extra)")),
    ($expected | to_entries[] as $e
     | require($chroma[$e.key] == {color:$e.value}; "Glow chroma.\($e.key): expected only color \($e.value), got \($chroma[$e.key])")),
    (("text", "operator", "punctuation") as $role
     | floor_ratio("Glow chroma.\($role)"; $expected[$role]; $canvas; 4.5));

def strip_glow_colors: with_entries(.value |= del(.color));

def check_glow($g; $h; $canvas; $bg2; $ui):
  # Six normal ANSI chromatic slots for headings, ANSI cyan for links and code,
  # ANSI 7 (tx-2) for muted prose, and ANSI 8 (tx-3) for decorative rules.
  {h1:"1", h2:"3", h3:"2", h4:"6", h5:"4", h6:"5"} as $headings
  | {link:"6", link_text:"6", code:"6", code_block:"6"} as $accents
  | {block_quote:"7", strikethrough:"7", image_text:"7"} as $muted
  | {hr:"8"} as $rules
  | ($headings + $accents + $muted + $rules) as $indexed
  | expected_glow_colors as $hex_roles
  | expected_glow_code_bg as $code_bg
  | (("document", "text", "paragraph", "heading") as $role
     | require(($g[$role] | has("color") | not); "Glow \($role): expected terminal foreground"),
       require(($h[$role] | has("color") | not); "Glow \($role): expected terminal foreground")),
    ($indexed | to_entries[] as $e
     | require($g[$e.key].color == $e.value; "Glow \($e.key): expected ANSI \($e.value)")),
    ($g | to_entries[] | .key as $role | .value | object_at("Glow \($role)")
     | require(has("background_color") | not; "Glow \($role): expected terminal background"),
       (select(has("color")) | .color as $slot
        | require($indexed | has($role); "Glow \($role): unexpected explicit ANSI color"),
          if ($slot|type) == "string" and ($slot|test("\\A([0-9]|1[0-5])\\z"))
          then
            if $muted | has($role) then floor_ratio("Glow \($role) ANSI \($slot)"; rex($slot); $canvas; 4.5)
            elif $headings | has($role) then floor_ratio("Glow \($role) ANSI \($slot)"; rex($slot); $canvas; 3)
            else empty end
          else fail("Glow \($role): invalid ANSI slot \($slot|tojson)") end)),
    require($code_bg == $bg2; "Glow code background \($code_bg) must match pi vars.bg-2 \($bg2)"),
    require($hex_roles.hr == $ui; "Glow hr \($hex_roles.hr) must match pi vars.ui \($ui)"),
    require($h.code == {prefix:"\u00a0", suffix:"\u00a0", color:$hex_roles.code, background_color:$code_bg};
            "Glow code: expected bg-2 chip with NBSP padding and terminal foreground, got \($h.code|tojson)"),
    ($h | to_entries[] | .key as $role | .value | object_at("Glow \($role)")
     | (if $role == "code" then empty
        else require(has("background_color") | not; "Glow \($role): expected terminal background") end),
       (select(has("color"))
        | require($hex_roles | has($role); "Glow \($role): unexpected explicit color"),
          require((.color|ascii_upcase) == $hex_roles[$role];
                  "Glow \($role): expected \($hex_roles[$role]), got \(.color)"))),
    ($hex_roles | to_entries[] as $e
     | require(($h[$e.key].color // "" | ascii_upcase) == $e.value;
               "Glow \($e.key): expected \($e.value), got \($h[$e.key].color)")),
    (("h1", "h2", "h3", "h4", "h5", "h6") as $role
     | floor_ratio("Glow \($role)"; $hex_roles[$role]; $canvas; 3)),
    (("block_quote", "strikethrough", "image_text") as $role
     | floor_ratio("Glow \($role)"; $hex_roles[$role]; $canvas; 4.5)),
    floor_ratio("Glow code on chip"; $hex_roles.code; $code_bg; 4.5),
    band("Glow code chip/canvas"; $code_bg; $canvas; 1.08; 1.2),
    (($h | del(.code_block.chroma, .code.background_color, .code.prefix, .code.suffix) | strip_glow_colors) as $h_layout
     | ($g | strip_glow_colors) as $g_layout
     | (($h_layout + $g_layout) | keys[]) as $role
     | require(($h_layout | has($role)) == ($g_layout | has($role)) and $h_layout[$role] == $g_layout[$role];
               "Glow \($role): only colors, inline-code chip styling, and fenced syntax should differ from the terminal style")),
    ($h.code_block.chroma | check_chroma(expected_chroma; $canvas));

def check_surfaces($c; $canvas):
  ["toolPendingBg", "toolSuccessBg", "toolErrorBg"] as $tools
  | (["userMessageBg", "customMessageBg", "selectedBg"] + $tools) as $surfaces
  | ["text", "userMessageText", "customMessageText", "toolTitle", "mdHeading"] as $primary
  | ["muted", "dim", "toolOutput", "mdQuote", "mdLinkUrl", "toolDiffContext",
     "mdCodeBlockBorder", "syntaxOperator", "syntaxPunctuation", "thinkingText",
     "thinkingMinimal"] as $muted
  | ["accent", "warning", "error", "success", "customMessageLabel", "mdLink",
     "mdListBullet", "mdCode", "mdCodeBlock", "toolDiffAdded", "toolDiffRemoved",
     "syntaxKeyword", "syntaxFunction", "syntaxVariable", "syntaxString",
     "syntaxNumber", "syntaxType"] as $accents
  | band("userMessageBg/canvas"; $c.userMessageBg; $canvas; 1.08; 1.2),
    floor_ratio("userMessageText/userMessageBg"; $c.userMessageText; $c.userMessageBg; 7),
    ($tools[] as $role | band("\($role)/canvas"; $c[$role]; $canvas; 1.05; 1.25)),
    (range(0; $tools|length) as $i | $tools[$i] as $a | $tools[$i+1:][] as $b
     | require(($c[$a]|ascii_downcase) != ($c[$b]|ascii_downcase); "\($a) and \($b) must have distinct colors"),
       band("\($a)/\($b)"; $c[$a]; $c[$b]; 1; 1.1)),
    # The cursor marks the selected row; keep its fill faint.
    band("selectedBg/canvas"; $c.selectedBg; $canvas; 1.1; 1.4),
    floor_ratio("searchMatchBg/canvas"; $c.searchMatchBg; $canvas; 3),
    floor_ratio("searchMatchText/searchMatchBg"; $c.searchMatchText; $c.searchMatchBg; 4.5),
    ($primary[] as $fg
     | floor_ratio("\($fg)/canvas"; $c[$fg]; $canvas; 7),
       ($surfaces[] as $bg
        | floor_ratio("\($fg)/\($bg)"; $c[$fg]; $c[$bg]; 7))),
    ($muted[] as $fg
     | floor_ratio("\($fg)/canvas"; $c[$fg]; $canvas; 4.5),
       ($surfaces[] as $bg
        | floor_ratio("\($fg)/\($bg)"; $c[$fg]; $c[$bg]; 4))),
    ($accents[] as $fg
     | floor_ratio("\($fg)/canvas"; $c[$fg]; $canvas; 3));

($pi | document("pi/\($name).json")) as $p
| ($base | document("glow/rex-flexoki.json")) as $g
| ($highlighted | document("glow/\($name).json")) as $h
| ($p.vars | object_at("pi vars")) as $vars
| ($p.colors | object_at("pi colors") | resolve_colors($vars)) as $c
| rex("background") as $canvas
| check_pi($p; $c), check_terminal($canvas; $c), check_glow($g; $h; $canvas; $vars["bg-2"]; $vars["ui"]), check_surfaces($c; $canvas),
  "\($name): weakest ANSI accent/canvas \([range(1;7),range(9;15) | contrast(rex(.); $canvas)] | min | rounded):1, " +
  "running/canvas \(contrast($c.toolPendingBg; $canvas)|rounded):1, " +
  "running/finished \(contrast($c.toolPendingBg; $c.toolSuccessBg)|rounded):1, " +
  "user text/band \(contrast($c.userMessageText; $c.userMessageBg)|rounded):1"
