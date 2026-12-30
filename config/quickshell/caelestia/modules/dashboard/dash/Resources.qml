pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.I18n
import Caelestia.Scheme
import Caelestia.Services
import qs.components
import qs.components.controls

Item {
    id: root

    // Ring currently under the cursor; drives the detail card.
    property Resource hovered: null

    function formatTemp(celsius: real): string {
        if (isNaN(celsius) || celsius <= 0)
            return qsTr("n/a");
        const f = GlobalConfig.services.useFahrenheitPerformance;
        return `${Math.round(f ? celsius * 1.8 + 32 : celsius)}°${f ? "F" : "C"}`;
    }

    function formatPerc(value: real): string {
        return isNaN(value) ? "...%" : `${Math.round(value * 100)}%`;
    }

    anchors.top: parent.top
    anchors.bottom: parent.bottom

    implicitWidth: layout.implicitWidth + layout.anchors.margins * 2

    ServiceRef {
        service: Cpu
    }

    ServiceRef {
        service: Gpu
    }

    ServiceRef {
        service: Memory
    }

    ServiceRef {
        service: Storage
    }

    ColumnLayout {
        id: layout

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.medium

        Resource {
            icon: "memory"
            title: qsTr("CPU")
            value: Cpu.percentage
            details: [Cpu.name, qsTr("Usage: %1").arg(root.formatPerc(Cpu.percentage)), qsTr("Temperature: %1").arg(root.formatTemp(Cpu.temperature))]
        }

        Resource {
            visible: Gpu.type !== Gpu.None
            icon: "desktop_windows"
            title: qsTr("GPU")
            value: Gpu.percentage
            fgColour: Colours.palette.error
            details: [Gpu.name, qsTr("Usage: %1").arg(root.formatPerc(Gpu.percentage)), qsTr("Temperature: %1").arg(root.formatTemp(Gpu.temperature))]
        }

        Resource {
            icon: "memory_alt"
            title: qsTr("Memory")
            value: Memory.percentage
            fgColour: Colours.palette.tertiary
            details: [Units.formatKibUsage(Memory.used, Memory.total), qsTr("Usage: %1").arg(root.formatPerc(Memory.percentage))]
        }

        Resource {
            icon: "hard_disk"
            title: qsTr("Storage")
            value: Storage.percentage
            fgColour: Colours.palette.secondary
            details: Storage.primaryDisk ? [Storage.primaryDisk.mount, Units.formatKibUsage(Storage.primaryDisk.used, Storage.primaryDisk.total), qsTr("Usage: %1").arg(root.formatPerc(Storage.percentage))] : [qsTr("No disks detected")]
        }
    }

    // Detail card, shown to the left of the ring being hovered (over the calendar).
    StyledRect {
        id: info

        readonly property Resource target: root.hovered

        z: 10
        x: -width - Tokens.spacing.medium
        y: {
            if (!target)
                return 0;
            const centre = target.y + layout.y + target.height / 2;
            return Math.max(0, Math.min(root.height - height, centre - height / 2));
        }

        implicitWidth: infoLayout.implicitWidth + Tokens.padding.large * 2
        implicitHeight: infoLayout.implicitHeight + Tokens.padding.medium * 2

        radius: Tokens.rounding.large
        color: Colours.palette.surfaceContainerHighest
        border.width: 1
        border.color: Colours.palette.outlineVariant

        opacity: target ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            Anim {}
        }

        Behavior on y {
            Anim {}
        }

        ColumnLayout {
            id: infoLayout

            anchors.centerIn: parent
            spacing: Tokens.spacing.extraSmall

            RowLayout {
                spacing: Tokens.spacing.small

                MaterialIcon {
                    text: info.target?.icon ?? ""
                    color: info.target?.fgColour ?? Colours.palette.primary
                    font: Tokens.font.icon.medium
                }

                StyledText {
                    text: info.target?.title ?? ""
                    color: info.target?.fgColour ?? Colours.palette.primary
                    font: Tokens.font.title.small
                }

                StyledText {
                    Layout.leftMargin: Tokens.spacing.small
                    text: root.formatPerc(info.target?.value ?? NaN)
                    color: Colours.palette.onSurface
                    font: Tokens.font.title.small
                }
            }

            Repeater {
                model: info.target?.details ?? []

                StyledText {
                    required property string modelData

                    Layout.maximumWidth: 260
                    visible: modelData !== ""
                    text: modelData
                    color: Colours.palette.onSurfaceVariant
                    font: Tokens.font.body.small
                    elide: Text.ElideRight
                }
            }
        }
    }

    component Resource: CircularProgress {
        id: res

        required property string icon
        required property string title
        property list<string> details

        Layout.fillHeight: true
        // Equal share of the column regardless of implicit size, so a ring that
        // becomes visible later (GPU is detected asynchronously in 2.7) still gets
        // its slot instead of staying collapsed at height 0.
        Layout.preferredHeight: 1
        implicitSize: height
        strokeWidth: Tokens.sizes.dashboard.resourceProgressThickness

        Behavior on clampedVal {
            Anim {}
        }

        HoverHandler {
            onHoveredChanged: {
                if (hovered)
                    root.hovered = res;
                else if (root.hovered === res)
                    root.hovered = null;
            }
        }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 0

            MaterialIcon {
                Layout.alignment: Qt.AlignHCenter
                text: res.icon
                font: Tokens.font.icon.medium
                color: res.fgColour
            }

            StyledText {
                Layout.alignment: Qt.AlignHCenter
                text: root.formatPerc(res.value)
                font: Tokens.font.label.small
                color: Colours.palette.onSurface
            }
        }
    }
}
