//
//  HeadingProvider.swift
//  VastuCompass
//

import Foundation
import Combine
import CoreLocation
import CoreMotion

@MainActor
final class HeadingProvider: NSObject, ObservableObject {

    @Published private(set) var heading: Double = 0
    @Published private(set) var rawHeading: Double = 0
    @Published private(set) var isAvailable: Bool = false
    @Published private(set) var authorizationDenied: Bool = false
    @Published private(set) var needsCalibration: Bool = false

    private let locationManager = CLLocationManager()
    private let motionManager = CMMotionManager()
    private let motionQueue: OperationQueue = {
        let q = OperationQueue()
        q.name = "com.vijayesh.VastuCompass.motion"
        q.maxConcurrentOperationCount = 1
        return q
    }()

    private let smoothing: Double = 0.18
    private var hasFirstSample = false

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.headingFilter = kCLHeadingFilterNone
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func start() {
        if locationManager.authorizationStatus == .notDetermined {
            locationManager.requestWhenInUseAuthorization()
        }
        if CLLocationManager.headingAvailable() {
            locationManager.startUpdatingHeading()
        }
        startMotion()
    }

    func stop() {
        locationManager.stopUpdatingHeading()
        if motionManager.isDeviceMotionActive {
            motionManager.stopDeviceMotionUpdates()
        }
    }

    private func startMotion() {
        guard motionManager.isDeviceMotionAvailable else { return }

        let available = CMMotionManager.availableAttitudeReferenceFrames()
        let frame: CMAttitudeReferenceFrame
        if available.contains(.xTrueNorthZVertical) {
            frame = .xTrueNorthZVertical
        } else if available.contains(.xMagneticNorthZVertical) {
            frame = .xMagneticNorthZVertical
        } else {
            return
        }

        motionManager.deviceMotionUpdateInterval = 1.0 / 30.0
        motionManager.showsDeviceMovementDisplay = true
        motionManager.startDeviceMotionUpdates(using: frame, to: motionQueue) { [weak self] motion, _ in
            guard let self, let motion else { return }
            let h = motion.heading
            guard h >= 0 else { return }
            Task { @MainActor in self.ingest(raw: h) }
        }
    }

    private func ingest(raw: Double) {
        isAvailable = true
        rawHeading = raw

        guard hasFirstSample else {
            hasFirstSample = true
            heading = raw
            return
        }

        var delta = raw - heading
        if delta > 180 { delta -= 360 }
        if delta < -180 { delta += 360 }

        guard abs(delta) > 0.08 else { return }

        var next = heading + delta * smoothing
        next = (next.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
        heading = next
    }
}

extension HeadingProvider: CLLocationManagerDelegate {

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        MainActor.assumeIsolated {
            switch manager.authorizationStatus {
            case .denied, .restricted:
                authorizationDenied = true
            case .authorizedWhenInUse, .authorizedAlways:
                authorizationDenied = false
                if CLLocationManager.headingAvailable() {
                    manager.startUpdatingHeading()
                }
            default:
                authorizationDenied = false
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading newHeading: CLHeading) {
        MainActor.assumeIsolated {
            needsCalibration = newHeading.headingAccuracy < 0
            guard !motionManager.isDeviceMotionActive else { return }
            let value = newHeading.trueHeading >= 0 ? newHeading.trueHeading : newHeading.magneticHeading
            guard value >= 0 else { return }
            ingest(raw: value)
        }
    }

    nonisolated func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool {
        true
    }
}
