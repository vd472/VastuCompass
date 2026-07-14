//
//  ContentView.swift
//  VastuCompass
//

import SwiftUI

struct ContentView: View {
    @StateObject private var headingProvider = HeadingProvider()

    @State private var scale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var isLocked = false
    @State private var frozenHeading: Double = 0

    @State private var manualHeading: Double = 0
    @State private var lastManualHeading: Double = 0

    private var displayedHeading: Double {
        if isLocked { return frozenHeading }
        if headingProvider.isAvailable { return headingProvider.heading }
        return manualHeading
    }

    private var cardinalLabel: String {
        let h = ((displayedHeading.truncatingRemainder(dividingBy: 360)) + 360)
            .truncatingRemainder(dividingBy: 360)
        let idx = Int((h / 22.5).rounded()) % 16
        return VastuChart.zones[idx].abbreviation
    }

    var body: some View {
        ZStack {
            Color(white: 0.08).ignoresSafeArea()

            chart

            topPointer

            VStack {
                headingReadout
                Spacer()
                if headingProvider.needsCalibration {
                    calibrationBanner
                }
                if !headingProvider.isAvailable {
                    manualBanner
                }
                controls
            }
            .padding()
        }
        .statusBarHidden()
        .onAppear { headingProvider.start() }
        .onDisappear { headingProvider.stop() }
    }

    private var chart: some View {
        ZoomableContainer(scale: $scale, offset: $offset, minScale: 1, maxScale: 5) { s, o in
            CompassChartView(scale: s, offset: o, rotationDegrees: -displayedHeading)
        }
        .simultaneousGesture(
            headingProvider.isAvailable ? nil :
                RotationGesture()
                    .onChanged { angle in
                        manualHeading = lastManualHeading - angle.degrees
                    }
                    .onEnded { _ in
                        lastManualHeading = manualHeading
                    }
        )
    }

    private var topPointer: some View {
        VStack(spacing: 0) {
            Triangle()
                .fill(Color.red)
                .frame(width: 22, height: 18)
                .shadow(radius: 2)
            Rectangle()
                .fill(Color.red.opacity(0.85))
                .frame(width: 2.5, height: 26)
            Spacer()
        }
        .padding(.top, 8)
        .allowsHitTesting(false)
    }

    private var headingReadout: some View {
        HStack(spacing: 10) {
            Text(cardinalLabel)
                .font(.system(size: 30, weight: .black, design: .rounded))
            Text("\(Int(displayedHeading.rounded()))°")
                .font(.system(size: 24, weight: .semibold, design: .rounded))
                .monospacedDigit()
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 18)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule())
    }

    private var controls: some View {
        HStack(spacing: 14) {
            controlButton(
                title: isLocked ? "Unlock" : "Lock",
                systemImage: isLocked ? "lock.fill" : "lock.open"
            ) {
                if !isLocked { frozenHeading = displayedHeading }
                isLocked.toggle()
            }

            controlButton(title: "Recenter", systemImage: "scope") {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    scale = 1
                    offset = .zero
                }
            }
        }
    }

    private func controlButton(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial, in: Capsule())
        }
    }

    private var calibrationBanner: some View {
        Label("Move your phone in a figure-8 to calibrate the compass",
              systemImage: "figure.walk.motion")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.white)
            .padding(10)
            .background(.orange.opacity(0.85), in: RoundedRectangle(cornerRadius: 12))
            .padding(.bottom, 6)
    }

    private var manualBanner: some View {
        Label("No compass sensor detected — rotate the dial with two fingers",
              systemImage: "hand.draw")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(.white)
            .padding(10)
            .background(.blue.opacity(0.8), in: RoundedRectangle(cornerRadius: 12))
            .padding(.bottom, 6)
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

#Preview {
    ContentView()
}
