import QtQuick
import QtQuick.Controls

TextArea {
    visible: text !== ""
    text: ExternalLinks.errorMessage
    readOnly: true
    selectByMouse: true
    wrapMode: TextEdit.Wrap
    color: Theme.danger
    font.family: Theme.uiFont
    font.pixelSize: Theme.detailSize
    background: null
    padding: 0
}
