class ApiConstants {
  ApiConstants._();

  //baseUrl endpoint
  // Defaults to the live server. For a local backend on a USB/Wi-Fi phone:
  //   adb reverse tcp:8080 tcp:8080
  //   flutter run --dart-define=API_BASE_URL=http://localhost:8080/api
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: "http://16.113.33.159:8080/api",
  );

  //auth endpoints
  static const String patientLogin = "/auth/login";
  static const String staffLogin = "/auth/staff/login";
  static const String refreshToken = "/auth/refresh";
  static const String logout = "/auth/logout";
  static const String sendRegisterOtp = "/auth/register/send-otp";
  static const String verifyRegisterOtp = "/auth/register/verify-otp";
  static const String sendLoginOtp = "/auth/login/send-otp";
  static const String verifyLoginOtp = "/auth/login/verify-otp";
  static const String me = "/auth/me";

  //patient endpoints
  static String patientProfile = "/patient/profile";

  //doctor endpoints
  static String doctorProfile = "/doctor/profile";
  static String getAllDoctors = "/doctor/all";

  //appointment endpoints
  static String getAppointmentsByPatientId(String patientId) =>
      "/appointments/patient/$patientId";
  static const String createAppointment = "/appointments";
  static const String getAllAppointments = "/appointments";
  static String getAppointmentsByDoctorId(String doctorId) =>
      "/appointments/doctor/$doctorId";
  static String getAppointmentsById(String appointmentId) =>
      "/appointments/$appointmentId";
  static String updateAppointmentStatus(String appointmentId) =>
      "/appointments/$appointmentId/status";

  //prescriptions endpoints
  static String getAllPrescriptions = "/prescriptions/all";
  static String createPrescription = "/prescriptions";
  static String getPrescriptionsByPatientId(String patientId) =>
      "/prescriptions/patient/$patientId";
  static String getPrescriptionsByDoctorId(String doctorId) =>
      "/prescriptions/doctor/$doctorId";
  static String downloadPrescription(String prescriptionId) =>
      "/prescriptions/$prescriptionId/download";
  static String getPrescriptionByAppointmentId(String appointmentId) =>
      "/prescriptions/appointment/$appointmentId";
  static String getPrescriptionsByPrescriptionId(String prescriptionId) =>
      "/prescriptions/$prescriptionId";
  static String updatePrescription(String prescripionId) =>
      "/prescriptions/$prescripionId";

  //lab-reports endpoints
  static String getLabReportsByPatientId(String patientId) =>
      "/lab-reports/patient/$patientId";
  static String getLabReportDownloadUrl(String reportId) =>
      "/lab-reports/$reportId/download-url";
  static const String labReports = '/lab-reports';

  static const String getMyLabReports = '$labReports/my';

  static String getLabReportById(String id) => '$labReports/$id';

  static String getLabReportsByAppointmentId(String appointmentId) =>
      '$labReports/appointment/$appointmentId';

  //Pharmacy endpoints
  static String dispenseMedicine = '/pharmacy/dispense';
  static String getDispenseHistoryByPatientId(String patientId) =>
      "/pharmacy/history/patient/$patientId";
  static String getDispenseHistoryByPharmacistId(String pharmacistId) =>
      "/pharmacy/history/pharmacist/$pharmacistId";

  //Inventory Endpoints
  static const String inventory = "/inventory";
  static const String getAllMedicines = "/inventory";
  static String getLowStockMedicines(int threshold) =>
      "/inventory/low-stock?threshold=$threshold";
  static const String getExpiredMedicines = "/inventory/expired";

  //Receptionist Endpoints
  static String receptionistProfile = "/receptionist/profile";
  static String receptionistGetAllPatients = "/receptionist/patients";

  //admin endpoints
  static String getAllStaff = "/admin/staff";
  static String adminGetAllPatients = "/admin/patients";

  //pharmacist endpoints
  static String pharmacistProfile = "/pharmacist/profile";

  //radiologist endpoints
  static const String radiologistProfile = "/radiologist/profile";

  //push notification device registration endpoints
  static const String devices = "/devices";
  static String device(String installationId) =>
      "/devices/${Uri.encodeComponent(installationId)}";
}
