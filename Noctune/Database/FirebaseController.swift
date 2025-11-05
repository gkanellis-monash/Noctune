//
//  FirebaseController.swift
//  Noctune
//
//  Created by Georgia Kanellis on 3/10/2025.
//

import FirebaseAuth
import FirebaseFirestore

class FirebaseController: ObservableObject {
    @Published var user: User?
    
    private var auth = Auth.auth()
    private var db = Firestore.firestore()
    
    init() {
        signInAnonymously()
    }
    
    func signInAnonymously() {
        auth.signInAnonymously{ result, error in
            if let error = error {
                print("Firebase Auth error: \(error.localizedDescription)")
                return
            }
            self.user = result?.user
            print("Signed in anonymously: \(self.user?.uid ?? "No UID")")
        }
    }
    
    func savInstrument(_ instrument: Instrument) {
        guard let uid = user?.uid else { return }
        
        let instrumentData: [String:Any] = [
            "name": instrument.name,
            "iconName": instrument.iconName,
        ]
        
        db.collection("users")
            .document(uid)
            .collection("instruments")
            .addDocument(data: instrumentData) { error in
                if let error = error {
                    print("Error saving instrument: \(error.localizedDescription)")
                }
                else {
                    print("Instrument saved to Firestore")
                }
            }
    }
}
