Smart Expense Tracker
A Flutter-based mobile application to help users track personal and business expenses efficiently.
The app allows you to add, edit, and delete expenses, capture receipts using OCR (Optical
Character Recognition), and generate expense summaries.
Features:
- Add new expenses with details such as vendor, amount, date, category, and notes
- Capture receipts using the device camera or upload from the gallery
- Automatic OCR extraction of vendor, amount, and date from receipts
- Edit or delete existing expenses
- View a list of all expenses with search and filter options
- Generate expense summaries and track spending over time
Getting Started:
Prerequisites:
- Flutter SDK (>=3.0.0)
- Android Studio or VS Code
- Dart SDK (comes with Flutter)
- Physical device or emulator for testing
Installation:
1. Clone the repository:
git clone (https://github.com/ZainEjaz102/smart_expense_tracker.git)
2. Navigate to the project directory:
cd smart_expense_tracker
3. Install dependencies:
flutter pub get
4. Run the app:
flutter run
Permissions:
- Camera: To capture receipts for OCR processing
- Storage: To save captured images and receipts
- Internet: For cloud-related features (optional)
- Notification: For local reminders and alerts (optional)
Project Structure:
- android/: Android native files
- ios/: iOS native files
- lib/: Flutter source code
- controllers/: GetX controllers for state management
- models/: Data models (Expense, etc.)
- screens/: UI screens (Home, AddExpense, etc.)
- services/: Services like OCR or database
- widgets/: Reusable UI components
- main.dart: Entry point of the app
- assets/: Images, icons, fonts
- pubspec.yaml: Flutter dependencies
- README.md: Project documentation
Packages / Libraries:
- get: State management and routing
- google_mlkit_text_recognition: OCR for extracting text from receipts
- image_picker: Capture images from camera or gallery
- intl: Date formatting and parsing
- path_provider: Access device storage paths
- csv_Export and import data in csv format
- hive_fast local database for storing expense data 
Usage:
1. Open the app to view existing expenses.
2. Tap the + button to add a new expense.
3. Fill in vendor, date, amount, category, and notes.
4. Capture receipt to automatically extract details.
5. Save the expense.
6. Edit or delete expenses by tapping any item.
7. Use the search bar to find expenses by vendor or category.
Contribution:
- Fork the repository
- Create a new branch (git checkout -b feature/your-feature)
- Make changes and commit (git commit -m "Add new feature")
- Push to branch (git push origin feature/your-feature)
- Open a Pull Request
