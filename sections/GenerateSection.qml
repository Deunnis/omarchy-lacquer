import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../ui"
import "../Contrast.js" as Contrast

// A theme generated from a wallpaper by aether, and aether's saved blueprints.
Item {
  id: section

  required property var app

  // Whether the theme this palette would make is one you can read. A wallpaper
  // can hand back a set of colours that looks lovely in a row of swatches and
  // is punishing as an editor, and that is worth knowing before the theme is
  // built rather than after.
  readonly property var reading: section.store && section.store.palette.length >= 8
    ? Contrast.readPalette(section.store.palette) : null

  readonly property var store: app.aether

  function fileUrl(path) { return path ? "file://" + encodeURI(path) : "" }

  onVisibleChanged: if (visible) store.refresh()

  Flickable {
    id: flick
    anchors.fill: parent
    clip: true
    contentWidth: width
    contentHeight: column.implicitHeight
    boundsBehavior: Flickable.StopAtBounds

    Column {
      id: column
      width: flick.width - Style.spacing.xxl
      spacing: Style.spacing.lg

      LqLabel { design: app.design; text: "From a picture"; foreground: section.app.foreground; fontFamily: section.app.fontFamily }

      Row {
        width: parent.width
        spacing: Style.spacing.xxl

        Rectangle {
          id: sourcePreview
          width: Style.space(260)
          height: Math.round(width * 9 / 16)
          radius: (app.design.cardRadius * 0.75)
          color: section.app.background
          clip: true
          border.width: 1
          border.color: Qt.rgba(section.app.foreground.r, section.app.foreground.g, section.app.foreground.b, 0.3)

          Image {
            anchors.fill: parent
            anchors.margins: 1
            source: section.fileUrl(section.store.source)
            sourceSize.width: 520
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
          }

          // The preview itself opens the picker.
          Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: previewHint.implicitHeight + Style.spacing.md * 2
            color: Qt.rgba(0, 0, 0, previewMouse.containsMouse ? 0.62 : 0.42)
            Text {
              id: previewHint
              anchors.centerIn: parent
              text: "󰸉  Choose wallpaper…"
              color: "#ffffff"
              font.family: section.app.fontFamily
              font.pixelSize: Style.font.caption
            }
          }

          MouseArea {
            id: previewMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: section.store.pick("wallpapers")
          }
        }

        Column {
          width: parent.width - sourcePreview.width - Style.spacing.xxl
          spacing: Style.spacing.lg

          Text {
            width: parent.width
            elide: Text.ElideMiddle
            text: section.store.source || "No wallpaper chosen"
            color: Qt.darker(section.app.foreground, 1.5)
            font.family: section.app.fontFamily
            font.pixelSize: Style.font.caption
          }

          LqTabs {
            design: app.design
            style: "chips"
            options: [{ value: "dark", label: "Dark" }, { value: "light", label: "Light" }]
            value: section.store.light ? "light" : "dark"
            foreground: section.app.foreground
            accent: section.app.accent
            fontFamily: section.app.fontFamily
            focusable: false
            onChanged: function(v) { section.store.setLight(v === "light") }
          }

          // The palette aether would build, read without applying anything.
          Flow {
            width: parent.width
            spacing: 3
            Repeater {
              model: section.store.palette
              Rectangle {
                required property var modelData
                width: Style.space(26)
                height: Style.space(26)
                radius: Math.min((app.design.cardRadius * 0.75), 4)
                color: modelData
                border.width: 1
                border.color: Qt.rgba(0, 0, 0, 0.15)
              }
            }
          }

          Text {
            text: section.store.extracting ? "Reading the palette…"
              : section.store.paletteError !== "" ? section.store.paletteError
              : section.store.palette.length + " colours"
            color: section.store.paletteError !== "" ? Commons.Color.urgent : Qt.darker(section.app.foreground, 1.6)
            font.family: section.app.fontFamily
            font.pixelSize: Style.font.caption
          }

          Row {
            visible: !!section.reading && !section.store.extracting
            spacing: 8

            Rectangle {
              anchors.verticalCenter: parent.verticalCenter
              width: Style.space(30)
              height: Style.space(18)
              radius: Math.min((app.design.cardRadius * 0.75), 3)
              color: section.reading ? section.reading.background : "transparent"
              border.width: 1
              border.color: app.design.rule
              Text {
                anchors.centerIn: parent
                text: "Aa"
                color: section.reading ? section.reading.foreground : "transparent"
                font.family: section.app.fontFamily
                font.pixelSize: Style.font.caption
              }
            }

            Text {
              anchors.verticalCenter: parent.verticalCenter
              readonly property var r: section.reading
              text: !r ? "" : "Text on the background: " + r.main.toFixed(1) + " to 1 — " + r.word
                + (r.weak > 0 ? "  ·  " + r.weak + " of the six colours " + (r.weak === 1 ? "is" : "are") + " hard to read on it" : "")
              color: !r ? "transparent"
                : (r.main < 4.5 || r.weak > 2) ? Commons.Color.urgent
                : r.main < 7 ? Qt.darker(section.app.foreground, 1.3)
                : Qt.darker(section.app.foreground, 1.6)
              font.family: section.app.fontFamily
              font.pixelSize: Style.font.caption
              wrapMode: Text.WordWrap
            }
          }
        }
      }

      LqLabel { design: app.design; text: "This theme's wallpapers"; foreground: section.app.foreground; fontFamily: section.app.fontFamily }

      ListView {
        id: walls
        width: parent.width
        height: Style.space(78)
        orientation: ListView.Horizontal
        spacing: Style.spacing.md
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: section.app.theme.wallpapers

        delegate: Rectangle {
          id: wall
          required property var modelData
          height: walls.height
          width: Math.round(height * 16 / 9)
          radius: (app.design.cardRadius * 0.75)
          color: section.app.background
          border.width: modelData.path === section.store.source ? Math.max(2, Style.space(2)) : 0
          border.color: section.app.accent
          clip: true

          Image {
            anchors.fill: parent
            anchors.margins: wall.border.width
            source: section.fileUrl(wall.modelData.path)
            sourceSize.width: 280
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
          }

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: section.store.setSource(wall.modelData.path)
          }
        }
      }

      Row {
        spacing: Style.spacing.md
        LqButton {
          design: app.design
          text: "All wallpapers…"
          iconText: "󰸉"
          tooltipText: "Every installed theme's wallpapers  ·  w"
          bordered: true
          foreground: section.app.foreground
          accent: section.app.accent
          fontFamily: section.app.fontFamily
          onClicked: section.store.pick("wallpapers")
        }
        LqButton {
          design: app.design
          text: "Other image…"
          iconText: "󰉋"
          tooltipText: "Any image on your computer  ·  f"
          bordered: true
          foreground: section.app.foreground
          accent: section.app.accent
          fontFamily: section.app.fontFamily
          onClicked: section.store.pick("file")
        }
        Text {
          anchors.verticalCenter: parent.verticalCenter
          text: "Lacquer closes while you pick, and comes back here."
          color: Qt.darker(section.app.foreground, 1.6)
          font.family: section.app.fontFamily
          font.pixelSize: Style.font.caption
        }
      }

      PanelSeparator { foreground: section.app.foreground; width: parent.width }

      LqLabel { design: app.design; text: "Also colour these code editors"; foreground: section.app.foreground; fontFamily: section.app.fontFamily }

      Row {
        spacing: Style.spacing.xxl
        Repeater {
          model: [{ key: "zed", label: "Zed" }, { key: "vscode", label: "VS Code" }, { key: "neovim", label: "Neovim" }]
          Row {
            required property var modelData
            spacing: Style.spacing.md
            LqSwitch {
              design: app.design
              anchors.verticalCenter: parent.verticalCenter
              foreground: section.app.foreground
              accent: section.app.accent
              checked: modelData.key === "zed" ? section.store.includeZed
                : modelData.key === "vscode" ? section.store.includeVscode : section.store.includeNeovim
              onToggled: {
                if (modelData.key === "zed") section.store.includeZed = !section.store.includeZed
                else if (modelData.key === "vscode") section.store.includeVscode = !section.store.includeVscode
                else section.store.includeNeovim = !section.store.includeNeovim
              }
            }
            Text { anchors.verticalCenter: parent.verticalCenter; text: modelData.label; color: section.app.foreground; font.family: section.app.fontFamily; font.pixelSize: Style.font.body }
          }
        }
      }

      BorderSurface {
        width: parent.width
        height: generateRow.implicitHeight + Style.spacing.xxl
        radius: (app.design.cardRadius * 0.75)
        color: section.app.confirmGenerate ? Style.selectedFillFor(Commons.Color.urgent, Commons.Color.urgent) : "transparent"
        borderSpec: Border.controlSpec("normal", section.app.foreground, section.app.accent)

        Row {
          id: generateRow
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.margins: Style.spacing.lg
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.spacing.lg

          Text {
            width: parent.width - generateButton.width - (generateCancel.visible ? generateCancel.width + Style.spacing.lg : 0) - Style.spacing.lg
            anchors.verticalCenter: parent.verticalCenter
            wrapMode: Text.WordWrap
            color: section.app.foreground
            font.family: section.app.fontFamily
            font.pixelSize: Style.font.caption
            text: section.store.generating ? "Making your theme…"
              : section.app.confirmGenerate
                ? "This switches your whole desktop to a new theme made from these colours (it is called “aether”, after the tool that makes it) and sets this picture as the wallpaper"
                  + ((section.store.includeZed || section.store.includeVscode || section.store.includeNeovim)
                     ? ", and colours the code editors ticked above to match." : ".")
                : "Makes a theme from these colours and switches to it."
          }

          LqButton {
            design: app.design
            id: generateButton
            anchors.verticalCenter: parent.verticalCenter
            text: section.app.confirmGenerate ? "Yes, generate" : "Generate & apply"
            enabled: !section.store.generating && section.store.source !== "" && section.store.available
            opacity: enabled ? 1 : 0.4
            bordered: true
            selected: section.app.confirmGenerate
            foreground: section.app.foreground
            accent: section.app.accent
            fontFamily: section.app.fontFamily
            onClicked: {
              if (section.app.confirmGenerate) { section.app.confirmGenerate = false; section.store.generate() }
              else section.app.confirmGenerate = true
            }
          }

          LqButton {
            design: app.design
            id: generateCancel
            visible: section.app.confirmGenerate
            anchors.verticalCenter: parent.verticalCenter
            text: "Cancel"
            bordered: true
            foreground: section.app.foreground
            accent: section.app.accent
            fontFamily: section.app.fontFamily
            onClicked: section.app.confirmGenerate = false
          }
        }
      }

      PanelSeparator { foreground: section.app.foreground; width: parent.width }

      Item {
        width: parent.width
        height: bpHeader.implicitHeight
        LqLabel { design: app.design; id: bpHeader; text: "Saved theme designs"; foreground: section.app.foreground; fontFamily: section.app.fontFamily }
        LqButton {
          design: app.design
          anchors.right: parent.right
          anchors.verticalCenter: bpHeader.verticalCenter
          text: "Open the theme maker"
          iconText: "󰏘"
          bordered: true
          foreground: section.app.foreground
          accent: section.app.accent
          fontFamily: section.app.fontFamily
          onClicked: section.store.openAether()
        }
      }

      Text {
        visible: section.store.blueprints.length === 0
        width: parent.width
        wrapMode: Text.WordWrap
        text: "No saved designs yet. Save one in the theme maker and it will show up here, ready to use in one click."
        color: Qt.darker(section.app.foreground, 1.55)
        font.family: section.app.fontFamily
        font.pixelSize: Style.font.caption
      }

      Flow {
        width: parent.width
        spacing: Style.spacing.xs
        Repeater {
          model: section.store.blueprints
          LqButton {
            design: app.design
            required property var modelData
            readonly property string bpName: typeof modelData === "string" ? modelData : String(modelData.name || "")
            text: section.store.applyingBlueprint === bpName ? bpName + "  …" : bpName
            bordered: true
            enabled: !section.store.generating
            foreground: section.app.foreground
            accent: section.app.accent
            fontFamily: section.app.fontFamily
            onClicked: section.store.applyBlueprint(bpName)
          }
        }
      }
    }
  }
}
