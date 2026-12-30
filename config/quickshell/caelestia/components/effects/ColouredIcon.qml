pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Widgets
import Caelestia.Multimedia

IconImage {
    id: root

    required property color colour

    asynchronous: true

    layer.enabled: true
    layer.effect: Colouriser {
        sourceColor: analyser.dominantColour
        colorizationColor: root.colour

        VisualAnalyser {
            id: analyser

            // Local fix: wait for the async IconImage load to finish. Analysing an
            // image://icon/ source while IconImage is still loading it on another
            // thread races inside QIcon and segfaults quickshell (caelestia 2.7.0).
            source: root.status === Image.Ready ? root.source : ""
        }
    }
}
