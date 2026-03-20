const std = @import("std");

pub const Direction = enum {
    ltr,
    rtl,
};

/// Return the mirrored form of a bracket/paired punctuation codepoint,
/// or null if the codepoint has no mirror.
pub fn mirrorCodepoint(cp: u21) ?u21 {
    return switch (cp) {
        '(' => ')',
        ')' => '(',
        '[' => ']',
        ']' => '[',
        '{' => '}',
        '}' => '{',
        '<' => '>',
        '>' => '<',
        0x00AB => 0x00BB, // «  →  »
        0x00BB => 0x00AB, // »  →  «
        0x2018 => 0x2019, // '  →  '
        0x2019 => 0x2018, // '  →  '
        0x201C => 0x201D, // "  →  "
        0x201D => 0x201C, // "  →  "
        0x2039 => 0x203A, // ‹  →  ›
        0x203A => 0x2039, // ›  →  ‹
        0x2045 => 0x2046, // ⁅  →  ⁆
        0x2046 => 0x2045, // ⁆  →  ⁅
        0x207D => 0x207E, // ⁽  →  ⁾
        0x207E => 0x207D, // ⁾  →  ⁽
        0x208D => 0x208E, // ₍  →  ₎
        0x208E => 0x208D, // ₎  →  ₍
        0x2329 => 0x232A, // 〈 →  〉
        0x232A => 0x2329, // 〉 →  〈
        0x27E8 => 0x27E9, // ⟨  →  ⟩
        0x27E9 => 0x27E8, // ⟩  →  ⟨
        else => null,
    };
}

/// BiDi character class for the simplified algorithm.
/// european_number represents digits (EN in UAX#9) which always resolve to LTR
/// even when surrounded by RTL text.
const BidiClass = enum {
    strong_ltr,
    strong_rtl,
    european_number,
    neutral,
};

/// Check if a codepoint is a strong RTL character (Hebrew, Arabic, and other RTL scripts).
pub fn isStrongRtl(cp: u21) bool {
    return switch (cp) {
        0x0590...0x05FF, // Hebrew
        0x0600...0x06FF, // Arabic
        0x0700...0x074F, // Syriac
        0x0750...0x077F, // Arabic Supplement
        0x0780...0x07BF, // Thaana
        0x07C0...0x07FF, // NKo
        0x0800...0x083F, // Samaritan
        0x0840...0x085F, // Mandaic
        0x0860...0x086F, // Syriac Supplement
        0x0870...0x089F, // Arabic Extended-B
        0x08A0...0x08FF, // Arabic Extended-A
        0xFB1D...0xFB4F, // Hebrew Presentation Forms
        0xFB50...0xFDFF, // Arabic Presentation Forms-A
        0xFE70...0xFEFF, // Arabic Presentation Forms-B
        0x10800...0x1083F, // Cypriot Syllabary
        0x10840...0x1085F, // Imperial Aramaic
        0x10860...0x1087F, // Palmyrene
        0x10880...0x108AF, // Nabataean
        0x108E0...0x108FF, // Hatran
        0x10900...0x1091F, // Phoenician
        0x10920...0x1093F, // Lydian
        0x10980...0x1099F, // Meroitic Hieroglyphs
        0x109A0...0x109FF, // Meroitic Cursive
        0x10A00...0x10A5F, // Kharoshthi
        0x10A60...0x10A7F, // Old South Arabian
        0x10A80...0x10A9F, // Old North Arabian
        0x10AC0...0x10AFF, // Manichaean
        0x10B00...0x10B3F, // Avestan
        0x10B40...0x10B5F, // Inscriptional Parthian
        0x10B60...0x10B7F, // Inscriptional Pahlavi
        0x10B80...0x10BAF, // Psalter Pahlavi
        0x10C00...0x10C4F, // Old Turkic
        0x10C80...0x10CFF, // Old Hungarian
        0x10D00...0x10D3F, // Hanifi Rohingya
        0x10E80...0x10EBF, // Yezidi
        0x10F00...0x10F2F, // Old Sogdian
        0x10F30...0x10F6F, // Sogdian
        0x10F70...0x10FAF, // Old Uyghur
        0x10FB0...0x10FDF, // Chorasmian
        0x10FE0...0x10FFF, // Elymaic
        0x1E800...0x1E8DF, // Mende Kikakui
        0x1E900...0x1E95F, // Adlam
        0x1EC70...0x1ECBF, // Indic Siyaq Numbers
        0x1ED00...0x1ED4F, // Ottoman Siyaq Numbers
        0x1EE00...0x1EEFF, // Arabic Mathematical Alphabetic Symbols
        => true,
        else => false,
    };
}

/// Check if a codepoint is a strong LTR character.
pub fn isStrongLtr(cp: u21) bool {
    return switch (cp) {
        'A'...'Z', 'a'...'z', // Basic Latin letters
        0x00C0...0x00D6, // Latin Extended (uppercase with diacritics)
        0x00D8...0x00F6, // Latin Extended (more)
        0x00F8...0x02AF, // Latin Extended (rest) + IPA Extensions
        0x0370...0x0373, // Greek capital letters
        0x0376...0x0377, // Greek
        0x037A...0x037D, // Greek
        0x037F...0x037F, // Greek capital letter YOT
        0x0386...0x0386, // Greek capital letter with tonos
        0x0388...0x038A, // Greek capitals with tonos
        0x038C...0x038C, // Greek capital omicron with tonos
        0x038E...0x03A1, // Greek uppercase
        0x03A3...0x03FF, // Greek rest
        0x0400...0x04FF, // Cyrillic
        0x0500...0x052F, // Cyrillic Supplement
        0x0530...0x058F, // Armenian
        0x10A0...0x10FF, // Georgian
        0x1100...0x11FF, // Hangul Jamo
        0x1200...0x137F, // Ethiopic
        0x13A0...0x13FF, // Cherokee
        0x1400...0x167F, // Unified Canadian Aboriginal Syllabics
        0x1680...0x169F, // Ogham
        0x16A0...0x16FF, // Runic
        0x1700...0x171F, // Tagalog
        0x1720...0x173F, // Hanunoo
        0x1740...0x175F, // Buhid
        0x1760...0x177F, // Tagbanwa
        0x1780...0x17FF, // Khmer
        0x1800...0x18AF, // Mongolian
        0x1E00...0x1EFF, // Latin Extended Additional
        0x1F00...0x1FFF, // Greek Extended
        0x2C00...0x2C5F, // Glagolitic
        0x2C60...0x2C7F, // Latin Extended-C
        0x2C80...0x2CFF, // Coptic
        0x2D00...0x2D2F, // Georgian Supplement
        0x2D30...0x2D7F, // Tifinagh
        0x3040...0x309F, // Hiragana
        0x30A0...0x30FF, // Katakana
        0x3100...0x312F, // Bopomofo
        0x3130...0x318F, // Hangul Compatibility Jamo
        0x3400...0x4DBF, // CJK Extension A
        0x4E00...0x9FFF, // CJK Unified Ideographs
        0xA000...0xA4CF, // Yi
        0xAC00...0xD7AF, // Hangul Syllables
        0xF900...0xFAFF, // CJK Compatibility Ideographs
        0xFB00...0xFB06, // Latin ligatures
        0x10000...0x1007F, // Linear B Syllabary
        0x10080...0x100FF, // Linear B Ideograms
        0x10300...0x1032F, // Old Italic
        0x10330...0x1034F, // Gothic
        0x20000...0x2A6DF, // CJK Extension B
        0x2A700...0x2B73F, // CJK Extension C
        => true,
        else => false,
    };
}

/// Check if a codepoint is a European Number (digit) per UAX#9.
/// These characters should always maintain LTR order, even in RTL context.
pub fn isEuropeanNumber(cp: u21) bool {
    return switch (cp) {
        '0'...'9', // ASCII digits
        0x0660...0x0669, // Arabic-Indic digits
        0x06F0...0x06F9, // Extended Arabic-Indic digits
        => true,
        else => false,
    };
}

/// Check if a codepoint is a European Number Separator or Terminator (ES/ET in UAX#9).
/// These include characters like decimal point, comma, plus/minus signs, and
/// number sign that should stay with adjacent numbers.
fn isNumberRelated(cp: u21) bool {
    return switch (cp) {
        '+', '-', // European Number Separators (ES)
        '#', // Number sign
        '%', // Percent
        0x2030, // Per mille sign
        0x2031, // Per ten thousand sign
        0x00B0, // Degree sign
        '$', 0x00A2, 0x00A3, 0x00A4, 0x00A5, // Currency signs (ET)
        0x20AC, // Euro sign
        => true,
        else => false,
    };
}

/// Quick scan: does this row contain any RTL characters?
/// Used for fast early-exit when no BiDi processing is needed.
pub fn hasRtlContent(cells: anytype, len: usize) bool {
    for (0..len) |i| {
        const cp = cells[i].codepoint();
        if (isStrongRtl(cp)) return true;
    }
    return false;
}

/// Determine base paragraph direction from first strong character (UAX#9 P2/P3).
///
/// For terminal usage this inspects the first strong character on the line.
/// If no strong character is found, defaults to LTR.
pub fn getBaseDirection(cells: anytype, len: usize) Direction {
    for (0..len) |i| {
        const cp = cells[i].codepoint();
        if (isStrongRtl(cp)) return .rtl;
        if (isStrongLtr(cp)) return .ltr;
    }
    return .ltr;
}

/// Classify a codepoint into its BiDi class.
/// Note: european_number is checked before strong_rtl because Arabic-Indic
/// digit ranges (U+0660-U+0669, U+06F0-U+06F9) overlap with the Arabic
/// script range, but digits should always be treated as LTR per UAX#9.
fn classifyBidi(cp: u21) BidiClass {
    if (cp == 0) return .neutral; // empty cell
    if (isEuropeanNumber(cp)) return .european_number;
    if (isStrongRtl(cp)) return .strong_rtl;
    if (isStrongLtr(cp)) return .strong_ltr;
    return .neutral;
}

/// Compute visual reordering map for a row.
///
/// The result `map[logical_x] = visual_x` tells you where to DRAW
/// the character at logical position `logical_x`.
///
/// Algorithm overview (simplified UAX#9):
///   1. Classify every character as Strong-LTR, Strong-RTL, or Neutral.
///   2. Resolve neutrals: each neutral takes the direction of the nearest
///      surrounding strong character on both sides. If the two sides disagree,
///      the neutral takes the base paragraph direction.
///   3. Identify maximal runs of the same resolved direction.
///   4. Reverse the runs whose resolved direction differs from the base direction.
///   5. If base direction is RTL, also reverse the overall order of runs
///      (runs appear right-to-left on screen).
pub fn computeLogicalToVisual(
    cells: anytype,
    len: usize,
    base_dir: Direction,
    map: []u16,
) void {
    if (len == 0) return;

    // Initialize identity mapping.
    for (0..len) |i| {
        map[i] = @intCast(i);
    }

    // Find the last non-empty cell (don't reorder trailing blanks).
    var text_end: usize = len;
    while (text_end > 0) {
        if (cells[text_end - 1].codepoint() != 0) break;
        text_end -= 1;
    }
    if (text_end == 0) return;

    // --- Step 1: Classify each character ---
    // We use a stack-allocated buffer up to a reasonable terminal width.
    // For wider terminals we fall back to identity (no reordering).
    const MAX_COLS = 1024;
    if (text_end > MAX_COLS) return;

    var resolved: [MAX_COLS]Direction = undefined;

    // First pass: classify strong characters; mark neutrals as placeholder.
    // We'll resolve neutrals in the next pass.
    var classes: [MAX_COLS]BidiClass = undefined;
    for (0..text_end) |i| {
        classes[i] = classifyBidi(cells[i].codepoint());
    }

    // --- Step 1b: Resolve European Numbers (UAX#9 W2/W5/W7-like) ---
    // Promote number-related neutrals (., comma, +, -, #, etc.) that sit between
    // digits to european_number so they stay together in the LTR number run.
    // Then resolve all european_number to strong_ltr.
    {
        // First: promote neutral characters that are number-related (ES/ET)
        // when they are adjacent to european_number on at least one side.
        // We do two passes to handle sequences like "2.0" or "$100".
        // Pass 1 (left to right): promote if left neighbor is EN.
        for (0..text_end) |i| {
            if (classes[i] == .neutral and isNumberRelated(cells[i].codepoint())) {
                // Check if left neighbor is a digit/EN
                if (i > 0 and classes[i - 1] == .european_number) {
                    classes[i] = .european_number;
                }
            }
        }
        // Pass 2 (right to left): promote if right neighbor is EN.
        {
            var i: usize = text_end;
            while (i > 0) {
                i -= 1;
                if (classes[i] == .neutral and isNumberRelated(cells[i].codepoint())) {
                    if (i + 1 < text_end and classes[i + 1] == .european_number) {
                        classes[i] = .european_number;
                    }
                }
            }
        }
        // Also promote '.' and ',' between two digits (for "2.0", "1,000").
        for (0..text_end) |i| {
            if (classes[i] == .neutral) {
                const cp = cells[i].codepoint();
                if (cp == '.' or cp == ',') {
                    const left_en = i > 0 and classes[i - 1] == .european_number;
                    const right_en = (i + 1 < text_end) and classes[i + 1] == .european_number;
                    if (left_en and right_en) {
                        classes[i] = .european_number;
                    }
                }
            }
        }

        // Now resolve all european_number to strong_ltr (UAX#9 W7).
        for (0..text_end) |i| {
            if (classes[i] == .european_number) {
                classes[i] = .strong_ltr;
            }
        }
    }

    // --- Step 2: Resolve neutrals ---
    // For each neutral, find the nearest strong character on the left and right.
    // If both agree, the neutral takes that direction.
    // If they disagree or one side has no strong character, the neutral takes
    // the base paragraph direction.
    {
        // Precompute: for each position, what is the direction of the nearest
        // strong character to the LEFT (including self if strong)?
        var left_strong: [MAX_COLS]Direction = undefined;
        var last_strong_dir: Direction = base_dir; // default if no strong char seen yet
        var have_left_strong = false;
        for (0..text_end) |i| {
            switch (classes[i]) {
                .strong_ltr => {
                    last_strong_dir = .ltr;
                    have_left_strong = true;
                    left_strong[i] = .ltr;
                },
                .strong_rtl => {
                    last_strong_dir = .rtl;
                    have_left_strong = true;
                    left_strong[i] = .rtl;
                },
                .neutral, .european_number => {
                    left_strong[i] = if (have_left_strong) last_strong_dir else base_dir;
                },
            }
        }

        // Precompute: nearest strong character to the RIGHT.
        var right_strong: [MAX_COLS]Direction = undefined;
        var last_strong_dir_r: Direction = base_dir;
        var have_right_strong = false;
        {
            var i: usize = text_end;
            while (i > 0) {
                i -= 1;
                switch (classes[i]) {
                    .strong_ltr => {
                        last_strong_dir_r = .ltr;
                        have_right_strong = true;
                        right_strong[i] = .ltr;
                    },
                    .strong_rtl => {
                        last_strong_dir_r = .rtl;
                        have_right_strong = true;
                        right_strong[i] = .rtl;
                    },
                    .neutral, .european_number => {
                        right_strong[i] = if (have_right_strong) last_strong_dir_r else base_dir;
                    },
                }
            }
        }

        // Now resolve each character.
        for (0..text_end) |i| {
            switch (classes[i]) {
                .strong_ltr => resolved[i] = .ltr,
                .strong_rtl => resolved[i] = .rtl,
                .european_number => resolved[i] = .ltr, // EN always resolves to LTR
                .neutral => {
                    const l = left_strong[i];
                    const r = right_strong[i];
                    if (l == r) {
                        // Both neighbors agree: neutral takes their direction.
                        resolved[i] = l;
                    } else {
                        // Neighbors disagree: neutral takes base direction.
                        resolved[i] = base_dir;
                    }
                },
            }
        }
    }

    // --- Step 3 & 4: Identify runs and reverse those opposite to base ---
    // A "run" is a maximal contiguous sequence of characters with the same
    // resolved direction.

    // We build the visual order by collecting runs and, for RTL base,
    // emitting them in reverse order; for LTR base, in forward order.
    // Within each run, if the run direction differs from base, we reverse it.

    // Count runs first.
    var run_count: usize = 1;
    for (1..text_end) |i| {
        if (resolved[i] != resolved[i - 1]) {
            run_count += 1;
        }
    }

    // Build run boundaries (start indices). We have at most MAX_COLS runs.
    var run_starts: [MAX_COLS]usize = undefined;
    var run_dirs: [MAX_COLS]Direction = undefined;
    {
        var ri: usize = 0;
        run_starts[0] = 0;
        run_dirs[0] = resolved[0];
        for (1..text_end) |i| {
            if (resolved[i] != resolved[i - 1]) {
                ri += 1;
                run_starts[ri] = i;
                run_dirs[ri] = resolved[i];
            }
        }
    }

    // Compute run lengths.
    var run_lens: [MAX_COLS]usize = undefined;
    for (0..run_count) |ri| {
        const start = run_starts[ri];
        const end = if (ri + 1 < run_count) run_starts[ri + 1] else text_end;
        run_lens[ri] = end - start;
    }

    // --- Step 5: Build the visual mapping ---
    // For LTR base: runs go left-to-right, but RTL runs are internally reversed.
    // For RTL base: runs go right-to-left (rightmost run first visually),
    //               and LTR runs are internally reversed.
    {
        var visual_pos: usize = 0;

        if (base_dir == .ltr) {
            // Runs in logical order, reverse RTL runs internally.
            for (0..run_count) |ri| {
                const start = run_starts[ri];
                const rlen = run_lens[ri];
                if (run_dirs[ri] == .rtl) {
                    // RTL run: characters appear in reverse order.
                    var k: usize = 0;
                    while (k < rlen) : (k += 1) {
                        map[start + rlen - 1 - k] = @intCast(visual_pos);
                        visual_pos += 1;
                    }
                } else {
                    // LTR run: characters in order.
                    var k: usize = 0;
                    while (k < rlen) : (k += 1) {
                        map[start + k] = @intCast(visual_pos);
                        visual_pos += 1;
                    }
                }
            }
        } else {
            // RTL base: runs in reverse order, reverse LTR runs internally.
            var ri_iter: usize = run_count;
            while (ri_iter > 0) {
                ri_iter -= 1;
                const start = run_starts[ri_iter];
                const rlen = run_lens[ri_iter];
                if (run_dirs[ri_iter] == .ltr) {
                    // LTR run embedded in RTL: characters appear in reverse
                    // (because the run itself is placed right-to-left, but
                    // the characters within should read left-to-right, which
                    // means we need to reverse them so the leftmost logical
                    // character maps to the leftmost visual position within
                    // this run's visual slot).
                    //
                    // Actually for RTL base, runs are emitted right-to-left.
                    // An LTR run should have its characters in normal order
                    // within its visual slot.
                    var k: usize = 0;
                    while (k < rlen) : (k += 1) {
                        map[start + k] = @intCast(visual_pos);
                        visual_pos += 1;
                    }
                } else {
                    // RTL run: in RTL base, RTL runs have characters in
                    // their natural (logical) order since the whole line is
                    // already right-to-left. But since we reversed the run
                    // order, we need characters within an RTL run to also
                    // go in visual order (which is reverse of logical for RTL).
                    // Wait -- let's think about this more carefully.
                    //
                    // In RTL base, the rightmost run appears first visually.
                    // For an RTL run, the first logical character should
                    // appear rightmost (highest visual position within the run).
                    // But since we're iterating runs from last to first, and
                    // visual_pos goes from 0 upward (left to right on screen),
                    // the last logical run gets visual positions 0,1,2,...
                    //
                    // For an RTL run in RTL base: logical chars should map
                    // such that logical[0] -> rightmost visual in the run.
                    // Since we're building from the right (last run first),
                    // the last run gets the leftmost visual positions.
                    // Within that RTL run, logical[start] should get the
                    // highest visual pos of the run (rightmost on screen).
                    // So we assign in reverse.
                    var k: usize = 0;
                    while (k < rlen) : (k += 1) {
                        map[start + rlen - 1 - k] = @intCast(visual_pos);
                        visual_pos += 1;
                    }
                }
            }
        }
    }
}

fn reverseMapping(map: []u16, start: usize, end: usize) void {
    if (start >= end) return;
    var lo = start;
    var hi = end - 1;
    while (lo < hi) {
        const tmp = map[lo];
        map[lo] = map[hi];
        map[hi] = tmp;
        lo += 1;
        hi -= 1;
    }
}

// --- Tests ---

const testing = std.testing;

/// Mock cell for testing.
const MockCell = struct {
    cp: u21,
    pub fn codepoint(self: MockCell) u21 {
        return self.cp;
    }
};

fn makeCells(comptime str: []const u8) [str.len]MockCell {
    var cells: [str.len]MockCell = undefined;
    for (0..str.len) |i| {
        cells[i] = .{ .cp = str[i] };
    }
    return cells;
}

/// Helper to build cells from a slice of codepoints.
fn makeCellsFromCps(comptime cps: []const u21) [cps.len]MockCell {
    var cells: [cps.len]MockCell = undefined;
    for (0..cps.len) |i| {
        cells[i] = .{ .cp = cps[i] };
    }
    return cells;
}

test "hasRtlContent: pure latin" {
    const cells = makeCells("Hello");
    try testing.expect(!hasRtlContent(&cells, cells.len));
}

test "hasRtlContent: hebrew" {
    var cells: [3]MockCell = .{
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = 0x05DD }, // mem-final
    };
    try testing.expect(hasRtlContent(&cells, cells.len));
}

test "hasRtlContent: empty cells" {
    var cells: [3]MockCell = .{
        .{ .cp = 0 },
        .{ .cp = 0 },
        .{ .cp = 0 },
    };
    try testing.expect(!hasRtlContent(&cells, cells.len));
}

test "getBaseDirection: LTR first" {
    const cells = makeCells("Hello");
    try testing.expect(getBaseDirection(&cells, cells.len) == .ltr);
}

test "getBaseDirection: RTL first" {
    var cells: [3]MockCell = .{
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = 0x05DD }, // mem-final
    };
    try testing.expect(getBaseDirection(&cells, cells.len) == .rtl);
}

test "getBaseDirection: neutrals then LTR" {
    // "  Hello" - spaces then Latin
    var cells: [7]MockCell = .{
        .{ .cp = ' ' },
        .{ .cp = ' ' },
        .{ .cp = 'H' },
        .{ .cp = 'e' },
        .{ .cp = 'l' },
        .{ .cp = 'l' },
        .{ .cp = 'o' },
    };
    try testing.expect(getBaseDirection(&cells, cells.len) == .ltr);
}

test "getBaseDirection: neutrals then RTL" {
    // "  shin lamed" - spaces then Hebrew
    var cells: [4]MockCell = .{
        .{ .cp = ' ' },
        .{ .cp = ' ' },
        .{ .cp = 0x05E9 },
        .{ .cp = 0x05DC },
    };
    try testing.expect(getBaseDirection(&cells, cells.len) == .rtl);
}

test "getBaseDirection: only neutrals defaults LTR" {
    var cells: [3]MockCell = .{
        .{ .cp = ' ' },
        .{ .cp = '1' },
        .{ .cp = '!' },
    };
    try testing.expect(getBaseDirection(&cells, cells.len) == .ltr);
}

test "isStrongRtl: Hebrew range" {
    try testing.expect(isStrongRtl(0x05D0)); // alef
    try testing.expect(isStrongRtl(0x05E9)); // shin
    try testing.expect(isStrongRtl(0x0627)); // Arabic alif
}

test "isStrongRtl: not RTL" {
    try testing.expect(!isStrongRtl('A'));
    try testing.expect(!isStrongRtl(' '));
    try testing.expect(!isStrongRtl('0'));
    try testing.expect(!isStrongRtl(0));
}

test "isStrongLtr: Latin range" {
    try testing.expect(isStrongLtr('A'));
    try testing.expect(isStrongLtr('z'));
    try testing.expect(isStrongLtr(0x00C0)); // A with grave
}

test "isStrongLtr: not LTR" {
    try testing.expect(!isStrongLtr(0x05D0)); // Hebrew alef
    try testing.expect(!isStrongLtr(' '));
    try testing.expect(!isStrongLtr('0'));
    try testing.expect(!isStrongLtr(0));
}

test "computeLogicalToVisual: pure LTR no change" {
    const cells = makeCells("Hello");
    var map: [5]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    try testing.expectEqualSlices(u16, &.{ 0, 1, 2, 3, 4 }, &map);
}

test "computeLogicalToVisual: pure RTL reversal" {
    // Four Hebrew chars in RTL base -> reversed
    var cells: [4]MockCell = .{
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = 0x05D5 }, // vav
        .{ .cp = 0x05DD }, // mem-final
    };
    var map: [4]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .rtl, &map);
    // In RTL base, pure RTL text: logical[0] -> visual[3], etc.
    try testing.expectEqualSlices(u16, &.{ 3, 2, 1, 0 }, &map);
}

test "computeLogicalToVisual: LTR base with RTL run" {
    // "Hi shin-lamed-mem" (LTR base: "Hi " stays, Hebrew reversed)
    var cells: [6]MockCell = .{
        .{ .cp = 'H' },
        .{ .cp = 'i' },
        .{ .cp = ' ' },
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = 0x05DD }, // mem-final
    };
    var map: [6]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    // H->0, i->1, space->2 (space between LTR and RTL: left is LTR, right is RTL -> base=LTR)
    // shin->5, lamed->4, mem->3 (RTL run reversed)
    try testing.expectEqualSlices(u16, &.{ 0, 1, 2, 5, 4, 3 }, &map);
}

test "computeLogicalToVisual: RTL base with LTR run" {
    // RTL base: "shin lamed space H i"
    // Visual should be: "H i" on the right (reversed run order), "shin lamed" on left
    // In RTL base, runs are reversed: last run first visually.
    // Run 0: [shin, lamed] = RTL
    // Run 1: [space] = neutral -> left=RTL, right=LTR -> disagree -> base=RTL
    // Run 2: [H, i] = LTR
    // RTL base run order: run2, run1, run0
    // run2 (LTR): H->0, i->1
    // run1 (RTL): space -> reversed(1 element) = 2
    // run0 (RTL): shin->4, lamed->3
    var cells: [5]MockCell = .{
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = ' ' },
        .{ .cp = 'H' },
        .{ .cp = 'i' },
    };
    var map: [5]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .rtl, &map);
    // Runs: [shin,lamed]=RTL, [space]=RTL(resolved), [H,i]=LTR
    // RTL base reverses run order: LTR run first, then space, then RTL
    // run2(LTR, H,i): H->vis0, i->vis1
    // run1(RTL, space): space->vis2
    // run0(RTL, shin,lamed): lamed->vis3, shin->vis4
    // So: shin->4, lamed->3, space->2, H->0, i->1
    try testing.expectEqualSlices(u16, &.{ 4, 3, 2, 0, 1 }, &map);
}

test "computeLogicalToVisual: mixed Hebrew then English in LTR base" {
    // Logical: "shin lamed space W o r d"
    // LTR base: RTL run is [shin, lamed], space is neutral, [W,o,r,d] is LTR.
    // Space between RTL(left) and LTR(right): disagree -> takes base = LTR.
    // So runs: [shin,lamed]=RTL, [space,W,o,r,d]=LTR
    // LTR base: RTL run reversed, LTR run stays.
    // shin->1, lamed->0, space->2, W->3, o->4, r->5, d->6
    var cells: [7]MockCell = .{
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = ' ' },
        .{ .cp = 'W' },
        .{ .cp = 'o' },
        .{ .cp = 'r' },
        .{ .cp = 'd' },
    };
    var map: [7]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    try testing.expectEqualSlices(u16, &.{ 1, 0, 2, 3, 4, 5, 6 }, &map);
}

test "computeLogicalToVisual: mixed Hebrew then English in RTL base" {
    // Logical: "shin lamed space W o r d"
    // RTL base: space between RTL(left) and LTR(right) -> disagree -> base=RTL
    // Runs: [shin,lamed,space]=RTL, [W,o,r,d]=LTR
    // RTL base reverses run order: LTR first, then RTL
    // run1(LTR, W,o,r,d): W->0, o->1, r->2, d->3
    // run0(RTL, shin,lamed,space): space->4, lamed->5, shin->6
    var cells: [7]MockCell = .{
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = ' ' },
        .{ .cp = 'W' },
        .{ .cp = 'o' },
        .{ .cp = 'r' },
        .{ .cp = 'd' },
    };
    var map: [7]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .rtl, &map);
    try testing.expectEqualSlices(u16, &.{ 6, 5, 4, 0, 1, 2, 3 }, &map);
}

test "computeLogicalToVisual: space between two RTL words in LTR base" {
    // Logical: "shin lamed space gimel dalet"
    // LTR base: all RTL and the space between them.
    // Space: left=RTL, right=RTL -> agrees -> RTL
    // Single RTL run: [shin,lamed,space,gimel,dalet]
    // Reversed: dalet->0, gimel->1, space->2, lamed->3, shin->4
    var cells: [5]MockCell = .{
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = ' ' },
        .{ .cp = 0x05D2 }, // gimel
        .{ .cp = 0x05D3 }, // dalet
    };
    var map: [5]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    try testing.expectEqualSlices(u16, &.{ 4, 3, 2, 1, 0 }, &map);
}

test "computeLogicalToVisual: digits between RTL in LTR base" {
    // Logical: "shin 1 2 3 lamed"
    // LTR base: digits are european_number -> resolved to LTR.
    // Runs: [shin]=RTL, [1,2,3]=LTR, [lamed]=RTL
    // LTR base: RTL runs reversed (single chars stay), LTR runs stay.
    // shin->0 (single RTL, reversed = same), 1->1, 2->2, 3->3, lamed->4 (single RTL)
    // Actually with run ordering: [shin]=RTL -> reversed -> shin->0
    //   [1,2,3]=LTR -> 1->1, 2->2, 3->3
    //   [lamed]=RTL -> reversed -> lamed->4
    var cells: [5]MockCell = .{
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = '1' },
        .{ .cp = '2' },
        .{ .cp = '3' },
        .{ .cp = 0x05DC }, // lamed
    };
    var map: [5]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    try testing.expectEqualSlices(u16, &.{ 0, 1, 2, 3, 4 }, &map);
}

test "computeLogicalToVisual: LTR-space-RTL-space-LTR in LTR base" {
    // "A space shin lamed space B"
    // LTR base.
    // Classify: LTR, neutral, RTL, RTL, neutral, LTR
    // Resolve neutrals:
    //   pos0 (A): LTR
    //   pos1 (space): left=LTR, right=RTL -> disagree -> base=LTR
    //   pos2 (shin): RTL
    //   pos3 (lamed): RTL
    //   pos4 (space): left=RTL, right=LTR -> disagree -> base=LTR
    //   pos5 (B): LTR
    // Resolved: LTR, LTR, RTL, RTL, LTR, LTR
    // Runs: [A,space]=LTR, [shin,lamed]=RTL, [space,B]=LTR
    // LTR base: RTL run reversed.
    // A->0, space->1, lamed->2, shin->3, space->4, B->5
    var cells: [6]MockCell = .{
        .{ .cp = 'A' },
        .{ .cp = ' ' },
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = ' ' },
        .{ .cp = 'B' },
    };
    var map: [6]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    try testing.expectEqualSlices(u16, &.{ 0, 1, 3, 2, 4, 5 }, &map);
}

test "computeLogicalToVisual: empty cells at end" {
    // "H i 0 0" - trailing empty cells should be excluded
    var cells: [4]MockCell = .{
        .{ .cp = 'H' },
        .{ .cp = 'i' },
        .{ .cp = 0 },
        .{ .cp = 0 },
    };
    var map: [4]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    // Only first 2 cells matter, identity map for LTR
    try testing.expectEqualSlices(u16, &.{ 0, 1, 2, 3 }, &map);
}

test "computeLogicalToVisual: empty cells in middle" {
    // "shin 0 lamed" - empty cell between RTL chars
    // Empty cell is neutral; left=RTL, right=RTL -> RTL
    // Single RTL run, reversed.
    var cells: [3]MockCell = .{
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0 }, // empty
        .{ .cp = 0x05DC }, // lamed
    };
    var map: [3]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    try testing.expectEqualSlices(u16, &.{ 2, 1, 0 }, &map);
}

test "computeLogicalToVisual: terminal prompt chars stay LTR" {
    // Prompt ">" followed by Hebrew: "arrow space shin lamed"
    // LTR base.
    // arrow is neutral, space is neutral, shin is RTL, lamed is RTL
    // Resolve: arrow: left=base(LTR), right=RTL -> disagree -> LTR
    //          space: left=base(LTR from arrow resolved), right=RTL -> disagree -> LTR
    //   Actually: left of arrow (no strong left) = base = LTR. Right of arrow = RTL.
    //   Disagree -> LTR.
    //   left of space = base(LTR, no strong left found). Right of space = RTL.
    //   Disagree -> LTR.
    // Resolved: LTR, LTR, RTL, RTL
    // Runs: [arrow,space]=LTR, [shin,lamed]=RTL
    // LTR base: [arrow,space] stays, [shin,lamed] reversed.
    var cells: [4]MockCell = .{
        .{ .cp = '>' },
        .{ .cp = ' ' },
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
    };
    var map: [4]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    // arrow->0, space->1, lamed->2, shin->3
    try testing.expectEqualSlices(u16, &.{ 0, 1, 3, 2 }, &map);
}

test "computeLogicalToVisual: only digits in LTR base" {
    // "1 2 3" - digits are european_number -> resolved to LTR -> identity
    var cells: [3]MockCell = .{
        .{ .cp = '1' },
        .{ .cp = '2' },
        .{ .cp = '3' },
    };
    var map: [3]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    try testing.expectEqualSlices(u16, &.{ 0, 1, 2 }, &map);
}

test "computeLogicalToVisual: only digits in RTL base" {
    // "1 2 3" - digits are european_number -> resolved to LTR even in RTL base.
    // Per UAX#9, digits always maintain LTR order.
    var cells: [3]MockCell = .{
        .{ .cp = '1' },
        .{ .cp = '2' },
        .{ .cp = '3' },
    };
    var map: [3]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .rtl, &map);
    // Single LTR run in RTL base: characters maintain forward order.
    try testing.expectEqualSlices(u16, &.{ 0, 1, 2 }, &map);
}

test "computeLogicalToVisual: only neutrals (non-digit) in RTL base" {
    // "! @ ?" - true neutrals (not digits), RTL base -> all resolve to RTL -> reversed
    var cells: [3]MockCell = .{
        .{ .cp = '!' },
        .{ .cp = '@' },
        .{ .cp = '?' },
    };
    var map: [3]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .rtl, &map);
    try testing.expectEqualSlices(u16, &.{ 2, 1, 0 }, &map);
}

test "computeLogicalToVisual: zero length" {
    var map: [1]u16 = undefined;
    var cells: [1]MockCell = .{.{ .cp = 0 }};
    computeLogicalToVisual(&cells, 0, .ltr, &map);
}

test "computeLogicalToVisual: single LTR char" {
    var cells: [1]MockCell = .{.{ .cp = 'A' }};
    var map: [1]u16 = undefined;
    computeLogicalToVisual(&cells, 1, .ltr, &map);
    try testing.expectEqualSlices(u16, &.{0}, &map);
}

test "computeLogicalToVisual: single RTL char in LTR base" {
    var cells: [1]MockCell = .{.{ .cp = 0x05D0 }};
    var map: [1]u16 = undefined;
    computeLogicalToVisual(&cells, 1, .ltr, &map);
    // Single char, position 0 -> 0 regardless
    try testing.expectEqualSlices(u16, &.{0}, &map);
}

test "computeLogicalToVisual: Hebrew-English-Hebrew sandwich in LTR base" {
    // shin lamed space H i space gimel dalet
    // LTR base.
    // Classes: RTL RTL N LTR LTR N RTL RTL
    // Resolve neutrals:
    //   pos2(space): left=RTL, right=LTR -> disagree -> base=LTR
    //   pos5(space): left=LTR, right=RTL -> disagree -> base=LTR
    // Resolved: RTL RTL LTR LTR LTR LTR RTL RTL
    // Runs: [shin,lamed]=RTL, [space,H,i,space]=LTR, [gimel,dalet]=RTL
    // LTR base: RTL runs reversed, LTR stays.
    // lamed->0, shin->1, space->2, H->3, i->4, space->5, dalet->6, gimel->7
    var cells: [8]MockCell = .{
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = ' ' },
        .{ .cp = 'H' },
        .{ .cp = 'i' },
        .{ .cp = ' ' },
        .{ .cp = 0x05D2 }, // gimel
        .{ .cp = 0x05D3 }, // dalet
    };
    var map: [8]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    try testing.expectEqualSlices(u16, &.{ 1, 0, 2, 3, 4, 5, 7, 6 }, &map);
}

test "computeLogicalToVisual: English-Hebrew-English sandwich in RTL base" {
    // H i space shin lamed space W d
    // RTL base.
    // Classes: LTR LTR N RTL RTL N LTR LTR
    // Resolve neutrals:
    //   pos2(space): left=LTR, right=RTL -> disagree -> base=RTL
    //   pos5(space): left=RTL, right=LTR -> disagree -> base=RTL
    // Resolved: LTR LTR RTL RTL RTL RTL LTR LTR
    // Runs: [H,i]=LTR, [space,shin,lamed,space]=RTL, [W,d]=LTR
    // RTL base: runs in reverse order. LTR runs keep internal order.
    // RTL runs: characters reversed within (but they're already being placed
    // right-to-left due to RTL base).
    //
    // Run order (reversed): run2[W,d], run1[space,shin,lamed,space], run0[H,i]
    // run2(LTR): W->0, d->1
    // run1(RTL, 4 chars): reversed: space(pos5)->2, lamed(pos4)->3, shin(pos3)->4, space(pos2)->5
    // run0(LTR): H->6, i->7
    // Map: H->6, i->7, space(2)->5, shin->4, lamed->3, space(5)->2, W->0, d->1
    var cells: [8]MockCell = .{
        .{ .cp = 'H' },
        .{ .cp = 'i' },
        .{ .cp = ' ' },
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = ' ' },
        .{ .cp = 'W' },
        .{ .cp = 'd' },
    };
    var map: [8]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .rtl, &map);
    try testing.expectEqualSlices(u16, &.{ 6, 7, 5, 4, 3, 2, 0, 1 }, &map);
}

test "computeLogicalToVisual: punctuation between RTL words stays RTL" {
    // shin dash lamed (LTR base)
    // dash is neutral. left=RTL, right=RTL -> RTL.
    // Single RTL run: reversed.
    var cells: [3]MockCell = .{
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = '-' },
        .{ .cp = 0x05DC }, // lamed
    };
    var map: [3]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    try testing.expectEqualSlices(u16, &.{ 2, 1, 0 }, &map);
}

test "computeLogicalToVisual: all empty cells" {
    var cells: [3]MockCell = .{
        .{ .cp = 0 },
        .{ .cp = 0 },
        .{ .cp = 0 },
    };
    var map: [3]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    // All empty -> text_end=0 -> identity
    try testing.expectEqualSlices(u16, &.{ 0, 1, 2 }, &map);
}

test "computeLogicalToVisual: mixed with trailing empty cells" {
    // "shin lamed 0 0" in LTR base
    // text_end = 2 (trailing empties excluded)
    // RTL run [shin, lamed] reversed.
    var cells: [4]MockCell = .{
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = 0 },
        .{ .cp = 0 },
    };
    var map: [4]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    // shin->1, lamed->0, empties stay identity (2,3)
    try testing.expectEqualSlices(u16, &.{ 1, 0, 2, 3 }, &map);
}

test "computeLogicalToVisual: prompt with mixed content LTR base" {
    // Simulating: "$ echo shin lamed mem"
    // $ space e c h o space shin lamed mem
    // LTR base.
    // Classes: N N LTR LTR LTR LTR N RTL RTL RTL
    // Resolve: $ left=base(LTR), right=LTR -> LTR. space: left=LTR(from base), right=LTR -> LTR.
    //   space(6): left=LTR, right=RTL -> disagree -> base=LTR
    // Resolved: LTR LTR LTR LTR LTR LTR LTR RTL RTL RTL
    // Runs: [0..7]=LTR, [7..10]=RTL
    // RTL reversed: mem->7, lamed->8, shin->9
    var cells: [10]MockCell = .{
        .{ .cp = '$' },
        .{ .cp = ' ' },
        .{ .cp = 'e' },
        .{ .cp = 'c' },
        .{ .cp = 'h' },
        .{ .cp = 'o' },
        .{ .cp = ' ' },
        .{ .cp = 0x05E9 }, // shin
        .{ .cp = 0x05DC }, // lamed
        .{ .cp = 0x05DD }, // mem-final
    };
    var map: [10]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    try testing.expectEqualSlices(u16, &.{ 0, 1, 2, 3, 4, 5, 6, 9, 8, 7 }, &map);
}

// --- Tests for digit handling in RTL context (UAX#9 European Number fix) ---

test "computeLogicalToVisual: digits in Hebrew RTL base - number 10" {
    // "מספר 10 בעברית" simplified: mem-samekh-pe-resh space 1 0 space bet-ayin-bet-resh-yod-tav
    // We test the key part: Hebrew digits Hebrew in RTL base.
    // Logical: shin lamed space 1 0 space gimel dalet
    // RTL base.
    // Classes: RTL RTL N EN EN N RTL RTL
    // After EN resolution: RTL RTL N LTR LTR N RTL RTL
    // Neutrals: space(2): left=RTL, right=LTR -> disagree -> base=RTL
    //           space(5): left=LTR, right=RTL -> disagree -> base=RTL
    // Resolved: RTL RTL RTL LTR LTR RTL RTL RTL
    // Runs: [shin,lamed,space]=RTL, [1,0]=LTR, [space,gimel,dalet]=RTL
    // RTL base reverses run order: run2, run1, run0
    // run2(RTL, [space,gimel,dalet]): dalet->0, gimel->1, space->2
    // run1(LTR, [1,0]): 1->3, 0->4
    // run0(RTL, [shin,lamed,space]): space->5, lamed->6, shin->7
    // Map: shin->7, lamed->6, space(2)->5, 1->3, 0->4, space(5)->2, gimel->1, dalet->0
    const cps = [_]u21{ 0x05E9, 0x05DC, ' ', '1', '0', ' ', 0x05D2, 0x05D3 };
    const cells = makeCellsFromCps(&cps);
    var map: [8]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .rtl, &map);
    // Key assertion: '1' (pos3) -> vis3, '0' (pos4) -> vis4.
    // The digits maintain their LTR order: "10" not "01".
    try testing.expectEqualSlices(u16, &.{ 7, 6, 5, 3, 4, 2, 1, 0 }, &map);
}

test "computeLogicalToVisual: version number 2.0 in Hebrew RTL base" {
    // "גרסה 2.0" simplified: gimel resh space 2 . 0
    // RTL base.
    // Classes: RTL RTL N EN N EN
    // After number-related promotion: '.' between two EN -> EN
    // So: RTL RTL N EN EN EN -> RTL RTL N LTR LTR LTR
    // Neutral space(2): left=RTL, right=LTR -> disagree -> base=RTL
    // Resolved: RTL RTL RTL LTR LTR LTR
    // Runs: [gimel,resh,space]=RTL, [2,.,0]=LTR
    // RTL base reverses: run1(LTR) first, run0(RTL) second.
    // run1(LTR, [2,.,0]): 2->0, .->1, 0->2
    // run0(RTL, [gimel,resh,space]): space->3, resh->4, gimel->5
    const cps = [_]u21{ 0x05D2, 0x05E8, ' ', '2', '.', '0' };
    const cells = makeCellsFromCps(&cps);
    var map: [6]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .rtl, &map);
    // "2.0" stays as "2.0" (positions 3,4,5 -> visual 0,1,2)
    try testing.expectEqualSlices(u16, &.{ 5, 4, 3, 0, 1, 2 }, &map);
}

test "computeLogicalToVisual: error #42 in Hebrew RTL base" {
    // "שגיאה #42" simplified: shin gimel space # 4 2
    // RTL base.
    // Classes: RTL RTL N N EN EN
    // After number-related promotion: '#' is number-related, right neighbor is EN -> promote to EN
    // So: RTL RTL N EN EN EN -> RTL RTL N LTR LTR LTR
    // Neutral space(2): left=RTL, right=LTR -> disagree -> base=RTL
    // Resolved: RTL RTL RTL LTR LTR LTR
    // Runs: [shin,gimel,space]=RTL, [#,4,2]=LTR
    // RTL base reverses: LTR run first, RTL run second.
    // run1(LTR, [#,4,2]): #->0, 4->1, 2->2
    // run0(RTL, [shin,gimel,space]): space->3, gimel->4, shin->5
    const cps = [_]u21{ 0x05E9, 0x05D2, ' ', '#', '4', '2' };
    const cells = makeCellsFromCps(&cps);
    var map: [6]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .rtl, &map);
    // "#42" stays as "#42"
    try testing.expectEqualSlices(u16, &.{ 5, 4, 3, 0, 1, 2 }, &map);
}

test "computeLogicalToVisual: pure digit string 12345 unaffected" {
    // Pure digits "12345" in LTR base -> all LTR -> identity
    const cells = makeCells("12345");
    var map: [5]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    try testing.expectEqualSlices(u16, &.{ 0, 1, 2, 3, 4 }, &map);
}

test "computeLogicalToVisual: pure digit string 12345 in RTL base" {
    // Pure digits "12345" in RTL base -> all EN -> resolved LTR -> single LTR run
    // In RTL base, single LTR run maintains forward order.
    const cells = makeCells("12345");
    var map: [5]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .rtl, &map);
    try testing.expectEqualSlices(u16, &.{ 0, 1, 2, 3, 4 }, &map);
}

test "computeLogicalToVisual: 10 agents in Hebrew LTR base" {
    // Simulating "10 אג'נטים" in LTR base.
    // Logical: 1 0 space alef gimel nun tet yod mem-final
    // Classes: EN EN N RTL RTL RTL RTL RTL RTL
    // After EN resolution: LTR LTR N RTL RTL RTL RTL RTL RTL
    // Neutral space(2): left=LTR, right=RTL -> disagree -> base=LTR
    // Resolved: LTR LTR LTR RTL RTL RTL RTL RTL RTL
    // Runs: [1,0,space]=LTR, [alef..mem]=RTL
    // LTR base: RTL run reversed.
    const cps = [_]u21{ '1', '0', ' ', 0x05D0, 0x05D2, 0x05E0, 0x05D8, 0x05D9, 0x05DD };
    const cells = makeCellsFromCps(&cps);
    var map: [9]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    // "10" stays as "10": 1->0, 0->1, space->2
    // Hebrew reversed: mem->3, yod->4, tet->5, nun->6, gimel->7, alef->8
    try testing.expectEqualSlices(u16, &.{ 0, 1, 2, 8, 7, 6, 5, 4, 3 }, &map);
}

test "computeLogicalToVisual: Arabic-Indic digits maintain LTR order" {
    // Arabic-Indic digits (U+0660-U+0669) between Hebrew chars.
    // Logical: shin arabic_1 arabic_2 lamed
    // Classes: RTL EN EN RTL -> RTL LTR LTR RTL
    // Runs: [shin]=RTL, [a1,a2]=LTR, [lamed]=RTL
    // LTR base: RTL runs reversed (single chars, same), LTR stays.
    const cps = [_]u21{ 0x05E9, 0x0661, 0x0662, 0x05DC };
    const cells = makeCellsFromCps(&cps);
    var map: [4]u16 = undefined;
    computeLogicalToVisual(&cells, cells.len, .ltr, &map);
    // Digits stay in order: a1->1, a2->2
    try testing.expectEqualSlices(u16, &.{ 0, 1, 2, 3 }, &map);
}

test "isEuropeanNumber: ASCII digits" {
    try testing.expect(isEuropeanNumber('0'));
    try testing.expect(isEuropeanNumber('5'));
    try testing.expect(isEuropeanNumber('9'));
}

test "isEuropeanNumber: Arabic-Indic digits" {
    try testing.expect(isEuropeanNumber(0x0660)); // Arabic-Indic zero
    try testing.expect(isEuropeanNumber(0x0669)); // Arabic-Indic nine
    try testing.expect(isEuropeanNumber(0x06F0)); // Extended Arabic-Indic zero
    try testing.expect(isEuropeanNumber(0x06F9)); // Extended Arabic-Indic nine
}

test "isEuropeanNumber: non-digits" {
    try testing.expect(!isEuropeanNumber('A'));
    try testing.expect(!isEuropeanNumber(' '));
    try testing.expect(!isEuropeanNumber(0x05D0)); // Hebrew alef
    try testing.expect(!isEuropeanNumber(0));
}
