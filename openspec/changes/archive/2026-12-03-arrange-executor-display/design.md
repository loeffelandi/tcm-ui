# Design

## Context

Cue items are half a second long and their notes paint every stored field on the arrange. The fade is a number in the cue list and on the marker, with no fade-in curve. An executor is a folder track (ADR 0003). One project is one song (ADR 0002). The program item is the first video item whose track is not timecode, not the project length and not the visible arrange span. A track is timecode when its name begins with "TC" or contains "LTC" as a word.

The cue-list color menu already edits the executor color and, for a child cue, that child's color. The color action still sends a selected child to the folder. This change retargets that action. It does not repaint the Executor cell. The soft join between the two cell colors stays in `executor-cell-gradient`.

## Goals / Non-Goals

**Goals:**

- One readable line on each cue item: cue number, then cue name when it exists.
- Hover for the command, the cue command, the fade, the delay, and the marker id.
- Status items that show how long the look stays up, and bump items that stay a flash.
- The fade-in handle and the stored fade stay the same number.
- A mode switch on the executor track, and a color action that colors the track that is selected.

**Non-Goals:**

- A button drawn into the track control panel. Those buttons come from the loaded theme.
- Custom drawing on the arrange. SWS and ReaImGui cannot paint there.
- Using the project length as the song end. Cue items would make that length chase itself.
- The Executor cell gradient.
- A new timecode command. The commands stay Go, Goto, Top, On, Off, and Kill. A cue name "Bump" is only a name.

## Decisions

### The line is the take name, and the fields leave the notes

The large item label is the take name. REAPER's take-name size is a global preference, so this change does not set a font size. The line is the cue number and the cue name joined by one space, with empty parts omitted. Both empty leaves the take name empty.

Item notes are what REAPER paints when notes display is on. The machine fields move to the item's extended state, as the same key=value lines, and the notes are cleared. A read with empty extended state and key=value notes still uses the notes, then writes them across. Hover and the cue list read the same fields.

Rejected: leaving the lines in the notes and hoping the user hides notes. The notes would come back whenever notes display is on.

### Hover comes from the arrange helper

`scripts/tcm-arrange.lua` already runs a defer loop with the cue list closed. That loop finds the item under the mouse and sets the arrange tooltip. The tooltip lists the command, the cue command, the fade, the delay, and the marker id. Number and name stay on the item.

### Status length, bump length, and the program end

A pure function takes the executor's cues in time order, the mode, each fade, and the program end. The host applies the result. New items use that length instead of a fixed half second.

Status, default:

- A cue other than Off or Kill holds until the next cue of the same executor. Sub-tracks are one cue list.
- Off and Kill end that hold. Their own item is half a second, or the fade when the fade is longer.
- The last holding cue runs to the program item's end (`position + length` of the first video item whose track is not timecode). When that end is not after the cue, the item is 4 seconds, or the fade when the fade is longer.
- A gap that is not positive stays half a second, so two cues at one time remain grabbable.
- Delay does not change the length.

Bump:

- Each item is half a second, or the fade when the fade is longer. It does not run to the next cue or to the program end.

When the fade is longer than that span, the item grows to the fade and may overlap the next cue. REAPER then stacks a second lane. The handle can only shorten an item. A longer fade is set from the list, which grows the item and the curve together.

Rejected: item length equals fade plus delay. Empty fades are common and would become a chip.

Rejected: one maximum length for every cue. A single cue at the start of the song is the look until the song ends.

Rejected: clamping a longer fade down to the gap. A fade typed as 10 would become 6, so the list and the curve would not stay equal.

### The fade-in handle is the fade, and the right edge is not

Fade-in length is the stored fade, clipped only by the item. Fade 0 or an empty fade leaves no curve. The fade-out handle stays unused. A native fade-in starts at the left edge, so delay-then-fade is not a curve.

The arrange loop writes lengths and handles when the project state changes, the same way marker positions are followed. Writes made by that loop do not count as an edit. A fade-in that differs from the stored fade is a handle drag: store it, grow nothing, and rewrite the marker name in canonical order. A right edge that differs from the rule is reset to the rule and does not change the fade. Marker time stays the item start.

### The mode is extended state and an icon

The folder track stores `status` or `bump`. Missing means status. Sub-tracks read the folder. The folder name is not the switch.

The folder's track icon shows which one it is. An action on the selected track toggles the folder, including when the selected track is a child. The same action can sit in the cue list. There is no FX parameter for this. Deleting an FX would delete the switch.

Rejected: a real button in the track control panel. The theme owns those buttons, and the window has to use the loaded theme.

### The color action colors the selected track

The floating picker stays. A selected folder sets the executor color, as it does now. A selected child sets that child's color only, through the existing child-color write, and does not change the folder color or any marker. A track outside a folder sets its own color and does not rewrite marker names.

This replaces the rule that a child sets the folder. The cue-list menu already has both colors. The track action matches the track that is selected.

## Risks / Trade-offs

- [A fade longer than the gap overlaps the next item] → The list stays the source for a longer fade. Shortening still happens on the handle.
- [Clearing notes drops text the user typed there] → Only key=value notes move. Other note text stays.
- [The take-name font stays a REAPER preference] → The gain is one large line instead of six small ones. Font size is not per item.
- [4 seconds and half a second are fixed] → They are the no-program tail and the shortest grabbable item. Changing them is a spec change.
- [The loop's own writes look like user edits] → It compares against the last values it wrote, as the marker follow already ignores its own moves.
