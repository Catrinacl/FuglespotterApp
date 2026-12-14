//
//  BirdSpecies.swift
//  FulgespotterApp
//
//  Created by dmu mac 23 on 30/11/2026.
//

import Foundation

enum BirdSpecies: String, CaseIterable, Identifiable, Codable {
    case alk = "Alk"
    case ellekrage = "Ellekrage"
    case natugle = "Natugle"
    case isfugl = "Isfugl"
    case musvaage = "Musvåge"
    case silkehale = "Silkehale"


    var id: Self { self }
}
