//
//  SpotDetailView.swift
//  FulgespotterApp
//
//  Created by dmu mac 23 on 03/12/2026.
//

import SwiftUI
import MapKit

struct SpotDetailView: View {
    @Environment(SpotController.self) private var spotController
    @Environment(\.dismiss) private var dismiss

    let spot: BirdModel

    @State private var cameraPosition: MapCameraPosition

    private let green = Color(red: 0.14, green: 0.32, blue: 0.18)
    private let orange = Color(red: 0.78, green: 0.34, blue: 0.24)

    init(spot: BirdModel) {
        self.spot = spot
        _cameraPosition = State(initialValue: .region(
            MKCoordinateRegion(
                center: spot.location,
                span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
            )
        ))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Map(position: $cameraPosition) {
                    Marker(spot.species.rawValue, systemImage: "pin.fill", coordinate: spot.location)
                        .tint(orange)
                }
                .frame(height: 260)
                .cornerRadius(20)

                VStack(alignment: .leading, spacing: 14) {
                    Text(spot.species.rawValue)
                        .font(.title)
                        .fontDesign(.rounded)
                        .bold()
                        .foregroundStyle(green)

                    Divider()

                    HStack(spacing: 8) {
                        Image(systemName: "calendar")
                            .foregroundStyle(green)
                        Text(spot.date.formatted(date: .long, time: .shortened))
                            .font(.subheadline)
                    }

                    HStack(spacing: 8) {
                        Image(systemName: "mappin")
                            .foregroundStyle(orange)
                        Text(String(format: "%.4f, %.4f", spot.latitude, spot.longitude))
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    if !spot.note.isEmpty {
                        Divider()

                        Text("Note:")
                            .font(.headline)
                            .foregroundStyle(green)

                        Text(spot.note)
                            .font(.body)
                    }
                }
                .padding()
                .background(.white)
                .cornerRadius(20)

                Button(role: .destructive) {
                    Task {
                        await spotController.deleteSpot(spot)
                        dismiss()
                    }
                } label: {
                    Text("Slet spot")
                        .bold()
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .tint(orange)
            }
            .padding()
        }
        .background(Color.green.opacity(0.2))
    }
}

#Preview {
    NavigationStack {
        SpotDetailView(
            spot: BirdModel(
                id: "1",
                species: .isfugl,
                date: .now,
                latitude: 56.15,
                longitude: 10.20,
                note: "Set ved åen tidligt om morgenen"
            )
        )
        .environment(SpotController())
    }
}
