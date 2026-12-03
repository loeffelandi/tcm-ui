# Spec Delta

## MODIFIED Requirements

### Requirement: Search narrows the list
The cue list MUST offer a search. A cue MUST stay visible when its executor, cue number, cue name, or command contains the search text, ignoring case. An empty search MUST NOT hide a cue by itself. The matching text MUST be highlighted in the field that matched. When more than one of those fields contains the text, the highlighted field MUST be the leftmost of executor, cue number, cue name, and command.

#### Scenario: The name matches
- **WHEN** the list contains a cue named "hit" whose executor does not contain "hi", and the user searches for "hi"
- **THEN** that cue stays visible and the matching part of the name is highlighted

#### Scenario: The executor matches
- **WHEN** the list contains a cue on the executor "Wash" whose cue number, name, and command do not contain "wa", and the user searches for "wa"
- **THEN** that cue stays visible and the matching part of the executor name is highlighted

#### Scenario: Another executor stays hidden
- **WHEN** the list contains a cue on the executor "Wash" and a cue on the executor "Main", no cue number, name, or command contains "wash", and the user searches for "wash"
- **THEN** the Wash cue stays visible and the Main cue is hidden

#### Scenario: The executor is highlighted when it also matches
- **WHEN** a cue's executor is "Main" and its name is "Main lamp", and the user searches for "main"
- **THEN** that cue stays visible and the matching part of the executor is highlighted

#### Scenario: An empty search shows the cues
- **WHEN** the search text is empty
- **THEN** the search hides no cue
