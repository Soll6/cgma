import 'package:flutter/material.dart';

import 'routes.dart';
import 'screens/access_portal.dart';
import 'screens/achats_stocks.dart';
import 'screens/admin_fournisseurs.dart';
import 'screens/admin_formations.dart';
import 'screens/admin_home.dart';
import 'screens/admin_notifications.dart';
import 'screens/admin_parc.dart';
import 'screens/admin_parcelles.dart';
import 'screens/admin_referentiels.dart';
import 'screens/admin_subventions.dart';
import 'screens/admin_users.dart';
import 'screens/agent_caisse.dart';
import 'screens/agent_demandes.dart';
import 'screens/agent_home.dart';
import 'screens/agent_planning.dart';
import 'screens/catalogue.dart';
import 'screens/dg_home.dart';
import 'screens/dg_achats.dart';
import 'screens/dg_provinces.dart';
import 'screens/dg_rapports.dart';
import 'screens/dg_sla.dart';
import 'screens/field_home.dart';
import 'screens/formations.dart';
import 'screens/habilitations.dart';
import 'screens/manager_home.dart';
import 'screens/mission.dart';
import 'screens/mobile_work_orders.dart';
import 'screens/notifications.dart';
import 'screens/parcelles.dart';
import 'screens/producer_home.dart';
import 'screens/profile_admin.dart';
import 'screens/profile_agent.dart';
import 'screens/profile_dg.dart';
import 'screens/profile_field.dart';
import 'screens/profile_manager.dart';
import 'screens/profile_producer.dart';
import 'screens/profile_tutelle.dart';
import 'screens/profile_visitor.dart';
import 'screens/public_home.dart';
import 'screens/quote_request.dart';
import 'screens/reservations.dart';
import 'screens/security_mfa.dart';
import 'screens/tutelle_home.dart';
import 'screens/tutelle_audit.dart';
import 'screens/tutelle_rapports.dart';
import 'screens/tutelle_subventions.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const CgmaApp());
}

/// CGMA portal app — Stitch screens imported as native Flutter routes.
class CgmaApp extends StatelessWidget {
  const CgmaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CGMA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Démo : l'application ouvre sur le guichet d'accès multi-rôles.
      initialRoute: Routes.accessPortal,
      routes: {
        // Public & accès
        Routes.publicHome: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          return PublicHomeScreen(initialSection: args is String ? args : null);
        },
        Routes.catalogue: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          // args peut être un Map {homeRoute: String, role: String} ou juste une String homeRoute
          String home = args is Map ? (args['homeRoute'] as String? ?? Routes.publicHome) : (args as String? ?? Routes.publicHome);
          String? role;
          if (args is Map) {
            role = args['role'] as String?;
          }
          return CatalogueScreen(homeRoute: home, role: role);
        },
        Routes.accessPortal: (_) => const AccessPortalScreen(),
        Routes.securityMfa: (_) => const SecurityMfaScreen(),

        // Producteur / Coopérative
        Routes.producerHome: (_) => const ProducerHomeScreen(),
        Routes.quoteRequest: (_) => const QuoteRequestScreen(),
        Routes.reservations: (_) => const ReservationsScreen(),
        Routes.notifications: (_) => const NotificationsScreen(),
        Routes.parcelles: (_) => const ParcellesScreen(),
        Routes.formations: (_) => const FormationsScreen(),

        // Agent d'antenne
        Routes.agentHome: (_) => const AgentHomeScreen(),
        Routes.agentDemandes: (_) => const AgentDemandesScreen(),
        Routes.agentPlanning: (_) => const AgentPlanningScreen(),
        Routes.agentCaisse: (_) => const AgentCaisseScreen(),

        // Responsable d'antenne
        Routes.managerHome: (_) => const ManagerHomeScreen(),
        Routes.habilitations: (_) => const HabilitationsScreen(),
        Routes.achatsStocks: (_) => const AchatsStocksScreen(),

        // Agent technique de terrain
        Routes.fieldHome: (_) => const FieldHomeScreen(),
        Routes.mission: (_) => const MissionScreen(),
        Routes.mobileWorkOrders: (_) => const MobileWorkOrdersScreen(),

        // Direction, Tutelle, Administration
        Routes.dgHome: (_) => const DgHomeScreen(),
        Routes.dgSla: (_) => const DgSlaScreen(),
        Routes.dgAchats: (_) => const DgAchatsScreen(),
        Routes.dgProvinces: (_) => const DgProvincesScreen(),
        Routes.dgRapports: (_) => const DgRapportsScreen(),
        Routes.tutelleHome: (_) => const TutelleHomeScreen(),
        Routes.tutelleSubventions: (_) => const TutelleSubventionsScreen(),
        Routes.tutelleRapports: (_) => const TutelleRapportsScreen(),
        Routes.tutelleAudit: (_) => const TutelleAuditScreen(),
        Routes.adminHome: (_) => const AdminHomeScreen(),
        Routes.adminUsers: (_) => const AdminUsersScreen(),
        Routes.adminReferentiels: (_) => const AdminReferentielsScreen(),
        Routes.adminParc: (_) => const AdminParcScreen(),
        Routes.adminFormations: (_) => const AdminFormationsScreen(),
        Routes.adminNotifications: (_) => const AdminNotificationsScreen(),
        Routes.adminParcelles: (_) => const AdminParcellesScreen(),
        Routes.adminSubventions: (_) => const AdminSubventionsScreen(),
        Routes.adminFournisseurs: (_) => const AdminFournisseursScreen(),

        // Profils (8 rôles)
        Routes.profileProducer: (_) => const ProfileProducerScreen(),
        Routes.profileAgent: (_) => const ProfileAgentScreen(),
        Routes.profileManager: (_) => const ProfileManagerScreen(),
        Routes.profileField: (_) => const ProfileFieldScreen(),
        Routes.profileDg: (_) => const ProfileDgScreen(),
        Routes.profileTutelle: (_) => const ProfileTutelleScreen(),
        Routes.profileAdmin: (_) => const ProfileAdminScreen(),
        Routes.profileVisitor: (_) => const ProfileVisitorScreen(),
      },
    );
  }
}
