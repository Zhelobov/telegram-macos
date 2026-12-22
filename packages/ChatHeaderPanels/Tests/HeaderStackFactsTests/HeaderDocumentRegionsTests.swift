import LoomGeometry
import HeaderStackFacts
import XCTest

final class HeaderDocumentRegionsTests: XCTestCase {
    private let frame = CGRect(x: 8, y: 17, width: 400, height: 62)

    func testStackChecksSignedHeightBeforeTranslation() {
        let slot = HeaderStackSlot(key: "p", kind: "pinned", height: 32)
        func stack(_ height: CGFloat) -> CGRect? {
            let bounds = HeaderStackBounds(CGRect(x: 13, y: 70, width: 380, height: height))
            return HeaderStackFacts(slots: [slot], bounds: bounds).visibleBounds?.rect(relativeTo: frame.origin)
        }
        XCTAssertNil(stack(-32))
        XCTAssertNil(stack(0))
        XCTAssertEqual(stack(32), CGRect(x: 5, y: 53, width: 380, height: 32))
    }

    func testPopupClipsInDocumentCoordinatesWithoutDroppingSlots() {
        var regions = HeaderDocumentRegions()
        let button = CGRect(x: 4, y: 10, width: 32, height: 40)
        let menu = CGRect(x: 350, y: 10, width: 40, height: 40)
        regions.bar = [button, menu]
        regions.inline = CGRect(x: 40, y: 12, width: 128, height: 32)
        let stack = CGRect(x: 0, y: 62, width: 400, height: 36)
        regions.stack = stack
        regions.selection = CGRect(x: 160, y: 32, width: 240, height: 40)
        let viewport = CGRect(x: 28, y: 33, width: 240, height: 64)
        let clipped = regions.rects(in: frame, viewport: viewport)
        XCTAssertEqual(clipped, [
            CGRect(x: 20, y: 16, width: 16, height: 34), .null,
            CGRect(x: 40, y: 16, width: 128, height: 28),
            CGRect(x: 20, y: 62, width: 240, height: 18),
            CGRect(x: 160, y: 32, width: 100, height: 40)
        ])
        XCTAssertEqual(HeaderDocumentRegions.visibleBar(in: frame, viewport: viewport), CGRect(x: 20, y: 16, width: 240, height: 46))
        regions.inline = nil
        regions.selection = nil
        XCTAssertEqual(regions.rects(in: frame, viewport: nil), [button, menu, stack])
        XCTAssertEqual(HeaderDocumentRegions.visibleBar(in: frame, viewport: nil), CGRect(origin: .zero, size: frame.size))
    }
}
