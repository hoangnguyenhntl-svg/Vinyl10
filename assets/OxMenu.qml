import bb.cascades 1.3

// Drop-down menu card for the header buttons (≡ on Home, ⋮ on Now Playing).
// items: [{icon, text, key}] ; key "" = disabled entry (feature not built yet).
Container {
    id: mn
    property variant items: []
    property int itemH: 66
    signal picked(string key)

    topPadding: 64
    rightPadding: 12
    leftPadding: 12
    preferredWidth: 400

    onItemsChanged: {
        model.clear();
        model.append(mn.items);
    }
    onCreationCompleted: {
        model.clear();
        model.append(mn.items);
    }

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        layout: DockLayout {}
        ImageView {
            imageSource: "asset:///images/onyx/card_sel.amd"
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
        }
        ListView {
            horizontalAlignment: HorizontalAlignment.Fill
            preferredHeight: mn.items.length * mn.itemH + 16
            topPadding: 8
            bottomPadding: 8
            scrollIndicatorMode: ScrollIndicatorMode.None
            dataModel: ArrayDataModel {
                id: model
            }
            listItemComponents: [
                ListItemComponent {
                    Container {
                        id: it
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredHeight: 66
                        leftPadding: 18
                        rightPadding: 18
                        background: it.ListItem.active && ListItemData.key != "" ? Color.create("#3B2A6B") : Color.Transparent
                        opacity: ListItemData.key != "" ? 1.0 : 0.4
                        layout: StackLayout {
                            orientation: LayoutOrientation.LeftToRight
                        }
                        ImageView {
                            imageSource: ListItemData.icon
                            filterColor: Color.create("#C084FC")
                            preferredWidth: 34
                            preferredHeight: 34
                            verticalAlignment: VerticalAlignment.Center
                        }
                        Label {
                            text: ListItemData.text
                            leftMargin: 16
                            verticalAlignment: VerticalAlignment.Center
                            textStyle.color: Color.create("#F5F2FF")
                            textStyle.fontSize: FontSize.PointValue
                            textStyle.fontSizeValue: 6.5
                        }
                    }
                }
            ]
            onTriggered: {
                var d = model.data(indexPath);
                if (d.key != "") mn.picked(d.key);
            }
        }
    }
}
