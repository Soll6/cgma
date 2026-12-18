/// Named routes for the imported Stitch screens and their portal extensions.
abstract final class Routes {
  // Public
  static const publicHome = '/';
  static const catalogue = '/catalogue';

  // Producteur / Coopérative
  static const producerHome = '/producteur';
  static const quoteRequest = '/producteur/devis';
  static const reservations = '/producteur/reservations';
  static const notifications = '/producteur/notifications';
  static const parcelles = '/producteur/parcelles';
  static const formations = '/producteur/formations';

  // Agent d'antenne
  static const agentHome = '/agent';
  static const agentDemandes = '/agent/demandes';
  static const agentPlanning = '/agent/planning';
  static const agentCaisse = '/agent/caisse';

  // Responsable d'antenne
  static const managerHome = '/responsable';
  static const habilitations = '/responsable/habilitations';
  static const achatsStocks = '/responsable/achats';

  // Agent technique de terrain
  static const fieldHome = '/terrain';
  static const mission = '/terrain/mission';
  static const mobileWorkOrders = '/mobile/ordres-travail';

  // Direction Générale
  static const dgHome = '/direction';
  static const dgSla = '/direction/sla';
  static const dgAchats = '/direction/achats';
  static const dgProvinces = '/direction/provinces';
  static const dgRapports = '/direction/rapports';

  // Tutelle & Auditeurs
  static const tutelleHome = '/tutelle';
  static const tutelleSubventions = '/tutelle/subventions';
  static const tutelleRapports = '/tutelle/rapports';
  static const tutelleAudit = '/tutelle/audit';

  // Administrateur Système
  static const adminHome = '/admin';
  static const adminUsers = '/admin/utilisateurs';
  static const adminReferentiels = '/admin/referentiels';
  static const adminParc = '/admin/parc';
  static const adminFormations = '/admin/formations';
  static const adminNotifications = '/admin/notifications';
  static const adminParcelles = '/admin/parcelles';
  static const adminSubventions = '/admin/subventions';
  static const adminFournisseurs = '/admin/fournisseurs';

  // Accès & sécurité
  static const accessPortal = '/acces';
  static const securityMfa = '/acces/securite';

  // Profils
  static const profileProducer = '/profil/producteur';
  static const profileAgent = '/profil/agent-antenne';
  static const profileManager = '/profil/responsable-antenne';
  static const profileField = '/profil/agent-terrain';
  static const profileDg = '/profil/direction-generale';
  static const profileTutelle = '/profil/tutelle';
  static const profileAdmin = '/profil/administrateur';
  static const profileVisitor = '/profil/visiteur';
}
