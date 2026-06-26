class APIEndPoints {
  static const String appConfiguration = 'app-configuration';
  static const String aboutPages = 'page-list';

  // Authentification & Utilisateur
  static const String register = 'inscription';
  static const String socialLogin = 'social-login';
  static const String login = 'connexion';
  static const String logout = 'deconnexion';
  static const String forgotPassword = 'mot-de-passe-oublie';
  static const String changePassword = 'changer-mot-de-passe';
  static const String verify = 'otp/verifier';

  // Profil utilisateur
  static const String userDetail = 'moi';
  static const String updateProfile = 'modifier-profil';
  static const String deleteUserAccount = 'supprimer-compte';
  static const String addUserPhoneNumber = 'add-phone-number';

  // Notifications
  static const String getNotification = 'notifications';
  static const String removeNotification = 'notifications/supprimer';
  static const String clearAllNotification = 'notifications/vider';

  // Portefeuille
  static const String getPatientWallet = 'portefeuille';
  static const String getWalletHistory = 'portefeuille/historique';

  // Dashboard & Accueil
  static const String getDashboard = 'tableau-de-bord';
  static const String getSystemService = 'services-systeme';
  static const String getCategoryList = 'categories';
  static const String getServiceList = 'services';
  static const String getServiceDetails = 'services'; // + /{id}
  static const String getClinicList = 'cliniques';
  static const String getClinicDetails = 'cliniques'; // + /{id}
  static const String getClinicGallery = 'cliniques'; // + /{id}/galerie
  static const String getDoctorList = 'medecins';
  static const String getDoctorDetails = 'medecins'; // + /{id}
  static const String getTimeSlots = 'creneaux';

  // Autres patients membres
  static const String addPatient = 'patients/ajouter';
  static const String otherMemberPatientList = 'patients/membres';
  static const String deleteOtherMember = 'patients/supprimer-membre';

  // Rendez-vous
  static const String getAppointments = 'rendez-vous';
  static const String saveBooking = 'rendez-vous';
  static const String savePayment = 'rendez-vous/payer';
  static const String updateStatus = 'rendez-vous/statut';
  static const String rescheduleBooking = 'rendez-vous/replanifier';
  static const String getAppointmentDetail = 'rendez-vous'; // + /{id}
  static const String downloadInvoice = 'factures/telecharger';

  // Consultations médicales
  static const String getEncounterList = 'consultations';
  static const String encounterDashboardDetail = 'consultations';

  // Avis & Évaluations
  static const String saveRating = 'avis';
  static const String getRating = 'avis';
  static const String deleteRating = 'avis';

  // Services (vendeur)
  static const String updateService = 'update-service';
  static const String addServiceTraining = 'service-training';
  static const String listeServices = 'service-list';
  static const String deleteService = 'delete-service';
  static const String getCategory = 'category-list';
  static const String addService = 'service';

  // Incidents
  static const String incidenceList = 'incidence-list';
  static const String incidenceSave = 'incidence-save';
  static const String updateIncidentStatus = 'update-incident-status';
}
