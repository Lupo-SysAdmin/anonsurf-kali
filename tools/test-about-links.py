#!/usr/bin/env python3
"""Exercise actual QML mouse clicks without starting Tor or opening a browser.

Requires python3-pyside6.qtwidgets, python3-pyside6.qtqml,
python3-pyside6.qtquick. Pass the CMake GUI build dir.
Resources use the original QML files and generated qmldir files, unmodified.
"""
import os
import subprocess
import sys
import tempfile
from pathlib import Path
import xml.etree.ElementTree as ET

os.environ['QT_QPA_PLATFORM'] = 'offscreen'
from PySide6.QtCore import QObject, QPointF, QResource, Qt, QUrl, Slot, QEvent, QEventLoop, QTimer
from PySide6.QtGui import QDesktopServices, QMouseEvent
from PySide6.QtQuick import QQuickItem, QQuickWindow
from PySide6.QtQml import QQmlComponent, QQmlEngine
from PySide6.QtWidgets import QApplication

source = Path(__file__).resolve().parents[1]
build = Path(sys.argv[1]).resolve()
app = QApplication([])
app.setApplicationVersion((source / 'debian/changelog').read_text().split('(', 1)[1].split(')', 1)[0])
app.setQuitOnLastWindowClosed(False)
received = []


class Receiver(QObject):
    @Slot(QUrl)
    def receive(self, url):
        received.append(url.toString())


def wait(milliseconds):
    loop = QEventLoop()
    QTimer.singleShot(milliseconds, loop.quit)
    loop.exec()


def mouse_click(window, point):
    for kind, buttons in [(QEvent.MouseButtonPress, Qt.LeftButton),
                          (QEvent.MouseButtonRelease, Qt.NoButton)]:
        event = QMouseEvent(kind, QPointF(point), QPointF(point),
                            Qt.LeftButton, buttons, Qt.NoModifier)
        QApplication.sendEvent(window, event)


receiver = Receiver()
QDesktopServices.setUrlHandler('https', receiver, 'receive')
resources = ET.Element('RCC')
module = ET.SubElement(resources, 'qresource', prefix='/qt/qml/Parrot/AnonSurf')
for path in (source / 'gui/qml').rglob('*.qml'):
    ET.SubElement(module, 'file', alias=str(path.relative_to(source / 'gui'))).text = str(path)
module_path = build / 'Parrot/AnonSurf'
for path in module_path.rglob('qmldir'):
    ET.SubElement(module, 'file', alias=str(path.relative_to(module_path))).text = str(path)
icons = ET.SubElement(resources, 'qresource', prefix='/')
ET.SubElement(icons, 'file', alias='icons/anonsurf.png').text = str(source / 'icons/anonsurf.png')

with tempfile.TemporaryDirectory(prefix='anonsurf-links-') as temp:
    qrc, rcc = Path(temp) / 'test.qrc', Path(temp) / 'test.rcc'
    ET.ElementTree(resources).write(qrc, encoding='utf-8')
    subprocess.run(['/usr/lib/qt6/libexec/rcc', '--binary', str(qrc), '-o', str(rcc)], check=True)
    assert QResource.registerResource(str(rcc))
    engine = QQmlEngine()
    components = []

    def create(body):
        component = QQmlComponent(engine)
        components.append(component)
        component.setData(('import QtQuick\nimport Parrot.AnonSurf\n' + body).encode(), QUrl())
        obj = component.create()
        assert obj, [e.toString() for e in component.errors()]
        wait(100)
        return obj

    def button(window, text):
        return next(o for o in window.findChildren(QObject)
                    if o.property('text') == text and o.metaObject().indexOfSignal('clicked()') >= 0)

    def click(window, item, expected):
        before = len(received)
        point = item.mapToScene(QPointF(item.width() / 2, item.height() / 2)).toPoint()
        mouse_click(window, point)
        wait(30)
        assert received[before:] == [expected], (expected, received[before:])
        print('PASS click ->', expected)

    about = create('AboutWindow { visible: true }')
    project = 'https://github.com/Lupo-SysAdmin/anonsurf-kali'
    for text, url in [('Project', project), ('Report issue', project + '/issues')]:
        click(about, button(about, text), url)
    for url in ['https://github.com/Lupo-SysAdmin',
                project + '/blob/codex/kali-edition/docs/LICENSE-PROVENANCE.md']:
        field = next(o for o in about.findChildren(QObject) if o.property('link') == url)
        area = next(o for o in field.findChildren(QObject) if o.metaObject().className().startswith('QQuickMouseArea'))
        click(about, area, url)
    if os.environ.get('ANONSURF_ABOUT_CAPTURE'):
        assert about.grabWindow().save(os.environ['ANONSURF_ABOUT_CAPTURE'])
    header = create('Window { visible: true; width: 840; height: 100; HeaderBar { anchors.fill: parent } }')
    for window in (header, about):
        assert not any(str(o.property('text') or '') in ('Donate', 'Support development · PayPal') for o in window.findChildren(QObject))
    # The offscreen desktop rejects external URLs once the capture handler is removed.
    QDesktopServices.unsetUrlHandler('https')
    target = button(about, 'Project')
    point = target.mapToScene(QPointF(target.width()/2, target.height()/2)).toPoint()
    mouse_click(about, point)
    wait(50)
    errors = [o for o in about.findChildren(QObject)
              if str(o.property('text') or '').startswith('Could not ask the desktop')]
    assert errors and any(o.property('visible') and o.property('readOnly')
                          and o.property('selectByMouse') and project in o.property('text')
                          for o in errors)
    print('PASS rejected launch -> visible selectable error and URL')
    QDesktopServices.setUrlHandler('https', receiver, 'receive')
    click(about, button(about, 'Project'), project)
    assert all(not o.property('visible') for o in errors)
    print('PASS successful retry clears the launch error')
    target = button(about, 'Close')
    point = target.mapToScene(QPointF(target.width()/2, target.height()/2)).toPoint()
    mouse_click(about, point)
    wait(30)
    assert not about.isVisible()
    print('PASS Close')
    header.close()
