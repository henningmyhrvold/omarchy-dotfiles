import QtQuick
import QtQuick.Shapes

// Drop-in replacement for Omarchy's boot splash logo (default/splash/ui/Logo.qml):
// the Arch Linux mark (/usr/share/pixmaps/archlinux-logo.svg, filesystem package)
// instead of the Omarchy wordmark. Same interface as the stock file (width,
// height, color) and the same five horizontal accent bands, so it follows the
// theme like the original. Installed by scripts/omarchy-mods-branding.sh.
Item {
  id: logo

  property color color

  width: 810
  height: 190

  // The mark spans 12..244 of its 256-unit viewBox on both axes.
  readonly property real markOrigin: 12.08
  readonly property real markSize: 231.84
  readonly property real markScale: height / markSize
  readonly property string markPath: "m127.98 12.07c-10.316 25.309-16.543 41.855-28.031 66.41 7.043 7.4609 15.691 16.156 29.734 25.977-15.098-6.207-25.395-12.445-33.094-18.918-14.703 30.68-37.742 74.391-84.492 158.39 36.746-21.219 65.23-34.293 91.773-39.289-1.1406-4.8945-1.7852-10.195-1.7422-15.734l0.042969-1.1719c0.58203-23.551 12.828-41.645 27.336-40.418 14.508 1.2266 25.781 21.316 25.199 44.867-0.10938 4.4219-0.60938 8.6914-1.4805 12.641 26.258 5.1328 54.438 18.18 90.684 39.105-7.1484-13.156-13.527-25.016-19.621-36.316-9.5938-7.4336-19.605-17.117-40.023-27.594 14.035 3.6406 24.082 7.8516 31.914 12.555-61.941-115.32-66.957-130.66-88.199-180.5z"

  // Same five-step lightness and saturation curve as the stock logo,
  // over 19 rows of the logo's height.
  readonly property var bands: {
    const h = color.hslHue < 0 ? 0 : color.hslHue
    const l = color.hslLightness
    const s = color.hslSaturation
    const mid = Math.max(0.45, Math.min(0.72, l))
    return [
      { start: 0, end: 5, color: Qt.hsla(h, s, Math.min(0.92, mid + (1 - mid) * 0.62), 1) },
      { start: 5, end: 7, color: Qt.hsla(h, s, Math.min(0.84, mid + (1 - mid) * 0.30), 1) },
      { start: 7, end: 11, color: Qt.hsla(h, s, mid, 1) },
      { start: 11, end: 14, color: Qt.hsla(h, s * 0.65, Math.max(0.28, mid * 0.66), 1) },
      { start: 14, end: 19, color: Qt.hsla(h, s * 0.50, Math.max(0.18, mid * 0.38), 1) }
    ]
  }

  Repeater {
    model: logo.bands

    Item {
      required property var modelData

      x: 0
      y: logo.height * modelData.start / 19
      width: logo.width
      height: logo.height * modelData.end / 19 - y
      clip: true

      Shape {
        x: (logo.width - logo.height) / 2 - logo.markOrigin * logo.markScale
        y: -parent.y - logo.markOrigin * logo.markScale
        width: logo.width
        height: logo.height

        ShapePath {
          fillColor: modelData.color
          strokeColor: "transparent"
          fillRule: ShapePath.OddEvenFill
          scale: Qt.size(logo.markScale, logo.markScale)

          PathSvg {
            path: logo.markPath
          }
        }
      }
    }
  }
}
