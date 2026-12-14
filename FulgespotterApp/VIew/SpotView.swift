//
//  SpotView.swift
//  FulgespotterApp
//
//  Created by dmu mac 23 on 03/12/2026.
//

import SwiftUI
import MapKit

struct SpotView: View {
    @Environment(SpotController.self) private var spotController
    @Environment(AuthController.self) private var authController

    @State private var showAddSheet = false
    @State private var groupBySpecies = false
    @State private var selectedSpot: String?

    private let green = Color(red: 0.14, green: 0.32, blue: 0.18)
    private let orange = Color(red: 0.78, green: 0.34, blue: 0.24)

    private var sections: [(key: String, value: [BirdModel])] {
        if groupBySpecies {
            return Dictionary(grouping: spotController.spots, by: \.species.rawValue)
                .sorted { $0.key < $1.key }
        }
        return [("Alle fuglespots", spotController.spots)]
    }

    var body: some View {
        NavigationStack {
            VStack {
                List {
                    if spotController.spots.isEmpty {
                        Section {
                            Text("Ingen fuglespots tilføjet.")
                                .foregroundStyle(.secondary)
                        } header: {
                            Text("Alle fuglespots").foregroundStyle(green)
                        }
                    } else {
                        ForEach(sections, id: \.key) { section in
                            Section {
                                ForEach(section.value) { spot in
                                    NavigationLink {
                                        SpotDetailView(spot: spot)
                                    } label: {
                                        VStack(alignment: .leading, spacing: 6) {
                                            HStack {
                                                Text(spot.species.rawValue)
                                                    .font(.headline)
                                                    .fontDesign(.rounded)
                                                    .foregroundStyle(green)

                                                Spacer()

                                                Text(spot.date.formatted(date: .abbreviated, time: .shortened))
                                                    .font(.caption)
                                                    .foregroundStyle(.secondary)
                                            }
                                        }
                                        .padding(.vertical, 4)
                                    }
                                }
                                .onDelete { indexSet in
                                    for index in indexSet {
                                        let spot = section.value[index]
                                        Task {
                                            await spotController.deleteSpot(spot)
                                        }
                                    }
                                }
                            } header: {
                                Text(section.key).foregroundStyle(green)
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.green.opacity(0.2))

                Map(selection: $selectedSpot) {
                    ForEach(spotController.spots) { spot in
                        if let spotID = spot.id {
                            Marker(spot.species.rawValue, systemImage: "pin.fill", coordinate: spot.location)
                                .tint(orange)
                                .tag(spotID)
                        }
                    }
                }
                .navigationTitle("Fuglespots")
                .animation(.default, value: spotController.spots.count)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Log ud") {
                            authController.signOut()
                        }
                        .foregroundStyle(orange)
                    }

                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button {
                            groupBySpecies.toggle()
                        } label: {
                            Image(systemName: "arrow.up.arrow.down")
                        }.tint(green)

                        Button {
                            showAddSheet = true
                        } label: {
                            Image(systemName: "plus")
                        }.tint(green)
                    }
                }
                .sheet(isPresented: $showAddSheet) {
                    AddNewSpotView()
                }
                .navigationDestination(item: $selectedSpot) { spotID in
                    if let spot = spotController.spots.first(where: { $0.id == spotID }) {
                        SpotDetailView(spot: spot)
                    }
                }
                .onAppear {
                    spotController.listenToSpots()
                }
            }
        }
    }
}

#Preview {
    SpotView()
        .environment(AuthController())
        .environment(SpotController())
}
