# Dynamic Notch for macOS

Transform your MacBook Pro's notch into an interactive, expandable UI element inspired by iPhone's Dynamic Island. Dynamic Notch brings beautiful animations and useful widgets right to your menu bar.

## Features

### Core Functionality
- **Dynamic Overlay**: Floating UI element that anchors around the notch area (or top-center on devices without a notch)
- **Smooth Animations**: Spring-based animations with automatic expansion and collapse
- **System Integration**: Automatically adapts to macOS light and dark mode
- **Auto-hide**: Configurable auto-hide after periods of inactivity

### Widgets

#### Music Player
- Display currently playing track (title, artist, album art)
- Playback controls: Play/Pause, Skip Forward, Skip Backward
- Progress bar with time display
- Supports Apple Music via MediaPlayer API
- Compact and expanded views

#### Calendar & Reminders
- Shows upcoming events for the next 7 days
- Quick view of event details (date, time, title)
- Click to open events in Calendar app
- EventKit integration for real-time updates

#### Notifications
- Display incoming system notifications
- Auto-dismiss after 3 seconds
- Notification history
- Actionable notifications with dismiss button

## Requirements

- macOS 13.0 (Ventura) or later
- MacBook Pro with Apple Silicon (M1/M2/M3) recommended
- Xcode 15.0 or later for building

## Building the Project

1. Open the project in Xcode:
   ```bash
   open DynamicNotch.xcodeproj
   ```

2. Select your Mac as the build target

3. Build and run the project (⌘R)

## Permissions

Dynamic Notch requires the following permissions to function:

- **Calendar Access**: To display upcoming events and reminders
- **Media & Apple Music**: To control playback and display track information

On first launch, macOS will prompt you to grant these permissions. You can also manage permissions in:
`System Settings > Privacy & Security > Calendar/Media & Apple Music`

## Usage

### Basic Operation

1. **Idle State**: Shows the current time in a compact capsule
2. **Music Playing**: Automatically expands when music starts playing
3. **Tap to Expand**: Click the notch to expand and see full controls
4. **Hover**: Hovering over the notch prevents auto-hide
5. **Auto-hide**: Collapses after 5 seconds of inactivity (configurable)

### Settings

Access settings by clicking the menu bar icon:
- **Auto-hide**: Enable/disable automatic hiding
- **Auto-hide Delay**: Adjust delay from 1-10 seconds
- **Widgets**: Toggle individual widgets on/off
- **Theme**: Automatically follows system appearance

### Keyboard Shortcuts

- **⌘,**: Open Settings (when menu bar icon is selected)
- **⌘Q**: Quit application

## Architecture

```
DynamicNotch/
├── DynamicNotchApp.swift          # App entry point
├── AppDelegate.swift              # Menu bar setup and lifecycle
├── Views/
│   ├── NotchWindow.swift          # Main floating window controller
│   ├── NotchView.swift            # Primary notch UI container
│   └── SettingsView.swift         # Settings panel
├── Widgets/
│   ├── MusicPlayerWidget.swift    # Music playback controls
│   ├── CalendarWidget.swift       # Calendar events display
│   └── NotificationWidget.swift   # Notification banner
├── Managers/
│   ├── MusicPlayerManager.swift   # MediaPlayer integration
│   ├── CalendarManager.swift      # EventKit integration
│   └── NotificationManager.swift  # Notification handling
├── Models/
│   └── NotchState.swift           # State management
└── Helpers/
    └── AnimationHelpers.swift     # Animation utilities
```

## Customization

### Adding Custom Widgets

1. Create a new widget in the `Widgets/` directory
2. Implement your widget as a SwiftUI `View`
3. Add a new case to `NotchDisplayMode` enum
4. Update `NotchView` to display your widget
5. Add a toggle in `SettingsView`

### Modifying Dimensions

Edit `NotchDimensions` in `AnimationHelpers.swift`:
```swift
struct NotchDimensions {
    static let idleWidth: CGFloat = 160
    static let idleHeight: CGFloat = 37
    static let expandedWidth: CGFloat = 400
    // ... customize as needed
}
```

### Changing Animation Timing

Modify animation curves in `AnimationHelpers.swift`:
```swift
extension Animation {
    static let notchSpring = Animation.spring(response: 0.5, dampingFraction: 0.7)
    static let notchEaseInOut = Animation.easeInOut(duration: 0.3)
}
```

## Technical Details

### Window Management
- Uses borderless `NSWindow` positioned at `.statusBar` level
- Transparent background with shadow effects
- Stays visible across all spaces and doesn't appear in window cycle

### Music Integration
- MediaPlayer framework for system-wide music control
- Monitors playback state changes
- Updates in real-time with currently playing track

### Calendar Integration
- EventKit framework for calendar access
- Predicate-based queries for upcoming events
- Deep links to open events in Calendar app

### Notification Handling
- UserNotifications framework integration
- NSWorkspace notifications for app activation
- Custom notification display with auto-dismiss

## Troubleshooting

### Music Widget Not Working
- Ensure Music.app or another media player is running
- Check that MediaPlayer permission is granted
- Restart the app after granting permissions

### Calendar Widget Shows "No Access"
- Open System Settings > Privacy & Security > Calendar
- Enable calendar access for Dynamic Notch
- Grant full disk access if needed

### Notch Doesn't Appear
- Check that the app is running (menu bar icon visible)
- Verify the window level in NotchWindow.swift
- Try restarting the app

### Animation Performance
- Reduce transparency in System Settings if needed
- Close other apps using overlay windows
- Update to latest macOS version

## Known Limitations

- MediaPlayer API provides system-wide music info but may not support all third-party players
- Calendar deep links work best with default Calendar app
- Notification access is limited to apps that post UserNotifications

## Future Enhancements

- Spotify Web API integration for enhanced music controls
- Weather widget with location-based forecasts
- Timer and stopwatch functionality
- Custom shortcuts and script execution
- Plugin system for third-party widgets
- Handoff integration with iPhone
- AirPods battery indicator

## License

This project is provided as-is for educational and personal use.

## Credits

Inspired by Apple's Dynamic Island feature on iPhone 14 Pro and later.
