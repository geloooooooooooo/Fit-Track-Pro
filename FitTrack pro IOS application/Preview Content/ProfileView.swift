//
//  ProfileView.swift
//  FitTrack pro IOS application
//
//  Created by Serg on 13/10/2025.
//


import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var firebaseManager: FirebaseManager
    @State private var userProfile: UserProfile = UserProfile()
    @State private var isEditing = false
    @State private var showingSaveSuccess = false
    @State private var isLoading = true
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    if isLoading {
                        ProgressView()
                            .scaleEffect(1.5)
                            .padding(.top, 100)
                    } else {
                        // MARK: - Profile Header
                        profileHeader
                            
                        // MARK: - Profile Information Form
                        if isEditing {
                            profileEditForm
                        } else {
                            profileDisplayView
                        }
                        
                        // MARK: - Action Buttons
                        actionButtons
                        
                        Spacer(minLength: 40)
                    }
                }
                .padding()
            }
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [Color.purple.opacity(0.05), Color.white]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        withAnimation {
                            if isEditing {
                                saveProfile()
                            }
                            isEditing.toggle()
                        }
                    }) {
                        Text(isEditing ? "Save" : "Edit")
                            .fontWeight(.semibold)
                            .foregroundColor(.purple)
                    }
                }
            }
            .alert("Profile Saved", isPresented: $showingSaveSuccess) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your profile has been updated successfully!")
            }
            .onAppear {
                loadProfile()
            }
        }
    }
    
    // MARK: - Profile Header
    private var profileHeader: some View {
        VStack(spacing: 16) {
            // Profile Avatar
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        gradient: Gradient(colors: [Color.purple.opacity(0.3), Color.purple.opacity(0.1)]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 120, height: 120)
                
                Circle()
                    .fill(Color.purple)
                    .frame(width: 100, height: 100)
                
                Text(userProfile.name.prefix(1).uppercased())
                    .font(.system(size: 50, weight: .bold))
                    .foregroundColor(.white)
            }
            .shadow(color: Color.purple.opacity(0.3), radius: 10, x: 0, y: 5)
            
            if !isEditing && !userProfile.name.isEmpty {
                Text(userProfile.name)
                    .font(.title2)
                    .fontWeight(.bold)
                
                if !userProfile.location.isEmpty {
                    HStack {
                        Image(systemName: "location.fill")
                            .foregroundColor(.gray)
                            .font(.caption)
                        Text(userProfile.location)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(.top, 20)
    }
    
    // MARK: - Profile Display View
    private var profileDisplayView: some View {
        VStack(spacing: 20) {
            // Bio Section
            if !userProfile.bio.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("About Me")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(userProfile.bio)
                        .font(.body)
                        .foregroundColor(.secondary)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.white)
                        .cornerRadius(12)
                }
            }
            
            // Contact Info
            VStack(alignment: .leading, spacing: 12) {
                Text("Contact Information")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                VStack(spacing: 12) {
                    InfoRow(icon: "envelope.fill", label: "Email", value: userProfile.email)
                    if !userProfile.location.isEmpty {
                        InfoRow(icon: "location.fill", label: "Location", value: userProfile.location)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
            }
            
            // Empty State
            if userProfile.name.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "person.crop.circle.badge.plus")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text("Complete Your Profile")
                        .font(.title3)
                        .fontWeight(.semibold)
                    
                    Text("Add your information to connect with workout buddies")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(40)
            }
        }
    }
    
    // MARK: - Profile Edit Form
    private var profileEditForm: some View {
        VStack(spacing: 20) {
            // Name Field
            VStack(alignment: .leading, spacing: 8) {
                Text("Name")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                TextField("Enter your name", text: $userProfile.name)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            // Location Field
            VStack(alignment: .leading, spacing: 8) {
                Text("Location")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                TextField("City, Country", text: $userProfile.location)
                    .textFieldStyle(.plain)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            // Bio Field
            VStack(alignment: .leading, spacing: 8) {
                Text("Bio")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                TextEditor(text: $userProfile.bio)
                    .frame(height: 120)
                    .padding(8)
                    .background(Color.white)
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
            }
            
            Text("\(userProfile.bio.count)/200 characters")
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .onChange(of: userProfile.bio) { oldValue, newValue in
                    if newValue.count > 200 {
                        userProfile.bio = String(newValue.prefix(200))
                    }
                }
        }
    }
    
    // MARK: - Action Buttons
    private var actionButtons: some View {
        VStack(spacing: 16) {
            if !isEditing {
                Button(action: {
                    firebaseManager.signOut()
                }) {
                    HStack {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                        Text("Sign Out")
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .cornerRadius(12)
                }
                .padding(.top, 20)
            }
        }
    }
    
    // MARK: - Helper Methods
    private func loadProfile() {
        guard let userId = firebaseManager.currentUser?.uid else {
            isLoading = false
            return
        }
        
        firebaseManager.fetchUserProfile { profile in
            if let profile = profile {
                userProfile = profile
            } else {
                // Create new profile with email from Firebase Auth
                userProfile.userId = userId
                userProfile.email = firebaseManager.currentUser?.email ?? ""
            }
            isLoading = false
        }
    }
    
    private func saveProfile() {
        guard let userId = firebaseManager.currentUser?.uid else { return }
        
        userProfile.userId = userId
        userProfile.lastUpdated = Date()
        
        if userProfile.createdDate.timeIntervalSince1970 < 1000 {
            userProfile.createdDate = Date()
        }
        
        firebaseManager.saveUserProfile(userProfile)
        showingSaveSuccess = true
    }
}


// MARK: - Info Row Component
struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.purple)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.body)
            }
            
            Spacer()
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(FirebaseManager())
}

