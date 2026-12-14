//
//  FuglListView.swift
//  FulgespotterApp
//
//  Created by dmu mac 23 on 30/11/2026.
//

import SwiftUI

struct LoginView: View {
    @Environment(AuthController.self) private var authController
    @State private var email = ""
    @State private var password = ""
    @State private var isFloating = false

    var body: some View {

        VStack(spacing: 20) {
            Image("rawpixel_Image")
                .resizable()
                .scaledToFit()
                .frame(height: 140)
                .offset(y: isFloating ? -6 : 6)
                .onAppear {
                    withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                        isFloating = true
                    }
                }
            VStack(spacing: 4) {
                Text("Fuglespot")
                    .font(.largeTitle)
                    .fontDesign(.rounded)
                    .bold()
                    .foregroundStyle(Color(red: 0.14, green: 0.32, blue: 0.18))

                Text("Log ind her")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            VStack(spacing: 12) {
                TextField("Email", text: $email)
                    .padding()
                    .background(.white)
                    .cornerRadius(50)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()

                SecureField("Adgangskode", text: $password)
                    .padding()
                    .background(.white)
                    .cornerRadius(50)
            }

            if let errorMsg = authController.errorMsg {
                Text(errorMsg)
                    .foregroundStyle(.red)
                    .font(.caption)
            }

            Button("Log ind") {
                Task {
                    await authController.signIn(email: email, password: password)
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(Color(red: 0.78, green: 0.34, blue: 0.24))
            .disabled(email.isEmpty || password.isEmpty)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.green.opacity(0.2)).ignoresSafeArea()
    }
}

#Preview {
    LoginView()
        .environment(AuthController())
}
