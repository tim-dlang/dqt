// QT_MODULES: printsupport
module printsupport.kernel.tst_printer;

import qt.core.global : qreal;
import qt.core.margins : QMarginsF;
import qt.core.string : QString;
import qt.gui.pagelayout : QPageLayout;
import qt.gui.pagesize : QPageSize;
import qt.core.rect : QRectF;
import qt.core.size : QSizeF;
import qt.printsupport.printer : QPrinter;
import qt.printsupport.printerinfo : QPrinterInfo;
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
 * Port of qtbase/tests/auto/printsupport/kernel/qprinter/tst_qprinter.cpp.
 *
 * The C++ test exercises both the PDF and the native print engines. This port
 * covers the engine-independent PDF paths and the public setter/getter API.
 * Tests that need a real printer, an interactive dialog, window exposure, or
 * APIs missing from DQt are skipped explicitly in the final unittest so no test
 * function disappears silently.
 *
 * BINDING GAP: QPainter has `@disable this()`, so the C++ pattern
 * `QPainter painter; painter.begin(&printer)` used by errorReporting(),
 * taskQTBUG4497_reusePrinterOnDifferentFiles() and testPdfTitle() cannot be
 * expressed directly; those tests are recorded below.
 * BINDING GAP: QObject.findChild() and QTest::qWaitForWindowExposed() are not
 * bound, so testPrintPreviewDialog() and printDialogCompleter() are recorded.
 */

private QPrinter newPrinter()
{
    return cpp_new!QPrinter();
}

private QPrinter newPdfPrinter()
{
    QPrinter p = newPrinter();
    p.setOutputFormat(QPrinter.OutputFormat.PdfFormat);
    return p;
}

private bool hasPrinters()
{
    return QPrinterInfo.availablePrinters().length() != 0;
}

// QPrinter requires a QCoreApplication (qprinter.cpp calls qFatal otherwise).
// When the target cannot create an application (`--no-app`, e.g. the Android
// qemu chroot has no ART/JVM), every slot that constructs a QPrinter must skip.
private bool skipWithoutApplication()
{
    version (NoApp)
    {
        writeln("SKIP tst_printer - QPrinter requires an application (--no-app)");
        return true;
    }
    else
        return false;
}

unittest
{
    if (skipWithoutApplication())
        return;

    // testMultipleKeys (PDF subset)
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);

    assert(!pdf.fullPage());
    assert(pdf.pageLayout().orientation() == QPageLayout.Orientation.Portrait);
    assert(pdf.copyCount() == 1);
    assert(pdf.collateCopies());
    assert(pdf.printRange() == QPrinter.PrintRange.AllPages);

    pdf.setFullPage(true);
    pdf.setPageOrientation(QPageLayout.Orientation.Landscape);
    pdf.setCopyCount(9);
    pdf.setCollateCopies(false);
    pdf.setPrintRange(QPrinter.PrintRange.CurrentPage);

    assert(pdf.fullPage());
    assert(pdf.pageLayout().orientation() == QPageLayout.Orientation.Landscape);
    assert(pdf.copyCount() == 9);
    assert(!pdf.collateCopies());
    assert(pdf.printRange() == QPrinter.PrintRange.CurrentPage);

    pdf.setOutputFormat(QPrinter.OutputFormat.NativeFormat);
    pdf.setOutputFormat(QPrinter.OutputFormat.PdfFormat);
    assert(pdf.fullPage());
    assert(pdf.pageLayout().orientation() == QPageLayout.Orientation.Landscape);
    assert(pdf.copyCount() == 9);
    assert(!pdf.collateCopies());
    assert(pdf.printRange() == QPrinter.PrintRange.CurrentPage);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // collateCopies
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.collateCopies());
    pdf.setCollateCopies(false);
    assert(!pdf.collateCopies());
    pdf.setCollateCopies(true);
    assert(pdf.collateCopies());
}

unittest
{
    if (skipWithoutApplication())
        return;

    // colorMode
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.colorMode() == QPrinter.ColorMode.Color);
    pdf.setColorMode(QPrinter.ColorMode.GrayScale);
    assert(pdf.colorMode() == QPrinter.ColorMode.GrayScale);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // copyCount
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(!pdf.supportsMultipleCopies());
    assert(pdf.copyCount() == 1);
    pdf.setCopyCount(9);
    assert(pdf.copyCount() == 9);
    pdf.setCopyCount(7);
    assert(pdf.copyCount() == 7);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // creator and docName
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.creator() == QString());
    pdf.setCreator(QString("Test Creator"));
    assert(pdf.creator() == QString("Test Creator"));

    assert(pdf.docName() == QString());
    pdf.setDocName(QString("Test Name"));
    assert(pdf.docName() == QString("Test Name"));
}

unittest
{
    if (skipWithoutApplication())
        return;

    // duplex
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.duplex() == QPrinter.DuplexMode.DuplexNone);
    pdf.setDuplex(QPrinter.DuplexMode.DuplexAuto);
    assert(pdf.duplex() == QPrinter.DuplexMode.DuplexNone);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // fontEmbedding and fullPage
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.fontEmbeddingEnabled());
    pdf.setFontEmbeddingEnabled(false);
    assert(!pdf.fontEmbeddingEnabled());

    assert(!pdf.fullPage());
    pdf.setFullPage(true);
    assert(pdf.fullPage());
    pdf.setFullPage(false);
    assert(!pdf.fullPage());
}

unittest
{
    if (skipWithoutApplication())
        return;

    // orientation
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.pageLayout().orientation() == QPageLayout.Orientation.Portrait);
    pdf.setPageOrientation(QPageLayout.Orientation.Landscape);
    assert(pdf.pageLayout().orientation() == QPageLayout.Orientation.Landscape);
    pdf.setPageOrientation(QPageLayout.Orientation.Portrait);
    assert(pdf.pageLayout().orientation() == QPageLayout.Orientation.Portrait);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // outputFileName
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.outputFileName() == QString());
    QString fileName = QString("/tmp/dqt-printsupport-test.pdf");
    pdf.setOutputFileName(fileName);
    assert(pdf.outputFileName() == fileName);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // pageOrder
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.pageOrder() == QPrinter.PageOrder.FirstPageFirst);
    pdf.setPageOrder(QPrinter.PageOrder.LastPageFirst);
    assert(pdf.pageOrder() == QPrinter.PageOrder.LastPageFirst);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // pageSize
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.pageLayout().pageSize().id() == QPageSize.PageSizeId.A4);
    QPageSize a1 = QPageSize(QPageSize.PageSizeId.A1);
    pdf.setPageSize(a1);
    assert(pdf.pageLayout().pageSize().id() == QPageSize.PageSizeId.A1);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // paperSource
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.paperSource() == QPrinter.PaperSource.Auto);
    pdf.setPaperSource(QPrinter.PaperSource.Lower);
    assert(pdf.paperSource() == QPrinter.PaperSource.Lower);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // printProgram and printerSelectionOption
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.printProgram() == QString());
    pdf.setPrintProgram(QString("/usr/bin/lpr"));
    assert(pdf.printProgram() == QString("/usr/bin/lpr"));

    assert(pdf.printerSelectionOption() == QString());
    pdf.setPrinterSelectionOption(QString("Optional option"));
    assert(pdf.printerSelectionOption() == QString("Optional option"));
}

unittest
{
    if (skipWithoutApplication())
        return;

    // printRange
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.printRange() == QPrinter.PrintRange.AllPages);
    pdf.setPrintRange(QPrinter.PrintRange.CurrentPage);
    assert(pdf.printRange() == QPrinter.PrintRange.CurrentPage);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // printerName
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    assert(pdf.printerName() == QString());
    if (!hasPrinters())
    {
        pdf.setPrinterName(QString("Test Printer"));
        assert(pdf.printerName() == QString());
        assert(pdf.outputFormat() == QPrinter.OutputFormat.PdfFormat);
    }
    else
    {
        auto defaultName = QPrinterInfo.defaultPrinter().printerName();
        pdf.setPrinterName(defaultName);
        assert(pdf.printerName() == defaultName);
        assert(pdf.outputFormat() == QPrinter.OutputFormat.NativeFormat);
    }
}

unittest
{
    if (skipWithoutApplication())
        return;

    // resolution
    QPrinter screen = cpp_new!QPrinter(QPrinter.PrinterMode.ScreenResolution);
    scope(exit) cpp_delete(screen);
    screen.setOutputFormat(QPrinter.OutputFormat.PdfFormat);
    assert(screen.resolution() == 96);
    screen.setResolution(333);
    assert(screen.resolution() == 333);

    QPrinter printerRes = cpp_new!QPrinter(QPrinter.PrinterMode.PrinterResolution);
    scope(exit) cpp_delete(printerRes);
    printerRes.setOutputFormat(QPrinter.OutputFormat.PdfFormat);
    assert(printerRes.resolution() == 72);
    printerRes.setResolution(333);
    assert(printerRes.resolution() == 333);

    QPrinter high = cpp_new!QPrinter(QPrinter.PrinterMode.HighResolution);
    scope(exit) cpp_delete(high);
    high.setOutputFormat(QPrinter.OutputFormat.PdfFormat);
    assert(high.resolution() == 1200);
    high.setResolution(333);
    assert(high.resolution() == 333);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // supportedResolutions
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    auto resolutions = pdf.supportedResolutions();
    assert(resolutions.length() == 1);
    assert(resolutions[0] == 72);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // outputFormat
    QPrinter printer = newPrinter();
    scope(exit) cpp_delete(printer);
    if (!hasPrinters())
    {
        assert(printer.outputFormat() == QPrinter.OutputFormat.PdfFormat);
        assert(printer.printerName() == QString());
    }
    else
    {
        assert(printer.outputFormat() == QPrinter.OutputFormat.NativeFormat);
        if (QPrinterInfo.defaultPrinter().isNull())
            assert(printer.printerName() == QPrinterInfo.availablePrinters()[0].printerName());
        else
            assert(printer.printerName() == QPrinterInfo.defaultPrinter().printerName());
    }

    printer.setOutputFormat(QPrinter.OutputFormat.PdfFormat);
    assert(printer.outputFormat() == QPrinter.OutputFormat.PdfFormat);
    assert(printer.printerName() == QString());
}

unittest
{
    if (skipWithoutApplication())
        return;

    // fromToPage
    QPrinter printer = newPrinter();
    scope(exit) cpp_delete(printer);
    assert(printer.fromPage() == 0);
    assert(printer.toPage() == 0);
    printer.setFromTo(3, 7);
    assert(printer.fromPage() == 3);
    assert(printer.toPage() == 7);
}

unittest
{
    if (skipWithoutApplication())
        return;

    // testPageRectAndPaperRect: basic PDF sanity checks.
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);

    QRectF paper = pdf.paperRect(QPrinter.Unit.DevicePixel);
    QRectF page = pdf.pageRect(QPrinter.Unit.DevicePixel);
    assert(paper.width() > 0 && paper.height() > 0);
    assert(page.width() > 0 && page.height() > 0);
    assert(page.width() <= paper.width());
    assert(page.height() <= paper.height());
}

unittest
{
    if (skipWithoutApplication())
        return;

    // testPageMargins (PDF rows)
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);

    static immutable struct Row
    {
        qreal left, top, right, bottom;
        QPageLayout.Unit unit;
    }
    immutable Row[] rows = [
        Row(25.5, 26.5, 27.5, 28.5, QPageLayout.Unit.Millimeter),
        Row(55.5, 56.5, 57.5, 58.5, QPageLayout.Unit.Point),
        Row(5.5, 6.5, 7.5, 8.5, QPageLayout.Unit.Inch),
        Row(5.5, 6.5, 7.5, 8.5, QPageLayout.Unit.Pica),
        Row(55.5, 56.5, 57.5, 58.5, QPageLayout.Unit.Didot),
        Row(5.5, 6.5, 7.5, 8.5, QPageLayout.Unit.Cicero),
    ];

    foreach (row; rows)
    {
        QMarginsF margins = QMarginsF(row.left, row.top, row.right, row.bottom);
        assert(pdf.setPageMargins(margins, row.unit));
        QMarginsF actual = pdf.pageLayout().margins(row.unit);
        assert(actual.left() == row.left);
        assert(actual.top() == row.top);
        assert(actual.right() == row.right);
        assert(actual.bottom() == row.bottom);
    }
}

unittest
{
    if (skipWithoutApplication())
        return;

    // testCustomPageSizes (PDF subset)
    QPrinter pdf = newPdfPrinter();
    scope(exit) cpp_delete(pdf);
    QSizeF size = QSizeF(7.0, 11.0);
    QPageSize customSize = QPageSize(size, QPageSize.Unit.Inch);
    pdf.setPageSize(customSize);
    QSizeF paperSize = pdf.pageLayout().pageSize().size(QPageSize.Unit.Inch);
    assert(paperSize.width() == customSize.size(QPageSize.Unit.Inch).width());
    assert(paperSize.height() == customSize.size(QPageSize.Unit.Inch).height());
}

unittest
{
    // Explicitly record every source test that is not ported, with the reason.
    writeln("SKIP testPageSetupDialog - constructs an interactive QPageSetupDialog");
    writeln("SKIP testPrintPreviewDialog - needs findChild() and qWaitForWindowExposed() (BINDING GAP)");
    writeln("SKIP testMargins_data/testMargins - needs a real printer and physical page metrics");
    writeln("SKIP testMultipleSets_data/testMultipleSets - needs printer page sizes");
    writeln("SKIP outputFormatFromSuffix - requires installed printers");
    writeln("SKIP customPaperSizeAndMargins_data/customPaperSizeAndMargins - needs a printer engine");
    writeln("SKIP errorReporting - needs QPainter default construction to test begin() failure (BINDING GAP)");
    writeln("SKIP printDialogCompleter - needs QTest keyboard input and a shown dialog");
    writeln("SKIP taskQTBUG4497_reusePrinterOnDifferentFiles - needs QPainter default construction (BINDING GAP)");
    writeln("SKIP testCurrentPage - needs QPrintDialog without a printer backend");
    writeln("SKIP testPdfTitle - needs QPainter default construction and binary PDF inspection (BINDING GAP)");
    writeln("SKIP customPaperNameSettingBySize - needs printer-supported page sizes");
    writeln("SKIP testMultipleKeys native branch - requires NativeFormat and an installed printer");
    writeln("SKIP collateCopies/colorMode/copyCount/creator/docName/duplex/fontEmbedding/fullPage/orientation native branches - require a printer");
    writeln("SKIP outputFileName/pageOrder/pageSize/paperSource/printProgram/printRange/printerName/printerSelectionOption native branches - require a printer");
    writeln("SKIP supportedPaperSources - Windows-only and requires a printer");
    writeln("SKIP testPageMetrics_data/testPageMetrics/reusePageMetrics - data-driven physical metric tests need a printer");
}
