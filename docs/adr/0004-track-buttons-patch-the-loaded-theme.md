# 4. Track buttons patch the loaded theme

Date: 2026-12-03

## Status

Superceded by [13. Retire the TCP theme patch](0013-retire-the-tcp-theme-patch.md)

## Context

The track panel is drawn by the loaded theme. A script cannot add a button there. Shipping a separate theme would make the user leave the theme they loaded.

## Decision

TCM adds the color and mode buttons by patching the loaded theme when that file is writable. It does not ship a theme and does not select one. A factory theme inside the application bundle stays untouched. Rejected: a TCM theme the user must load.

## Consequences

The buttons appear on the theme the user already uses, when its file can be written. An unwritable theme shows no buttons. A theme update drops the buttons until the next start patches the file again.
