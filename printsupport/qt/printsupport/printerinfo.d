/*
 * DQt - D bindings for the Qt Toolkit
 *
 * GNU Lesser General Public License Usage
 * This file may be used under the terms of the GNU Lesser
 * General Public License version 3 as published by the Free Software
 * Foundation and appearing in the file LICENSE.LGPL3 included in the
 * packaging of this file. Please review the following information to
 * ensure the GNU Lesser General Public License version 3 requirements
 * will be met: https://www.gnu.org/licenses/lgpl-3.0.html.
 */
module qt.printsupport.printerinfo;
extern(C++):

import qt.config;
import qt.helpers;
version (QT_NO_PRINTER) {} else
{
    import qt.core.list;
    import qt.core.scopedpointer;
    import qt.core.string;
    import qt.core.stringlist;
    import qt.gui.pagesize;
    import qt.printsupport.printer;
}

version (QT_NO_PRINTER) {} else
{
extern(C++, class) struct QPrinterInfoPrivate;
extern(C++, class) struct QPrinterInfoPrivateDeleter;
/+ class QDebug; +/
extern(C++, class) struct /+ Q_PRINTSUPPORT_EXPORT +/ QPrinterInfo
{
public:
    @disable this();
    pragma(mangle, defaultConstructorMangling(__traits(identifier, typeof(this))))
    void rawConstructor();
    static typeof(this) create()
    {
        typeof(this) r = typeof(this).init;
        r.rawConstructor();
        return r;
    }

    /+ @disable this(this); +/
    this(ref const(QPrinterInfo) other);
    /+ /+ explicit +/this(ref const(ValueClass!(QPrinter)) printer); +/
    ~this();

    ref QPrinterInfo opAssign(ref const(QPrinterInfo) other);

    QString printerName() const;
    QString description() const;
    QString location() const;
    QString makeAndModel() const;

    bool isNull() const;
    bool isDefault() const;
    bool isRemote() const;

    QPrinter.PrinterState state() const;

    QList!(QPageSize) supportedPageSizes() const;
    QPageSize defaultPageSize() const;

    bool supportsCustomPageSizes() const;

    QPageSize minimumPhysicalPageSize() const;
    QPageSize maximumPhysicalPageSize() const;

    QList!(int) supportedResolutions() const;

    QPrinter.DuplexMode defaultDuplexMode() const;
    QList!(QPrinter.DuplexMode) supportedDuplexModes() const;

    QPrinter.ColorMode defaultColorMode() const;
    QList!(QPrinter.ColorMode) supportedColorModes() const;

    static QStringList availablePrinterNames();
    static QList!(QPrinterInfo) availablePrinters();

    static QString defaultPrinterName();
    static QPrinterInfo defaultPrinter();

    static QPrinterInfo printerInfo(ref const(QString) printerName);

private:
    /+ explicit +/this(ref const(QString) name);

private:
    /+ friend class QPlatformPrinterSupport; +/
/+ #  ifndef QT_NO_DEBUG_STREAM
    friend Q_PRINTSUPPORT_EXPORT QDebug operator<<(QDebug debug, const QPrinterInfo &);
#  endif
    Q_DECLARE_PRIVATE(QPrinterInfo) +/
    /+ QScopedPointer!(QPrinterInfoPrivate, QPrinterInfoPrivateDeleter) d_ptr; +/
    QPrinterInfoPrivate* d_ptr; // DQt: plain pointer keeps the generated layout copyable.
    mixin(CREATE_CONVENIENCE_WRAPPERS);
}

static assert(QPrinterInfo.sizeof == (void*).sizeof);

}

