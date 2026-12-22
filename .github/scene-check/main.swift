import Foundation
import simd

func record(_ group: String, _ values: [Float]) {
    print(group, values.map { String($0) }.joined(separator: " "))
}

func components(_ v: SIMD4<Float>) -> [Float] {
    [v.x, v.y, v.z, v.w]
}

func components(_ v: SIMD2<Float>) -> [Float] {
    [v.x, v.y]
}

for i in -1...1440 {
    let time = Float(i) / 240
    let l = DiamondLightAnimation.state(time: time)
    let beams = [l.crown, l.pavilion, l.sweep, l.crownSweep, l.rightCrownSweep, l.leftCrownSweep, l.pavilionSweep, l.rightPavilionSweep, l.leftPavilionSweep]
    record("light", beams.flatMap { components($0) })
    for look in [DiamondStyle.Appearance.blue, .white, .cool] {
        let s = DiamondSparkleAnimation.state(time: time, appearance: look)
        record("sparkle", components(s.shape) + [s.haloScale])
        for streak in DiamondReferenceHighlights.streaks(at: time, appearance: look) {
            record("streak", components(streak.center) + components(streak.axisX) + components(streak.axisY) + [streak.opacity])
        }
    }
    var pulse = DiamondSparkleAnimation.RotationPulse()
    pulse.advance(rotation: 0, dt: max(0, time))
    record("pulse", components(pulse.state.shape) + [pulse.state.haloScale])
}

for mode in [DiamondStyle.AnimationMode.continuous, .entrance, .reference] {
    for look in [DiamondStyle.Appearance.blue, .white, .cool] {
        var motion = DiamondMotion()
        for i in 0...720 {
            let time = Float(i) / 120
            if i == 30 { motion.begin(at: Double(time)) }
            if (31...60).contains(i) { motion.drag(dx: 2, dy: -1, scale: 1, at: Double(time)) }
            if i == 61 { motion.end(at: Double(time)) }
            if i == 340 { _ = motion.tap(direction: -1, speed: 0.6, mode: mode, time: time, appearance: look) }
            motion.step(dt: 1 / 120, speed: i < 480 ? 0.6 : -0.5, reduceMotion: (245...288).contains(i), mode: mode, time: time, appearance: look)
            record("motion", [motion.pitch, motion.renderedYaw, motion.zoom])
        }
    }
}

for pitch in [DiamondMotion.referencePitch, 0, -0.15, 0.03, -1.1, 1.1] {
    for i in -720...720 {
        let yaw = Float(i) * .pi / 720
        let rx = simd_quatf(angle: pitch, axis: SIMD3<Float>(1, 0, 0))
        let ry = simd_quatf(angle: yaw, axis: SIMD3<Float>(0, 1, 0))
        let model = simd_float4x4(rx * ry)
        for speed: Float in [0, -1.25, 4, 8] {
            for trigger in [false, true] {
                #if LEGACY
                let p = DiamondSparkleAnimation.mainPlacement(model: model, angularSpeed: speed, rotationTriggered: trigger)
                #else
                let p = DiamondSparkleAnimation.mainPlacement(xAxis: model.columns.0, zAxis: model.columns.2, angularSpeed: speed, rotationTriggered: trigger)
                #endif
                record("face", [p.faceRotation])
                record("visibility", [p.visibility])
            }
        }
    }
}
