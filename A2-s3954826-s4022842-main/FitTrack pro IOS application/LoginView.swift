//
//  LoginView.swift
//  FitTrack pro IOS application
//
//  Created by Assistant on 10/11/25.
//

import SwiftUI

/**
 * Login View
 *
 * Handles user authentication with email/password
 * Features:
 * - User login
 * - New user registration
 * - Password reset
 * - Guest mode (anonymous sign-in)
 */
struct LoginView: View {
    @EnvironmentObject var dataManager: UnifiedDataManager
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isLoginMode = true
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showingAlert = false
    @State private var showingPasswordReset = false
    @State private var resetEmail = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 30) {
                    // MARK: - Header
                    VStack(spacing: 16) {
                        Image(systemName: "figure.run.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.blue)
                        
                        Text("FitTrack Pro")
                            .font(.system(size: 40, weight: .bold))
                        
                        Text(isLoginMode ? "Welcome Back!" : "Create Account")
                            .font(.title2)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 50)
                    
                    // MARK: - Form
                    VStack(spacing: 20) {
                        // Email Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .font(.headline)
                            
                            TextField("Enter your email", text: $email)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                .autocorrectionDisabled()
                        }
                        
                        // Password Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.headline)
                            
                            SecureField("Enter your password", text: $password)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                        }
                        
                        // Confirm Password (Registration only)
                        if !isLoginMode {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Confirm Password")
                                    .font(.headline)
                                
                                SecureField("Confirm your password", text: $confirmPassword)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                            }
                        }
                        
                        // Action Button
                        Button(action: handleAuthAction) {
                            HStack {
                                if isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                }
                                
                                Text(isLoginMode ? "Sign In" : "Create Account")
                                    .fontWeight(.semibold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(isFormValid ? Color.blue : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(!isFormValid || isLoading)
                        
                        // Toggle Mode Button
                        Button(action: {
                            withAnimation {
                                isLoginMode.toggle()
                                errorMessage = ""
                                password = ""
                                confirmPassword = ""
                            }
                        }) {
                            Text(isLoginMode ? "Don't have an account? Sign Up" : "Already have an account? Sign In")
                                .foregroundColor(.blue)
                                .font(.subheadline)
                        }
                        
                        // Forgot Password (Login only)
                        if isLoginMode {
                            Button(action: {
                                showingPasswordReset = true
                            }) {
                                Text("Forgot Password?")
                                    .foregroundColor(.blue)
                                    .font(.subheadline)
                            }
                        }
                    }
                    .padding(.horizontal, 30)
                    
                    // MARK: - Guest Mode
                    VStack(spacing: 15) {
                        HStack {
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.gray.opacity(0.3))
                            
                            Text("OR")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Rectangle()
                                .frame(height: 1)
                                .foregroundColor(.gray.opacity(0.3))
                        }
                        .padding(.horizontal, 30)
                        
                        Button(action: handleGuestMode) {
                            HStack {
                                Image(systemName: "person.crop.circle")
                                Text("Continue as Guest")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.gray.opacity(0.2))
                            .foregroundColor(.primary)
                            .cornerRadius(12)
                        }
                        .padding(.horizontal, 30)
                    }
                    
                    Spacer()
                }
            }
            .navigationBarHidden(true)
            .alert("Error", isPresented: $showingAlert) {
                Button("OK") { }
            } message: {
                Text(errorMessage)
            }
            .sheet(isPresented: $showingPasswordReset) {
                PasswordResetView(email: $resetEmail)
                    .environmentObject(dataManager)
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var isFormValid: Bool {
        if isLoginMode {
            return !email.isEmpty && !password.isEmpty && password.count >= 6
        } else {
            return !email.isEmpty && 
                   !password.isEmpty && 
                   password == confirmPassword && 
                   password.count >= 6 &&
                   email.contains("@")
        }
    }
    
    // MARK: - Actions
    
    private func handleAuthAction() {
        isLoading = true
        errorMessage = ""
        
        if isLoginMode {
            handleSignIn()
        } else {
            handleRegistration()
        }
    }
    
    private func handleSignIn() {
        print("🔐 Attempting sign in with email: \(email)")
        dataManager.firebaseManager.signIn(email: email, password: password) { success, error in
            DispatchQueue.main.async {
                isLoading = false
                if success {
                    print("✅ Sign in successful - Existing user")
                    // Authentication state will automatically update and show main app
                } else {
                    print("❌ Sign in failed: \(error ?? "Unknown error")")
                    errorMessage = error ?? "Sign in failed. Please check your credentials."
                    showingAlert = true
                }
            }
        }
    }
    
    private func handleRegistration() {
        print("📝 Attempting registration with email: \(email)")
        dataManager.firebaseManager.createUser(email: email, password: password) { success, error in
            DispatchQueue.main.async {
                isLoading = false
                if success {
                    print("✅ Registration successful - Saving user profile...")
                    // Save the profile with onboarding data
                    self.saveUserProfile()
                    // User is now authenticated and profile is saved
                } else {
                    print("❌ Registration failed: \(error ?? "Unknown error")")
                    errorMessage = error ?? "Registration failed. Please try again."
                    showingAlert = true
                }
            }
        }
    }
    
    private func saveUserProfile() {
        // Get onboarding data
        let name = UserDefaults.standard.string(forKey: "onboardingName") ?? "User"
        let age = UserDefaults.standard.string(forKey: "onboardingAge") ?? "25"
        let weight = UserDefaults.standard.string(forKey: "onboardingWeight") ?? "70"
        let targetWeight = UserDefaults.standard.string(forKey: "onboardingTargetWeight") ?? ""
        let height = UserDefaults.standard.string(forKey: "onboardingHeight") ?? "170"
        let goals = UserDefaults.standard.array(forKey: "onboardingGoals") as? [String] ?? []
        
        // Create profile
        let profile = UserProfile(
            name: name,
            email: dataManager.firebaseManager.currentUser?.email ?? email,
            fitnessGoals: goals,
            currentWeight: Double(weight) ?? 70.0,
            targetWeight: Double(targetWeight),
            height: Double(height) ?? 170.0,
            age: Int(age) ?? 25,
            activityLevel: .moderatelyActive
        )
        
        // Save to Firebase
        dataManager.saveUserProfile(profile)
        print("✅ User profile saved to Firebase with name: \(name)")
    }
    
    private func handleGuestMode() {
        print("👤 User chose guest mode")
        dataManager.firebaseManager.signInAnonymously()
        // Guest users skip to main app
    }
}

// MARK: - Password Reset View

struct PasswordResetView: View {
    @EnvironmentObject var dataManager: UnifiedDataManager
    @Environment(\.dismiss) private var dismiss
    @Binding var email: String
    @State private var isLoading = false
    @State private var message = ""
    @State private var showingAlert = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Image(systemName: "lock.rotation")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Text("Reset Password")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Enter your email address and we'll send you a link to reset your password.")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Email")
                        .font(.headline)
                    
                    TextField("Enter your email", text: $email)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                }
                .padding(.horizontal, 30)
                
                Button(action: handlePasswordReset) {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        }
                        
                        Text("Send Reset Link")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(email.isEmpty ? Color.gray : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(email.isEmpty || isLoading)
                .padding(.horizontal, 30)
                
                Spacer()
            }
            .padding(.top, 50)
            .navigationBarItems(trailing: Button("Cancel") {
                dismiss()
            })
            .alert("Password Reset", isPresented: $showingAlert) {
                Button("OK") {
                    if message.contains("sent") {
                        dismiss()
                    }
                }
            } message: {
                Text(message)
            }
        }
    }
    
    private func handlePasswordReset() {
        guard !email.isEmpty else { return }
        
        isLoading = true
        dataManager.firebaseManager.resetPassword(email: email) { success, error in
            DispatchQueue.main.async {
                isLoading = false
                if success {
                    message = "Password reset email sent! Check your inbox."
                } else {
                    message = error ?? "Failed to send reset email"
                }
                showingAlert = true
            }
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(UnifiedDataManager())
}

