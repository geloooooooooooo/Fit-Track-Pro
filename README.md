# FitTrack Pro - iOS App Assignment

## Project Information
- **App Name:** FitTrack Pro
- **Group Members:** Tamim Saadat (s4012842) & Serg Angelo Torres (s3954826)
- **GitHub Repository:** https://github.com/rmit-iPSE-s2-2025/a2-s4022842-S3954826

## Assignment Details
- **Course:** COSC2471/3139 iPhone Software Engineering
- **Assignment:** A1 - Complete iOS SwiftUI & Software Engineering (SE) Artefacts

## Project Overview
FitTrack Pro is a comprehensive fitness tracking iOS application built with SwiftUI. The app combines essential fitness tracking features with community-driven motivation through workout buddy matching and community challenges.

## Key Features
1. **Home Dashboard** - Daily progress and motivational content
2. **Workout Tracker** - Weekly statistics and activity logging
3. **Add Workout** - Comprehensive workout logging form
4. **Buddy Match** - Workout partner matching system
5. **Community Challenges** - Challenge participation and progress tracking

## Technical Requirements Met
✅ 5 connected screens implemented  
✅ Custom Layout protocol (ActivityGraphLayout)  
✅ SwiftUI layouts and components  
✅ Data structures for storage (no databases)  
✅ Clean, well-commented code  
✅ Apple HIG compliance  

## Features
- **Workout Tracking**: Multiple workout types, duration, calories, exercises
- **Achievements System**: Unlockable badges and progress tracking
- **Activity Analytics**: Weekly activity graph with custom layout
- **Social Features**: Buddy matching and community challenges
- **Dashboard**: Personalized welcome and quick stats

## Technical Stack
- **Framework**: SwiftUI
- **Language**: Swift 5.0
- **iOS Target**: 17.5+
- **Architecture**: MVVM with ObservableObject pattern

## Getting Started
1. Clone the repository
2. Open `FitTrack pro IOS application.xcodeproj` in Xcode
3. Build and run the project

## Project Structure
```
FitTrack pro IOS application/
├── ContentView.swift              # Main content view
├── HomeView.swift                 # Dashboard
├── AddWorkoutView.swift           # Workout logging
├── AchievementsView.swift         # Achievements system
├── BuddyMatchView.swift           # Social matching
├── CommunityChallengeView.swift   # Community features
├── ActivityGraphLayout.swift      # Custom activity graph
├── DataModels.swift               # Data structures
└── DataManagers.swift             # Business logic
```

## Architecture
- **MVVM Pattern**: Model-View-ViewModel architecture
- **ObservableObject**: Reactive data binding
- **Environment Objects**: Shared state management
- **Custom Layout**: ActivityGraphLayout protocol implementation

## Testing
- **Unit Tests**: Data models and business logic
- **UI Tests**: User interactions and navigation
- **Preview Testing**: SwiftUI previews for rapid development
- **Integration Tests**: Cross-feature functionality

## Future Enhancements
- **Data Persistence**: Core Data integration
- **HealthKit Sync**: Apple Health integration
- **Push Notifications**: Workout reminders
- **Cloud Sync**: iCloud data synchronization
- **Advanced Analytics**: Detailed fitness insights

## Contributors
- **Tamim Saadat** - Main developer
- **Serg Angelo Torres** - Team member

## License
This project is created for educational purposes as part of the RMIT iOS Programming course.

## References

Google Blog (2023) 'Meet the new Fitbit app that's redesigned with you in mind', Google. Available at: https://blog.google/products/fitbit/introducing-the-all-new-fitbit-app/ (Accessed: 17 August 2025).

Android Police (2025) 'Fitbit's big Wear OS redesign is starting to show up', Android Police. Available at: https://www.androidpolice.com/fitbit-wearos-material-3-expressive-redesign/ (Accessed: 17 August 2025).

Grandview Research (2024) 'Fitness App Market Size & Share | Industry Report, 2030', Grandview Research. Available at: https://www.grandviewresearch.com/industry-analysis/fitness-app-market (Accessed: 17 August 2025).

Lemon8 (2024) 'Top 5 Must-Have Fitness Apps for Your Fitness Journey', Lemon8. Available at: https://www.lemon8-app.com/emily_kidd/7267339739705983494?region=us (Accessed: 17 August 2025).

Neklo (2025) 'How to Create a Fitness App', Neklo. Available at: https://neklo.com/blog/fitness-app-development-essentials (Accessed: 17 August 2025).

Apple Developer (2025) Human Interface Guidelines. Available at: https://developer.apple.com/design/human-interface-guidelines/ (Accessed: 25 August 2025).

Edamam (2025) Edamam Food and Nutrition Database API. Available at: https://developer.edamam.com/ (Accessed: 25 August 2025).

ZenQuotes (2025) ZenQuotes API Documentation. Available at: https://zenquotes.io/ (Accessed: 25 August 2025).

---

**FitTrack Pro** - Your complete fitness companion on iOS! 🏃‍♂️💪

