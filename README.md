# CourtClock

CourtClock is a native UIKit basketball period timer for iPad, designed for the iPad mini 2 on iOS 12. The Xcode project includes the original `BuzzerSDSP01.wav` arena recording. The installed app runs offline and has no third-party dependencies.

## Run the clock

1. Hold the iPad in landscape. Tap **Period length** to set 1–99 minutes. The default is 10 minutes, and the app remembers your last setting.
2. Tap **Test Buzzer** to hear the recording through your game-day speaker. Set the volume on the iPad or speaker.
3. Tap **Start**. The display stays awake while the clock runs. Tap **Pause** to freeze the remaining time and **Resume** to continue.
4. At `00:00`, the horn plays once. Tap **Reset** to reload the configured period and stop any current buzzer playback.

Leaving the app pauses a running clock. Changing the period length while paused resets the countdown to the new duration.

## Build and install on iPad mini 2

Use **Xcode 15.3 on macOS Sonoma 14.x**. Apple lists support for deploying to and debugging iOS 12 with this version. Newer Xcode versions have higher minimum deployment targets. For example, Xcode 27.2 starts at iOS 15. Keep the project's deployment target at **iOS 12.0** for the mini 2. [Apple's Xcode compatibility table](https://developer.apple.com/xcode/system-requirements/) · [Apple's older Xcode downloads](https://developer.apple.com/download/all/?q=Xcode%2015.3)

1. Extract the source ZIP or clone your repository, then open `CourtClock.xcodeproj` in Xcode 15.3.
2. Sign in under **Xcode → Settings → Accounts**. In the **CourtClock** target under **Signing & Capabilities**, enable **Automatically manage signing**, select your team, and replace `com.example.CourtClock` with a unique bundle identifier.
3. Connect and unlock the iPad over USB. Tap **Trust** if prompted. In Xcode, select the connected iPad as the run destination for the **CourtClock** scheme.
4. Choose **Product → Run**. If iOS 12 shows **Untrusted Developer**, open **Settings → General → Profiles & Device Management** and trust your development profile, if shown. Then open CourtClock on the iPad.
5. Disconnect the cable, turn on Airplane Mode, and try the one-minute check below.

Apple provisioning may require an internet connection during setup. With a free Personal Team, the provisioning profile expires after seven days. Run from Xcode again to refresh the installation. [Apple's device installation guide](https://developer.apple.com/documentation/xcode/building-and-running-an-app) · [Apple's account and provisioning limits](https://developer.apple.com/help/account/basics/about-your-developer-account/)

To compile locally without signing, run this in the repository folder using the compatible Xcode installation:

```sh
xcodebuild -project CourtClock.xcodeproj -scheme CourtClock \
  -destination 'generic/platform=iOS' -derivedDataPath DerivedData \
  CODE_SIGNING_ALLOWED=NO build
```

## Guided Access on iOS 12

1. Open **Settings → General → Accessibility → Guided Access**. Turn on Guided Access and set a passcode.
2. Open CourtClock in landscape and triple-click the **Home** button. If you see a shortcut menu, choose **Guided Access**.
3. In **Options**, leave **Touch** and **Software Keyboards** enabled so the timer and period editor work. Keep **Time Limit** off. Leave the controls outside any masked area, then tap **Start**.
4. To end the session, triple-click **Home**, enter the Guided Access passcode, and tap **End**. [Apple's iPad user guide for Home-button models](https://cdsassets.apple.com/live/6GJYWVAV/user/ma1725_ipad_user_guide.pdf)

## Host the source on GitHub

GitHub stores and shares the repository. To run the native app on an iPad, use Xcode to compile, sign, and install it. Create an empty private repository named **CourtClock** and run the following commands from the extracted source folder. Replace `YOUR-USERNAME` with your GitHub username.

```sh
git init -b main
git add .
git commit -m "Add native CourtClock iPad app"
git remote add origin https://github.com/YOUR-USERNAME/CourtClock.git
git push -u origin main
```

On another Mac, clone that URL and open the Xcode project. Keep the repository private if the recording is for your own use.

## One-minute iPad check

- Set the period to one minute and test the horn at game volume with the intended speaker.
- Start, pause after a few seconds, confirm the display holds, then resume. Let it reach `00:00` and listen for one full horn.
- Reset and verify that the display returns to `01:00`. Start again and check the screen remains awake beyond the configured Auto-Lock interval. Use a longer period if needed.
- Repeat in Airplane Mode and check all controls in Guided Access. If using Bluetooth audio, turn Bluetooth back on while leaving Wi-Fi off.

The countdown logic passed local checks for pause, resume, reset, and single completion. The Swift sources compiled and linked for arm64 with an iOS 12.0 minimum using the command-line compiler. A full Xcode 15.3 build and on-device verification are pending.
