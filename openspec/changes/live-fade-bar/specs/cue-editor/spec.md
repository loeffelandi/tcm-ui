# Spec Delta

## ADDED Requirements

### Requirement: Live mode shows a running fade in Zeit
While live mode is on, a cue with a positive fade MUST show a bar in its Zeit cell from the cue time until that fade has elapsed. The bar MUST be full at the cue time and MUST show the remaining fraction of the fade after that. The bar MUST use `#6CBB89`. The cue time MUST stay readable in that cell.

#### Scenario: The fade has just started
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 10 seconds
- **THEN** the Zeit cell of that cue shows a full bar and the cue time

#### Scenario: Half of the fade remains
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 12 seconds
- **THEN** the Zeit cell shows a bar at half width and the cue time

#### Scenario: The fade has ended
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 14 seconds
- **THEN** that Zeit cell shows no bar

#### Scenario: The cue has not started
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, and the play position is 9 seconds
- **THEN** that Zeit cell shows no bar

### Requirement: The countdown stays beside a running fade
A cue that has not reached the play position MUST keep its countdown while another cue's fade bar is showing. The running cue MUST keep its cue time.

#### Scenario: The next cue still counts down
- **WHEN** live mode is on, a cue at 10 seconds has fade 4, the play position is 12 seconds, and the next cue is at 20 seconds
- **THEN** the cue at 20 seconds shows -8.0s

### Requirement: A fade bar needs a positive fade
A cue with an empty fade, a fade of zero, or a fade that is not a number MUST show no bar. Live mode off MUST show no bar. Delay MUST NOT move the start of the bar or change its length.

#### Scenario: No fade is stored
- **WHEN** live mode is on, a cue at 10 seconds has an empty fade, and the play position is 11 seconds
- **THEN** that Zeit cell shows no bar

#### Scenario: Live mode is off during a fade
- **WHEN** live mode is off, a cue at 10 seconds has fade 4, and the play position is 12 seconds
- **THEN** that Zeit cell shows no bar

#### Scenario: Delay does not shift the fade
- **WHEN** live mode is on, a cue at 10 seconds has delay 5 and fade 2, and the play position is 14 seconds
- **THEN** that Zeit cell shows no bar

### Requirement: A fade bar does not rewrite the cue
Showing a fade bar MUST NOT change a marker name, a marker id, a cue time, or a fade.

#### Scenario: The bar leaves the marker
- **WHEN** live mode shows a fade bar for a cue whose marker name is `{Main}`
- **THEN** that marker name and that marker id stay unchanged
