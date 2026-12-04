# Spec Delta

## ADDED Requirements

### Requirement: The install offers two shortcuts
A shortcut belongs to the user's main keymap for that REAPER resource, not to a project. When the install is interactive and the user has not skipped it, New cue and the cue list MUST each be offered one new main-section shortcut if that action has none. The offer MUST name C for New cue, and Command-Shift-C on macOS or Ctrl-Shift-C otherwise for the cue list. The user MUST be able to confirm a different key. A confirmed shortcut MUST NOT add a project undo step.

#### Scenario: The user accepts the suggested keys
- **WHEN** the install is interactive, the user continues, and neither action has a shortcut
- **THEN** the user is asked to press a key for New cue with C named, then a key for the cue list with Command-Shift-C named on macOS or Ctrl-Shift-C otherwise, and each confirmed key is bound

#### Scenario: The user presses a different key
- **WHEN** the user confirms a key other than the named suggestion
- **THEN** that key is bound and the suggestion is not

#### Scenario: Another action already owns the key
- **WHEN** the named or chosen key is already bound to a different action
- **THEN** that action keeps the key unless the user confirms the replacement, and declining leaves this action unbound

### Requirement: Looking up a shortcut does not write
Counting or reading the shortcuts on New cue or the cue list MUST NOT add, remove, or replace a shortcut and MUST NOT add an undo step. Zero shortcuts is the unbound state. One or many shortcuts is the bound state. The only transition from unbound to bound is a key the user confirms. Cancel, skip, and an unavailable offer stay unbound.

#### Scenario: A shortcut check does not write
- **WHEN** the install looks up the shortcuts an action already has
- **THEN** the shortcuts are unchanged and no project undo step is created

### Requirement: An existing shortcut is kept
When New cue or the cue list already has one or more shortcuts, including one set outside this install, the install MUST NOT add, replace, or remove any of them. The report MUST name that action and the existing shortcut text. The other action MUST still be offered when it has none.

#### Scenario: The cue list already has a shortcut
- **WHEN** the cue list already has a shortcut and New cue has none
- **THEN** the cue list shortcut is unchanged and New cue is still offered

#### Scenario: Both actions already have shortcuts
- **WHEN** both actions already have one or more shortcuts
- **THEN** no shortcut offer is opened and the report names each existing shortcut

### Requirement: A skipped or failed shortcut does not fail the install
When the user skips the offer, cancels one dialog, the shortcut dialog is missing, the action id is missing, nil, false, or not positive, or there is no main window, the install MUST still finish and the actions MUST stay registered. No shortcut is written for an action in that case. The user MUST see that the shortcut was not set and how to bind it from the Actions window.

#### Scenario: The user skips
- **WHEN** the user declines the offer, `TCM_SKIP_KEYS=1` is set, or the install has no terminal
- **THEN** no shortcut dialog opens, the actions stay registered, and the output says the shortcuts were left alone

#### Scenario: The user cancels one dialog
- **WHEN** the user cancels the dialog for one action and the other action has no shortcut
- **THEN** the cancelled action gains no shortcut, the other action is still offered, and the install finishes

#### Scenario: The shortcut dialog is unavailable
- **WHEN** the shortcut dialog cannot be opened, or the action id is missing, nil, false, or not positive
- **THEN** the user sees that the shortcut was not set and how to bind it, and the install finishes

### Requirement: The report records each shortcut
The install output MUST contain one line for New cue and one line for the cue list. Each line MUST say bound and the shortcut text, already and the existing text, skipped, cancelled, or unavailable. The same lines MUST be written to `Scripts/TCM-UI/install-report.txt`.

#### Scenario: One action is bound and one is cancelled
- **WHEN** New cue is bound to C and the cue-list offer is cancelled
- **THEN** the output and the report name C for New cue and say the cue list was cancelled

### Requirement: The manual names the actions and the binding
The README install section MUST name the two suggested shortcuts, `TCM_SKIP_KEYS=1`, and the manual. The manual MUST be English. It MUST name the action-list entries for the cue list, New cue, track color, executor mode, and the arrange helper, what each one is for, and the Actions-window steps that bind a main-section shortcut. It MUST state that a shortcut belongs to the REAPER resource and is not stored in the project.

#### Scenario: The shortcuts were left unbound
- **WHEN** a reader opens the README and the manual after an install that bound no shortcut
- **THEN** the README names the suggested shortcuts, the skip switch, and the manual, and the manual names each action and the steps to bind one
