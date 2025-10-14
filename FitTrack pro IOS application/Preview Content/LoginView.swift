//
//  LoginView.swift
//  FitTrack pro IOS application
//
//  Created by Serg on 10/12/25.
//


import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel: AuthenticationViewModel
    @EnvironmentObject var firebaseManager: FirebaseManager
    @State private var showResetPassword = false
    
    init(firebaseManager: FirebaseManager) {
        _viewModel = StateObject(wrappedValue: AuthenticationViewModel(firebaseManager: firebaseManager))
    }
    
    var body: some View {
        ZStack {
            // Background Gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.purple.opacity(0.6), Color.blue.opacity(0.4)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 25) {
                    // Logo/Header
                    headerSection
                    
                    // Form Fields
                    formFieldsSection
                    
                    // Action Button
                    actionButtonSection
                    
                    // Toggle Mode
                    toggleModeSection
                    
                    // Forgot Password
                    if !viewModel.isSignUpMode {
                        forgotPasswordSection
                    }
                }
                .padding(.horizontal, 30)
                .padding(.vertical, 50)
            }
        }
        .alert("Authentication", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage ?? "An error occurred")
        }
        .sheet(isPresented: $showResetPassword) {
            PasswordResetView(viewModel: viewModel)
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 15) {
            Image(systemName: "figure.run.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.white)
            
            Text("FitTrack Pro")
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(.white)
            
            Text(viewModel.isSignUpMode ? "Create Your Account" : "Welcome Back")
                .font(.title3)
                .foregroundColor(.white.opacity(0.9))
        }
        .padding(.bottom, 30)
    }
    
    // MARK: - Form Fields Section
    private var formFieldsSection: some View {
        VStack(spacing: 20) {
            // Full Name (Sign Up Only)
            if viewModel.isSignUpMode {
                CustomTextField(
                    placeholder: "Full Name",
                    text: $viewModel.fullName,
                    icon: "person.fill"
                )
            }
            
            // Email
            CustomTextField(
                placeholder: "Email",
                text: $viewModel.email,
                icon: "envelope.fill",
                keyboardType: .emailAddress,
                isValid: viewModel.isEmailValid || viewModel.email.isEmpty
            )
            
            // Password
            CustomSecureField(
                placeholder: "Password",
                text: $viewModel.password,
                icon: "lock.fill"
            )
            
            // Password Requirements (Sign Up Only)
            if viewModel.isSignUpMode {
                PasswordRequirementsView(requirements: viewModel.getPasswordRequirements())
            }
            
            // Confirm Password (Sign Up Only)
            if viewModel.isSignUpMode {
                CustomSecureField(
                    placeholder: "Confirm Password",
                    text: $viewModel.confirmPassword,
                    icon: "lock.fill",
                    isValid: viewModel.doPasswordsMatch || viewModel.confirmPassword.isEmpty
                )
                
                if !viewModel.confirmPassword.isEmpty && !viewModel.doPasswordsMatch {
                    Text("Passwords do not match")
                        .font(.caption)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 5)
                }
            }
        }
    }
    
    // MARK: - Action Button Section
    private var actionButtonSection: some View {
        Button(action: {
            if viewModel.isSignUpMode {
                viewModel.signUp()
            } else {
                viewModel.signIn()
            }
        }) {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text(viewModel.isSignUpMode ? "Sign Up" : "Sign In")
                        .font(.headline)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                viewModel.isSignUpMode ?
                    (viewModel.canSignUp ? Color.green : Color.gray) :
                    (viewModel.canSignIn ? Color.blue : Color.gray)
            )
            .foregroundColor(.white)
            .cornerRadius(15)
        }
        .disabled(
            viewModel.isLoading ||
            (viewModel.isSignUpMode ? !viewModel.canSignUp : !viewModel.canSignIn)
        )
        .padding(.top, 10)
    }
    
    // MARK: - Toggle Mode Section
    private var toggleModeSection: some View {
        Button(action: {
            withAnimation {
                viewModel.toggleMode()
            }
        }) {
            HStack {
                Text(viewModel.isSignUpMode ? "Already have an account?" : "Don't have an account?")
                    .foregroundColor(.white.opacity(0.8))
                Text(viewModel.isSignUpMode ? "Sign In" : "Sign Up")
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
        }
    }
    
    // MARK: - Forgot Password Section
    private var forgotPasswordSection: some View {
        Button(action: {
            showResetPassword = true
        }) {
            Text("Forgot Password?")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.9))
        }
    }
}

// MARK: - Custom TextField
struct CustomTextField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String
    var keyboardType: UIKeyboardType = .default
    var isValid: Bool = true
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.gray)
                .frame(width: 30)
            
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .autocapitalization(.none)
                .disableAutocorrection(true)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(isValid ? Color.clear : Color.red, lineWidth: 1)
        )
    }
}

// MARK: - Custom Secure Field
struct CustomSecureField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String
    var isValid: Bool = true
    @State private var isSecured: Bool = true
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.gray)
                .frame(width: 30)
            
            if isSecured {
                SecureField(placeholder, text: $text)
            } else {
                TextField(placeholder, text: $text)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
            
            Button(action: {
                isSecured.toggle()
            }) {
                Image(systemName: isSecured ? "eye.slash.fill" : "eye.fill")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(isValid ? Color.clear : Color.red, lineWidth: 1)
        )
    }
}

// MARK: - Password Requirements View
struct PasswordRequirementsView: View {
    let requirements: [PasswordRequirement]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(requirements) { requirement in
                HStack(spacing: 8) {
                    Image(systemName: requirement.isMet ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(requirement.isMet ? .green : .white.opacity(0.6))
                        .font(.caption)
                    
                    Text(requirement.text)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.9))
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.1))
        .cornerRadius(10)
    }
}

// MARK: - Password Reset View
struct PasswordResetView: View {
    @ObservedObject var viewModel: AuthenticationViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [Color.purple.opacity(0.6), Color.blue.opacity(0.4)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    Image(systemName: "lock.rotation")
                        .font(.system(size: 60))
                        .foregroundColor(.white)
                    
                    Text("Reset Password")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Enter your email address and we'll send you a link to reset your password")
                        .multilineTextAlignment(.center)
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.horizontal, 30)
                    
                    CustomTextField(
                        placeholder: "Email",
                        text: $viewModel.email,
                        icon: "envelope.fill",
                        keyboardType: .emailAddress,
                        isValid: viewModel.isEmailValid || viewModel.email.isEmpty
                    )
                    .padding(.horizontal, 30)
                    
                    Button(action: {
                        viewModel.resetPassword()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            dismiss()
                        }
                    }) {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Send Reset Link")
                                    .font(.headline)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(viewModel.isEmailValid ? Color.blue : Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                    }
                    .disabled(!viewModel.isEmailValid || viewModel.isLoading)
                    .padding(.horizontal, 30)
                    
                    Spacer()
                }
                .padding(.top, 50)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
}
