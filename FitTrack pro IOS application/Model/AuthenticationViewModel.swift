//
//  AuthenticationViewModel.swift
//  FitTrack pro IOS application
//
//  Created by Serg on 13/10/2025.
//
//

import Foundation
import SwiftUI
import Combine

@MainActor
class AuthenticationViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var fullName: String = ""
    
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var showError: Bool = false
    @Published var isSignUpMode: Bool = false
    
    // Validation states
    @Published var isEmailValid: Bool = false
    @Published var isPasswordValid: Bool = false
    @Published var doPasswordsMatch: Bool = false
    
    // MARK: - Dependencies
    private let firebaseManager: FirebaseManager
    
    // MARK: - Computed Properties
    var canSignIn: Bool {
        isEmailValid && password.count >= 6
    }
    
    var canSignUp: Bool {
        isEmailValid && isPasswordValid && doPasswordsMatch && !fullName.isEmpty
    }
    
    // MARK: - Initialization
    init(firebaseManager: FirebaseManager) {
        self.firebaseManager = firebaseManager
        setupValidation()
    }
    
    // MARK: - Validation Setup
    private func setupValidation() {
        // Email validation
        $email
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .map { email in
                self.validateEmail(email)
            }
            .assign(to: &$isEmailValid)
        
        // Password validation
        $password
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .map { password in
                self.validatePassword(password)
            }
            .assign(to: &$isPasswordValid)
        
        // Password match validation
        Publishers.CombineLatest($password, $confirmPassword)
            .debounce(for: 0.3, scheduler: DispatchQueue.main)
            .map { password, confirmPassword in
                !password.isEmpty && !confirmPassword.isEmpty && password == confirmPassword
            }
            .assign(to: &$doPasswordsMatch)
    }
    
    // MARK: - Email Validation
    private func validateEmail(_ email: String) -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    // MARK: - Password Validation
    private func validatePassword(_ password: String) -> Bool {
        // Firebase requires minimum 6 characters
        // We'll add additional requirements:
        // - At least 8 characters (stricter than Firebase's 6)
        // - At least one uppercase letter
        // - At least one lowercase letter
        // - At least one number
        
        guard password.count >= 8 else { return false }
        
        let uppercaseLetterRegex = ".*[A-Z]+.*"
        let lowercaseLetterRegex = ".*[a-z]+.*"
        let numberRegex = ".*[0-9]+.*"
        
        let uppercasePredicate = NSPredicate(format: "SELF MATCHES %@", uppercaseLetterRegex)
        let lowercasePredicate = NSPredicate(format: "SELF MATCHES %@", lowercaseLetterRegex)
        let numberPredicate = NSPredicate(format: "SELF MATCHES %@", numberRegex)
        
        return uppercasePredicate.evaluate(with: password) &&
               lowercasePredicate.evaluate(with: password) &&
               numberPredicate.evaluate(with: password)
    }
    
    // MARK: - Password Requirements
    func getPasswordRequirements() -> [PasswordRequirement] {
        return [
            PasswordRequirement(
                text: "At least 8 characters",
                isMet: password.count >= 8
            ),
            PasswordRequirement(
                text: "Contains uppercase letter",
                isMet: password.range(of: "[A-Z]", options: .regularExpression) != nil
            ),
            PasswordRequirement(
                text: "Contains lowercase letter",
                isMet: password.range(of: "[a-z]", options: .regularExpression) != nil
            ),
            PasswordRequirement(
                text: "Contains number",
                isMet: password.range(of: "[0-9]", options: .regularExpression) != nil
            )
        ]
    }
    
    // MARK: - Sign In
    func signIn() {
        guard canSignIn else {
            showErrorMessage("Please enter valid email and password (min 6 characters)")
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        firebaseManager.signIn(email: email, password: password) { [weak self] success, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isLoading = false
                
                if success {
                    // Sign in successful - FirebaseManager will update isAuthenticated
                    self.clearFields()
                } else {
                    self.showErrorMessage(error ?? "Sign in failed. Please try again.")
                }
            }
        }
    }
    
    // MARK: - Sign Up
    func signUp() {
        guard canSignUp else {
            showErrorMessage("Please complete all fields with valid information")
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        firebaseManager.createUser(email: email, password: password) { [weak self] success, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isLoading = false
                
                if success {
                    // Create user profile after successful account creation
                    self.createInitialProfile()
                    self.clearFields()
                } else {
                    self.showErrorMessage(error ?? "Sign up failed. Please try again.")
                }
            }
        }
    }
    
    // MARK: - Create Initial Profile
    private func createInitialProfile() {
        let initialProfile = UserProfile(
            userId: "",            // or firebaseManager.currentUser?.uid ?? ""
            name: fullName,
            email: email,
            location: "",
            bio: "",
            profileImageURL: nil,
            fitnessGoals: [],
            createdDate: Date(),
            lastUpdated: Date()
        )

        
        firebaseManager.saveUserProfile(initialProfile)
    }
    
    // MARK: - Password Reset
    func resetPassword() {
        guard isEmailValid else {
            showErrorMessage("Please enter a valid email address")
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        firebaseManager.resetPassword(email: email) { [weak self] success, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                self.isLoading = false
                
                if success {
                    self.showErrorMessage("Password reset email sent! Check your inbox.")
                } else {
                    self.showErrorMessage(error ?? "Failed to send reset email.")
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    private func showErrorMessage(_ message: String) {
        errorMessage = message
        showError = true
    }
    
    func clearFields() {
        email = ""
        password = ""
        confirmPassword = ""
        fullName = ""
    }
    
    func toggleMode() {
        isSignUpMode.toggle()
        errorMessage = nil
        showError = false
    }
}

// MARK: - Supporting Structures
struct PasswordRequirement: Identifiable {
    let id = UUID()
    let text: String
    let isMet: Bool
}

