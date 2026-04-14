import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pos_flutter/core/config.dart';
import 'package:pos_flutter/data/local/db.dart';
import 'package:pos_flutter/data/repository/product_repository.dart';
import 'package:pos_flutter/data/repository/sale_repository.dart';
import 'package:pos_flutter/data/repository/shift_repository.dart';
import 'package:pos_flutter/data/sync/sync_service.dart';
import 'package:pos_flutter/logic/history_bloc.dart';
import 'package:pos_flutter/logic/history_event.dart';
import 'package:pos_flutter/logic/product_bloc.dart';
import 'package:pos_flutter/logic/sale_bloc.dart';
import 'package:pos_flutter/logic/shift_bloc.dart';
import 'package:pos_flutter/logic/shift_event.dart';
import 'package:pos_flutter/ui_legacy/pos/pos_screen.dart';
import 'package:pos_flutter/ui_legacy/shift/shift_management_screen.dart';
import 'package:pos_flutter/ui_legacy/history/history_screen.dart';
import 'package:pos_flutter/ui_legacy/widgets/responsive_scaffold.dart';
import 'package:pos_flutter/ui_legacy/style/app_style.dart';
import 'package:http/http.dart' as http;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Inicializar Base de Datos Local (SQLite/Drift)
  final database = AppDatabase();

  // 2. Inicializar Repositorios
  final productRepository = ProductRepository(database);
  final saleRepository = SaleRepository(database);
  final shiftRepository = ShiftRepository(database);

  // 3. Inicializar Sync Service
  final syncService = SyncService(
    saleRepository,
    productRepository,
    baseUrl: AppConfig.baseUrl,
    client: http.Client(),
  );

  syncService.startSync();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: database),
        RepositoryProvider.value(value: productRepository),
        RepositoryProvider.value(value: saleRepository),
        RepositoryProvider.value(value: shiftRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                ProductBloc(productRepository)..add(LoadProducts()),
          ),
          BlocProvider(
            create: (context) =>
                ShiftBloc(repository: shiftRepository)..add(LoadCurrentShift()),
          ),
          BlocProvider(
            create: (context) => SaleBloc(
              repository: saleRepository,
              productRepository: productRepository,
            ),
          ),
          BlocProvider(
            create: (context) =>
                HistoryBloc(saleRepository)..add(LoadHistory()),
          ),
        ],
        child: const EcosistemaPOSApp(),
      ),
    ),
  );
}

class EcosistemaPOSApp extends StatelessWidget {
  const EcosistemaPOSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ecosistema POS',
      debugShowCheckedModeBanner: false,
      theme: AppStyle.lightTheme,
      home: const ResponsiveScaffold(
        destinations: [
          NavigationDestinationData(
            label: 'Venta',
            icon: Icons.shopping_cart,
            screen: PosScreen(),
          ),
          NavigationDestinationData(
            label: 'Caja',
            icon: Icons.account_balance_wallet,
            screen: ShiftManagementScreen(),
          ),
          NavigationDestinationData(
            label: 'Historial',
            icon: Icons.history,
            screen: HistoryScreen(),
          ),
        ],
      ),
    );
  }
}
