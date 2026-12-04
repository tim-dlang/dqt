// QT_MODULES: printsupport
module printsupport.dialogs.tst_abstractprintdialog;

import qt.core.object : QObject;
import qt.helpers;
import qt.printsupport.abstractprintdialog : QAbstractPrintDialog;
import qt.printsupport.printdialog : QPrintDialog;
import qt.printsupport.printer : QPrinter;
import qt.widgets.dialog : QDialog;
import qt.widgets.widget : QWidget;
import std.stdio : writeln;

import qt.config;
import qt.widgets.application : QApplication;
import core.runtime : Runtime;
import core.stdcpp.new_ : cpp_new, cpp_delete;

QApplication app;
version (NoApp)
{}
else
{
shared static this()
{
    static __gshared int argc_copy;
    argc_copy = Runtime.cArgs.argc;
    app = cpp_new!QApplication(argc_copy, Runtime.cArgs.argv);
}
shared static ~this()
{
    cpp_delete(app);
    app = null;
}
}


/*
 * Port of qtbase/tests/auto/printsupport/dialogs/qabstractprintdialog/tst_qabstractprintdialog.cpp.
 *
 * The C++ helper MyPrintDialog is ported as a D QObject subclass with
 * Q_OBJECT_D; its exec() override avoids showing a real dialog.
 */

private class MyPrintDialog : QPrintDialog
{
    mixin(Q_OBJECT_D);

public:
    this(QPrinter printer)
    {
        super(printer);
    }

    override extern(C++) int exec()
    {
        return 0;
    }

    void resetAllOptions()
    {
        setOption(QAbstractPrintDialog.PrintDialogOption.PrintToFile, false);
        setOption(QAbstractPrintDialog.PrintDialogOption.PrintSelection, false);
        setOption(QAbstractPrintDialog.PrintDialogOption.PrintPageRange, false);
        setOption(QAbstractPrintDialog.PrintDialogOption.PrintShowPageSize, false);
        setOption(QAbstractPrintDialog.PrintDialogOption.PrintCollateCopies, false);
        setOption(QAbstractPrintDialog.PrintDialogOption.PrintCurrentPage, false);
    }
}

// QPrintDialog is a QWidget, so it needs a QApplication instance. When the
// target cannot create an application (`--no-app`, e.g. the Android qemu
// chroot has no ART/JVM), skip the slots explicitly.
private bool skipWithoutApplication()
{
    version (NoApp)
    {
        writeln("SKIP tst_abstractprintdialog - QPrintDialog requires an application (--no-app)");
        return true;
    }
    else
        return false;
}

unittest
{
    // getSetCheck
    if (skipWithoutApplication())
        return;

    QPrinter printer = cpp_new!QPrinter();
    scope(exit) cpp_delete(printer);

    MyPrintDialog dialog = cpp_new!MyPrintDialog(printer);
    scope(exit) cpp_delete(dialog);

    assert(dialog.printer() == printer);

    auto expectedDefault =
        QAbstractPrintDialog.PrintDialogOption.PrintToFile |
        QAbstractPrintDialog.PrintDialogOption.PrintPageRange |
        QAbstractPrintDialog.PrintDialogOption.PrintShowPageSize |
        QAbstractPrintDialog.PrintDialogOption.PrintCollateCopies;
    assert(dialog.options().toInt() == expectedDefault);

    auto selectionAndCurrent =
        QAbstractPrintDialog.PrintDialogOption.PrintSelection |
        QAbstractPrintDialog.PrintDialogOption.PrintCurrentPage;
    dialog.setOptions(selectionAndCurrent);
    assert(dialog.options().toInt() == selectionAndCurrent);

    dialog.resetAllOptions();
    assert(dialog.options().toInt() == QAbstractPrintDialog.PrintDialogOptions.init.toInt());

    dialog.setOption(QAbstractPrintDialog.PrintDialogOption.PrintToFile);
    assert(dialog.testOption(QAbstractPrintDialog.PrintDialogOption.PrintToFile));
    assert(dialog.options().toInt() == cast(int) QAbstractPrintDialog.PrintDialogOption.PrintToFile);

    dialog.setOption(QAbstractPrintDialog.PrintDialogOption.PrintSelection);
    assert(dialog.testOption(QAbstractPrintDialog.PrintDialogOption.PrintSelection));
    assert(dialog.options().toInt() ==
        cast(int) (QAbstractPrintDialog.PrintDialogOption.PrintToFile |
                   QAbstractPrintDialog.PrintDialogOption.PrintSelection));

    dialog.setOption(QAbstractPrintDialog.PrintDialogOption.PrintPageRange);
    assert(dialog.testOption(QAbstractPrintDialog.PrintDialogOption.PrintPageRange));

    dialog.setOption(QAbstractPrintDialog.PrintDialogOption.PrintCollateCopies);
    assert(dialog.testOption(QAbstractPrintDialog.PrintDialogOption.PrintCollateCopies));

    foreach (range; [QAbstractPrintDialog.PrintRange.AllPages,
                     QAbstractPrintDialog.PrintRange.Selection,
                     QAbstractPrintDialog.PrintRange.PageRange])
    {
        dialog.setPrintRange(range);
        assert(dialog.printRange() == range);
    }
}

unittest
{
    // setMinMax
    if (skipWithoutApplication())
        return;

    QPrinter printer = cpp_new!QPrinter();
    scope(exit) cpp_delete(printer);
    MyPrintDialog dialog = cpp_new!MyPrintDialog(printer);
    scope(exit) cpp_delete(dialog);

    dialog.resetAllOptions();

    assert(dialog.minPage() == 0);
    assert(dialog.maxPage() == int.max);
    assert(!dialog.testOption(QAbstractPrintDialog.PrintDialogOption.PrintPageRange));

    dialog.setMinMax(2, 5);
    assert(dialog.minPage() == 2);
    assert(dialog.maxPage() == 5);
    assert(dialog.options() & QAbstractPrintDialog.PrintDialogOption.PrintPageRange);
    assert(dialog.testOption(QAbstractPrintDialog.PrintDialogOption.PrintPageRange));
}

unittest
{
    // setFromTo
    if (skipWithoutApplication())
        return;

    QPrinter printer = cpp_new!QPrinter();
    scope(exit) cpp_delete(printer);
    MyPrintDialog dialog = cpp_new!MyPrintDialog(printer);
    scope(exit) cpp_delete(dialog);

    assert(dialog.fromPage() == 0);
    assert(dialog.toPage() == 0);
    dialog.setMinMax(0, 0);
    assert(dialog.minPage() == 0);
    assert(dialog.maxPage() == 0);
    dialog.setFromTo(20, 50);
    assert(dialog.fromPage() == 20);
    assert(dialog.toPage() == 50);
    assert(dialog.minPage() == 1);
    assert(dialog.maxPage() == 50);
}
