
# uTUI: Text User Interface for Microcontrollers

Design decisions:
 * application is executed outside of any interrupt contexts:
   * on `light` runtimes, for example, in Thread Mode of Cortex-M CPU
   * on tasking runtimes, application is executed in own task
 * input/output operations are asynchronous, use of interrupts/DMA is expected
 * each terminal's cell contains one Unicode code point only

## Known incompatible terminal emulators

- `minicom`: although it claims UTF-8 support, it can fail to decode multi-byte UTF-8 sequences when they split across `read()` calls or buffer boundaries.

## License

This project is licensed under the Apache License v2.0 with LLVM Exceptions - see the [LICENSE](LICENSE.txt) file for details.
