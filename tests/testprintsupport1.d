// QT_MODULES: printsupport
module testprintsupport1;

import qt.gui.pagedpaintdevice;
import qt.printsupport.abstractprintdialog;
import qt.printsupport.pagesetupdialog;
import qt.printsupport.printdialog;
import qt.printsupport.printengine;
import qt.printsupport.printer;
import qt.printsupport.printerinfo;
import qt.printsupport.printpreviewdialog;
import qt.printsupport.printpreviewwidget;
import qt.widgets.dialog;
import qt.widgets.widget;

// Compile-time coverage of the public QtPrintSupport API. Instantiating all
// dialog classes would require a printer backend and a shown window, so this
// test verifies the declarations and value-type operations instead.
unittest
{
    static assert(is(QPrinter : QPagedPaintDevice));
    static assert(is(QPrinterInfo == struct));
    static assert(is(QAbstractPrintDialog : QDialog));
    static assert(is(QPrintDialog : QAbstractPrintDialog));
    static assert(is(QPageSetupDialog : QDialog));
    static assert(is(QPrintPreviewDialog : QDialog));
    static assert(is(QPrintPreviewWidget : QWidget));
    static assert(is(QPrintEngine == class));

    static assert(__traits(hasMember, QPrinter, "setOutputFormat"));
    static assert(__traits(hasMember, QPrinter, "setPrinterName"));
    static assert(__traits(hasMember, QPrinter, "newPage"));
    static assert(__traits(hasMember, QPrinter, "printEngine"));
    static assert(__traits(hasMember, QPrinterInfo, "availablePrinterNames"));
    static assert(__traits(hasMember, QPrinterInfo, "defaultPrinter"));
    static assert(__traits(hasMember, QAbstractPrintDialog, "setPrintRange"));
    static assert(__traits(hasMember, QPrintDialog, "setOption"));
    static assert(__traits(hasMember, QPrintDialog, "accepted"));
    static assert(__traits(hasMember, QPrintPreviewDialog, "paintRequested"));
    static assert(__traits(hasMember, QPrintPreviewWidget, "print"));
    static assert(__traits(hasMember, QPrintPreviewWidget, "zoomIn"));
    static assert(__traits(hasMember, QPrintPreviewWidget, "updatePreview"));
    static assert(__traits(hasMember, QPrintPreviewWidget, "paintRequested"));
    static assert(__traits(hasMember, QPrintPreviewWidget, "previewChanged"));

    QAbstractPrintDialog.PrintDialogOptions options =
        QAbstractPrintDialog.PrintDialogOption.PrintToFile |
        QAbstractPrintDialog.PrintDialogOption.PrintPageRange;
    assert((options & QAbstractPrintDialog.PrintDialogOption.PrintToFile) != 0);

    QPrinter.PrinterMode mode = QPrinter.PrinterMode.ScreenResolution;
    QPrinter.OutputFormat outputFormat = QPrinter.OutputFormat.PdfFormat;
    QPrinter.PaperSource paperSource = QPrinter.PaperSource.Auto;
    QPrinter.DuplexMode duplex = QPrinter.DuplexMode.DuplexAuto;
    QPrintPreviewWidget.ViewMode viewMode = QPrintPreviewWidget.ViewMode.SinglePageView;
    QPrintPreviewWidget.ZoomMode zoomMode = QPrintPreviewWidget.ZoomMode.FitInView;
    assert(mode == QPrinter.PrinterMode.ScreenResolution);
    assert(outputFormat == QPrinter.OutputFormat.PdfFormat);
    assert(paperSource == QPrinter.PaperSource.Auto);
    assert(duplex == QPrinter.DuplexMode.DuplexAuto);
    assert(viewMode == QPrintPreviewWidget.ViewMode.SinglePageView);
    assert(zoomMode == QPrintPreviewWidget.ZoomMode.FitInView);
}

unittest
{
    QPrinterInfo info = QPrinterInfo.create();
    QPrinterInfo copy = QPrinterInfo(info);
    copy = info;
    assert(info.isNull() == copy.isNull());
}
