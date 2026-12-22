import XCTest
import SceneKit
@testable import ModelPreviewCore

final class CompareWithAppleSIMD: XCTestCase {
    func testMeshResults() throws {
        var seed = UInt32(1234)
        func next() -> UInt32 {
            seed = seed &* 1664525 &+ 1013904223
            return seed >> 8
        }
        var maximumNormalDifference: Float = 0
        var maximumRelativeRadiusDifference: Float = 0
        var compared = 0
        for i in 1...512 {
            let count = 3 + Int(next() % 125)
            let positions = (0..<(count * 3)).map { _ in
                Float(Int(next() % 2001) - 1000) / (i % 2 == 0 ? 8 : 13)
            }
            var indices = (0..<(count * 6)).map { _ in next() % UInt32(count) }
            if i % 3 == 0 { indices.append(contentsOf: [1, 1, 1, 2, 1, 0]) }
            let mesh = ModelPreviewPayload.Mesh(positions: positions, normals: [], texcoords: [], indices: indices, material: -1)
            let payload = ModelPreviewPayload(meshes: [mesh], materials: [], textures: [])
            let old = try XCTUnwrap(OldModelPreviewStatistics(payload: payload))
            let new = try XCTUnwrap(ModelPreviewStatistics(payload: payload))
            XCTAssertEqual(old.boundsMin, new.boundsMin)
            XCTAssertEqual(old.boundsMax, new.boundsMax)
            XCTAssertEqual(old.center, new.center)
            XCTAssertEqual(old.meshCount, new.meshCount)
            XCTAssertEqual(old.vertexCount, new.vertexCount)
            XCTAssertEqual(old.triangleCount, new.triangleCount)
            maximumRelativeRadiusDifference = max(maximumRelativeRadiusDifference, abs(old.radius - new.radius) / max(1, old.radius))
            let a = OldModelPreviewModel.computeNormals(positions: positions, indices: indices)
            let b = ModelPreviewGeometry.computeNormals(positions: positions, indices: indices)
            XCTAssertEqual(a.count, b.count)
            for (p, q) in zip(a, b) {
                guard p.isFinite && q.isFinite else { XCTFail("nonfinite normal"); return }
                maximumNormalDifference = max(maximumNormalDifference, abs(p - q))
                compared += 1
            }
        }
        print("meshes 512, normal components", compared, "maximum absolute error", maximumNormalDifference, "maximum relative radius error", maximumRelativeRadiusDifference)
        XCTAssertLessThanOrEqual(maximumNormalDifference, 1e-5)
        XCTAssertLessThanOrEqual(maximumRelativeRadiusDifference, 1e-6)
    }

    func testSceneKitContent() throws {
        let mesh = ModelPreviewPayload.Mesh(positions: [-4,0,1, 0,1,1, 0,0,2, 1,2,3], normals: [], texcoords: [], indices: [0,1,2, 0,2,3], material: -1)
        let payload = ModelPreviewPayload(meshes: [mesh], materials: [], textures: [])
        let a = try OldModelPreviewModel(payload: payload)
        let b = try ModelPreviewModel(payload: payload)
        XCTAssertEqual(a.byteCost, b.byteCost)
        let left = try XCTUnwrap(OldModelPreviewStatistics.measure(a.makeContentNode()))
        let right = try XCTUnwrap(ModelPreviewStatistics.measure(b.makeContentNode()))
        XCTAssertEqual(left.boundsMin, right.boundsMin)
        XCTAssertEqual(left.boundsMax, right.boundsMax)
        XCTAssertEqual(left.center, right.center)
        XCTAssertEqual(left.radius, right.radius, accuracy: 1e-6)
        var sizes = [Int]()
        b.makeContentNode().enumerateHierarchy { node, _ in
            if let source = node.geometry?.sources(for: .normal).first { sizes.append(source.vectorCount) }
        }
        XCTAssertEqual(sizes, [4])
    }
}
