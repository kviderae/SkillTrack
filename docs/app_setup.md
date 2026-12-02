# App Startup Guide

## Overview

This guide explains how to install the required dependencies and run the application.

## 1. Install Required Dependencies

Make sure these dependencies are installed on your device:
Node.js (LTS)
npm
Expo Go (for running on a physical device)
Android Studio and Android Emulator (for running on an emulated device)
Git

If you do not already have the required software installed, follow these steps first.
### Node.js and npm

1. Visit the [official Node.js website](https://nodejs.org/).
2. Download and install the recommended LTS version.
3. Open PowerShell or a terminal and verify the installation:

```powershell
node -v
npm -v
```
Both commands should display version numbers.

### Git (if needed)

If you need to download the project from its repository, install Git from the [official Git website](https://git-scm.com/downloads).

### Expo Go (optional)

If you want to test the app on a physical phone, install **Expo Go** from your device's app store.

Alternatively, you can use an Android emulator if one is already configured on your computer.

## 2. Download and Open the Application

If you have not already received the project files, clone the repository using the URL provided by the project team:

```powershell
git clone https://github.com/kviderae/SkillTrack.git
```

Navigate into the downloaded project folder:

```powershell
cd <project-folder-location>
```

If you already have the project files, open a terminal in the project folder instead. This should be the folder containing `package.json`.

## 3. Install the Application Dependencies

Run the following command from the project folder:

```powershell
npm install
```

This installs the packages needed to run the application. You generally only need to do this the first time, or whenever the project's dependencies change.

Wait for the command to finish before continuing.

## 4. Start the Application

Run:

```powershell
npx expo start
```

Wait for Expo to finish starting. A QR code and available launch options should appear in the terminal.

## 5. Open the App for Testing

Choose one of the following methods.

### Option A: Physical Phone

1. Make sure your phone and computer are connected to the same Wi-Fi network.
2. Open Expo Go on your phone.
3. Scan the QR code displayed in the terminal.
4. Wait for the application to load.

### Option B: Android Emulator

1. Start your configured Android emulator.
2. With the Expo server running, press `a` in the terminal where Expo is running, or run `npx expo start --android` from another terminal in the project folder.
3. Wait for the application to launch.

## 6. Basic Testing Checklist

Once the application opens, verify the following:

- [ ] The app launches without crashing.
- [ ] The main navigation tabs are visible.
- [ ] Each tab opens the expected screen.
- [ ] Subpages can be opened.
- [ ] Placeholder detail pages display correctly.
- [ ] Back navigation works as expected.
- [ ] No unexpected error messages appear.

Some screens may contain placeholder content if their functionality has not yet been implemented.

## 7. Troubleshooting

### The app cannot connect

Stop the Expo server with `Ctrl + C`, then restart it using:

```powershell
npx expo start --tunnel
```

Scan the new QR code if you are using a phone.

### The app does not load or displays outdated content

Stop the server and restart it with the cache cleared:

```powershell
npx expo start --clear
```

### A dependency or package error appears

Make sure you are in the project folder containing `package.json`, then run:

```powershell
npm install
```

Try starting the app again after installation finishes.

### The app still fails to start

Check that Node.js and npm are installed correctly and that you are using the correct project files. If the problem continues, share the error message with the project team.

## 8. Shut Down the Application

1. Return to the terminal running Expo.
2. Press `Ctrl + C` to stop the server.
3. Close Expo Go or the browser when finished.

The application can be started again later by opening the project folder and repeating Step 4.