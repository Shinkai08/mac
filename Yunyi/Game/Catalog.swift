import Foundation

enum Catalog {
    static let starterTypeId = "yq70"
    static let startingCash = 500_000

    static let aircraftTypes: [AircraftType] = [
        AircraftType(
            id: "yq70",
            name: "云雀 YQ-70",
            seatsHint: 70,
            rangeKm: 1_300,
            fuelPerKm: 2.15,
            speedKmh: 510,
            leasePrice: 0,
            weeklyLease: 0,
            weeklyHours: 64
        ),
        AircraftType(
            id: "yj90",
            name: "云翼 YJ-90",
            seatsHint: 90,
            rangeKm: 2_200,
            fuelPerKm: 3.05,
            speedKmh: 780,
            leasePrice: 0,
            weeklyLease: 28_000,
            weeklyHours: 72
        ),
        AircraftType(
            id: "yn160",
            name: "云翼 YN-160",
            seatsHint: 160,
            rangeKm: 3_600,
            fuelPerKm: 4.40,
            speedKmh: 830,
            leasePrice: 0,
            weeklyLease: 62_000,
            weeklyHours: 76
        ),
    ]

    static let airports: [Airport] = [
        Airport(id: "sha", name: "上海", code: "SHA", latitude: 31.20, longitude: 121.34, size: 1.35, tourism: 1.10, business: 1.30, hubEligible: true),
        Airport(id: "hgh", name: "杭州", code: "HGH", latitude: 30.23, longitude: 120.43, size: 1.05, tourism: 1.20, business: 1.05, hubEligible: true),
        Airport(id: "nkg", name: "南京", code: "NKG", latitude: 31.74, longitude: 118.86, size: 0.98, tourism: 1.05, business: 1.00, hubEligible: true),
        Airport(id: "tao", name: "青岛", code: "TAO", latitude: 36.27, longitude: 120.38, size: 0.92, tourism: 1.18, business: 0.92, hubEligible: true),
        Airport(id: "wuh", name: "武汉", code: "WUH", latitude: 30.78, longitude: 114.21, size: 1.02, tourism: 0.95, business: 1.02, hubEligible: true),
        Airport(id: "xmn", name: "厦门", code: "XMN", latitude: 24.54, longitude: 118.13, size: 0.88, tourism: 1.22, business: 0.90, hubEligible: true),
        Airport(id: "foc", name: "福州", code: "FOC", latitude: 25.93, longitude: 119.66, size: 0.80, tourism: 1.00, business: 0.82, hubEligible: false),
        Airport(id: "cgo", name: "郑州", code: "CGO", latitude: 34.52, longitude: 113.84, size: 0.90, tourism: 0.88, business: 0.90, hubEligible: false),
        Airport(id: "csx", name: "长沙", code: "CSX", latitude: 28.19, longitude: 113.22, size: 0.90, tourism: 1.02, business: 0.88, hubEligible: false),
        Airport(id: "khn", name: "南昌", code: "KHN", latitude: 28.86, longitude: 115.90, size: 0.72, tourism: 0.86, business: 0.74, hubEligible: false),
        Airport(id: "hfe", name: "合肥", code: "HFE", latitude: 31.78, longitude: 117.30, size: 0.74, tourism: 0.84, business: 0.80, hubEligible: false),
        Airport(id: "ngb", name: "宁波", code: "NGB", latitude: 29.83, longitude: 121.46, size: 0.78, tourism: 0.96, business: 0.86, hubEligible: false),
        Airport(id: "wnz", name: "温州", code: "WNZ", latitude: 27.91, longitude: 120.85, size: 0.70, tourism: 0.94, business: 0.78, hubEligible: false),
        Airport(id: "tna", name: "济南", code: "TNA", latitude: 36.86, longitude: 117.22, size: 0.82, tourism: 0.90, business: 0.84, hubEligible: false),
        Airport(id: "pek", name: "北京", code: "PEK", latitude: 40.08, longitude: 116.58, size: 1.40, tourism: 1.15, business: 1.35, hubEligible: true),
        Airport(id: "can", name: "广州", code: "CAN", latitude: 23.39, longitude: 113.30, size: 1.28, tourism: 1.08, business: 1.22, hubEligible: true),
        Airport(id: "szx", name: "深圳", code: "SZX", latitude: 22.64, longitude: 113.81, size: 1.18, tourism: 1.00, business: 1.25, hubEligible: false),
        Airport(id: "ctu", name: "成都", code: "CTU", latitude: 30.58, longitude: 103.95, size: 1.12, tourism: 1.20, business: 1.00, hubEligible: false),
        Airport(id: "ckg", name: "重庆", code: "CKG", latitude: 29.72, longitude: 106.64, size: 1.05, tourism: 1.12, business: 0.96, hubEligible: false),
        Airport(id: "kmg", name: "昆明", code: "KMG", latitude: 25.10, longitude: 102.93, size: 0.86, tourism: 1.25, business: 0.80, hubEligible: false),
        Airport(id: "nrt", name: "东京", code: "NRT", latitude: 35.77, longitude: 140.39, size: 1.30, tourism: 1.28, business: 1.20, hubEligible: false),
        Airport(id: "kix", name: "大阪", code: "KIX", latitude: 34.43, longitude: 135.24, size: 1.05, tourism: 1.24, business: 0.98, hubEligible: false),
        Airport(id: "icn", name: "首尔", code: "ICN", latitude: 37.46, longitude: 126.44, size: 1.16, tourism: 1.18, business: 1.10, hubEligible: false),
        Airport(id: "sin", name: "新加坡", code: "SIN", latitude: 1.36, longitude: 103.99, size: 1.10, tourism: 1.22, business: 1.18, hubEligible: false),
    ]

    static let competitors = ["东海快线", "北辰航空", "南风航旅"]

    static func airport(_ id: String) -> Airport {
        airports.first { $0.id == id } ?? airports[0]
    }

    static func aircraftType(_ id: String) -> AircraftType {
        aircraftTypes.first { $0.id == id } ?? aircraftTypes[0]
    }

    static func distanceKm(from: Airport, to: Airport) -> Double {
        let earth = 6_371.0
        let lat1 = from.latitude * .pi / 180
        let lat2 = to.latitude * .pi / 180
        let dLat = (to.latitude - from.latitude) * .pi / 180
        let dLon = (to.longitude - from.longitude) * .pi / 180
        let a = sin(dLat / 2) * sin(dLat / 2) + cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2)
        return 2 * earth * asin(min(1, sqrt(a)))
    }

    static func marketFare(distanceKm: Double, business: Bool) -> Int {
        let base = 180 + distanceKm * 0.42
        return Int((business ? base * 2.15 : base).rounded())
    }
}
