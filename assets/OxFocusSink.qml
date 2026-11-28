import bb.cascades 1.4

// Invisible 1-pixel trackpad focus target (idea from Zalo10's FocusSink.qml): Cascades puts the
// trackpad highlight on the first focusable control when a page opens, which looks odd on a
// header button. This takes that initial focus and draws no highlight; the first trackpad move
// sends focus to the nearest real control.
Container {
    preferredWidth: 1
    preferredHeight: 1
    locallyFocused: true
    navigation.focusPolicy: NavigationFocusPolicy.Focusable
    navigation.defaultHighlightEnabled: false
}
