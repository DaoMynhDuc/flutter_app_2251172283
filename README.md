# Flutter Appointment Booking App

Ứng dụng Flutter để quản lý và đặt lịch hẹn khám bệnh với bác sĩ.

## Giới thiệu

Đây là một dự án ứng dụng di động được xây dựng bằng Flutter và sử dụng Firebase (Cloud Firestore) làm backend. Ứng dụng cho phép bệnh nhân đặt lịch hẹn với bác sĩ, và bác sĩ quản lý lịch làm việc cũng như các cuộc hẹn của mình.

## Tính năng chính

- **Đặt lịch hẹn:** Bệnh nhân có thể đặt lịch hẹn với bác sĩ theo ngày và khung giờ có sẵn.
- **Quản lý lịch hẹn:**
    - Xác nhận, hoàn thành, hoặc hủy lịch hẹn.
    - Thêm chẩn đoán và đơn thuốc khi hoàn thành.
- **Kiểm tra tính hợp lệ:**
    - Hệ thống tự động kiểm tra xem bác sĩ có làm việc vào ngày và giờ được chọn hay không.
    - Ngăn chặn việc đặt trùng lịch vào cùng một khung giờ của bác sĩ.
- **Xem lịch sử:**
    - Bệnh nhân có thể xem tất cả các lịch hẹn của mình.
    - Bác sĩ có thể xem các lịch hẹn được gán cho mình.
- **Real-time Updates:** Giao diện người dùng được cập nhật theo thời gian thực khi có thay đổi về lịch hẹn (sử dụng Stream).

## Cấu trúc dự án

```
flutter_app_2251172283/
├── lib/
│   ├── models/                 # Chứa các data model (Appointment, Doctor, Patient)
│   │   ├── appointment_model.dart
│   │   ├── doctor_model.dart
│   │   └── patient_model.dart
│   ├── repositories/           # Chứa logic tương tác với database (Firestore)
│   │   ├── appointment_repository.dart
│   │   ├── doctor_repository.dart
│   │   └── patient_repository.dart
│   ├── screens/                # Chứa các màn hình của ứng dụng
│   │   ├── booking_screen.dart
│   │   ├── doctor_detail_screen.dart
│   │   ├── home_screen.dart
│   │   ├── login_screen.dart
│   │   ├── my_appointments_screen.dart
│   │   └── register_screen.dart
│   ├── utils/                  # Chứa các tiện ích, ví dụ: seed data
│   │   └── data_seeder.dart
│   ├── firebase_options.dart   # Cấu hình Firebase
│   └── main.dart               # Điểm khởi đầu của ứng dụng
├── android/
├── ios/
└── pubspec.yaml
```

## Hướng dẫn cài đặt và sử dụng

### Yêu cầu
- Đã cài đặt [Flutter SDK](https://flutter.dev/docs/get-started/install).
- Có một project trên [Firebase](https://firebase.google.com/).

### Các bước cài đặt
1. **Clone a repository:**
   ```sh
   git clone <your-repository-url>
   cd flutter_app_2251172283
   ```
2. **Cài đặt Firebase:**
   -   Tạo một project mới trên Firebase Console.
   -   Thêm một ứng dụng Android/iOS vào project Firebase của bạn.
   -   Tải tệp cấu hình `google-services.json` (cho Android) hoặc `GoogleService-Info.plist` (cho iOS) và đặt vào thư mục tương ứng (`android/app/` hoặc `ios/Runner/`).
3. **Cài đặt dependencies:**
   ```sh
   flutter pub get
   ```
4. **Chạy ứng dụng:**
   ```sh
   flutter run
   ```

### Tạo dữ liệu mẫu (Seeding)

Để thuận tiện cho việc kiểm thử và demo, ứng dụng cung cấp một chức năng để tự động tạo dữ liệu mẫu (doctors, patients, appointments) trên Firebase.

1.  Sau khi chạy ứng dụng, màn hình **Đăng nhập** sẽ hiện ra.
2.  Nhấn vào nút **"Tạo Dữ Liệu Mẫu"**.
3.  Chờ một vài giây để quá trình hoàn tất.
4.  Sau khi có thông báo thành công, bạn có thể đăng nhập bằng email mẫu: `test@student.com` để bắt đầu sử dụng ứng dụng.

## CRUD Operations

### `AppointmentRepository`
Lớp `AppointmentRepository` (`lib/repositories/appointment_repository.dart`) cung cấp các phương thức để tương tác với collection `appointments` trong Firestore.

| Phương thức | Mô tả |
| --- | --- |
| `createAppointment(...)` | Tạo một lịch hẹn mới, kiểm tra tính hợp lệ về thời gian làm việc của bác sĩ và kiểm tra trùng lịch. |
| `confirmAppointment(id)` | Cập nhật trạng thái lịch hẹn thành `confirmed`. |
| `completeAppointment(id, dx, rx)`| Cập nhật trạng thái lịch hẹn thành `completed` và lưu thông tin chẩn đoán, đơn thuốc. |
| `cancelAppointment(id)` | Cập nhật trạng thái lịch hẹn thành `cancelled`. |
| `getAppointmentsByPatient(id)` | Lấy danh sách lịch hẹn của một bệnh nhân. |
| `getAppointmentsByDoctor(id)` | Lấy danh sách lịch hẹn của một bác sĩ. |
| `getAppointmentsByDate(date)` | Lấy danh sách lịch hẹn trong một ngày cụ thể. |
| `getAppointmentsByPatientStream(id)`| Lắng nghe (stream) các thay đổi trong danh sách lịch hẹn của bệnh nhân. |

### `DoctorRepository`
Lớp `DoctorRepository` (`lib/repositories/doctor_repository.dart`) quản lý dữ liệu cho các bác sĩ.

| Phương thức | Mô tả |
| --- | --- |
| `addDoctor(doctor)` | Thêm một bác sĩ mới vào hệ thống. |
| `getDoctorById(id)` | Lấy thông tin chi tiết của một bác sĩ bằng ID. |
| `getAllDoctorsStream()` | Lấy danh sách tất cả bác sĩ đang hoạt động (dạng Stream, real-time). |
| `searchDoctors(query)` | Tìm kiếm bác sĩ theo tên hoặc chuyên khoa (lọc ở client-side). |
| `getDoctorsBySpecialization(spec)` | Lọc và lấy danh sách bác sĩ theo một chuyên khoa cụ thể. |
| `getAvailableDoctors(date, time)`| Lấy danh sách bác sĩ có lịch trống vào một ngày và khung giờ cụ thể. |

### `PatientRepository`
Lớp `PatientRepository` (`lib/repositories/patient_repository.dart`) quản lý dữ liệu cho các bệnh nhân.

| Phương thức | Mô tả |
| --- | --- |
| `addPatient(patient)` | Thêm một bệnh nhân mới vào hệ thống. |
| `getPatientById(id)` | Lấy thông tin chi tiết của một bệnh nhân bằng ID. |
| `getAllPatientsStream()` | Lấy danh sách tất cả bệnh nhân (dạng Stream, real-time). |
| `getAllPatients()` | Lấy danh sách tất cả bệnh nhân (dạng Future, một lần). |
| `updatePatient(id, data)` | Cập nhật thông tin cho một bệnh nhân. |
| `deletePatient(id)` | Xóa một bệnh nhân ra khỏi hệ thống (có kiểm tra điều kiện ràng buộc). |
