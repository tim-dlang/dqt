# QtPrintSupport test port

This directory ports the public test targets from
`qtbase/tests/auto/printsupport` following the conventions of
`dqt/tests/corelib`:

- `kernel/tst_printerinfo.d` from `kernel/qprinterinfo/tst_qprinterinfo.cpp`
- `kernel/tst_printer.d` from `kernel/qprinter/tst_qprinter.cpp`
- `dialogs/tst_abstractprintdialog.d` from
  `dialogs/qabstractprintdialog/tst_qabstractprintdialog.cpp`

Each file starts with `// QT_MODULES: printsupport`, so `runtests.d`
discovers and compiles it automatically. Environment-dependent cases print an
explicit `SKIP` line with the reason; missing DQt bindings are marked
`BINDING GAP` in the source.

## Not ported: qprintdevice

`kernel/qprintdevice/tst_qprintdevice.cpp` is intentionally not ported. It
tests private Qt internals (`QPlatformPrinterSupport`,
`QPlatformPrinterSupportPlugin`, `private/qprintdevice_p.h`) that are not part
of the public QtPrintSupport API and are not exposed by DQt. Porting it would
require private QPA bindings or fake stubs that do not exercise the real
behavior.
