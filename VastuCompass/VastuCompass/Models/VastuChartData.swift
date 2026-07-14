//
//  VastuChartData.swift
//  VastuCompass
//
//  The authentic data model for the Vastu Shakti Chakra.
//  Angles use compass convention: 0 = North, 90 = East, 180 = South,
//  270 = West, increasing clockwise.
//

import SwiftUI

// MARK: - Pancha Mahabhuta (five elements)

enum VastuElement: String, CaseIterable {
    case water, air, fire, earth, space

    var displayName: String {
        switch self {
        case .water: return "Water"
        case .air:   return "Air"
        case .fire:  return "Fire"
        case .earth: return "Earth"
        case .space: return "Space"
        }
    }

    var color: Color {
        switch self {
        case .water: return Color(red: 0.18, green: 0.62, blue: 0.86)
        case .air:   return Color(red: 0.27, green: 0.69, blue: 0.31)
        case .fire:  return Color(red: 0.95, green: 0.49, blue: 0.25)
        case .earth: return Color(red: 0.85, green: 0.66, blue: 0.47)
        case .space: return Color(red: 0.97, green: 0.84, blue: 0.16)
        }
    }

    var softColor: Color { color.opacity(0.35) }
}

// MARK: - 16 directional zones

struct DirectionZone: Identifiable {
    let id = UUID()
    let index: Int
    let abbreviation: String
    let fullName: String
    let element: VastuElement
    let lifeArea: String
    let organ: String
    let dosha: String

    var centerAngle: Double { Double(index) * 22.5 }
    var startAngle: Double { centerAngle - 11.25 }
    var endAngle: Double { centerAngle + 11.25 }

    var ringLabel: String {
        index % 4 == 0 ? fullName.uppercased() : abbreviation
    }
}

// MARK: - 12 organ segments

struct OrganSegment: Identifiable {
    let id = UUID()
    let name: String
    let centerAngle: Double
    var startAngle: Double { centerAngle - 15 }
    var endAngle: Double { centerAngle + 15 }
}

// MARK: - 32 entrances (padas)

struct Entrance: Identifiable {
    let id = UUID()
    let name: String
    let centerAngle: Double
}

// MARK: - 45 Devtas

enum DevtaBand {
    case outer
    case innerCardinal
    case innerDiagonal
}

struct Devta: Identifiable {
    let id = UUID()
    let name: String
    let centerAngle: Double
    let band: DevtaBand
    let element: VastuElement
}

// MARK: - Ring layout

struct RingBand {
    let inner: CGFloat
    let outer: CGFloat
    var mid: CGFloat { (inner + outer) / 2 }
}

enum VastuChart {

    static let degreeTicks   = RingBand(inner: 0.90, outer: 1.00)
    static let lifeAreaBand  = RingBand(inner: 0.795, outer: 0.90)
    static let organBand     = RingBand(inner: 0.715, outer: 0.795)
    static let doshaBand     = RingBand(inner: 0.665, outer: 0.715)
    static let zoneBand      = RingBand(inner: 0.575, outer: 0.665)
    static let entranceBand  = RingBand(inner: 0.500, outer: 0.575)
    static let devtaOuterBand = RingBand(inner: 0.390, outer: 0.500)
    static let devtaCornerBand = RingBand(inner: 0.300, outer: 0.390)
    static let devtaInnerBand = RingBand(inner: 0.150, outer: 0.390)
    static let brahmaBand     = RingBand(inner: 0.000, outer: 0.150)

    static let zones: [DirectionZone] = [
        DirectionZone(index: 0,  abbreviation: "N",   fullName: "North",      element: .water, lifeArea: "Money & Opportunities", organ: "Kidney",          dosha: "Sattva"),
        DirectionZone(index: 1,  abbreviation: "NNE", fullName: "North-NE",   element: .water, lifeArea: "Health & Immunity",     organ: "Bladder",         dosha: "Sattva"),
        DirectionZone(index: 2,  abbreviation: "NE",  fullName: "North-East", element: .water, lifeArea: "Ideas & Vision",        organ: "Pericardium",     dosha: "Kapha"),
        DirectionZone(index: 3,  abbreviation: "ENE", fullName: "East-NE",    element: .air,   lifeArea: "Fun & Recreation",      organ: "Circulation",     dosha: "Kapha"),
        DirectionZone(index: 4,  abbreviation: "E",   fullName: "East",       element: .air,   lifeArea: "Social Associations",   organ: "Small Intestine", dosha: "Kapha"),
        DirectionZone(index: 5,  abbreviation: "ESE", fullName: "East-SE",    element: .air,   lifeArea: "Analysis & Churning",   organ: "Liver",           dosha: "Tamas"),
        DirectionZone(index: 6,  abbreviation: "SE",  fullName: "South-East", element: .fire,  lifeArea: "Cash & Liquidity",      organ: "Gall Bladder",    dosha: "Tamas"),
        DirectionZone(index: 7,  abbreviation: "SSE", fullName: "South-SE",   element: .fire,  lifeArea: "Power & Confidence",    organ: "Spleen",          dosha: "Pitta"),
        DirectionZone(index: 8,  abbreviation: "S",   fullName: "South",      element: .fire,  lifeArea: "Relaxation & Fame",     organ: "Stomach",         dosha: "Pitta"),
        DirectionZone(index: 9,  abbreviation: "SSW", fullName: "South-SW",   element: .earth, lifeArea: "Disposal & Spending",   organ: "Small Intestine", dosha: "Pitta"),
        DirectionZone(index: 10, abbreviation: "SW",  fullName: "South-West", element: .earth, lifeArea: "Relationship & Skills", organ: "Heart",           dosha: "Vata"),
        DirectionZone(index: 11, abbreviation: "WSW", fullName: "West-SW",    element: .earth, lifeArea: "Education & Savings",   organ: "Reproductive",    dosha: "Vata"),
        DirectionZone(index: 12, abbreviation: "W",   fullName: "West",       element: .space, lifeArea: "Gains & Fulfilment",    organ: "Large Intestine", dosha: "Vata"),
        DirectionZone(index: 13, abbreviation: "WNW", fullName: "West-NW",    element: .space, lifeArea: "Depression & Detox",    organ: "Colon",           dosha: "Vata"),
        DirectionZone(index: 14, abbreviation: "NW",  fullName: "North-West", element: .air,   lifeArea: "Bank Support",          organ: "Lungs",           dosha: "Sattva"),
        DirectionZone(index: 15, abbreviation: "NNW", fullName: "North-NW",   element: .air,   lifeArea: "Sex & Attraction",      organ: "Bladder",         dosha: "Sattva")
    ]

    static func zone(forAngle angle: Double) -> DirectionZone {
        let normalized = ((angle.truncatingRemainder(dividingBy: 360)) + 360).truncatingRemainder(dividingBy: 360)
        let idx = Int((normalized / 22.5).rounded()) % 16
        return zones[idx]
    }

    static func element(forAngle angle: Double) -> VastuElement {
        zone(forAngle: angle).element
    }

    static let organs: [OrganSegment] = [
        OrganSegment(name: "Kidney",          centerAngle: 15),
        OrganSegment(name: "Pericardium",     centerAngle: 45),
        OrganSegment(name: "Circulation",     centerAngle: 75),
        OrganSegment(name: "Liver",           centerAngle: 105),
        OrganSegment(name: "Gall Bladder",    centerAngle: 135),
        OrganSegment(name: "Spleen",          centerAngle: 165),
        OrganSegment(name: "Stomach",         centerAngle: 195),
        OrganSegment(name: "Heart",           centerAngle: 225),
        OrganSegment(name: "Small Intestine", centerAngle: 255),
        OrganSegment(name: "Lungs",           centerAngle: 285),
        OrganSegment(name: "Large Intestine", centerAngle: 315),
        OrganSegment(name: "Bladder",         centerAngle: 345)
    ]

    static let entrances: [Entrance] = {
        var result: [Entrance] = []
        let blocks = ["N", "E", "S", "W"]
        for (b, prefix) in blocks.enumerated() {
            let blockStart = Double(b) * 90.0 - 45.0
            for pada in 0..<8 {
                let center = blockStart + 11.25 * (Double(pada) + 0.5)
                result.append(Entrance(name: "\(prefix)\(pada + 1)", centerAngle: center))
            }
        }
        return result
    }()

    private static let outerDevtaNames = [
        "Soma", "Bhujanga", "Aditi", "Diti",
        "Shikhi", "Parjanya", "Jayanta", "Mahendra",
        "Surya", "Satya", "Bhrisha", "Antariksha",
        "Anila", "Pusha", "Vitatha", "Grihakshata",
        "Yama", "Gandharva", "Bhringaraja", "Mriga",
        "Pitru", "Dauvarika", "Sugriva", "Pushpadanta",
        "Varuna", "Asura", "Shosha", "Papayakshma",
        "Roga", "Ahi", "Mukhya", "Bhallata"
    ]

    static let devtas: [Devta] = {
        var result: [Devta] = []

        for (i, name) in outerDevtaNames.enumerated() {
            let center = Double(i) * 11.25 + 5.625
            result.append(Devta(name: name, centerAngle: center, band: .outer,
                                 element: element(forAngle: center)))
        }

        let cardinals: [(String, Double)] = [
            ("Bhudhar", 0), ("Aryama", 90), ("Vivaswan", 180), ("Mitra", 270)
        ]
        for (name, angle) in cardinals {
            result.append(Devta(name: name, centerAngle: angle, band: .innerCardinal,
                                 element: element(forAngle: angle)))
        }

        let diagonals: [(String, Double)] = [
            ("Apah", 33.75), ("Apavatsa", 56.25),
            ("Savita", 123.75), ("Savitra", 146.25),
            ("Indra", 213.75), ("Indrajaya", 236.25),
            ("Rudra", 303.75), ("Rudrajaya", 326.25)
        ]
        for (name, angle) in diagonals {
            result.append(Devta(name: name, centerAngle: angle, band: .innerDiagonal,
                                 element: element(forAngle: angle)))
        }

        return result
    }()

    struct DoshaArc {
        let name: String
        let startAngle: Double
        let endAngle: Double
        let color: Color
    }

    static let doshaArcs: [DoshaArc] = [
        DoshaArc(name: "Sattva", startAngle: -45,  endAngle: 33.75, color: Color(red: 0.98, green: 0.95, blue: 0.80)),
        DoshaArc(name: "Kapha",  startAngle: 33.75, endAngle: 90,   color: Color(red: 0.20, green: 0.60, blue: 0.85)),
        DoshaArc(name: "Tamas",  startAngle: 90,   endAngle: 146.25, color: Color(red: 0.45, green: 0.35, blue: 0.30)),
        DoshaArc(name: "Pitta",  startAngle: 146.25, endAngle: 213.75, color: Color(red: 0.86, green: 0.27, blue: 0.22)),
        DoshaArc(name: "Vata",   startAngle: 213.75, endAngle: 315,  color: Color(red: 0.70, green: 0.74, blue: 0.78))
    ]
}
