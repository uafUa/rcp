// SPDX-License-Identifier: GPL-3.0-only

pragma Singleton

import QtQuick

QtObject {
    readonly property string displayFontFamily:
        Qt.platform.os === "osx" || Qt.platform.os === "ios"
        ? "Palatino"
        : "Palatino Linotype"
}
