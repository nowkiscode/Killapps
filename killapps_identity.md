# Killapps Project Identity

## Overview
**Killapps** is a lightweight macOS utility application built with Swift and SwiftUI. Its primary purpose is to monitor real-time memory usage of running applications and provide a quick, user-friendly interface to force-terminate (kill) selected apps.

## Tech Stack
- **Platform**: macOS
- **Language**: Swift
- **UI Framework**: SwiftUI (with AppKit bridging via `NSViewRepresentable` for visual effects)
- **Architecture**: MVVM-pattern (Model-View-ViewModel)

## Key Features
1. **Real-time App Monitoring**: Uses `NSWorkspace.shared.runningApplications` to track currently active macOS apps.
2. **Memory Usage Tracking**: Executes the UNIX command `/bin/ps -ax -o pid=,rss=` via `Process` to fetch real-time memory consumption for each running process, displaying it cleanly in MB or GB.
3. **Auto-refresh**: Periodically updates the application list and memory data every 5 seconds using a Combine `Timer.publish`.
4. **App Termination**: Allows users to select multiple applications via checkboxes and force-quit them simultaneously using `forceTerminate()`.
5. **Native macOS UI**: Utilizes `NSVisualEffectView` for the native blurred background look (translucent header).

## Code Structure (Key Components)
- `AppItem` (Model): Represents a running application, storing its ID (PID), name, icon, `NSRunningApplication` instance, memory usage string, and selection state.
- `AppListViewModel` (ViewModel): 
  - Manages the state (`@Published var runningApps`).
  - Contains `updateApps()` to fetch apps and memory.
  - Contains `fetchAllMemoryUsage()` which runs the `ps` command.
  - Contains `killSelected()` to terminate apps.
- `ContentView` (View): The main SwiftUI view rendering the header, the list of apps with memory tags and checkboxes, and the footer button to kill selected apps.
- `VisualEffectView`: A helper struct to wrap `NSVisualEffectView` for SwiftUI.

## AI Reference Note
When working on this project, keep in mind that it relies on system-level permissions (specifically `ps` command execution). If memory usage isn't displaying correctly, sandbox or permission settings are likely the cause. Modifying the UI should adhere to native macOS design guidelines (AppKit/SwiftUI integration).
