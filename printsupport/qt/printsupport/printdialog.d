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
module qt.printsupport.printdialog;
extern(C++):

import qt.config;
import qt.core.object;
import qt.helpers;
import qt.printsupport.abstractprintdialog;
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


extern(C++, class) struct QPrintDialogPrivate;

class /+ Q_PRINTSUPPORT_EXPORT +/ QPrintDialog : QAbstractPrintDialog
{
    mixin(Q_OBJECT);
    /+ Q_DECLARE_PRIVATE(QPrintDialog) +/
    /+ Q_PROPERTY(PrintDialogOptions options READ options WRITE setOptions) +/

public:
    /+ explicit +/this(Identity!(mixin((!versionIsSet!("QT_NO_PRINTER"))?q{QPrinter}:q{QPrinter*})) printer, QWidget parent = null);
    /+ explicit +/this(QWidget parent = null);
    ~this();

    override int exec();
    static if ((!versionIsSet!("OSX") && !versionIsSet!("iOS") && !versionIsSet!("TVOS") && !versionIsSet!("WatchOS") && (!versionIsSet!("Windows") || versionIsSet!("Cygwin"))))
    {
        /+ virtual +/ override void accept();
    }
    override void done(int result);

    final void setOption(PrintDialogOption option, bool on = true);
    final bool testOption(PrintDialogOption option) const;
    final void setOptions(PrintDialogOptions options);
    final PrintDialogOptions options() const;

/+ #if defined(Q_OS_UNIX) || defined(Q_OS_WIN) +/
    override void setVisible(bool visible);
/+ #endif +/

    alias open = QDialog.open;
    final void open(QObject receiver, const(char)* member);

/+ #ifdef Q_QDOC
    QPrinter *printer();
#endif +/

    alias accepted = QDialog.accepted;

/+ Q_SIGNALS +/public:
    @QSignal final void accepted(Identity!(mixin((!versionIsSet!("QT_NO_PRINTER"))?q{QPrinter}:q{QPrinter*})) printer);

private:
/+ #if defined (Q_OS_UNIX) && !defined(Q_OS_MAC)
    Q_PRIVATE_SLOT(d_func(), void _q_togglePageSetCombo(bool))
    Q_PRIVATE_SLOT(d_func(), void _q_collapseOrExpandDialog())
#if QT_CONFIG(messagebox)
    Q_PRIVATE_SLOT(d_func(), void _q_checkFields())
#endif +/ // QT_CONFIG(messagebox)
    static if ((!versionIsSet!("OSX") && !versionIsSet!("iOS") && !versionIsSet!("TVOS") && !versionIsSet!("WatchOS") && (!versionIsSet!("Windows") || versionIsSet!("Cygwin"))))
    {
        /+ friend class QUnixPrintWidget; +/
    }
/+ # endif +/ // Q_OS_UNIX
    mixin(CREATE_CONVENIENCE_WRAPPERS);
}

