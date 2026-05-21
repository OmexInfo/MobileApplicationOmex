import 'package:prosis_pro/l10n/app_localizations_en.dart';

/// Locale-specific strings with English fallback for untranslated entries.
final class AppLocalizationsFallback extends AppLocalizationsEn {
  AppLocalizationsFallback(this.code) : super(code);

  final String code;

  bool get _es => code == 'es';
  bool get _fr => code == 'fr';
  bool get _nl => code == 'nl';
  bool get _da => code == 'da';
  bool get _de => code == 'de';
  bool get _it => code == 'it';
  bool get _sv => code == 'sv';

  @override
  String get loginScreenHeading => _es
      ? 'Iniciar sesion'
      : _fr
          ? 'Connexion'
          : _nl
              ? 'Inloggen'
              : _da
                  ? 'Log ind'
                  : _de
                      ? 'Anmelden'
                      : _it
                          ? 'Accedi'
                          : _sv
                              ? 'Logga in'
                              : super.loginScreenHeading;

  @override
  String get loginUsernameLabel => _es
      ? 'Nombre de usuario'
      : _fr
          ? "Nom d'utilisateur"
          : _nl
              ? 'Gebruikersnaam'
              : _da
                  ? 'Brugernavn'
                  : _de
                      ? 'Benutzername'
                      : _it
                          ? 'Nome utente'
                          : _sv
                              ? 'Anvandarnamn'
                              : super.loginUsernameLabel;

  @override
  String get loginPasswordFieldHint => _es
      ? 'Contrasena'
      : _fr
          ? 'Mot de passe'
          : _nl
              ? 'Wachtwoord'
              : _da
                  ? 'Adgangskode'
                  : _de
                      ? 'Passwort'
                      : _it
                          ? 'Password'
                          : _sv
                              ? 'Losenord'
                              : super.loginPasswordFieldHint;

  @override
  String get loginForgetPassword => _es
      ? 'Olvide mi contrasena'
      : _fr
          ? 'Mot de passe oublie'
          : _nl
              ? 'Wachtwoord vergeten'
              : _da
                  ? 'Glemt adgangskode'
                  : _de
                      ? 'Passwort vergessen'
                      : _it
                          ? 'Password dimenticata'
                          : _sv
                              ? 'Glomt losenord'
                              : super.loginForgetPassword;

  @override
  String get loginBtnLb => _es
      ? 'Iniciar sesion'
      : _fr
          ? 'Connexion'
          : _nl
              ? 'Inloggen'
              : _da
                  ? 'Log ind'
                  : _de
                      ? 'Anmelden'
                      : _it
                          ? 'Accedi'
                          : _sv
                              ? 'Logga in'
                              : super.loginBtnLb;

  @override
  String get dashToolBarTitle => _es
      ? 'Panel'
      : _fr
          ? 'Tableau de bord'
          : _nl
              ? 'Dashboard'
              : _da
                  ? 'Kontrolpanel'
                  : _de
                      ? 'Dashboard'
                      : _it
                          ? 'Dashboard'
                          : _sv
                              ? 'Instrumentpanel'
                              : super.dashToolBarTitle;

  @override
  String get dashEngineSearchCardTitle => _es
      ? 'Busqueda de especificaciones del motor'
      : _fr
          ? 'Recherche des specifications moteur'
          : _nl
              ? 'Zoeken in motorspecificaties'
              : _da
                  ? 'Sog i motorspecifikationer'
                  : _de
                      ? 'Suche in Motorspezifikationen'
                      : _it
                          ? 'Ricerca specifiche motore'
                          : _sv
                              ? 'Sok motorspecifikationer'
                              : super.dashEngineSearchCardTitle;

  @override
  String get dashEngineSearchCardSubtitle => _es
      ? 'Encuentre especificaciones detalladas para cualquier motor'
      : _fr
          ? 'Trouvez les specifications detaillees pour tout moteur'
          : _nl
              ? 'Vind gedetailleerde specificaties voor elke motor'
              : _da
                  ? 'Find detaljerede specifikationer for enhver motor'
                  : _de
                      ? 'Finden Sie detaillierte Spezifikationen fur jeden Motor'
                      : _it
                          ? 'Trova specifiche dettagliate per qualsiasi motore'
                          : _sv
                              ? 'Hitta detaljerade specifikationer for valfri motor'
                              : super.dashEngineSearchCardSubtitle;

  @override
  String get actionClear => _es
      ? 'Limpiar'
      : _fr
          ? 'Effacer'
          : _nl
              ? 'Wissen'
              : _da
                  ? 'Ryd'
                  : _de
                      ? 'Loschen'
                      : _it
                          ? 'Cancella'
                          : _sv
                              ? 'Rensa'
                              : super.actionClear;

  @override
  String get actionSearch => _es
      ? 'Buscar'
      : _fr
          ? 'Rechercher'
          : _nl
              ? 'Zoeken'
              : _da
                  ? 'Sog'
                  : _de
                      ? 'Suchen'
                      : _it
                          ? 'Cerca'
                          : _sv
                              ? 'Sok'
                              : super.actionSearch;

  @override
  String get dialogCancel => _es
      ? 'Cancelar'
      : _fr
          ? 'Annuler'
          : _nl
              ? 'Annuleren'
              : _da
                  ? 'Annuller'
                  : _de
                      ? 'Abbrechen'
                      : _it
                          ? 'Annulla'
                          : _sv
                              ? 'Avbryt'
                              : super.dialogCancel;

  @override
  String get settingsSelectLanguageTitle => _es
      ? 'Seleccionar idioma'
      : _fr
          ? 'Choisir la langue'
          : _nl
              ? 'Selecteer taal'
              : _da
                  ? 'Vaelg sprog'
                  : _de
                      ? 'Sprache auswahlen'
                      : _it
                          ? 'Seleziona lingua'
                          : _sv
                              ? 'Valj sprak'
                              : super.settingsSelectLanguageTitle;

  @override
  String get settingsLanguageSystem => _es
      ? 'Predeterminado del sistema'
      : _fr
          ? 'Systeme'
          : _nl
              ? 'Systeemstandaard'
              : _da
                  ? 'Systemstandard'
                  : _de
                      ? 'Systemstandard'
                      : _it
                          ? 'Predefinito di sistema'
                          : _sv
                              ? 'Systemstandard'
                              : super.settingsLanguageSystem;

  @override
  String get navEngineSpec => _es
      ? 'Especificaciones'
      : _fr
          ? 'Specifications moteur'
          : _nl
              ? 'Motorspecificaties'
              : _da
                  ? 'Motorspecifikation'
                  : _de
                      ? 'Motorspezifikation'
                      : _it
                          ? 'Specifiche motore'
                          : _sv
                              ? 'Motorspecifikation'
                              : super.navEngineSpec;

  @override
  String get navBulletin => _es
      ? 'Boletin'
      : _fr
          ? 'Bulletin'
          : _nl
              ? 'Bulletin'
              : _da
                  ? 'Bulletin'
                  : _de
                      ? 'Bulletin'
                      : _it
                          ? 'Bollettino'
                          : _sv
                              ? 'Bulletin'
                              : super.navBulletin;

  @override
  String get navShopCounter => _es
      ? 'Mostrador'
      : _fr
          ? 'Comptoir atelier'
          : _nl
              ? 'Werkplaatsbalie'
              : _da
                  ? 'Vaerkstedsdisk'
                  : _de
                      ? 'Werkstattschalter'
                      : _it
                          ? 'Banco officina'
                          : _sv
                              ? 'Verkstadsdisk'
                              : super.navShopCounter;

  @override
  String get navShopTools => _es
      ? 'Herramientas'
      : _fr
          ? 'Outils atelier'
          : _nl
              ? 'Werkplaats tools'
              : _da
                  ? 'Vaerktoj'
                  : _de
                      ? 'Werkzeuge'
                      : _it
                          ? 'Strumenti officina'
                          : _sv
                              ? 'Verktyg'
                              : super.navShopTools;

  @override
  String get navEngineArticle => _es
      ? 'Articulo motor'
      : _fr
          ? 'Article moteur'
          : _nl
              ? 'Motorartikel'
              : _da
                  ? 'Motorartikel'
                  : _de
                      ? 'Motorartikel'
                      : _it
                          ? 'Articolo motore'
                          : _sv
                              ? 'Motorartikel'
                              : super.navEngineArticle;
}

