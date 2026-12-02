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
module qt.printsupport.printpreviewwidget;
extern(C++):

import qt.config;
import qt.core.global;
import qt.core.namespace;
import qt.gui.pagelayout;
import qt.helpers;
import qt.widgets.widget;
/+ version (QT_NO_PRINTER)
     import qt.webengine.view;
version (QT_NO_PRINTER) {} else
    import qt.printsupport.printer; +/
// DQt: import the printing module in both configurations; it forward-declares
// QPrinter when QT_NO_PRINTER is set.
import qt.printsupport.printer;

/+ QT_REQUIRE_CONFIG(printpreviewwidget); +/



extern(C++, class) struct QPrintPreviewWidgetPrivate;

class /+ Q_PRINTSUPPORT_EXPORT +/ QPrintPreviewWidget : QWidget
{
    mixin(Q_OBJECT);
    /+ Q_DECLARE_PRIVATE(QPrintPreviewWidget) +/
public:

    enum ViewMode {
        SinglePageView,
        FacingPagesView,
        AllPagesView
    }

    enum ZoomMode {
        CustomZoom,
        FitToWidth,
        FitInView
    }

    /+ explicit +/this(Identity!(mixin((!versionIsSet!("QT_NO_PRINTER"))?q{QPrinter}:q{QPrinter*})) printer, QWidget parent = null,
                                     /+ Qt:: +/qt.core.namespace.WindowFlags flags = /+ Qt:: +/qt.core.namespace.WindowFlags());
    /+ explicit +/this(QWidget parent = null, /+ Qt:: +/qt.core.namespace.WindowFlags flags = /+ Qt:: +/qt.core.namespace.WindowFlags());
    ~this();

    final qreal zoomFactor() const;
    final QPageLayout.Orientation orientation() const;
    final ViewMode viewMode() const;
    final ZoomMode zoomMode() const;
    final int currentPage() const;
    final int pageCount() const;
    override void setVisible(bool visible);

public /+ Q_SLOTS +/:
    @QSlot final void print();

    @QSlot final void zoomIn(qreal zoom = 1.1);
    @QSlot final void zoomOut(qreal zoom = 1.1);
    @QSlot final void setZoomFactor(qreal zoomFactor);
    @QSlot final void setOrientation(QPageLayout.Orientation orientation);
    @QSlot final void setViewMode(ViewMode viewMode);
    @QSlot final void setZoomMode(ZoomMode zoomMode);
    @QSlot final void setCurrentPage(int pageNumber);

    @QSlot final void fitToWidth();
    @QSlot final void fitInView();
    @QSlot final void setLandscapeOrientation();
    @QSlot final void setPortraitOrientation();
    @QSlot final void setSinglePageViewMode();
    @QSlot final void setFacingPagesViewMode();
    @QSlot final void setAllPagesViewMode();

    @QSlot final void updatePreview();

/+ Q_SIGNALS +/public:
    @QSignal final void paintRequested(Identity!(mixin((!versionIsSet!("QT_NO_PRINTER"))?q{QPrinter}:q{QPrinter*})) printer);
    @QSignal final void previewChanged();

private:
    /+ Q_PRIVATE_SLOT(d_func(), void _q_fit())
    Q_PRIVATE_SLOT(d_func(), void _q_updateCurrentPage()) +/
    mixin(CREATE_CONVENIENCE_WRAPPERS);
}

