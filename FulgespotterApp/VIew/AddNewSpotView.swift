//
//  AddNewSpotView.swift
//  FulgespotterApp
//
//  Created by dmu mac 23 on 03/12/2026.
//

import SwiftUI
import MapKit

struct AddNewSpotView: View {
    @Environment(SpotController.self) private var spotController
    @Environment(\.dismiss) private var dismiss

    @State private var species: BirdSpecies = .alk
    @State private var note: String = ""
    @State private var selectedLocation: CLLocationCoordinate2D?
    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 56.15, longitude: 10.20), span: MKCoordinateSpan(latitudeDelta: 0.5, longitudeDelta: 0.5)))

    private let green = Color(red: 0.14, green: 0.32, blue: 0.18)
    private let orange = Color(red: 0.78, green: 0.34, blue: 0.24)

    var body: some View {
        NavigationStack {
            Form {
                Section() {
                    Picker("Art", selection: $species) {
                        ForEach(BirdSpecies.allCases) { bird in
                            Text(bird.rawValue).tag(bird)
                        }
                    }
                } header: {
                    Text("Fugl og tidspunkt").foregroundStyle(green)
                }

                Section() {
                    TextField("(Valgfri)", text: $note, axis: .vertical)
                } header: {
                    Text("Note").foregroundStyle(green)
                }

                Section() {
                    MapReader { proxy in
                        Map(position: $cameraPosition) {
                            if let selectedLocation {
                                Marker(species.rawValue, systemImage: "pin.fill", coordinate: selectedLocation).tint(orange)
                            }
                        }
                        .onTapGesture { position in
                            if let coordinate = proxy.convert(position, from: .local) {
                                selectedLocation = coordinate
                            }
                        }
                    }
                    .frame(height: 250)
                    .listRowInsets(EdgeInsets())
                } header: {
                    Text("Lokation - Vælg på kortet").foregroundStyle(green)
                }

                Section {
                    Button {
                        guard let coordinate = selectedLocation else { return }
                        let newSpot = BirdModel(
                            id: nil,
                            species: species,
                            date: .now,
                            latitude: coordinate.latitude,
                            longitude: coordinate.longitude,
                            note: note)
                        spotController.addSpot(newSpot)
                        dismiss()
                    } label: {
                        Text("Gem fuglespot")
                            .bold()
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(green)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.green.opacity(0.2))
                .navigationTitle("Opret nyt fuglespot")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Annuller") { 
                            dismiss()
                        }
                        .foregroundStyle(orange)
                    }
                }
        }
    }
}

#Preview {
    AddNewSpotView().environment(SpotController())
}
