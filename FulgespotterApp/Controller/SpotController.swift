//
//  SpotController.swift
//  FulgespotterApp
//
//  Created by dmu mac 23 on 02/12/2026.
//

import Foundation

@Observable
class SpotController {
    var spots: [BirdModel] = []
    var errorMsg: String?
    private let fbService = FBService()

    init() {
        listenToSpots()
    }

    func listenToSpots(sortBy field: String = "date", descending: Bool = true) {
        fbService.subscribe(sortBy: field, descending: descending) { fetchedSpots in
            Task { @MainActor in
                self.spots = fetchedSpots
            }
        }
    }

    func addSpot(_ spot: BirdModel) {
        errorMsg = nil
        do {
            try fbService.addSpot(spot)
        } catch {
            self.errorMsg = "Kunne ikke tilføje fuglespot"
        }
    }

    func deleteSpot(_ spot: BirdModel) async {
        guard let id = spot.id else { return }
        errorMsg = nil
        do {
            try await fbService.deleteSpot(id: id)
        } catch {
            self.errorMsg = "Kunne ikke slette fuglespot"
        }
    }
}
