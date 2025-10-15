import SwiftUI

struct BuddyMatchView: View {
    @ObservedObject var buddyManager: BuddyManager
    @State private var currentBuddyIndex: Int = 0
    @State private var offset = CGSize.zero
    @State private var showMatchAnimation = false
    @State private var isLoading = true
    @State private var errorMessage: String? = nil

    var firebaseManager: FirebaseManager

    var body: some View {
        NavigationView {
            VStack {
                if isLoading {
                    ProgressView("Loading buddies…")
                        .progressViewStyle(CircularProgressViewStyle())
                        .padding()
                } else if let errorMessage = errorMessage {
                    Text("Error: \(errorMessage)")
                        .foregroundColor(.red)
                        .padding()
                } else if buddyManager.availableBuddies.isEmpty {
                    noBuddiesView
                } else {
                    buddyProfileCardStack
                    actionButtons
                    Spacer()
                }
            }
            .navigationTitle("Find a Buddy")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: MatchedBuddiesView()) {
                        Image(systemName: "heart.fill")
                            .imageScale(.large)
                            .foregroundColor(.purple)
                            .accessibilityLabel("View Matched Buddies")
                    }
                }
            }
            .onAppear {
                buddyManager.loadSampleBuddies()
                isLoading = false
            }
            .overlay(matchAnimationOverlay)
        }
        .environmentObject(buddyManager)

    }

    func loadBuddies() {
        isLoading = true
        errorMessage = nil
        buddyManager.fetchBuddies(firebaseManager: firebaseManager) {
            DispatchQueue.main.async {
                isLoading = false
            }
        }
    }

    // MARK: - Buddy Card Stack
    private var buddyProfileCardStack: some View {
        ZStack {
            ForEach(Array(buddyManager.availableBuddies.enumerated()), id: \.element.id) { index, buddy in
                if index >= currentBuddyIndex &&
                   index < currentBuddyIndex + 2 &&
                   index < buddyManager.availableBuddies.count {
                    
                    buddyProfileCard(buddy: buddy)
                        .offset(x: index == currentBuddyIndex ? offset.width : 0)
                        .scaleEffect(index == currentBuddyIndex ? 1 : 0.95)
                        .rotationEffect(.degrees(index == currentBuddyIndex ? Double(offset.width / 20) : 0))
                        .opacity(index == currentBuddyIndex ? 1 : 0.5)
                        .gesture(index == currentBuddyIndex ? swipeGesture : nil)
                        .zIndex(Double(buddyManager.availableBuddies.count - index))
                        .animation(.spring(), value: offset)
                }
            }
        }
        .frame(height: 550)
    }

    // MARK: - Buddy Profile Card
    private func buddyProfileCard(buddy: Buddy) -> some View {
        VStack(spacing: 32) {
            Circle()
                .fill(Color.blue)
                .frame(width: 120, height: 120)
                .overlay(
                    Text(String(buddy.name.prefix(1)))
                        .font(.largeTitle)
                        .foregroundColor(.white)
                )
                .padding(.top, 32)

            Text(buddy.name)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primary)

            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(.gray)
                Text(buddy.location)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer()
        }
        .frame(width: 320, height: 380)
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.07), radius: 9, x: 0, y: 4)
    }


    // MARK: - Action Buttons
    private var actionButtons: some View {
        HStack(spacing: 60) {
            Button(action: passBuddy) {
                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.1))
                        .frame(width: 70, height: 70)
                    Image(systemName: "xmark")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                }
            }

            Button(action: likeBuddy) {
                ZStack {
                    Circle()
                        .fill(Color.purple)
                        .frame(width: 70, height: 70)
                    Image(systemName: "heart.fill")
                        .font(.title)
                        .foregroundColor(.white)
                }
            }
        }
        .padding(.bottom, 10)
    }

    // MARK: - No Buddies View
    private var noBuddiesView: some View {
        VStack(spacing: 20) {
            Image(systemName: "person.2.slash")
                .font(.system(size: 80))
                .foregroundColor(.gray)
            
            Text("No More Buddies Available")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Check back later for new workout buddies in your area!")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    // MARK: - Match Animation Overlay
    private var matchAnimationOverlay: some View {
        Group {
            if showMatchAnimation {
                ZStack {
                    Color.black.opacity(0.7)
                        .ignoresSafeArea()
                    
                    VStack(spacing: 30) {
                        Image(systemName: "heart.circle.fill")
                            .font(.system(size: 100))
                            .foregroundColor(.purple)
                            .scaleEffect(showMatchAnimation ? 1.2 : 0.5)
                            .animation(.spring(response: 0.5, dampingFraction: 0.6), value: showMatchAnimation)
                        
                        Text("It's a Match!")
                            .font(.system(size: 36, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("You can now connect with this buddy")
                            .font(.body)
                            .foregroundColor(.white.opacity(0.8))
                        
                        Button(action: {
                            withAnimation {
                                showMatchAnimation = false
                            }
                        }) {
                            Text("Continue")
                                .font(.headline)
                                .foregroundColor(.purple)
                                .padding(.horizontal, 40)
                                .padding(.vertical, 12)
                                .background(Color.white)
                                .cornerRadius(25)
                        }
                        .padding(.top, 30)
                    }
                }
                .transition(.opacity)
            }
        }
    }

    // MARK: - Swipe Gesture
    private var swipeGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                offset = value.translation
            }
            .onEnded { value in
                let swipeThreshold: CGFloat = 100
                if abs(value.translation.width) > swipeThreshold {
                    if value.translation.width > 0 {
                        likeBuddy()
                    } else {
                        passBuddy()
                    }
                } else {
                    withAnimation(.spring()) {
                        offset = .zero
                    }
                }
            }
    }

    // MARK: - Action Methods
    private func likeBuddy() {
        guard currentBuddyIndex < buddyManager.availableBuddies.count else { return }
        withAnimation(.easeOut(duration: 0.3)) {
            offset = CGSize(width: 500, height: 0)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            let buddy = buddyManager.availableBuddies[currentBuddyIndex]
            buddyManager.matchWithBuddy(buddy)
            withAnimation {
                showMatchAnimation = true
            }
            moveToNextBuddy()
        }
    }

    private func passBuddy() {
        withAnimation(.easeOut(duration: 0.3)) {
            offset = CGSize(width: -500, height: 0)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            moveToNextBuddy()
        }
    }

    private func moveToNextBuddy() {
        offset = .zero
        currentBuddyIndex += 1
    }
}

// MARK: - Matched Buddies View
struct MatchedBuddiesView: View {
    @EnvironmentObject var buddyManager: BuddyManager
    
    var body: some View {
        List {
            ForEach(buddyManager.matchedBuddies) { buddy in
                HStack(spacing: 15) {
                    ZStack {
                        Circle()
                            .fill(Color.purple)
                            .frame(width: 50, height: 50)
                        Image(systemName: "person.fill")
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(buddy.name)
                            .font(.headline)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(.gray)
                        .font(.caption)
                }
                .padding(.vertical, 8)
            }
        }
        .navigationTitle("Matched Buddies")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview
#Preview {

    BuddyMatchView(
        buddyManager: BuddyManager(),
        firebaseManager: FirebaseManager()
    )
}
