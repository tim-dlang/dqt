// QT_MODULES: printsupport
module printsupport.kernel.tst_printerinfo;

import qt.core.bytearray : QByteArray;
import qt.core.list : QList;
import qt.core.string : QString;
import qt.core.stringlist : QStringList;
import qt.gui.pagesize : QPageSize;
import qt.printsupport.printer : QPrinter;
import qt.printsupport.printerinfo : QPrinterInfo;
import std.algorithm : canFind, sort;
import std.array : split;
import std.process : execute;
import std.string : indexOf, startsWith, strip;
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
 * Port of qtbase/tests/auto/printsupport/kernel/qprinterinfo/tst_qprinterinfo.cpp.
 *
 * Conventions follow dqt/tests/corelib: each C++ slot becomes a unittest,
 * QCOMPARE/QVERIFY are expressed with assert. The system-printer comparison
 * runs `lpstat` through std.process; when the command is unavailable or there
 * are no printers the comparison is skipped with an explicit message.
 *
 * BINDING GAP: QPrinterInfo(const QPrinter &) is not bound because QPrinter is
 * a D class here while the C++ constructor takes a value; the corresponding
 * copy2() checks from testConstructors() are therefore recorded as skipped.
 */

private string qs(QString s)
{
    auto ba = s.toUtf8();
    return cast(string) ba.constData()[0 .. ba.size()].idup;
}

private bool samePageSize(const QPageSize a, const QPageSize b)
{
    return a.name() == b.name()
        && a.sizePoints().width() == b.sizePoints().width()
        && a.sizePoints().height() == b.sizePoints().height();
}

private bool samePageSizes(const QList!(QPageSize) a, const QList!(QPageSize) b)
{
    if (a.length() != b.length())
        return false;
    foreach (i; 0 .. a.length())
        if (!samePageSize(a[i], b[i]))
            return false;
    return true;
}

private bool sameInts(const QList!(int) a, const QList!(int) b)
{
    if (a.length() != b.length())
        return false;
    foreach (i; 0 .. a.length())
        if (a[i] != b[i])
            return false;
    return true;
}

private template sameEnums(E)
{
    bool sameEnums(const QList!(E) a, const QList!(E) b)
    {
        if (a.length() != b.length())
            return false;
        foreach (i; 0 .. a.length())
            if (a[i] != b[i])
                return false;
        return true;
    }
}

private void compareInfo(ref const(QPrinterInfo) lhs, ref const(QPrinterInfo) rhs, string ctx)
{
    assert(lhs.printerName() == rhs.printerName(), ctx ~ ": printerName");
    assert(lhs.description() == rhs.description(), ctx ~ ": description");
    assert(lhs.location() == rhs.location(), ctx ~ ": location");
    assert(lhs.makeAndModel() == rhs.makeAndModel(), ctx ~ ": makeAndModel");
    assert(lhs.isNull() == rhs.isNull(), ctx ~ ": isNull");
    assert(lhs.isDefault() == rhs.isDefault(), ctx ~ ": isDefault");
    assert(lhs.isRemote() == rhs.isRemote(), ctx ~ ": isRemote");
    assert(lhs.state() == rhs.state(), ctx ~ ": state");
    assert(samePageSizes(lhs.supportedPageSizes(), rhs.supportedPageSizes()), ctx ~ ": supportedPageSizes");
    assert(samePageSize(lhs.defaultPageSize(), rhs.defaultPageSize()), ctx ~ ": defaultPageSize");
    assert(lhs.supportsCustomPageSizes() == rhs.supportsCustomPageSizes(), ctx ~ ": supportsCustomPageSizes");
    assert(samePageSize(lhs.minimumPhysicalPageSize(), rhs.minimumPhysicalPageSize()), ctx ~ ": minimumPhysicalPageSize");
    assert(samePageSize(lhs.maximumPhysicalPageSize(), rhs.maximumPhysicalPageSize()), ctx ~ ": maximumPhysicalPageSize");
    assert(sameInts(lhs.supportedResolutions(), rhs.supportedResolutions()), ctx ~ ": supportedResolutions");
    assert(lhs.defaultDuplexMode() == rhs.defaultDuplexMode(), ctx ~ ": defaultDuplexMode");
    assert(sameEnums!(QPrinter.DuplexMode)(lhs.supportedDuplexModes(), rhs.supportedDuplexModes()), ctx ~ ": supportedDuplexModes");
}

private bool runLpstat(string[] command, out string output)
{
    try
    {
        auto result = execute(command);
        output = result.status == 0 ? result.output : "";
        return result.status == 0;
    }
    catch (Exception)
    {
        output = "";
        return false;
    }
}

private string[] getPrintersFromSystem()
{
    string output;
    if (!runLpstat(["lpstat", "-e"], output))
    {
        writeln("SKIP getPrintersFromSystem - lpstat is not available");
        return [];
    }

    string[] printers;
    foreach (line; output.split('\n'))
    {
        auto candidate = line.strip();
        if (candidate.length)
            printers ~= candidate;
    }
    return printers;
}

private string getDefaultPrinterFromSystem()
{
    string output;
    if (!runLpstat(["lpstat", "-d"], output))
    {
        writeln("SKIP getDefaultPrinterFromSystem - lpstat is not available");
        return "";
    }

    foreach (line; output.split('\n'))
    {
        auto text = line.strip();
        if (text.length == 0 || text.canFind("no ") && text.canFind("default"))
            continue;

        auto colon = text.indexOf(':');
        if (text.startsWith("default") && colon >= 0)
            return text[colon + 1 .. $].strip();
    }
    return "";
}

unittest
{
    // testForPaperSizes: exercise the code path for diagnostics.
    auto printers = QPrinterInfo.availablePrinters();
    foreach (i; 0 .. printers.length())
    {
        auto info = printers[i];
        writeln("Printer       : ", qs(info.printerName()), " ", qs(info.defaultPageSize().name()));
        writeln("Paper Sizes   : ", info.supportedPageSizes().length());
        writeln("Custom Sizes  : ", info.supportsCustomPageSizes());
        writeln("Physical Sizes: ", qs(info.minimumPhysicalPageSize().name()), " .. ",
                qs(info.maximumPhysicalPageSize().name()));
    }
}

unittest
{
    // testConstructors
    QPrinterInfo nullInfo = QPrinterInfo.create();
    assert(nullInfo.printerName() == QString());
    assert(nullInfo.isNull());

    QPrinterInfo null2 = QPrinterInfo(nullInfo);
    assert(null2.isNull());

    auto printers = QPrinterInfo.availablePrinters();
    foreach (i; 0 .. printers.length())
    {
        QPrinterInfo original = printers[i];
        QPrinterInfo copy1 = QPrinterInfo(original);
        compareInfo(copy1, original, "testConstructors copy1");

        // BINDING GAP: QPrinterInfo(const QPrinter &) is not bound.
        version (NoApp)
        {
            writeln("SKIP testConstructors copy2 - QPrinter requires an application (--no-app)");
        }
        else
        {
            QPrinter printer = cpp_new!QPrinter(original);
            scope(exit) cpp_delete(printer);
            writeln("SKIP testConstructors copy2 - QPrinterInfo(QPrinter) is not bound");
        }
    }
}

unittest
{
    // testAssignment
    QPrinterInfo nullInfo = QPrinterInfo.create();
    assert(nullInfo.isNull());
    QPrinterInfo null2 = QPrinterInfo.create();
    null2 = nullInfo;
    assert(null2.isNull());

    auto printers = QPrinterInfo.availablePrinters();
    foreach (i; 0 .. printers.length())
    {
        QPrinterInfo copy = QPrinterInfo.create();
        copy = printers[i];
        compareInfo(copy, printers[i], "testAssignment");
    }
}

unittest
{
    // namedPrinter
    auto printers = QPrinterInfo.availablePrinters();
    foreach (i; 0 .. printers.length())
    {
        auto original = printers[i];
        QString name = original.printerName();
        QPrinterInfo info = QPrinterInfo.printerInfo(name);
        compareInfo(info, original, "namedPrinter");
    }
}

unittest
{
    // testForDefaultPrinter and testForPrinters. These compare against the
    // system's printer list and are skipped when lpstat cannot be used or no
    // printers are configured. The upstream C++ test declares these slots only
    // `#ifndef Q_OS_WIN32`, because `lpstat` has no Windows equivalent.
    version (Windows)
    {
        writeln("SKIP testForDefaultPrinter/testForPrinters - lpstat is not available on Windows");
        return;
    }
    else
    {
        auto systemPrinters = getPrintersFromSystem();
        auto qtPrinters = QPrinterInfo.availablePrinters();

        string[] qtNames;
        foreach (i; 0 .. qtPrinters.length())
            qtNames ~= qs(qtPrinters[i].printerName());

        if (systemPrinters.length == 0 && qtNames.length == 0)
        {
            writeln("SKIP testForDefaultPrinter/testForPrinters - no printers configured");
            return;
        }

        sort(systemPrinters);
        sort(qtNames);
        assert(qtNames.length == systemPrinters.length, "testForPrinters: printer count");
        foreach (i; 0 .. systemPrinters.length)
            assert(qtNames[i] == systemPrinters[i], "testForPrinters: printer name");

        auto systemDefault = getDefaultPrinterFromSystem();
        auto qtDefault = QPrinterInfo.defaultPrinter();
        int defaults;
        string availableDefault;
        foreach (i; 0 .. qtPrinters.length())
        {
            if (qtPrinters[i].isDefault())
            {
                availableDefault = qs(qtPrinters[i].printerName());
                ++defaults;
            }
        }

        assert(qs(qtDefault.printerName()) == systemDefault, "testForDefaultPrinter: defaultPrinter");
        assert(availableDefault == systemDefault, "testForDefaultPrinter: availablePrinters");
        if (availableDefault.length)
            assert(defaults == 1, "testForDefaultPrinter: exactly one default");
    }
}
