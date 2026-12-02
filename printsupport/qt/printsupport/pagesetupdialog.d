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
module qt.printsupport.pagesetupdialog;
extern(C++):

import qt.config;
import qt.core.object;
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


extern(C++, class) struct QPageSetupDialogPrivate;

class /+ Q_PRINTSUPPORT_EXPORT +/ QPageSetupDialog : QDialog
{
    mixin(Q_OBJECT);
    /+ Q_DECLARE_PRIVATE(QPageSetupDialog) +/

public:
    /+ explicit +/this(Identity!(mixin((!versionIsSet!("QT_NO_PRINTER"))?q{QPrinter}:q{QPrinter*})) printer, QWidget parent = null);
    /+ explicit +/this(QWidget parent = null);
    ~this();

    static if ((versionIsSet!("OSX") || versionIsSet!("iOS") || versionIsSet!("TVOS") || versionIsSet!("WatchOS") || (versionIsSet!("Windows") && !versionIsSet!("Cygwin"))))
    {
        override void setVisible(bool visible);
    }
    override int exec();

    alias open = QDialog.open;
    final void open(QObject receiver, const(char)* member);

    override void done(int result);

    final Identity!(mixin((!versionIsSet!("QT_NO_PRINTER"))?q{QPrinter}:q{QPrinter*})) printer();
    mixin(CREATE_CONVENIENCE_WRAPPERS);
}

