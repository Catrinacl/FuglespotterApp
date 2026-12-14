//
//  FBService.swift
//  FulgespotterApp
//
//  Created by dmu mac 23 on 30/11/2026.
//

import FirebaseFirestore
import FirebaseAuth
import Foundation

class FBService {
    private let db = Firestore.firestore()
    private let collectionName = "spots"
    private var listener: ListenerRegistration?

    func createUser(email: String, password: String, displayName: String) async throws {
        let authResult = try await Auth.auth().createUser(withEmail: email, password: password)
        let user = authResult.user
        if !displayName.isEmpty {
            let changeRequest = user.createProfileChangeRequest()
            changeRequest.displayName = displayName
            try await changeRequest.commitChanges()
        }
    }

    func signIn(email: String, password: String) async throws -> User {
        let authDataResult = try await Auth.auth().signIn(withEmail: email, password: password)
        return authDataResult.user
    }

    func signOut() throws {
        try Auth.auth().signOut()
    }

    func subscribe(sortBy field: String = "date", descending: Bool = true, x: @escaping ([BirdModel]) -> Void) {
        listener?.remove()
        listener = db.collection(collectionName)
            .order(by: field, descending: descending).addSnapshotListener { querySnapshot, error in
                if error != nil {
                    print("Firestore fejl")
                    return
                }
                guard let documents = querySnapshot?.documents else {return}

                let spots = documents.compactMap { document in
                    try? document.data(as: BirdModel.self)
                }
                x(spots)
        }
    }

    //når brugeren logger ind og der ikke er et displayname. Så spørger du efter et navn i et sheet.
    func addDisplayName(_ newName: String) async throws -> User? {
        guard let currentUser = Auth.auth().currentUser else {return nil}
        let changeRequest = currentUser.createProfileChangeRequest()
        changeRequest.displayName = newName
        try await changeRequest.commitChanges()
        try await currentUser.reload()
        return Auth.auth().currentUser
    }


    func addSpot(_ spot: BirdModel) throws {
        try db.collection(collectionName).addDocument(from: spot)
    }

    func deleteSpot(id: String) async throws {
        try await db.collection(collectionName).document(id).delete()
    }
}
