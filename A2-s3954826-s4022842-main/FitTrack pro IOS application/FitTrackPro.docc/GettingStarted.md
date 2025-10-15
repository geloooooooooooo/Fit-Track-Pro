# Getting Started

Learn how to set up and run FitTrack Pro.

## Overview

This guide will walk you through setting up FitTrack Pro on your development machine and understanding the basic workflow of the application.

## Prerequisites

Before you begin, ensure you have:

- macOS 13.0 or later
- Xcode 15.4 or later
- An active Apple Developer account (for device testing)
- Firebase project (for cloud sync features)

## Installation

### Step 1: Clone the Repository

```bash
git clone https://github.com/rmit-iPSE-s2-2025/A2-s3954826-s4022842.git
cd A2-s3954826-s4022842-main
```

### Step 2: Open the Project

Open `FitTrack pro IOS application.xcodeproj` in Xcode.

### Step 3: Configure Firebase

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com)
2. Add an iOS app to your Firebase project
3. Download `GoogleService-Info.plist`
4. Add it to your Xcode project

### Step 4: Build and Run

1. Select your target device or simulator
2. Press `Cmd + R` to build and run
3. The app will launch with the splash screen

## First Launch Flow

When you first launch FitTrack Pro, you'll experience:

1. **Splash Screen**: Animated intro (2.5 seconds)
2. **Login/Registration**: Create an account or continue as guest
3. **Onboarding**: Set up your fitness profile (new users only)
4. **Home Dashboard**: Your main fitness hub

## Quick Start Guide

### Logging Your First Workout

1. Navigate to the **Workouts** tab
2. Tap the **+** button in the top-right
3. Select workout type (Cardio, Strength, Core, Yoga, or Custom)
4. Add exercises with sets, reps, and weight
5. Save your workout

### Viewing Progress

1. Go to the **Home** tab
2. View your daily progress rings
3. Check weekly statistics
4. Read your motivational quote (fetched from REST API)

### Finding Workout Buddies

1. Navigate to the **Buddies** tab
2. Browse nearby users with similar goals
3. Send match requests
4. Connect and motivate each other

### Joining Challenges

1. Go to the **Challenges** tab
2. Browse active community challenges
3. Join challenges that match your goals
4. Track your progress against the community

## Understanding the Gesture System

FitTrack Pro includes a custom sequenced gesture on workout cards:

1. **Long press** on a workout card (0.5 seconds)
2. Card highlights and scales up
3. **Drag right** while holding to mark as priority
4. Release to see the priority star

This gesture prevents accidental interactions while enabling power users to quickly prioritize workouts.

## Data Syncing

Your workout data is automatically saved to:

- **SwiftData** (local device storage)
- **Firebase Firestore** (cloud storage)

This ensures your data is:
- Available offline
- Synchronized across devices
- Backed up in the cloud

## Troubleshooting

### Build Errors

If you encounter build errors:

1. Clean build folder: `Cmd + Shift + K`
2. Delete derived data
3. Restart Xcode
4. Ensure all dependencies are resolved

### Firebase Connection Issues

If Firebase isn't working:

1. Verify `GoogleService-Info.plist` is in the project
2. Check your Firebase project settings
3. Ensure Firestore is enabled in Firebase Console

### API Rate Limiting

The motivational quotes API (ZenQuotes) has a rate limit:

- 5 requests per 30 seconds
- FitTrack Pro caches quotes to avoid hitting limits
- Fallback quotes are available offline

## Next Steps

- Explore the <doc:Architecture> to understand the codebase structure
- Learn about <doc:DataPersistence> for advanced data management
- Check the API documentation for specific components

