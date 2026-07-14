//
//  CompassChartView.swift
//  VastuCompass
//

import SwiftUI
import Foundation

struct CompassChartView: View {
    var scale: CGFloat = 1
    var offset: CGSize = .zero
    var rotationDegrees: Double = 0

    var body: some View {
        Canvas { context, size in
            var ctx = context
            ctx.translateBy(x: size.width / 2 + offset.width,
                            y: size.height / 2 + offset.height)
            ctx.scaleBy(x: scale, y: scale)
            ctx.rotate(by: .degrees(rotationDegrees))
            ctx.translateBy(x: -size.width / 2, y: -size.height / 2)
            Renderer(context: ctx, size: size, scale: scale).draw()
        }
        .background(Color.black.opacity(0.001))
        .clipped()
    }
}

private struct Renderer {
    let context: GraphicsContext
    let size: CGSize
    let scale: CGFloat

    let center: CGPoint
    let radius: CGFloat

    init(context: GraphicsContext, size: CGSize, scale: CGFloat) {
        self.context = context
        self.size = size
        self.scale = scale
        let side = min(size.width, size.height)
        self.center = CGPoint(x: size.width / 2, y: size.height / 2)
        self.radius = side / 2 * 0.98
    }

    private func point(_ angleDeg: Double, _ rFrac: CGFloat) -> CGPoint {
        let a: Double = angleDeg * .pi / 180
        let r = rFrac * radius
        return CGPoint(x: center.x + r * CGFloat(Foundation.sin(a)),
                       y: center.y - r * CGFloat(Foundation.cos(a)))
    }

    private func annularSector(_ rInner: CGFloat, _ rOuter: CGFloat,
                               _ startDeg: Double, _ endDeg: Double) -> Path {
        var p = Path()
        let span = abs(endDeg - startDeg)
        let steps = max(2, Int(span / 1.5))
        for i in 0...steps {
            let a = startDeg + (endDeg - startDeg) * Double(i) / Double(steps)
            let pt = point(a, rOuter)
            if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
        }
        for i in 0...steps {
            let a = endDeg + (startDeg - endDeg) * Double(i) / Double(steps)
            p.addLine(to: point(a, rInner))
        }
        p.closeSubpath()
        return p
    }

    private func ring(_ rInner: CGFloat, _ rOuter: CGFloat) -> Path {
        var p = Path()
        p.addEllipse(in: CGRect(x: center.x - rOuter * radius, y: center.y - rOuter * radius,
                                width: rOuter * radius * 2, height: rOuter * radius * 2))
        p.addEllipse(in: CGRect(x: center.x - rInner * radius, y: center.y - rInner * radius,
                                width: rInner * radius * 2, height: rInner * radius * 2))
        return p
    }

    private func radialLine(_ angleDeg: Double, _ rInner: CGFloat, _ rOuter: CGFloat) -> Path {
        var p = Path()
        p.move(to: point(angleDeg, rInner))
        p.addLine(to: point(angleDeg, rOuter))
        return p
    }

    private func drawText(_ str: String, atRadius rFrac: CGFloat, angle: Double,
                          radial: Bool, fontSize: CGFloat, weight: Font.Weight = .semibold,
                          color: Color, opacity: Double = 1) {
        guard opacity > 0.02, !str.isEmpty else { return }
        var rot = radial ? angle - 90 : angle
        if angle > 90 && angle < 270 { rot += 180 }

        var resolved = context.resolve(
            Text(str).font(.system(size: fontSize, weight: weight, design: .rounded))
        )
        resolved.shading = .color(color.opacity(opacity))

        let pt = point(angle, rFrac)
        context.drawLayer { ctx in
            ctx.translateBy(x: pt.x, y: pt.y)
            ctx.rotate(by: .degrees(rot))
            ctx.draw(resolved, at: .zero, anchor: .center)
        }
    }

    private func drawHorizontalStack(_ lines: [String], atRadius rFrac: CGFloat, angle: Double,
                                     fontSize: CGFloat, weight: Font.Weight = .semibold,
                                     color: Color, opacity: Double = 1) {
        guard opacity > 0.02 else { return }
        let n = lines.count
        guard n > 0 else { return }
        let base = point(angle, rFrac)
        let lineH = fontSize * 1.05
        for (i, line) in lines.enumerated() where !line.isEmpty {
            var resolved = context.resolve(
                Text(line).font(.system(size: fontSize, weight: weight, design: .rounded))
            )
            resolved.shading = .color(color.opacity(opacity))
            let dy = (CGFloat(i) - CGFloat(n - 1) / 2) * lineH
            context.draw(resolved, at: CGPoint(x: base.x, y: base.y + dy), anchor: .center)
        }
    }

    private func words(_ s: String) -> [String] {
        s.replacingOccurrences(of: "&", with: " ")
            .split(separator: " ")
            .map(String.init)
    }

    private func clamp(_ v: CGFloat, _ lo: CGFloat, _ hi: CGFloat) -> CGFloat {
        min(max(v, lo), hi)
    }

    private func lod(start: CGFloat, full: CGFloat) -> Double {
        Double(clamp((scale - start) / (full - start), 0, 1))
    }

    func draw() {
        let entranceOpacity = lod(start: 1.6, full: 2.2)
        let devtaNameOpacity = lod(start: 2.0, full: 2.8)
        let innerDevtaOpacity = lod(start: 2.6, full: 3.4)

        drawBaseDisc()
        drawLifeAreaRing()
        drawOrganRing()
        drawDoshaRing()
        drawZoneRing()
        drawEntranceRing(opacity: entranceOpacity)
        drawOuterDevtas(opacity: devtaNameOpacity)
        drawInnerDevtas(opacity: innerDevtaOpacity)
        drawBrahmasthan()
        drawDegreeScale()
    }

    private func drawBaseDisc() {
        let disc = Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius,
                                          width: radius * 2, height: radius * 2))
        context.fill(disc, with: .color(.white))
        context.stroke(disc, with: .color(.black), lineWidth: 1.5)
    }

    private func drawLifeAreaRing() {
        let band = VastuChart.lifeAreaBand
        for zone in VastuChart.zones {
            let sector = annularSector(band.inner, band.outer, zone.startAngle, zone.endAngle)
            context.fill(sector, with: .color(zone.element.color))
            context.stroke(sector, with: .color(.white.opacity(0.8)), lineWidth: 1)

            drawHorizontalStack(words(zone.lifeArea), atRadius: band.mid, angle: zone.centerAngle,
                                fontSize: radius * 0.016, weight: .bold, color: .white)
        }
    }

    private func drawOrganRing() {
        let band = VastuChart.organBand
        for organ in VastuChart.organs {
            let sector = annularSector(band.inner, band.outer, organ.startAngle, organ.endAngle)
            context.fill(sector, with: .color(Color(white: 0.96)))
            context.stroke(sector, with: .color(.black.opacity(0.3)), lineWidth: 0.7)
            drawHorizontalStack(words(organ.name), atRadius: band.mid, angle: organ.centerAngle,
                                fontSize: radius * 0.014, weight: .semibold,
                                color: Color(red: 0.62, green: 0.10, blue: 0.10))
        }
    }

    private func drawDoshaRing() {
        let band = VastuChart.doshaBand
        for arc in VastuChart.doshaArcs {
            let sector = annularSector(band.inner, band.outer, arc.startAngle, arc.endAngle)
            context.fill(sector, with: .color(arc.color))
            context.stroke(sector, with: .color(.white.opacity(0.7)), lineWidth: 1)
            let mid = (arc.startAngle + arc.endAngle) / 2
            let textColor: Color = arc.name == "Sattva" ? .black : .white
            drawText(arc.name.uppercased(), atRadius: band.mid, angle: mid, radial: false,
                     fontSize: radius * 0.018, weight: .heavy, color: textColor)
        }
    }

    private func drawZoneRing() {
        let band = VastuChart.zoneBand
        let yellow = Color(red: 0.97, green: 0.84, blue: 0.10)
        for zone in VastuChart.zones {
            let sector = annularSector(band.inner, band.outer, zone.startAngle, zone.endAngle)
            context.fill(sector, with: .color(yellow))
            context.stroke(sector, with: .color(.black.opacity(0.55)), lineWidth: 1)
            let isCardinal = zone.index % 4 == 0
            drawText(zone.ringLabel, atRadius: band.mid, angle: zone.centerAngle, radial: false,
                     fontSize: radius * (isCardinal ? 0.020 : 0.026), weight: .black, color: .black)
        }
    }

    private func drawEntranceRing(opacity: Double) {
        let band = VastuChart.entranceBand
        context.fill(ring(band.inner, band.outer), with: .color(Color(white: 0.99)))
        for entrance in VastuChart.entrances {
            let start = entrance.centerAngle - 5.625
            let end = entrance.centerAngle + 5.625
            context.stroke(annularSector(band.inner, band.outer, start, end),
                           with: .color(.black.opacity(0.3)), lineWidth: 0.5)
            drawText(entrance.name, atRadius: band.mid, angle: entrance.centerAngle, radial: true,
                     fontSize: radius * 0.018, weight: .bold, color: .black, opacity: opacity)
        }
    }

    private func drawOuterDevtas(opacity: Double) {
        let band = VastuChart.devtaOuterBand
        let devtas = VastuChart.devtas.filter { $0.band == .outer }
        for devta in devtas {
            let start = devta.centerAngle - 5.625
            let end = devta.centerAngle + 5.625
            let sector = annularSector(band.inner, band.outer, start, end)
            context.fill(sector, with: .color(devta.element.softColor))
            context.stroke(sector, with: .color(.black.opacity(0.3)), lineWidth: 0.5)
            drawText(devta.name, atRadius: band.mid, angle: devta.centerAngle, radial: true,
                     fontSize: radius * 0.016, weight: .semibold, color: .black, opacity: opacity)
        }
    }

    private func drawInnerDevtas(opacity: Double) {
        let inner = VastuChart.devtaInnerBand
        let corner = VastuChart.devtaCornerBand

        let cardinals = VastuChart.devtas.filter { $0.band == .innerCardinal }
        for devta in cardinals {
            let sector = annularSector(inner.inner, inner.outer,
                                       devta.centerAngle - 45, devta.centerAngle + 45)
            context.fill(sector, with: .color(devta.element.color.opacity(0.55)))
            context.stroke(sector, with: .color(.white.opacity(0.7)), lineWidth: 1)
            drawText(devta.name.uppercased(), atRadius: (inner.inner + corner.inner) / 2,
                     angle: devta.centerAngle, radial: false,
                     fontSize: radius * 0.020, weight: .black, color: .white,
                     opacity: max(opacity, 0.85))
        }

        let diagonals = VastuChart.devtas.filter { $0.band == .innerDiagonal }
        for devta in diagonals {
            let sector = annularSector(corner.inner, corner.outer,
                                       devta.centerAngle - 11.25, devta.centerAngle + 11.25)
            context.fill(sector, with: .color(devta.element.color.opacity(0.5)))
            context.stroke(sector, with: .color(.black.opacity(0.45)), lineWidth: 0.6)
            drawText(devta.name, atRadius: corner.mid, angle: devta.centerAngle, radial: true,
                     fontSize: radius * 0.013, weight: .semibold, color: .black, opacity: opacity)
        }
    }

    private func drawBrahmasthan() {
        let band = VastuChart.brahmaBand
        let r = band.outer * radius
        let disc = Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
        context.fill(disc, with: .color(Color(red: 0.98, green: 0.92, blue: 0.74)))
        context.stroke(disc, with: .color(Color(red: 0.78, green: 0.15, blue: 0.15)), lineWidth: 1.5)

        for frac in [0.78, 0.52, 0.26] {
            let rr = band.outer * CGFloat(frac)
            let c = Path(ellipseIn: CGRect(x: center.x - rr * radius, y: center.y - rr * radius,
                                           width: rr * radius * 2, height: rr * radius * 2))
            context.stroke(c, with: .color(Color(red: 0.78, green: 0.15, blue: 0.15).opacity(0.7)),
                           lineWidth: 0.8)
        }
        for i in 0..<24 {
            let a = Double(i) * 15
            var p = Path()
            p.move(to: point(a, band.outer * 0.26))
            p.addLine(to: point(a, band.outer * 0.92))
            context.stroke(p, with: .color(Color(red: 0.78, green: 0.15, blue: 0.15).opacity(0.5)),
                           lineWidth: 0.5)
        }
        let dot = Path(ellipseIn: CGRect(x: center.x - r * 0.12, y: center.y - r * 0.12,
                                         width: r * 0.24, height: r * 0.24))
        context.fill(dot, with: .color(Color(red: 0.78, green: 0.15, blue: 0.15)))

        drawText("BRAHMA", atRadius: band.outer * 0.6, angle: 0, radial: false,
                 fontSize: radius * 0.02, weight: .black, color: Color(red: 0.55, green: 0.10, blue: 0.10))
    }

    private func circle(_ frac: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: center.x - frac * radius, y: center.y - frac * radius,
                               width: frac * radius * 2, height: frac * radius * 2))
    }

    private func drawDegreeScale() {
        let band = VastuChart.degreeTicks
        let numberRadius: CGFloat = 0.925
        let tickBase: CGFloat = 0.955

        context.stroke(circle(band.inner), with: .color(.black), lineWidth: 1)
        context.stroke(circle(band.outer), with: .color(.black), lineWidth: 1)
        context.stroke(circle(tickBase), with: .color(.black.opacity(0.35)), lineWidth: 0.5)

        for deg in 0..<360 {
            let isMajor = deg % 10 == 0
            let isMedium = deg % 5 == 0
            let innerFrac: CGFloat = isMajor ? tickBase : (isMedium ? tickBase + 0.012 : tickBase + 0.024)
            context.stroke(radialLine(Double(deg), innerFrac, band.outer),
                           with: .color(.black.opacity(isMajor ? 0.9 : 0.5)),
                           lineWidth: isMajor ? 1.0 : 0.5)
            if isMajor {
                drawText("\(deg)", atRadius: numberRadius, angle: Double(deg), radial: false,
                         fontSize: radius * 0.019, weight: .semibold, color: .black)
            }
        }
    }
}

#Preview {
    CompassChartView(scale: 1)
        .frame(width: 360, height: 360)
        .padding()
}
