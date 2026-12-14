//
//  ContentView.swift
//  FulgespotterApp
//
//  Created by dmu mac 23 on 30/11/2026.
//

import SwiftUI

struct ContentView: View {
    @Environment(AuthController.self) private var authController
    @State private var newDisplayName = ""

    private let green = Color(red: 0.14, green: 0.32, blue: 0.18)
    private let orange = Color(red: 0.78, green: 0.34, blue: 0.24)

    var body: some View {
        @Bindable var authController = authController
        ZStack {
            if authController.user != nil {
                SpotView().transition(.opacity)
            } else {
                LoginView().transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authController.user != nil)
        .sheet(isPresented: $authController.showDisplayNameSheet) {
            VStack(spacing: 20) {
                Text("Vælg et kaldenavn")
                    .font(.headline)
                    .fontDesign(.rounded)
                    .bold()
                    .foregroundStyle(green)
                TextField("Navn", text: $newDisplayName)
                    .padding()
                    .background(.white)
                    .clipShape(Capsule())
                    .autocorrectionDisabled()
                Button("Gem") {
                    Task {
                        await authController.updateDisplayName(newDisplayName)
                        newDisplayName = ""
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(orange)
                .clipShape(Capsule())
                .disabled(newDisplayName.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.green.opacity(0.2))
            .interactiveDismissDisabled()
        }

    }
}

#Preview {
    ContentView()
        .environment(AuthController())
        .environment(SpotController())
}
