//
//  BirdlModel.swift
//  FulgespotterApp
//
//  Created by dmu mac 23 on 30/11/2026.
//

import Foundation
import FirebaseFirestore
import CoreLocation

struct BirdModel:  Identifiable, Codable, Hashable {
    @DocumentID var  id: String?
    let species: BirdSpecies
    let date:  Date
    let latitude: Double
    let longitude: Double
    let note: String

    var location: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}
