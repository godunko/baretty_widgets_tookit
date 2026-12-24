# BareTTY

## Widget API

### Event handlers

`Widget` has separate subprograms to handle different kinds of events:
 * code point in target phase only
 * key in phases:
   * preview
   * target
   * bubble

Event handler function should return `True` when it recognize and process event. Event propagation is stopped in this case.
