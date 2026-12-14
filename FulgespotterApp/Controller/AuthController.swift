//
//  AuthController.swift
//  FulgespotterApp
//
//  Created by dmu mac 23 on 01/12/2026.
//

import Foundation
import FirebaseAuth

@Observable
class AuthController {
    var user: User?
    var errorMsg: String?
    var showDisplayNameSheet: Bool = false

    private let fbService = FBService()
    private let usersFileName = "users.json"

    init() {
        registerAuthStateHandler()
    }

    func registerAuthStateHandler() {
        Auth.auth().addStateDidChangeListener { _, user in
            self.user = user
        }
    }

    func createDefaultUsers() async {
        if let existingUsers = readCreatedUsers(), !existingUsers.isEmpty {
            return
        }

        guard let url = Bundle.main.url(forResource: "users", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let defaultUsers = try? JSONDecoder().decode([UserModel].self, from: data) else {
                return
            }

        for createUser in defaultUsers {
            do {
                try await fbService.createUser(
                email: createUser.email,
                password: createUser.password,
                displayName: createUser.displayName)
            } catch {
                print("Brugeren findes allerede")
            }
        }

        try? fbService.signOut()

        saveCreatedUsers(defaultUsers)
    }

    private func readCreatedUsers() -> [UserModel]? {
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        guard let url = folder?.appendingPathComponent(usersFileName),
        let data = try? Data(contentsOf: url) else {
            return nil
        }
        return try? JSONDecoder().decode([UserModel].self, from: data)
    }


    private func saveCreatedUsers(_ users: [UserModel]) {
        let folder = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        guard let url = folder?.appendingPathComponent(usersFileName),
        let data = try? JSONEncoder().encode(users) else {
            return
        }
        try? data.write(to: url)
    }


    func signIn(email: String, password: String) async {
        errorMsg = nil
        do {
            let loggedInUser = try await fbService.signIn(email: email, password: password)
            self.user = loggedInUser

            if loggedInUser.displayName == nil || loggedInUser.displayName?.isEmpty == true {
                self.showDisplayNameSheet = true
            }
        } catch {
            self.errorMsg = "Kunne ikke logge ind - tjek email og adgangskode igen"
        }
    }

    func updateDisplayName(_ newName: String) async {
        do {
            self.user = try await fbService.addDisplayName(newName)
            self.showDisplayNameSheet = false
        } catch {
            self.errorMsg = error.localizedDescription
        }
    }

    func signOut() {
        do {
            try fbService.signOut()
            self.user = nil
            self.showDisplayNameSheet = false
        } catch {
            self.errorMsg = error.localizedDescription
        }
    }
}
