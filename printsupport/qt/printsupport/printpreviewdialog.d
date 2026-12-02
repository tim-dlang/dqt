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
module qt.printsupport.printpreviewdialog;
extern(C++):

import qt.config;
import qt.core.namespace;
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

/+ QT_REQUIRE_CONFIG(printpreviewdialog); +/


extern(C++, class) struct QGraphicsView;
extern(C++, class) struct QPrintPreviewDialogPrivate;

class /+ Q_PRINTSUPPORT_EXPORT +/ QPrintPreviewDialog : QDialog
{
    mixin(Q_OBJECT);
    /+ Q_DECLARE_PRIVATE(QPrintPreviewDialog) +/

public:
    /+ explicit +/this(QWidget parent = null, /+ Qt:: +/qt.core.namespace.WindowFlags flags = /+ Qt:: +/qt.core.namespace.WindowFlags());
    /+ explicit +/this(Identity!(mixin((!versionIsSet!("QT_NO_PRINTER"))?q{QPrinter}:q{QPrinter*})) printer, QWidget parent = null,
                                     /+ Qt:: +/qt.core.namespace.WindowFlags flags = /+ Qt:: +/qt.core.namespace.WindowFlags());
    ~this();

    alias open = QDialog.open;
    final void open(QObject receiver, const(char)* member);

    final Identity!(mixin((!versionIsSet!("QT_NO_PRINTER"))?q{QPrinter}:q{QPrinter*})) printer();

    override void setVisible(bool visible);
    override void done(int result);

/+ Q_SIGNALS +/public:
    @QSignal final void paintRequested(Identity!(mixin((!versionIsSet!("QT_NO_PRINTER"))?q{QPrinter}:q{QPrinter*})) printer);

private:
    /+ Q_PRIVATE_SLOT(d_func(), void _q_fit(QAction *action))
    Q_PRIVATE_SLOT(d_func(), void _q_zoomIn())
    Q_PRIVATE_SLOT(d_func(), void _q_zoomOut())
    Q_PRIVATE_SLOT(d_func(), void _q_navigate(QAction *action))
    Q_PRIVATE_SLOT(d_func(), void _q_setMode(QAction *action))
    Q_PRIVATE_SLOT(d_func(), void _q_pageNumEdited())
    Q_PRIVATE_SLOT(d_func(), void _q_print())
    Q_PRIVATE_SLOT(d_func(), void _q_pageSetup())
    Q_PRIVATE_SLOT(d_func(), void _q_previewChanged())
    Q_PRIVATE_SLOT(d_func(), void _q_zoomFactorChanged()) +/
    mixin(CREATE_CONVENIENCE_WRAPPERS);
}

