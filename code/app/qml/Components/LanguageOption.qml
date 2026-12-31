// SPDX-FileCopyrightText: 2026 Alexandre Petitjean
// SPDX-License-Identifier: MIT
import QtQuick
import QtQuick.Controls

import Kemai

// One language of the settings' radio list: its name, then a muted detail
RadioButton {
    id: root

    property string detail: ""

    implicitHeight: 34
    padding: 0
    leftPadding: 36
    rightPadding: 10
    topInset: 0
    bottomInset: 0
    font.pixelSize: Theme.fontSizeMedium

    HoverHandler {
        cursorShape: Qt.PointingHandCursor
    }

    background: Rectangle {
        radius: Theme.radiusMedium
        color: root.checked ? Theme.colorSurface : "transparent"
        border.width: root.visualFocus ? 1 : 0
        border.color: Theme.colorAccentGreenDim
    }

    indicator: Rectangle {
        x: 10
        y: (root.height - height) / 2
        width: 16
        height: 16
        radius: 8
        color: "transparent"
        border.width: 1.5
        border.color: root.checked ? Theme.colorAccentGreen : Theme.colorTextDim

        Rectangle {
            visible: root.checked
            anchors.centerIn: parent
            width: 8
            height: 8
            radius: 4
            color: Theme.colorAccentGreen
        }
    }

    contentItem: Row {
        spacing: 10

        Text {
            id: nameText
            anchors.verticalCenter: parent.verticalCenter
            text: root.text
            color: Theme.colorTextPrimary
            font.pixelSize: Theme.fontSizeMedium
            font.weight: root.checked ? Font.Medium : Font.Normal
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: root.detail
            color: Theme.colorTextSecondary
            font.pixelSize: Theme.fontSizeSmall
        }
    }
}
