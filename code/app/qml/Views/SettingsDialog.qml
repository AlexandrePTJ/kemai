// SPDX-FileCopyrightText: 2026 Alexandre Petitjean
// SPDX-License-Identifier: MIT
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Kemai

// Per-computer settings, opened from the account menu and the login view. Every change applies and is saved
// at once: no Save/Cancel. Sections come with their features (SettingsSection), none is built in.
Popup {
    id: root

    required property KemaiContext kemaiContext
    required property PresenceMonitor presence
    required property UpdateNotifier updates
    // The tray icon (system-tray), null until Kemai has one: its `available` drives the Window section
    property var tray: null
    property list<SettingsSection> sections: {
        const list = []
        if (root.tray !== null)
            list.push(windowSection)
        list.push(inactivitySection)
        if (root.updates.enabled)
            list.push(updatesSection)
        list.push(languageSection)
        list.push(certificatesSection)
        return list
    }

    // Trusted certificate asking for removal confirmation ("" if none)
    property string _confirmRemoveHost: ""

    onClosed: root._confirmRemoveHost = ""

    SettingsSection {
        id: certificatesSection
        key: "certificates"
        title: qsTr("Trusted certificates")
        navLabel: qsTr("Certificates")
        description: qsTr("Server certificates you chose to trust although they couldn't be verified.")
        icon: "shield-check"
        content: Component {
            ColumnLayout {
                spacing: 0

                // Empty state
                Item {
                    visible: root.kemaiContext.trustedCertificates.length === 0
                    Layout.fillWidth: true
                    Layout.topMargin: 10
                    Layout.preferredHeight: emptyColumn.implicitHeight + 56

                    DashedBorder {
                        anchors.fill: parent
                        radius: Theme.radiusMedium
                        color: Theme.colorBorderSubtle
                    }

                    ColumnLayout {
                        id: emptyColumn
                        anchors.centerIn: parent
                        width: Math.min(parent.width - 40, 300)
                        spacing: 6

                        Icon {
                            Layout.alignment: Qt.AlignHCenter
                            name: "shield"
                            size: 22
                            color: Theme.colorTextDim
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            Layout.topMargin: 4
                            text: qsTr("No trusted certificates")
                            color: Theme.colorTextPrimary
                            font.pixelSize: Theme.fontSizeMedium
                            font.weight: Font.Medium
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: qsTr("When you connect to a server whose certificate can't be verified and choose to trust it, it appears here.")
                            color: Theme.colorTextSecondary
                            font.pixelSize: Theme.fontSizeSmall
                            wrapMode: Text.Wrap
                        }
                    }
                }

                // List
                Rectangle {
                    visible: root.kemaiContext.trustedCertificates.length > 0
                    Layout.fillWidth: true
                    Layout.topMargin: 10
                    Layout.preferredHeight: certificateRows.implicitHeight + 2
                    radius: Theme.radiusMedium
                    color: Theme.colorSurfaceDark
                    border.width: 1
                    border.color: Theme.colorBorderSubtle
                    clip: true

                    ColumnLayout {
                        id: certificateRows
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 1
                        spacing: 0

                        Repeater {
                            model: root.kemaiContext.trustedCertificates

                            delegate: ColumnLayout {
                                id: certificateRow

                                required property var modelData
                                required property int index

                                readonly property bool confirming: root._confirmRemoveHost === certificateRow.modelData.host
                                // First and last 3 bytes
                                readonly property string shortSha: {
                                    const bytes = certificateRow.modelData.sha256.split(":")
                                    return bytes.slice(0, 3).join(":") + ":…:" + bytes.slice(-3).join(":")
                                }

                                Layout.fillWidth: true
                                spacing: 0

                                Rectangle {
                                    visible: certificateRow.index > 0
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 1
                                    color: Theme.colorDivider
                                }

                                // Row
                                RowLayout {
                                    visible: !certificateRow.confirming
                                    Layout.fillWidth: true
                                    Layout.margins: 10
                                    Layout.leftMargin: 12
                                    Layout.rightMargin: 12
                                    spacing: 10

                                    Icon {
                                        name: "shield"
                                        size: 15
                                        color: certificateRow.modelData.expired ? Theme.colorAccentRed : Theme.colorTextSecondary
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2

                                        Text {
                                            Layout.fillWidth: true
                                            text: certificateRow.modelData.host
                                            color: Theme.colorTextPrimary
                                            font.pixelSize: Theme.fontSizeMedium
                                            font.weight: Font.Medium
                                            elide: Text.ElideRight
                                        }

                                        RowLayout {
                                            spacing: 10

                                            Text {
                                                text: "SHA-256 " + certificateRow.shortSha // notr
                                                color: Theme.colorTextSecondary
                                                font.family: Theme.fontFamilyMono
                                                font.pixelSize: Theme.fontSizeXSmall

                                                HoverHandler {
                                                    id: shaHover
                                                }

                                                ToolTip.visible: shaHover.hovered
                                                ToolTip.delay: 400
                                                ToolTip.text: certificateRow.modelData.sha256
                                            }

                                            Text {
                                                text: (certificateRow.modelData.expired ? qsTr("Expired %1") : qsTr("Expires %1")).arg(certificateRow.modelData.expiresAt.toLocaleDateString(Qt.locale(), qsTr("d MMM yyyy", "date format")))
                                                color: certificateRow.modelData.expired ? Theme.colorAccentRed : Theme.colorTextSecondary
                                                font.pixelSize: Theme.fontSizeXSmall
                                                font.features: Theme.fontFeaturesTabular
                                            }
                                        }
                                    }

                                    AbstractButton {
                                        id: removeButton
                                        Layout.preferredWidth: 28
                                        Layout.preferredHeight: 28
                                        focusPolicy: Qt.StrongFocus
                                        onClicked: root._confirmRemoveHost = certificateRow.modelData.host

                                        ToolTip.visible: removeButton.hovered
                                        ToolTip.delay: 500
                                        ToolTip.text: qsTr("Stop trusting")

                                        HoverHandler {
                                            cursorShape: Qt.PointingHandCursor
                                        }

                                        background: Rectangle {
                                            radius: Theme.radiusMedium
                                            color: removeButton.hovered ? Theme.colorSurface : "transparent"
                                            border.width: removeButton.visualFocus ? 1 : 0
                                            border.color: Theme.colorAccentGreenDim
                                        }

                                        contentItem: Item {
                                            Icon {
                                                anchors.centerIn: parent
                                                name: "trash-2"
                                                size: 14
                                                color: Theme.colorTextSecondary
                                            }
                                        }
                                    }
                                }

                                // Inline removal confirmation
                                Rectangle {
                                    visible: certificateRow.confirming
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: confirmRow.implicitHeight + 20
                                    color: Theme.colorAccentRedSoft
                                    border.width: 1
                                    border.color: Theme.colorAccentRedLine

                                    Keys.onEscapePressed: root._confirmRemoveHost = ""

                                    RowLayout {
                                        id: confirmRow
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 10

                                        Icon {
                                            name: "trash-2"
                                            size: 15
                                            color: Theme.colorAccentRed
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2

                                            Text {
                                                Layout.fillWidth: true
                                                text: qsTr("Stop trusting %1?").arg(certificateRow.modelData.host)
                                                color: Theme.colorTextPrimary
                                                font.pixelSize: Theme.fontSizeMedium
                                                font.weight: Font.DemiBold
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                Layout.fillWidth: true
                                                text: qsTr("Kemai will ask again at the next connection.")
                                                color: Theme.colorTextSecondary
                                                font.pixelSize: Theme.fontSizeSmall
                                                elide: Text.ElideRight
                                            }
                                        }

                                        DialogButton {
                                            id: keepButton
                                            text: qsTr("Keep")
                                            onClicked: root._confirmRemoveHost = ""
                                            Keys.onEscapePressed: root._confirmRemoveHost = ""
                                        }

                                        DialogButton {
                                            variant: "danger"
                                            text: qsTr("Remove")
                                            onClicked: {
                                                root.kemaiContext.removeTrustedCertificate(certificateRow.modelData.host)
                                                root._confirmRemoveHost = ""
                                            }
                                        }
                                    }

                                    // Keep has the focus: removal is a deliberate choice
                                    onVisibleChanged: if (visible)
                                        keepButton.forceActiveFocus(Qt.TabFocusReason)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    SettingsSection {
        id: windowSection
        key: "window"
        title: qsTr("Window")
        description: qsTr("What happens when you close or minimize Kemai.")
        icon: "app-window"
        content: Component {
            ColumnLayout {
                id: windowRows

                readonly property AppPreferences preferences: root.kemaiContext.preferences
                readonly property string noTray: root.tray !== null && root.tray.available ? "" : qsTr("Your desktop provides no tray area.")

                spacing: 0

                SettingsRow {
                    Layout.fillWidth: true
                    title: qsTr("Close to tray")
                    description: qsTr("Closing the window keeps Kemai running in the tray. Quit from the tray menu.")
                    unavailableReason: windowRows.noTray
                    control: SettingsToggle {
                        objectName: "closeToTrayToggle"
                        checked: windowRows.preferences.closeToTray && windowRows.noTray === ""
                        onToggled: windowRows.preferences.closeToTray = checked
                    }
                }

                SettingsRow {
                    Layout.fillWidth: true
                    last: true
                    title: qsTr("Minimize to tray")
                    description: qsTr("Minimizing hides the window from the taskbar. Click the tray icon to bring it back.")
                    unavailableReason: windowRows.noTray
                    control: SettingsToggle {
                        objectName: "minimizeToTrayToggle"
                        checked: windowRows.preferences.minimizeToTray && windowRows.noTray === ""
                        onToggled: windowRows.preferences.minimizeToTray = checked
                    }
                }
            }
        }
    }

    SettingsSection {
        id: updatesSection
        key: "updates"
        title: qsTr("Updates")
        description: "Kemai " + root.updates.currentVersion + (root.updates.channel === "alpha" ? " alpha" : "") // notr
        icon: "download"
        content: Component {
            ColumnLayout {
                id: updateRows

                readonly property AppPreferences preferences: root.kemaiContext.preferences
                // A result of "Check now" (results of the menus show in the update strip)
                readonly property int result: root.updates.source === UpdateNotifier.Settings ? root.updates.status : UpdateNotifier.Idle
                readonly property string reason: {
                    switch (root.updates.failure) {
                    case UpdateNotifier.NoNetwork:
                        return qsTr("No connection to the update server. Try again later.")
                    case UpdateNotifier.ServerError:
                        return qsTr("GitHub didn't answer (server error). Try again later.")
                    }
                    return qsTr("GitHub sent an unexpected response. Try again later.")
                }

                spacing: 0

                SettingsRow {
                    Layout.fillWidth: true
                    last: root.updates.devBuild
                    title: qsTr("Check for a new version at start")
                    description: qsTr("Kemai asks GitHub once when it starts. Nothing is installed without you.")
                    unavailableReason: root.updates.devBuild ? qsTr("Development build — update checks are off.") : ""
                    control: SettingsToggle {
                        objectName: "checkUpdatesAtStartToggle"
                        checked: updateRows.preferences.checkUpdatesAtStart && !root.updates.devBuild
                        onToggled: updateRows.preferences.checkUpdatesAtStart = checked
                    }
                }

                // Development builds never check: no manual check either
                SettingsRow {
                    visible: !root.updates.devBuild
                    Layout.fillWidth: true
                    last: updateRows.preferences.ignoredVersion === ""
                    title: qsTr("Check now")
                    description: root.updates.channel === "stable" ? qsTr("Looks for a newer release of the stable channel on GitHub.") : qsTr("Looks for a newer release of the alpha channel on GitHub.")
                    control: DialogButton {
                        objectName: "checkNowButton"
                        implicitHeight: 28
                        iconName: "refresh-cw"
                        text: qsTr("Check now")
                        enabled: updateRows.result !== UpdateNotifier.Checking
                        onClicked: root.updates.checkNow(UpdateNotifier.Settings)
                    }

                    // Checking
                    RowLayout {
                        visible: updateRows.result === UpdateNotifier.Checking
                        Layout.topMargin: 10
                        spacing: 8

                        Spinner {
                            id: checkSpinner
                            visible: false
                            size: 12
                            color: Theme.colorAccentGreen
                            trackColor: Theme.colorBorderSubtle

                            // Only for checks that take a while
                            Timer {
                                running: updateRows.result === UpdateNotifier.Checking
                                interval: 150
                                onRunningChanged: if (!running)
                                    checkSpinner.visible = false
                                onTriggered: checkSpinner.visible = true
                            }
                        }

                        Text {
                            text: qsTr("Checking for updates…")
                            color: Theme.colorTextSecondary
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }

                    // Up to date
                    RowLayout {
                        visible: updateRows.result === UpdateNotifier.UpToDate
                        Layout.topMargin: 10
                        spacing: 8

                        Icon {
                            name: "check"
                            size: 14
                            color: Theme.colorAccentGreen
                        }

                        Text {
                            text: qsTr("<b>Kemai is up to date.</b> Checked just now.")
                            color: Theme.colorTextSecondary
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }

                    // New version
                    Rectangle {
                        visible: updateRows.result === UpdateNotifier.Available
                        Layout.topMargin: 10
                        Layout.fillWidth: true
                        Layout.preferredHeight: availableRow.implicitHeight + 20
                        radius: Theme.radiusMedium
                        color: Theme.colorAccentGreenSoft
                        border.width: 1
                        border.color: Theme.colorAccentGreenDim

                        ColumnLayout {
                            id: availableRow
                            anchors.fill: parent
                            anchors.margins: 10
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Icon {
                                    Layout.alignment: Qt.AlignTop
                                    Layout.topMargin: 2
                                    name: "download"
                                    size: 15
                                    color: Theme.colorAccentGreen
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        Layout.fillWidth: true
                                        text: qsTr("Version %1 is available").arg(root.updates.latestVersion + (root.updates.latestPrerelease ? " alpha" : "")) // notr
                                        color: Theme.colorTextPrimary
                                        font.pixelSize: Theme.fontSizeMedium
                                        font.weight: Font.DemiBold
                                        font.features: Theme.fontFeaturesTabular
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        text: qsTr("You have %1.").arg(root.updates.currentVersion)
                                        color: Theme.colorTextSecondary
                                        font.pixelSize: Theme.fontSizeSmall
                                        font.features: Theme.fontFeaturesTabular
                                    }
                                }
                            }

                            RowLayout {
                                Layout.alignment: Qt.AlignRight
                                spacing: 8

                                DialogButton {
                                    implicitHeight: 28
                                    variant: "ghost"
                                    text: qsTr("Ignore this version")
                                    onClicked: {
                                        updateRows.preferences.ignoredVersion = root.updates.latestVersion
                                        root.updates.reset()
                                    }
                                }

                                DialogButton {
                                    implicitHeight: 28
                                    variant: "primary"
                                    iconName: "external-link"
                                    text: qsTr("See the release")
                                    onClicked: Qt.openUrlExternally(root.updates.releaseUrl)
                                }
                            }
                        }
                    }

                    // Failed
                    Rectangle {
                        visible: updateRows.result === UpdateNotifier.Failed
                        Layout.topMargin: 10
                        Layout.fillWidth: true
                        Layout.preferredHeight: failedRow.implicitHeight + 20
                        radius: Theme.radiusMedium
                        color: Theme.colorAccentRedSoft
                        border.width: 1
                        border.color: Theme.colorAccentRedLine

                        RowLayout {
                            id: failedRow
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 10

                            Icon {
                                Layout.alignment: Qt.AlignTop
                                Layout.topMargin: 2
                                name: root.updates.failure === UpdateNotifier.NoNetwork ? "wifi-off" : "circle-alert"
                                size: 15
                                color: Theme.colorAccentRed
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                Text {
                                    text: qsTr("Couldn't check for updates")
                                    color: Theme.colorTextPrimary
                                    font.pixelSize: Theme.fontSizeMedium
                                    font.weight: Font.DemiBold
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: updateRows.reason
                                    color: Theme.colorTextSecondary
                                    font.pixelSize: Theme.fontSizeSmall
                                    wrapMode: Text.Wrap
                                }
                            }
                        }
                    }
                }

                SettingsRow {
                    visible: !root.updates.devBuild && updateRows.preferences.ignoredVersion !== ""
                    Layout.fillWidth: true
                    last: true
                    title: qsTr("Ignored version")
                    description: qsTr("You chose to skip <b>%1</b>. Kemai won't mention it again.").arg(updateRows.preferences.ignoredVersion)
                    control: DialogButton {
                        objectName: "stopIgnoringButton"
                        implicitHeight: 28
                        variant: "ghost"
                        text: qsTr("Stop ignoring")
                        onClicked: updateRows.preferences.ignoredVersion = ""
                    }
                }
            }
        }
    }

    SettingsSection {
        id: languageSection
        key: "language"
        title: qsTr("Language")
        description: qsTr("Language of Kemai's interface. Your Kimai data is not translated.")
        icon: "globe"
        content: Component {
            ColumnLayout {
                id: languageRows

                readonly property AppPreferences preferences: root.kemaiContext.preferences

                spacing: 2

                LanguageOption {
                    objectName: "language-system"
                    Layout.fillWidth: true
                    Layout.topMargin: 10
                    text: qsTr("System default")
                    detail: "· " + qsTr("currently %1", "language").arg(root.kemaiContext.translations.systemLanguageName)
                    checked: languageRows.preferences.language === "system"
                    onClicked: languageRows.preferences.language = "system"
                }

                Repeater {
                    model: root.kemaiContext.translations.languages

                    delegate: LanguageOption {
                        required property var modelData

                        objectName: "language-" + modelData.key
                        Layout.fillWidth: true
                        text: modelData.name
                        detail: modelData.englishName !== modelData.name ? modelData.englishName : ""
                        checked: languageRows.preferences.language === modelData.key
                        onClicked: languageRows.preferences.language = modelData.key
                    }
                }
            }
        }
    }

    SettingsSection {
        id: inactivitySection
        key: "inactivity"
        title: qsTr("Inactivity")
        description: qsTr("Stop a running timer when you step away.")
        icon: "moon"
        content: Component {
            ColumnLayout {
                id: inactivityRows

                readonly property AppPreferences preferences: root.kemaiContext.preferences

                spacing: 0

                SettingsRow {
                    Layout.fillWidth: true
                    title: qsTr("Stop the timer when idle")
                    description: qsTr("No keyboard or mouse activity for the chosen time. The entry ends when activity stopped.")
                    unavailableReason: root.presence.idleSupported ? "" : qsTr("This desktop session doesn't report idle time.")
                    control: SettingsToggle {
                        objectName: "stopOnIdleToggle"
                        checked: inactivityRows.preferences.stopOnIdle
                        onToggled: inactivityRows.preferences.stopOnIdle = checked
                    }

                    RowLayout {
                        Layout.topMargin: 10
                        spacing: 10
                        enabled: root.presence.idleSupported

                        Text {
                            //: Followed by a number field then "minutes": stop the timer after 10 minutes
                            text: qsTr("After")
                            color: root.presence.idleSupported ? Theme.colorTextPrimary : Theme.colorTextDim
                            font.pixelSize: Theme.fontSizeMedium
                        }

                        SettingsStepper {
                            objectName: "idleMinutesStepper"
                            from: AppPreferences.MinIdleMinutes
                            to: AppPreferences.MaxIdleMinutes
                            value: inactivityRows.preferences.idleMinutes
                            onEdited: minutes => inactivityRows.preferences.idleMinutes = minutes
                        }

                        Text {
                            //: After a number field: stop the timer after 10 minutes
                            text: qsTr("minutes")
                            color: root.presence.idleSupported ? Theme.colorTextPrimary : Theme.colorTextDim
                            font.pixelSize: Theme.fontSizeMedium
                        }

                        Text {
                            text: AppPreferences.MinIdleMinutes + " – " + AppPreferences.MaxIdleMinutes
                            color: Theme.colorTextDim
                            font.pixelSize: Theme.fontSizeXSmall
                            font.features: Theme.fontFeaturesTabular
                        }
                    }
                }

                SettingsRow {
                    Layout.fillWidth: true
                    last: true
                    title: qsTr("Stop the timer when the session is locked")
                    description: qsTr("The entry ends at the moment the screen was locked.")
                    unavailableReason: root.presence.lockSupported ? "" : qsTr("This desktop session doesn't report screen locking.")
                    control: SettingsToggle {
                        objectName: "stopOnLockToggle"
                        checked: inactivityRows.preferences.stopOnLock
                        onToggled: inactivityRows.preferences.stopOnLock = checked
                    }
                }
            }
        }
    }

    readonly property bool hasSections: root.sections.length > 0

    // Last section opened in this run
    property string _currentKey: ""
    readonly property int _currentIndex: Math.max(0, root._indexOf(root._currentKey))
    readonly property SettingsSection _current: root.hasSections ? root.sections[root._currentIndex] : null

    function _indexOf(key) {
        for (let i = 0; i < root.sections.length; ++i) {
            if (root.sections[i].key === key)
                return i
        }
        return -1
    }

    parent: Overlay.overlay
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    width: parent ? Math.min(660, parent.width - 40) : 660
    height: parent ? Math.min(500, parent.height - 40) : 500
    x: parent ? (parent.width - width) / 2 : 0
    y: parent ? (parent.height - height) / 2 : 0
    padding: 0

    onOpened: navList.forceActiveFocus()

    Overlay.modal: Rectangle {
        color: Theme.colorBackdrop
    }

    background: Rectangle {
        color: Theme.colorBackground
        border.color: Theme.colorBorderSubtle
        border.width: 1
        radius: Theme.radiusDialog
    }

    contentItem: ColumnLayout {
        spacing: 0

        // -- Header
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 18
            Layout.rightMargin: 18
            Layout.topMargin: 13
            Layout.bottomMargin: 13
            spacing: 10

            Icon {
                name: "settings"
                size: 16
                color: Theme.colorTextSecondary
            }

            Text {
                Layout.fillWidth: true
                text: qsTr("Settings")
                color: Theme.colorTextPrimary
                font.pixelSize: Theme.fontSizeNormal
                font.weight: Font.DemiBold
            }

            Icon {
                objectName: "settingsCloseButton"
                name: "x"
                size: 16
                color: Theme.colorTextSecondary

                TapHandler {

                    gesturePolicy: TapHandler.ReleaseWithinBounds
                    onTapped: root.close()
                }

                HoverHandler {
                    cursorShape: Qt.PointingHandCursor
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Theme.colorDivider
        }

        // -- Settings file unreadable: nothing is written
        Rectangle {
            objectName: "sessionOnlyNotice"
            visible: !root.kemaiContext.settingsPersistent
            Layout.fillWidth: true
            Layout.preferredHeight: noticeRow.implicitHeight + 20
            color: Theme.colorWarningSoft

            RowLayout {
                id: noticeRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 18
                anchors.rightMargin: 18
                spacing: 10

                Icon {
                    Layout.alignment: Qt.AlignTop
                    Layout.topMargin: 1
                    name: "circle-alert"
                    size: 15
                    color: Theme.colorWarning
                }

                Text {
                    Layout.fillWidth: true
                    textFormat: Text.StyledText
                    text: "<b>" + qsTr("Changes are kept for this session only.") + "</b> <font color=\"" + Theme.colorTextSecondary + "\">" + qsTr("Kemai couldn't read its settings file, so it won't overwrite it.") + "</font>"
                    color: Theme.colorTextPrimary
                    font.pixelSize: Theme.fontSizeSmall
                    // 12 px at 1.45
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 17
                    wrapMode: Text.Wrap
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: Theme.colorWarningLine
            }
        }

        // -- Navigation | content
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            Rectangle {
                Layout.preferredWidth: 170
                Layout.fillHeight: true
                color: Theme.colorBackgroundDark
                // Square under the dialog's rounded bottom-left corner: clipped by a radius on the outer corner only
                bottomLeftRadius: Theme.radiusDialog

                ListView {
                    id: navList
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 2
                    interactive: false
                    keyNavigationEnabled: true
                    currentIndex: root._currentIndex
                    model: root.sections
                    // Tab goes on to the content
                    activeFocusOnTab: true

                    onCurrentIndexChanged: {
                        if (navList.currentIndex >= 0 && navList.currentIndex < root.sections.length)
                            root._currentKey = root.sections[navList.currentIndex].key
                    }

                    delegate: AbstractButton {
                        id: navItem

                        required property SettingsSection modelData
                        required property int index

                        readonly property bool active: navItem.index === root._currentIndex

                        width: ListView.view.width
                        implicitHeight: 34
                        focusPolicy: Qt.NoFocus
                        onClicked: root._currentKey = navItem.modelData.key

                        HoverHandler {
                            cursorShape: Qt.PointingHandCursor
                        }

                        background: Rectangle {
                            radius: Theme.radiusMedium
                            color: navItem.active ? Theme.colorSurface : "transparent"

                            // Accent bar at the column's left edge
                            Rectangle {
                                visible: navItem.active
                                x: -8
                                y: 8
                                width: 2
                                height: parent.height - 16
                                radius: 1
                                color: Theme.colorAccentGreen
                            }
                        }

                        contentItem: RowLayout {
                            spacing: 10

                            Icon {
                                Layout.leftMargin: 10
                                name: navItem.modelData.icon
                                size: 15
                                color: navItem.active ? Theme.colorAccentGreen : Theme.colorTextSecondary
                            }

                            Text {
                                Layout.fillWidth: true
                                text: navItem.modelData.navLabel !== "" ? navItem.modelData.navLabel : navItem.modelData.title
                                color: navItem.active ? Theme.colorTextPrimary : Theme.colorTextSecondary
                                font.pixelSize: Theme.fontSizeMedium
                                font.weight: navItem.active ? Font.Medium : Font.Normal
                                elide: Text.ElideRight
                            }
                        }
                    }
                }

                Rectangle {
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.right: parent.right
                    width: 1
                    color: Theme.colorDivider
                }
            }

            Flickable {
                id: contentFlick
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: width
                contentHeight: contentColumn.implicitHeight + 36
                boundsBehavior: Flickable.StopAtBounds

                WheelScroller {
                    flickable: contentFlick
                }

                ScrollBar.vertical: ScrollBar {}

                ColumnLayout {
                    id: contentColumn
                    x: 22
                    y: 18
                    width: contentFlick.width - 44
                    spacing: 0

                    Text {
                        Layout.fillWidth: true
                        text: root._current ? root._current.title : ""
                        color: Theme.colorTextPrimary
                        font.pixelSize: Theme.fontSizeTitle
                        font.weight: Font.DemiBold
                    }

                    Text {
                        visible: text !== ""
                        Layout.fillWidth: true
                        Layout.topMargin: 3
                        Layout.bottomMargin: 4
                        text: root._current ? root._current.description : ""
                        color: Theme.colorTextSecondary
                        font.pixelSize: Theme.fontSizeSmall
                        wrapMode: Text.Wrap
                    }

                    Loader {
                        Layout.fillWidth: true
                        sourceComponent: root._current ? root._current.content : null
                        onLoaded: contentFlick.contentY = 0
                    }
                }
            }
        }
    }
}
