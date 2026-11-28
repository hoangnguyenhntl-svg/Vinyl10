import bb.cascades 1.3

// Active Frame with two detail levels, like Weather10 (High = app switcher frame,
// Medium = smaller placements). Loaded at runtime by main.qml; if MultiCover is not available
// on this OS version the load fails and main.qml falls back to OxCoverSingle.qml.
MultiCover {
    id: mc
    onCreationCompleted: {
        add(highCover, CoverDetailLevel.High);
        add(mediumCover, CoverDetailLevel.Medium);
    }
    attachedObjects: [
        SceneCover {
            id: highCover
            content: OxCoverContent {
                compact: false
            }
        },
        SceneCover {
            id: mediumCover
            content: OxCoverContent {
                compact: true
            }
        }
    ]
}
