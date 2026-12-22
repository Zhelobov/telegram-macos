import LoomGeometry

extension HeaderStackBounds {
    package init(_ rect: CGRect) {
        self.init(x: Double(rect.minX), y: Double(rect.minY), width: Double(rect.width), height: Double(rect.size.height))
    }

    package func rect(relativeTo origin: CGPoint) -> CGRect {
        CGRect(x: x, y: y, width: width, height: height).offsetBy(dx: -origin.x, dy: -origin.y)
    }
}

package struct HeaderDocumentRegions {
    package var bar: [CGRect] = []
    package var stack: CGRect?
    package var inline: CGRect?
    package var selection: CGRect?

    package init() {}

    private static func local(_ viewport: CGRect, in frame: CGRect) -> CGRect {
        viewport.offsetBy(dx: -frame.minX, dy: -frame.minY)
    }

    package static func visibleBar(in frame: CGRect, viewport: CGRect?) -> CGRect {
        let bounds = CGRect(origin: .zero, size: frame.size)
        guard let viewport else { return bounds }
        return bounds.intersection(local(viewport, in: frame))
    }

    package func rects(in frame: CGRect, viewport: CGRect?) -> [CGRect] {
        let rects = bar + [inline, stack, selection].compactMap { $0 }
        guard let viewport else { return rects }
        let clip = Self.local(viewport, in: frame)
        return rects.map { $0.intersection(clip) }
    }
}
