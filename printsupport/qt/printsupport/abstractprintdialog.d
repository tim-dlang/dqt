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
module qt.printsupport.abstractprintdialog;
extern(C++):

import qt.config;
import qt.core.flags;
import qt.core.list;
import qt.helpers;
import qt.widgets.dialog;
import qt.widgets.widget;
/+ version (QT_NO_PRINTER)
     import qt.webengine.view;
version (QT_NO_PRINTER) {} else
    import qt.printsupport.printer; +/
// DQt: import the printing module in both configurations; it forward-declares
// QPrinter when QT_NO_PRINTER is set.
import qt.printsupport.printer;

/+ QT_REQUIRE_CONFIG(printdialog); +/


extern(C++, class) struct QAbstractPrintDialogPrivate;

class /+ Q_PRINTSUPPORT_EXPORT +/ QAbstractPrintDialog : QDialog
{
private:
    /+ Q_DECLARE_PRIVATE(QAbstractPrintDialog) +/
    mixin(Q_OBJECT);

public:
    // Keep in sync with QPrinter::PrintRange
    enum PrintRange {
        AllPages,
        Selection,
        PageRange,
        CurrentPage
    }

    enum PrintDialogOption {
        PrintToFile             = 0x0001,
        PrintSelection          = 0x0002,
        PrintPageRange          = 0x0004,
        PrintShowPageSize       = 0x0008,
        PrintCollateCopies      = 0x0010,
        PrintCurrentPage        = 0x0040
    }
    /+ Q_ENUM(PrintDialogOption) +/

    /+ Q_DECLARE_FLAGS(PrintDialogOptions, PrintDialogOption) +/
alias PrintDialogOptions = QFlags!(PrintDialogOption);    /+ Q_FLAG(PrintDialogOptions) +/

    /+ explicit +/this(Identity!(mixin((!versionIsSet!("QT_NO_PRINTER"))?q{QPrinter}:q{QPrinter*})) printer, QWidget parent = null);
    ~this();

    final void setOptionTabs(ref const(QList!(QWidget)) tabs);

    final void setPrintRange(PrintRange range);
    final PrintRange printRange() const;

    final void setMinMax(int min, int max);
    final int minPage() const;
    final int maxPage() const;

    final void setFromTo(int fromPage, int toPage);
    final int fromPage() const;
    final int toPage() const;

    final Identity!(mixin((!versionIsSet!("QT_NO_PRINTER"))?q{QPrinter}:q{QPrinter*})) printer() const;

protected:
    this(ref QAbstractPrintDialogPrivate ptr, Identity!(mixin((!versionIsSet!("QT_NO_PRINTER"))?q{QPrinter}:q{QPrinter*})) printer, QWidget parent = null);

private:
    /+ Q_DISABLE_COPY(QAbstractPrintDialog) +/

    mixin(CREATE_CONVENIENCE_WRAPPERS);
}
/+pragma(inline, true) QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) operator |(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, QAbstractPrintDialog.PrintDialogOptions.enum_type f2)nothrow{return QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type)(f1)|f2;}+/
/+pragma(inline, true) QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) operator |(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) f2)nothrow{return f2|f1;}+/
/+pragma(inline, true) QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) operator &(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, QAbstractPrintDialog.PrintDialogOptions.enum_type f2)nothrow{return QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type)(f1)&f2;}+/
/+pragma(inline, true) QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) operator &(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) f2)nothrow{return f2&f1;}+/
/+pragma(inline, true) QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) operator ^(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, QAbstractPrintDialog.PrintDialogOptions.enum_type f2)nothrow{return QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type)(f1)^f2;}+/
/+pragma(inline, true) QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) operator ^(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) f2)nothrow{return f2^f1;}+/
/+pragma(inline, true) void operator +(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, QAbstractPrintDialog.PrintDialogOptions.enum_type f2)nothrow;+/
/+pragma(inline, true) void operator +(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) f2)nothrow;+/
/+pragma(inline, true) void operator +(int f1, QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) f2)nothrow;+/
/+pragma(inline, true) void operator -(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, QAbstractPrintDialog.PrintDialogOptions.enum_type f2)nothrow;+/
/+pragma(inline, true) void operator -(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) f2)nothrow;+/
/+pragma(inline, true) void operator -(int f1, QFlags!(QAbstractPrintDialog.PrintDialogOptions.enum_type) f2)nothrow;+/
/+pragma(inline, true) void operator +(int f1, QAbstractPrintDialog.PrintDialogOptions.enum_type f2)nothrow;+/
/+pragma(inline, true) void operator +(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, int f2)nothrow;+/
/+pragma(inline, true) void operator -(int f1, QAbstractPrintDialog.PrintDialogOptions.enum_type f2)nothrow;+/
/+pragma(inline, true) void operator -(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, int f2)nothrow;+/
static if (defined!"QT_TYPESAFE_FLAGS")
{
/+pragma(inline, true) QAbstractPrintDialog.PrintDialogOptions operator ~(QAbstractPrintDialog.PrintDialogOptions.enum_type e)nothrow{return~QAbstractPrintDialog.PrintDialogOptions(e);}+/
/+pragma(inline, true) void operator |(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, int f2)nothrow;+/
}
static if (!defined!"QT_TYPESAFE_FLAGS")
{
/+pragma(inline, true) QIncompatibleFlag operator |(QAbstractPrintDialog.PrintDialogOptions.enum_type f1, int f2)nothrow{return QIncompatibleFlag(int(f1)|f2);}+/
}

/+ Q_DECLARE_OPERATORS_FOR_FLAGS(QAbstractPrintDialog::PrintDialogOptions) +/
