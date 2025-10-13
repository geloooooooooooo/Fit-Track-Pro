//
//  SignInView.swift
//  FitTrack pro IOS application
//
//  Created by Serg on 13/10/2025.
//

import SwiftUI

struct SignInView: View {
    @EnvironmentObject var firebaseManager: FirebaseManager
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 24) {
            Text("Sign In")
                .font(.largeTitle)
                .fontWeight(.bold)

            TextField("Email", text: $email)
                .autocapitalization(.none)
                .keyboardType(.emailAddress)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)

            SecureField("Password", text: $password)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .padding(.horizontal)

            if let error = errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }

            Button("Sign In") {
                firebaseManager.signIn(email: email, password: password) { success, error in
                    if success {
                        errorMessage = nil
                        // Optionally dismiss or navigate after successful sign-in
                    } else {
                        errorMessage = error
                    }
                }
            }
            .buttonStyle(.borderedProminent)
            .padding(.top)
        }
        .padding()
    }
}
