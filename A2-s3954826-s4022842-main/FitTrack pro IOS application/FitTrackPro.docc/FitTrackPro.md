# ``FitTrack_pro_IOS_application``

A comprehensive fitness tracking iOS application built with SwiftUI.

## Overview

FitTrack Pro is a modern fitness tracking application that helps users monitor their workouts, track progress, connect with workout buddies, and participate in community challenges. Built with SwiftUI and leveraging both local (SwiftData) and cloud (Firebase) persistence.

![FitTrack Pro Logo](fittrack-header)

## Topics

### Essentials

- <doc:GettingStarted>
- <doc:Architecture>
- <doc:DataPersistence>

### Views

- ``HomeView``
- ``WorkoutTrackerView``
- ``AddWorkoutView``
- ``BuddyMatchView``
- ``CommunityChallengeView``
- ``AchievementsView``

### ViewModels

- ``HomeViewModel``
- ``WorkoutTrackerViewModel``
- ``AddWorkoutViewModel``

### Data Models

- ``Workout``
- ``Exercise``
- ``UserProfile``
- ``Achievement``
- ``Buddy``
- ``Challenge``

### Data Management

- ``UnifiedDataManager``
- ``SwiftDataManager``
- ``FirebaseManager``
- ``WorkoutManager``
- ``AchievementManager``
- ``BuddyManager``
- ``ChallengeManager``

### Networking

- ``NetworkService``
- ``QuoteService``
- ``APIConfiguration``

### Custom Components

- ``ActivityGraphLayout``
- ``WorkoutCardView``

## Features

### Workout Tracking
Log and monitor your workouts with detailed exercise tracking, including sets, reps, weight, and duration.

### Progress Analytics
View weekly statistics and track your progress over time with intuitive visualizations.

### Social Features
Connect with nearby workout buddies who share similar fitness goals and activity preferences.

### Community Challenges
Participate in community-wide fitness challenges and compete with other users.

### Achievement System
Unlock achievements as you hit fitness milestones and maintain consistent workout routines.

### Cloud Sync
Your data is automatically synchronized between local storage (SwiftData) and cloud storage (Firebase).

## Technical Requirements

- iOS 17.0+
- Xcode 15.4+
- Swift 5.9+

## Architecture

FitTrack Pro follows the MVVM (Model-View-ViewModel) architectural pattern with clean separation of concerns:

- **Models**: Data structures representing app entities
- **Views**: SwiftUI views for the user interface
- **ViewModels**: Business logic and state management
- **Managers**: Specialized components for data persistence and networking

## Data Persistence

The app uses a dual-persistence strategy:

1. **Local Storage (SwiftData)**: Fast, offline-first data access
2. **Cloud Storage (Firebase)**: Backup and sync across devices

The ``UnifiedDataManager`` coordinates between both systems seamlessly.

## Copyright

© 2025 FitTrack Pro. All rights reserved.
Created by Tamim Saadat & Serg Angelo Torres for COSC2471/3139 iPhone Software Engineering.

