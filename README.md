# Student Base -- Student Management System

A Flutter-based Student Management System that allows an authenticated
user to maintain student records using **Firebase Authentication** and
**Cloud Firestore**. The application provides account access, a student
dashboard, student registration, student profile viewing, editing, and
deletion.

> **Project documentation note:** This README is based on the source
> files in the supplied `student_base.zip` archive. It describes the
> implemented application and separately identifies setup requirements
> and features that are not demonstrated by the supplied source.

------------------------------------------------------------------------

## Table of Contents

1.  [Project Overview](#1-project-overview)
2.  [Objectives](#2-objectives)
3.  [Core Features and Modules](#3-core-features-and-modules)
4.  [Technology Stack and Apparatus](#4-technology-stack-and-apparatus)
5.  [System Architecture](#5-system-architecture)
6.  [Project Folder Structure](#6-project-folder-structure)
7.  [Firebase Integration](#7-firebase-integration)
8.  [Cloud Firestore Database
    Architecture](#8-cloud-firestore-database-architecture)
9.  [Application Workflow and
    Operations](#9-application-workflow-and-operations)
10. [Installation and Setup](#10-installation-and-setup)
11. [How to Run the Application](#11-how-to-run-the-application)
12. [How to Build an Android APK](#12-how-to-build-an-android-apk)
13. [Testing and Verification](#13-testing-and-verification)
14. [Advantages](#14-advantages)
15. [Limitations and Disadvantages](#15-limitations-and-disadvantages)
16. [Future Enhancements](#16-future-enhancements)
17. [Security and Deployment Notes](#17-security-and-deployment-notes)
18. [Troubleshooting](#18-troubleshooting)

------------------------------------------------------------------------

## 1. Project Overview

**Student Base** is a mobile application developed with Flutter and
Dart. It is intended to make basic student-record management easier
through a mobile interface backed by Firebase cloud services.

A user creates an account or signs in using an email address and
password. After successful authentication, the application opens the
student dashboard. Student records can be added and viewed, opened as
individual profiles, edited, and deleted. The application stores each
signed-in user's student records in a separate Firestore subcollection.

The application uses:

-   **Flutter** to build the user interface and Android application.
-   **Dart** as the programming language.
-   **Firebase Authentication** for email-and-password account access.
-   **Cloud Firestore** to store and synchronize student records.
-   **Internet connection checking** to detect connectivity before
    presenting the authenticated application flow.

The supplied source has a dark interface with green accents and includes
student-related screens and image assets.

## 2. Objectives

The main objectives of Student Base are to:

-   Provide a straightforward mobile interface for managing student
    information.
-   Authenticate users before allowing access to their student records.
-   Store records in a cloud-hosted database rather than relying only on
    local device storage.
-   Keep each user's student records logically separated by Firebase
    user ID.
-   Support common record operations: create, read, update, and delete.
-   Display student information in a dashboard and individual profile
    view.
-   Provide a foundation that can be extended with additional
    student-management features.

## 3. Core Features and Modules

### 3.1 Authentication module

Implemented in `lib/screens/auth.dart` and
`lib/service/auth_service.dart`.

The authentication interface provides sign-up and login flows using
Firebase Authentication.

-   **Sign up:** creates a Firebase Authentication user with an email
    address and password, then updates the user's display name.
-   **Login:** signs in an existing account using email and password.
-   **Logout:** signs out the currently authenticated Firebase user.
-   **Authentication state:** the app listens to Firebase Authentication
    state changes to decide whether to show the authentication screen or
    student dashboard.

### 3.2 Student dashboard

Implemented in `lib/screens/students.dart`.

The dashboard retrieves the signed-in user's student documents from
Firestore. It uses a `StreamBuilder` to display data from a Firestore
snapshots stream, so changes to the collection can appear in the
interface without manually refreshing the page.

The dashboard also provides navigation to the account screen and
student-related screens.

### 3.3 Add student module

Implemented in `lib/screens/add_student.dart`.

The add-student form collects the following fields:

-   Student name
-   Student ID
-   Department
-   Year of study
-   Date of birth
-   Email address
-   Phone number

The department and year fields use predefined dropdown choices in the
current source. The student ID is used as the Firestore document ID. The
storage service checks whether that document already exists before
creating it, preventing a duplicate ID within the same user's student
collection.

### 3.4 Student profile module

Implemented in `lib/screens/student_profile.dart`.

The profile screen presents an individual student's information,
including the name, student ID, department, year, date of birth, email,
and phone number. It provides access to the edit flow and the relevant
student record actions.

### 3.5 Edit student module

Implemented in `lib/screens/edit_student.dart`.

The edit form is initialized with the existing student information. It
validates fields such as name, email, and phone number before saving
changes to Firestore.

The student ID is intentionally read-only because it is also the
Firestore document ID. The update operation changes editable student
fields without changing the document ID or its original `createdAt`
value.

### 3.6 Delete student operation

The storage service exposes a delete operation that removes the selected
student document from the current user's student subcollection. The
dashboard/profile interface provides the student-management navigation
and actions.

### 3.7 Account module

Implemented in `lib/screens/account.dart`.

The account screen displays information associated with the current
Firebase Authentication user and provides account-related actions,
including the account deletion flow. The current account-data deletion
service removes the user's student documents and the corresponding
Firestore user document before the authentication account deletion flow
completes.

### 3.8 Connectivity and startup module

Implemented in `lib/main.dart`.

At startup, the application:

1.  Initializes Flutter bindings.
2.  Initializes Firebase using `DefaultFirebaseOptions.currentPlatform`.
3.  Starts the application.
4.  Checks internet connectivity.
5.  Listens to Firebase Authentication state.
6.  Displays a loading screen, connectivity warning, authentication
    screen, or student dashboard as appropriate.

------------------------------------------------------------------------

## 4. Technology Stack and Apparatus

### Software requirements

  -----------------------------------------------------------------------
  Component                           Purpose
  ----------------------------------- -----------------------------------
  Flutter SDK                         Mobile application framework and
                                      build tools

  Dart SDK                            Application programming language

  Android Studio or VS Code           Development environment

  Android SDK                         Android compilation and platform
                                      tools

  Android emulator or physical        Running and testing the application
  Android device                      

  Firebase project                    Cloud backend configuration

  Firebase Authentication             User registration and login

  Cloud Firestore                     Student record database

  Git (optional)                      Version control
  -----------------------------------------------------------------------

The supplied `pubspec.yaml` declares Flutter packages including:

-   `firebase_core`
-   `firebase_auth`
-   `cloud_firestore`
-   `internet_connection_checker_plus`
-   `logging`
-   `flutter_launcher_icons`
-   `flutter_native_splash`

### Hardware requirements

-   A Windows, macOS, or Linux development computer capable of running
    Flutter and the Android toolchain.
-   An Android device or emulator for Android testing.
-   Internet connectivity for Firebase authentication and Firestore
    operations.

Actual minimum hardware requirements depend on the installed Android
Studio, emulator, and Flutter versions.

------------------------------------------------------------------------

## 5. System Architecture

The application follows a simple layered architecture:

``` text
                 STUDENT BASE APPLICATION
                           |
                    Flutter UI Layer
                           |
        +------------------+------------------+
        |                  |                  |
  Authentication      Student Screens    Account Screen
  Screen              Dashboard           Profile / Edit
        |                  |                  |
        +------------------+------------------+
                           |
                    Service Layer
                           |
             +-------------+-------------+
             |                           |
        AuthService                StorageService
             |                           |
             |                     Student Model
             |                           |
             +-------------+-------------+
                           |
                    Firebase SDK
                           |
              +------------+------------+
              |                         |
       Firebase Authentication    Cloud Firestore
              |                         |
       User identity / UID       users/{uid}/students
```

### Architecture explanation

**Presentation layer:** Flutter screens display forms, student lists,
profiles, account information, loading states, and messages.

**Model layer:** `Student` in `lib/model/student_model.dart` represents
a student record and converts it into a Firestore-compatible map through
`toMap()`.

**Service layer:**

-   `AuthService` centralizes Firebase Authentication operations.
-   `StorageService` centralizes Firestore student-record operations.

**Backend layer:** Firebase Authentication manages account identity,
while Cloud Firestore stores student records in the cloud.

**Platform layer:** The Android folder contains the Gradle
configuration, manifest, launcher resources, and Google Services
configuration needed for Android builds.

This is a client-to-Firebase architecture. The supplied project does not
contain a separate custom application server or REST API.

------------------------------------------------------------------------

## 6. Project Folder Structure

The important application files in the supplied archive are organized as
follows:

``` text
student_base/
|
|-- android/
|   |-- app/
|   |   |-- build.gradle.kts
|   |   |-- google-services.json
|   |   |-- src/main/AndroidManifest.xml
|   |   |-- src/main/kotlin/
|   |-- gradle/
|   |-- build.gradle.kts
|   |-- settings.gradle.kts
|
|-- assets/
|   |-- images/
|       |-- app_logo.png
|       |-- empty_student_placeholder.png
|       |-- student_fetch_error_placeholder.png
|
|-- lib/
|   |-- main.dart
|   |-- firebase_options.dart
|   |
|   |-- model/
|   |   |-- student_model.dart
|   |
|   |-- screens/
|   |   |-- auth.dart
|   |   |-- students.dart
|   |   |-- add_student.dart
|   |   |-- student_profile.dart
|   |   |-- edit_student.dart
|   |   |-- account.dart
|   |
|   |-- service/
|       |-- auth_service.dart
|       |-- storage_service.dart
|
|-- ios/
|-- web/
|-- windows/
|-- linux/
|-- macos/
|
|-- firebase.json
|-- pubspec.yaml
|-- pubspec.lock
|-- analysis_options.yaml
|-- README.md
```

Some platform folders contain generated or platform-specific files. The
structure above highlights the main source files and does not list every
generated file.

### Important source-file responsibilities

  -----------------------------------------------------------------------
  File                                Responsibility
  ----------------------------------- -----------------------------------
  `main.dart`                         Firebase initialization,
                                      connectivity and
                                      authentication-based startup

  `firebase_options.dart`             Firebase app configuration for
                                      supported platforms

  `student_model.dart`                Student data model and Firestore
                                      map conversion

  `auth.dart`                         Sign-up and login user interface

  `auth_service.dart`                 Firebase Authentication operations

  `students.dart`                     Student dashboard and live record
                                      listing

  `add_student.dart`                  Student creation form

  `student_profile.dart`              Individual student information

  `edit_student.dart`                 Student record editing and
                                      validation

  `account.dart`                      Account details and account-related
                                      actions

  `storage_service.dart`              Firestore create, read, update and
                                      delete operations

  `pubspec.yaml`                      Flutter dependencies and asset
                                      declarations
  -----------------------------------------------------------------------

------------------------------------------------------------------------

## 7. Firebase Integration

Firebase provides the cloud backend used by the application.

### 7.1 Firebase services used

**Firebase Authentication**

The project uses the `firebase_auth` package. Email-and-password
authentication is used to create accounts and sign in users. The
authenticated Firebase user's UID is used to identify that user's
Firestore data.

**Cloud Firestore**

The project uses the `cloud_firestore` package. It stores student
records under a user-specific subcollection and provides document reads,
writes, updates, deletes, and snapshot streams.

**Firebase Core**

The `firebase_core` package initializes Firebase before the Flutter
application starts.

### 7.2 Firebase configuration files

The supplied project includes:

-   `lib/firebase_options.dart`
-   `firebase.json`
-   `android/app/google-services.json`
-   Google Services Gradle plugin configuration in
    `android/app/build.gradle.kts`

The Android app applies the Google Services plugin. Firebase is
initialized in `main.dart` with:

``` dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

These configuration files connect the Flutter application to the
Firebase project configured when the files were generated. If you use a
different Firebase project, regenerate the configuration for that
project rather than reusing unrelated configuration.

### 7.3 Firebase setup for a new environment

1.  Open the Firebase Console: https://console.firebase.google.com/
2.  Create a Firebase project or select the project intended for this
    application.
3.  Register the Android application using the Android application ID
    shown in `android/app/build.gradle.kts` (`com.example.student_base`
    in the supplied project).
4.  Enable **Email/Password** under Firebase Authentication sign-in
    providers.
5.  Create a Cloud Firestore database.
6.  Configure Firestore security rules before using real student
    information.
7.  Install or use the Firebase CLI and FlutterFire CLI if configuration
    needs to be regenerated.
8.  From the project root, run `flutterfire configure` and select the
    required Firebase project and platforms.
9.  Confirm that the generated `firebase_options.dart` and Android
    `google-services.json` belong to the same Firebase project.
10. Run the application and test sign-up, login, and Firestore
    operations.

Typical CLI installation/configuration commands (where the tools are not
already installed):

``` bash
npm install -g firebase-tools
firebase login

dart pub global activate flutterfire_cli
flutterfire configure
```

The commands may require the Dart Pub global executable directory to be
added to the system PATH. Follow the FlutterFire CLI instructions for
your operating system.

### 7.4 Important Firebase security note

Firebase client configuration is not a replacement for database
security. Firestore security rules must ensure that an authenticated
user can access only their own records. Do not deploy permissive test
rules to production.

A conceptual starting point for a user-scoped data model is shown below.
Review and test rules in the Firebase Rules simulator before deployment:

``` javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/students/{studentId} {
      allow read, write: if request.auth != null
                         && request.auth.uid == userId;
    }

    // Add a matching rule for /users/{userId} if the app
    // reads or writes that parent document.
  }
}
```

This example protects the student subcollection by UID. It is not a
complete security audit and should be adapted to the final data model
and any additional operations.

------------------------------------------------------------------------

## 8. Cloud Firestore Database Architecture

### 8.1 Collection and document hierarchy

The storage service uses the following Firestore path:

``` text
users (collection)
 |
 +-- {userId} (document: Firebase Authentication UID)
      |
      +-- students (subcollection)
           |
           +-- {studentId} (document: Student ID)
                |
                |-- name
                |-- department
                |-- studentId
                |-- year
                |-- dob
                |-- email
                |-- phone
                |-- createdAt
```

Example using placeholder identifiers:

``` text
users/
  firebaseUserUid123/
    students/
      STU001/
        name: "Example Student"
        department: "Computer Science"
        studentId: "STU001"
        year: "2nd year"
        dob: "15/08/2005"
        email: "student@example.com"
        phone: "9876543210"
        createdAt: <Firestore server timestamp>
```

The values above are illustrative only. They are not real records from
the supplied project.

### 8.2 Why use a user-specific subcollection?

The parent document ID is the authenticated user's Firebase UID. Each
user's student documents are stored under that UID:

``` text
users/{currentUserUid}/students/{studentId}
```

This structure separates records by account and gives the application a
clear path for reading and writing the currently signed-in user's data.

### 8.3 Student document fields

  -----------------------------------------------------------------------
  Field                               Type / meaning
  ----------------------------------- -----------------------------------
  `name`                              String -- student name

  `department`                        String -- department

  `studentId`                         String -- unique record/document
                                      identifier within the user's
                                      collection

  `year`                              String -- year of study

  `dob`                               String -- date of birth as
                                      entered/formatted by the
                                      application

  `email`                             String -- student email address

  `phone`                             String -- phone number

  `createdAt`                         Firestore server timestamp created
                                      by the model's `toMap()` method
  -----------------------------------------------------------------------

### 8.4 CRUD operations

The `StorageService` class implements the main database operations.

**Create -- Add a student**

-   Get the currently signed-in user's UID.
-   Build a document reference under `users/{uid}/students/{studentId}`.
-   Check whether the document already exists.
-   If it exists, report a duplicate student ID.
-   Otherwise, write the student map to Firestore.

**Read -- Get students**

-   Build a reference to the current user's `students` subcollection.
-   Order documents by `createdAt` in descending order.
-   Listen to `.snapshots()` so the dashboard receives live updates.

**Update -- Edit a student**

-   Locate the student document using the current user's UID and student
    ID.
-   Update the editable fields using Firestore's `update()` operation.
-   The student ID and `createdAt` are intentionally not changed by the
    edit screen.

**Delete -- Remove a student**

-   Locate the selected student document under the current user's
    subcollection.
-   Delete that document.

### 8.5 Firestore utilization and behavior

Cloud Firestore stores the records remotely and provides snapshot
streams to the dashboard. This means the UI can react to database
changes while the stream is active. Firestore usage is subject to
Firebase project configuration, security rules, quotas, and billing
limits.

The current source uses Firestore documents and subcollections; it does
not demonstrate Firebase Storage for profile photos or file uploads.

------------------------------------------------------------------------

## 9. Application Workflow and Operations

### 9.1 Startup workflow

``` text
Launch application
       |
Initialize Flutter
       |
Initialize Firebase
       |
Check internet connection
       |
       +---- Disconnected ----> Show connection message
       |
       +---- Connected -------> Listen to authentication state
                                  |
                       +----------+----------+
                       |                     |
                  Signed in               Signed out
                       |                     |
                Student dashboard       Authentication screen
                       |
                Read Firestore stream
                       |
                Display student records
```

### 9.2 Registering a user

1.  Open the application.
2.  Select the sign-up flow.
3.  Enter the user's name, email address, and password.
4.  Submit the form.
5.  Firebase Authentication creates the account.
6.  The service updates the Firebase user's display name.
7.  The authentication-state listener detects the signed-in account and
    routes to the dashboard.

### 9.3 Logging in

1.  Enter the registered email address and password.
2.  Submit the login form.
3.  Firebase Authentication verifies the credentials.
4.  On success, the dashboard is displayed.
5.  The dashboard loads records belonging to the authenticated UID.

### 9.4 Adding a student

1.  Open the add-student screen.
2.  Enter the student details.
3.  Select the department and year.
4.  Select the date of birth using the date picker.
5.  Submit the record.
6.  The service checks for an existing document with the same student
    ID.
7.  If no duplicate exists, the student record is stored in Firestore.

### 9.5 Viewing student details

1.  Open the student dashboard.
2.  Select a student record.
3.  The student profile screen displays the record fields.
4.  Use the profile actions to edit or delete the relevant record.

### 9.6 Editing a student

1.  Open a student's profile.
2.  Select the edit action.
3.  The edit form loads the existing values.
4.  Modify the permitted fields.
5.  Complete the form validation.
6.  Save the changes.
7.  The storage service updates the corresponding Firestore document.
8.  The dashboard's Firestore stream can reflect the updated record.

The student ID remains unchanged because it is the document ID.

### 9.7 Deleting a student

1.  Select the relevant student record.
2.  Use the delete action and confirm if prompted.
3.  The app calls the storage service.
4.  The corresponding Firestore student document is deleted.

### 9.8 Logging out

The logout operation calls Firebase Authentication's `signOut()`. The
authentication-state stream then changes, allowing the app to show the
authentication screen.

### 9.9 Deleting an account

The account screen provides an account deletion flow. The storage
service retrieves the current user's student documents, deletes them
individually, and deletes the user's parent Firestore document. The
authentication service separately deletes the Firebase Authentication
user.

**Important:** Firestore subcollection documents are not automatically
deleted when a parent document is deleted. The current service
explicitly loops through the student's documents. For large collections,
use a trusted backend or a carefully designed batch/recursive deletion
strategy. Account deletion may also require recent authentication;
handle Firebase's `requires-recent-login` response appropriately.

------------------------------------------------------------------------

## 10. Installation and Setup

### 10.1 Install Flutter

Install the Flutter SDK by following the official guide:

https://docs.flutter.dev/get-started/install

Add Flutter's `bin` directory to the system PATH.

Verify the installation:

``` bash
flutter --version
dart --version
flutter doctor
```

Resolve the Android toolchain issues reported by `flutter doctor` before
attempting an Android build.

### 10.2 Install Android development tools

Install Android Studio and the Android SDK. From Android Studio's SDK
Manager, install the Android SDK platform and build tools required by
your Flutter setup. Accept Android licenses:

``` bash
flutter doctor --android-licenses
```

### 10.3 Extract the project

Extract `student_base.zip` into a convenient development folder.

Open a terminal in the directory containing `pubspec.yaml`. This is the
Flutter project root (`student_base/`), not the `android/` or `lib/`
folder.

### 10.4 Install project dependencies

Run:

``` bash
flutter clean
flutter pub get
```

`flutter pub get` downloads the packages declared in `pubspec.yaml`.

### 10.5 Configure Firebase

Complete the Firebase setup described in [Firebase
Integration](#7-firebase-integration). Ensure that:

-   Email/Password sign-in is enabled.
-   Firestore has been created.
-   The Firebase configuration files match the Firebase project.
-   Firestore rules allow authenticated users to access only their own
    data.

------------------------------------------------------------------------

## 11. How to Run the Application

Run these commands from the project root:

``` bash
flutter clean
flutter pub get
flutter devices
```

Start an Android emulator or connect a physical Android device with USB
debugging enabled. Then run:

``` bash
flutter run
```

To target a particular device:

``` bash
flutter devices
flutter run -d <device_id>
```

For verbose diagnostic output:

``` bash
flutter run -v
```

### Run checklist

-   [ ] Flutter SDK is installed and available in PATH.
-   [ ] `flutter doctor` reports a working Android toolchain.
-   [ ] Dependencies have been downloaded with `flutter pub get`.
-   [ ] Firebase configuration matches the intended Firebase project.
-   [ ] Email/Password Authentication is enabled.
-   [ ] Firestore database and security rules are configured.
-   [ ] An emulator or Android device is available.
-   [ ] The device has internet access for Firebase operations.

------------------------------------------------------------------------

## 12. How to Build an Android APK

Make sure Firebase is configured and the project builds successfully
before generating an APK.

### 12.1 Build a debug APK

From the project root:

``` bash
flutter build apk --debug
```

The output is normally:

``` text
build/app/outputs/flutter-apk/app-debug.apk
```

A debug APK is suitable for development and testing. It is not the
recommended artifact for public release.

### 12.2 Build a release APK

``` bash
flutter build apk --release
```

The output is normally:

``` text
build/app/outputs/flutter-apk/app-release.apk
```

### 12.3 Build smaller APKs per CPU architecture

``` bash
flutter build apk --split-per-abi
```

Flutter generates separate APKs for supported Android CPU architectures.
This can reduce the download size for each device, but you must
distribute the correct APK for the target architecture.

### 12.4 Install an APK on a connected device

For a debug build:

``` bash
flutter install
```

Or use Android Debug Bridge:

``` bash
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

You can also transfer the APK to an Android device and install it,
subject to the device's installation permission settings.

### 12.5 Release signing

The supplied `android/app/build.gradle.kts` currently configures the
release build to use the **debug signing configuration**. This is
convenient for local testing, but it is not an appropriate final signing
setup for publishing or distributing a production release.

Before publishing:

1.  Create and securely store a release keystore.
2.  Keep keystore passwords and signing credentials out of source
    control.
3.  Configure a release signing configuration in Gradle using protected
    local properties or environment variables.
4.  Build the release APK again.
5.  Preserve the keystore securely because future updates must be signed
    with the same signing identity.

Do not publish a production application signed with the debug key.

------------------------------------------------------------------------

## 13. Testing and Verification

Test the application with a Firebase project configured for development.
Suggested manual test cases:

  -----------------------------------------------------------------------
  Test                                Expected result
  ----------------------------------- -----------------------------------
  Open app while offline              Connectivity warning is displayed

  Open app while signed out and       Authentication screen is displayed
  online                              

  Register with valid credentials     Firebase account is created

  Log in with valid credentials       Student dashboard is displayed

  Log in with invalid credentials     Authentication error is handled

  Add a student with a new ID         Student document is created

  Add a student with an existing ID   Duplicate ID is rejected

  Open a student                      Correct profile details are
                                      displayed

  Edit student fields                 Firestore document is updated

  Change the student ID through edit  Not allowed by the current edit
                                      design

  Delete a student                    Corresponding document is removed

  Log out                             Authentication screen is displayed

  Sign in as another user             Only that user's student collection
                                      is queried
  -----------------------------------------------------------------------

Also test Firestore security rules using the Firebase Rules Simulator
and test account deletion with accounts that have and have not recently
authenticated.

------------------------------------------------------------------------

## 14. Advantages

-   **Cross-platform foundation:** Flutter supports building for
    multiple platforms from a shared Dart codebase, although each
    platform still requires configuration and testing.
-   **Cloud database:** student records are stored in Cloud Firestore
    rather than only on one device.
-   **Authentication:** Firebase Authentication provides an established
    email-and-password sign-in mechanism.
-   **User-scoped records:** the Firestore path separates student
    records by authenticated user UID.
-   **Live updates:** Firestore snapshot streams allow the dashboard to
    react to data changes.
-   **Modular organization:** screens, model classes, and service
    classes are separated into distinct folders.
-   **CRUD support:** the storage service provides create, read, update,
    and delete operations.
-   **Form validation:** the edit screen validates important fields
    before saving.
-   **Consistent interface:** the supplied screens use a common dark and
    green visual theme.

## 15. Limitations and Disadvantages

-   **Internet dependency:** the startup flow checks connectivity, and
    Firebase authentication/database operations require network access
    for normal cloud use. The supplied app does not demonstrate a
    dedicated offline-first synchronization strategy.
-   **Firebase service dependency:** application data operations depend
    on Firebase availability and correct project configuration.
-   **No role-based administration demonstrated:** the supplied source
    does not show separate administrator, staff, or student permission
    roles.
-   **Limited search/filter evidence:** advanced student search, sorting
    controls, and filtering are not established by the reviewed service
    implementation.
-   **No demonstrated export/report module:** PDF reports, spreadsheet
    exports, and printing are not implemented in the supplied source
    files reviewed.
-   **No demonstrated profile-image upload:** the project contains image
    assets, but the declared dependencies and reviewed storage service
    do not demonstrate Firebase Storage-based student photo uploads.
-   **Deletion scalability:** account-data deletion currently loops
    through student documents individually; a backend deletion workflow
    is more suitable for large datasets.
-   **Production signing not configured:** the Android release build
    currently uses debug signing.
-   **Security rules require deployment review:** the presence of
    Firebase configuration does not prove that Firestore rules are
    secure.
-   **Limited automated test coverage in the supplied project:** the
    archive does not show a dedicated application test suite covering
    the main Firebase workflows.

## 16. Future Enhancements

Possible future improvements include:

1.  Role-based access for administrators, faculty, and students.
2.  Search students by name, student ID, department, or email.
3.  Filters by department and year of study.
4.  Student profile photo upload using Firebase Storage.
5.  Dashboard statistics and department-wise summaries.
6.  Export student records to PDF or CSV.
7.  Pagination for large student collections.
8.  Improved offline handling and synchronization.
9.  Password reset and email verification flows.
10. Stronger field validation and duplicate checks.
11. Automated unit, widget, and integration tests.
12. Audit logs for record creation, editing, and deletion.
13. Cloud Functions or another trusted backend for privileged operations
    and large account-deletion workflows.
14. Production Android signing and a release distribution process.

These are recommendations, not claims that the features are already
present.

## 17. Security and Deployment Notes

-   Never commit passwords, private keys, keystore files, or signing
    credentials.
-   Treat Firebase client configuration as application configuration,
    not as a security boundary.
-   Enforce access control with Firestore Security Rules.
-   Use the authenticated user's UID to scope every user-owned database
    operation.
-   Validate data both in the app and at the database/security-rule or
    trusted-backend layer where appropriate.
-   Do not rely on a hidden button or client-side check as the only
    protection for a sensitive operation.
-   Review Firebase Authentication deletion and recent-login
    requirements.
-   Test rules with both authorized and unauthorized users.
-   Monitor Firebase usage, quotas, and billing before distributing the
    app widely.
-   Use a production signing key for release builds and store it
    securely.

## 18. Troubleshooting

### Flutter command is not recognized

Flutter may not be installed or its `bin` directory may not be in PATH.
Install Flutter and configure PATH, then reopen the terminal.

### Android device is not detected

Run:

``` bash
flutter devices
adb devices
```

Check USB debugging, device authorization, USB drivers (on Windows), or
emulator startup.

### Package resolution fails

Run:

``` bash
flutter clean
flutter pub get
```

Check internet access and the dependency constraints in `pubspec.yaml`.

### Firebase initialization fails

Check that `firebase_options.dart` is present and corresponds to the
intended Firebase project. For Android, confirm that
`android/app/google-services.json` is in the correct location and that
the Google Services Gradle plugin is applied.

### Email/password sign-in fails

Confirm that Email/Password is enabled in Firebase Authentication. Check
the email, password, Firebase Authentication error code, and network
connectivity.

### Firestore permission denied

Review Firestore Security Rules and confirm that the current user is
authenticated and the document path contains the correct UID. Do not
solve this by deploying unrestricted public read/write rules.

### Student list is empty

Confirm that the current user has student documents under:

``` text
users/{currentUserUid}/students
```

Also check Firestore permissions and the dashboard's error/loading
states.

### Release APK build fails

Run:

``` bash
flutter doctor -v
flutter clean
flutter pub get
flutter build apk --release -v
```

Review the first Gradle or Flutter error in the output. A later error
may only be a consequence of the first failure.

------------------------------------------------------------------------

## Conclusion

Student Base demonstrates a Flutter mobile application connected to
Firebase Authentication and Cloud Firestore for user-scoped
student-record management. Its main workflow covers authentication,
student creation, live listing, profile viewing, editing, and deletion.
The separation of screens, model, and services provides a useful
foundation for further development.

Before production deployment, configure and test Firestore security
rules, verify Firebase project settings, add a production signing key,
and test the complete workflow on real Android devices.

------------------------------------------------------------------------

## References

-   Flutter documentation: https://docs.flutter.dev/
-   Dart documentation: https://dart.dev/guides
-   Firebase for Flutter: https://firebase.google.com/docs/flutter/setup
-   Firebase Authentication: https://firebase.google.com/docs/auth
-   Cloud Firestore: https://firebase.google.com/docs/firestore
-   Flutter Android deployment:
    https://docs.flutter.dev/deployment/android
-   FlutterFire CLI: https://firebase.google.com/docs/flutter/setup
