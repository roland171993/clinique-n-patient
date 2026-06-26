// ignore_for_file: constant_identifier_names

import 'package:flutter/foundation.dart';

// Nom de l'application
const APP_NAME = 'Clinique N';
// URL du logo (chemin relatif au domaine)
const APP_LOGO_URL = '$DOMAIN_URL/img/logo/mini_logo.png';
// Langue par défaut : français
const DEFAULT_LANGUAGE = 'fr';
// Identifiant client serveur Firebase (à renseigner avant la mise en production)
const FIREBASE_SERVER_CLIENT_ID = "Your_Firebase_Server_Client_ID";

/// URL de production (à renseigner avant le déploiement)
const DOMAIN_URL = "";

// URL de base de l'API
const BASE_URL = '$DOMAIN_URL/api/';

// URLs des stores — commenter si non disponibles
// const APP_PLAY_STORE_URL = 'https://play.google.com/store/apps/details?id=...';
// const APP_APPSTORE_URL = 'https://apps.apple.com/...';
const APP_PLAY_STORE_URL = '';
const APP_APPSTORE_URL = '';

// Pages légales
const TERMS_CONDITION_URL = '$DOMAIN_URL/pages/conditions-utilisation';
const PRIVACY_POLICY_URL = '$DOMAIN_URL/pages/confidentialite';
// Adresse e-mail du support
const INQUIRY_SUPPORT_EMAIL = 'support@clinique-n.com';

/// Numéro d'assistance téléphonique (à personnaliser)
const HELP_LINE_NUMBER = '+15265897485';

//region Passerelles de paiement
//region STRIPE
const STRIPE_URL = 'https://api.stripe.com/v1/payment_intents';
const STRIPE_merchantIdentifier = "merchant.flutter.stripe.test";
const STRIPE_CURRENCY_CODE = 'INR';
//endregion

/// PAYSTACK
const String payStackCurrency = "NGN";

/// PAYPAL
const String payPalSupportedCurrency = 'USD';

/// Paiements Airtel Money
/// Devises prises en charge : ["UGX", "NGN", "TZS", "KES", "RWF", "ZMW", "CFA", "XOF", "XAF", "CDF", "USD", "XAF", "SCR", "MGA", "MWK"]
const airtel_currency_code = "MWK";
const airtel_country_code = "MW";
const AIRTEL_BASE = kDebugMode ? 'https://openapiuat.airtel.africa/' : "https://openapi.airtel.africa";

/// Détails paiement SADAD
const SADAD_API_URL = 'https://api-s.sadad.qa';
const SADAD_PAY_URL = "https://d.sadad.qa";

//endregion
