//
//  OnboardingView.swift
//  FitTrack pro IOS application
//
//  Professional Onboarding Experience
//
/*
import SwiftUI

/**
 * Onboarding Flow View
 * 
 * Guides new users through setup with:
 * - Name input
 * - Age input
 * - Weight input (current & target)
 * - Fitness goals selection
 */
struct OnboardingView: View {
    @EnvironmentObject var dataManager: UnifiedDataManager
    @State private var currentStep = 0
    @State private var name = ""
    @State private var age = ""
    @State private var currentWeight = ""
    @State private var targetWeight = ""
    @State private var height = ""
    @State private var selectedGoals: Set<String> = []
    @State private var activityLevel: UserProfile.ActivityLevel = .moderatelyActive
    
    let fitnessGoals = ["Weight Loss", "Muscle Gain", "Endurance", "Flexibility", "General Fitness", "Athletic Performance"]
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.6), Color.purple.opacity(0.6)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack {
                // Progress indicator
                ProgressView(value: Double(currentStep), total: 4)
                    .progressViewStyle(LinearProgressViewStyle(tint: .white))
                    .padding()
                
                TabView(selection: $currentStep) {
                    // Step 1: Name
                    stepOne.tag(0)
                    
                    // Step 2: Age & Height
                    stepTwo.tag(1)
                    
                    // Step 3: Weight
                    stepThree.tag(2)
                    
                    // Step 4: Goals
                    stepFour.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
        }
    }
    
    // MARK: - Step 1: Name
    private var stepOne: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "person.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.white)
            
            Text("What's your name?")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            Text("Let's personalize your experience")
                .foregroundColor(.white.opacity(0.8))
            
            TextField("Enter your name", text: $name)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .frame(maxWidth: 300)
                .font(.title3)
            
            Spacer()
            
            Button(action: { withAnimation { currentStep = 1 } }) {
                Text("Continue")
                    .fontWeight(.semibold)
                    .foregroundColor(.blue)
                    .frame(maxWidth: 300)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(15)
            }
            .disabled(name.isEmpty)
            .opacity(name.isEmpty ? 0.5 : 1.0)
            .padding(.bottom, 50)
        }
        .padding()
    }
    
    // MARK: - Step 2: Age & Height
    private var stepTwo: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "ruler.fill")
                .font(.system(size: 80))
                .foregroundColor(.white)
            
            Text("Tell us about yourself")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 20) {
                VStack(alignment: .leading) {
                    Text("Age")
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                    
                    TextField("Enter your age", text: $age)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.numberPad)
                        .font(.title3)
                }
                
                VStack(alignment: .leading) {
                    Text("Height (cm)")
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                    
                    TextField("Enter your height", text: $height)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.decimalPad)
                        .font(.title3)
                }
            }
            .frame(maxWidth: 300)
            
            Spacer()
            
            HStack(spacing: 20) {
                Button(action: { withAnimation { currentStep = 0 } }) {
                    Text("Back")
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(width: 140)
                        .padding()
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(15)
                }
                
                Button(action: { withAnimation { currentStep = 2 } }) {
                    Text("Continue")
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                        .frame(width: 140)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(15)
                }
                .disabled(age.isEmpty || height.isEmpty)
                .opacity(age.isEmpty || height.isEmpty ? 0.5 : 1.0)
            }
            .padding(.bottom, 50)
        }
        .padding()
    }
    
    // MARK: - Step 3: Weight
    private var stepThree: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "scalemass.fill")
                .font(.system(size: 80))
                .foregroundColor(.white)
            
            Text("Weight Goals")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 20) {
                VStack(alignment: .leading) {
                    Text("Current Weight (kg)")
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                    
                    TextField("Enter current weight", text: $currentWeight)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.decimalPad)
                        .font(.title3)
                }
                
                VStack(alignment: .leading) {
                    Text("Target Weight (kg) - Optional")
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                    
                    TextField("Enter target weight", text: $targetWeight)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.decimalPad)
                        .font(.title3)
                }
            }
            .frame(maxWidth: 300)
            
            Spacer()
            
            HStack(spacing: 20) {
                Button(action: { withAnimation { currentStep = 1 } }) {
                    Text("Back")
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(width: 140)
                        .padding()
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(15)
                }
                
                Button(action: { withAnimation { currentStep = 3 } }) {
                    Text("Continue")
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                        .frame(width: 140)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(15)
                }
                .disabled(currentWeight.isEmpty)
                .opacity(currentWeight.isEmpty ? 0.5 : 1.0)
            }
            .padding(.bottom, 50)
        }
        .padding()
    }
    
    // MARK: - Step 4: Goals
    private var stepFour: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: "target")
                .font(.system(size: 80))
                .foregroundColor(.white)
            
            Text("What are your goals?")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            Text("Select all that apply")
                .foregroundColor(.white.opacity(0.8))
            
            ScrollView {
                VStack(spacing: 15) {
                    ForEach(fitnessGoals, id: \.self) { goal in
                        Button(action: {
                            if selectedGoals.contains(goal) {
                                selectedGoals.remove(goal)
                            } else {
                                selectedGoals.insert(goal)
                            }
                        }) {
                            HStack {
                                Text(goal)
                                    .foregroundColor(selectedGoals.contains(goal) ? .blue : .white)
                                Spacer()
                                if selectedGoals.contains(goal) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.blue)
                                }
                            }
                            .padding()
                            .background(selectedGoals.contains(goal) ? Color.white : Color.white.opacity(0.2))
                            .cornerRadius(12)
                        }
                    }
                }
                .frame(maxWidth: 300)
            }
            .frame(height: 300)
            
            Spacer()
            
            HStack(spacing: 20) {
                Button(action: { withAnimation { currentStep = 2 } }) {
                    Text("Back")
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(width: 140)
                        .padding()
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(15)
                }
                
                Button(action: completeOnboarding) {
                    Text("Get Started")
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                        .frame(width: 140)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(15)
                }
                .disabled(selectedGoals.isEmpty)
                .opacity(selectedGoals.isEmpty ? 0.5 : 1.0)
            }
            .padding(.bottom, 50)
        }
        .padding()
    }
    
    // MARK: - Complete Onboarding
    private func completeOnboarding() {
        print("✅ Completing onboarding questions...")
        
        // Save the user's data temporarily
        UserDefaults.standard.set(name, forKey: "onboardingName")
        UserDefaults.standard.set(age, forKey: "onboardingAge")
        UserDefaults.standard.set(currentWeight, forKey: "onboardingWeight")
        UserDefaults.standard.set(targetWeight, forKey: "onboardingTargetWeight")
        UserDefaults.standard.set(height, forKey: "onboardingHeight")
        UserDefaults.standard.set(Array(selectedGoals), forKey: "onboardingGoals")
        
        // Mark that user has seen onboarding
        UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
        UserDefaults.standard.synchronize()
        
        print("✅ Onboarding data saved! Now showing login screen...")
        
        // Notify to transition to login
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: NSNotification.Name("OnboardingCompleted"), object: nil)
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(UnifiedDataManager())
}
*/
