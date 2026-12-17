
# uTUI: Text User Interface for Microcontrollers

Design decisions:
 * application is executed outside of any interrupt contexts:
   * on `light` runtimes, for example, in Thread Mode of Cortex-M CPU
   * on tasking runtimes, application is executed in own task
 * input/output operations are asynchronous, use of interrupts/DMA is expected
 * each terminal's cell contains one Unicode code point only
